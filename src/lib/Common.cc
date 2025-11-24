#include <llvm/IR/InlineAsm.h>
#include <llvm/IR/InstIterator.h>
#include <llvm/IR/Instructions.h>
#include <llvm/IR/IntrinsicInst.h>
#include <llvm/IR/Operator.h>
#include <llvm/IR/DebugInfoMetadata.h>
#include <llvm/IR/DebugInfo.h>
#include <llvm/BinaryFormat/Dwarf.h>
#include <fstream>
#include <regex>
#include "Common.h"
#include "Config.h"


// Map from struct elements to its name
static map<string, set<StringRef>>elementsStructNameMap;

// Structure to store struct information with function pointers
struct StructWithFptr {
	string name;
	string layout;  // String representation of field types
	StructType *type;
	string moduleName;
	unsigned numFields;
	vector<pair<unsigned, string>> functionPointerFields;  // (index, type_string)
	string sourceFile;  // Source file location
	unsigned sourceLine;  // Source line number
};

// Global map to store unique structs with function pointers (for final output)
// Key: struct_name + layout
static map<string, StructWithFptr> uniqueStructsWithFptr;

// Global set to store ALL struct types with function pointers (including duplicates)
// Used for cast checking - no deduplication
static set<StructType*> allStructsWithFptr;

// Counter for reported casts
static unsigned reportedCastsCount = 0;
static const unsigned MAX_REPORTED_CASTS = 100;  // Limit output

// Helper function to normalize struct names by removing LLVM numeric suffixes
// e.g., "struct.ASN1_ADB_st.968" -> "struct.ASN1_ADB_st"
string normalizeStructName(const string &name) {
	string normalized = name;
	// Check if the name ends with a pattern like ".digits"
	size_t lastDot = normalized.rfind('.');
	if (lastDot != string::npos) {
		// Check if everything after the last dot is a digit
		bool allDigits = true;
		for (size_t i = lastDot + 1; i < normalized.length(); ++i) {
			if (!isdigit(normalized[i])) {
				allDigits = false;
				break;
			}
		}
		// If it's all digits after the last dot, remove the suffix
		if (allDigits && lastDot + 1 < normalized.length()) {
			normalized = normalized.substr(0, lastDot);
		}
	}
	return normalized;
}

// Helper function to recursively search for DICompositeType in debug info
void searchForStructDebugInfo(DIType *Ty, const string &structName, const string &normalizedName,
                                string &sourceFile, unsigned &sourceLine, bool &found,
                                set<DIType*> &visited) {
	if (!Ty || found) return;

	// Check if we've already visited this type (cycle detection)
	if (visited.find(Ty) != visited.end()) return;
	visited.insert(Ty);

	// Unwrap derived types
	if (DIDerivedType *DTy = dyn_cast<DIDerivedType>(Ty)) {
		searchForStructDebugInfo(DTy->getBaseType(), structName, normalizedName, sourceFile, sourceLine, found, visited);
		return;
	}

	// Check if it's a composite type (struct/union/class)
	if (DICompositeType *CTy = dyn_cast<DICompositeType>(Ty)) {
		if (CTy->getTag() == llvm::dwarf::DW_TAG_structure_type ||
		    CTy->getTag() == llvm::dwarf::DW_TAG_class_type) {
			string typeName = CTy->getName().str();

			// Match by name (with or without numeric suffix)
			if (typeName == structName || typeName == normalizedName) {
				DIFile *File = CTy->getFile();
				if (File && CTy->getLine() > 0) {
					sourceFile = File->getFilename().str();
					sourceLine = CTy->getLine();
					found = true;
					return;
				}
			}
		}

		// Also search in elements (nested types) - but limit depth to avoid performance issues
		if (visited.size() < 100) {  // Limit recursion depth
			for (auto *Element : CTy->getElements()) {
				if (found) break;
				if (DIType *ElemTy = dyn_cast<DIType>(Element)) {
					searchForStructDebugInfo(ElemTy, structName, normalizedName, sourceFile, sourceLine, found, visited);
				}
			}
		}
	}
}

// Helper function to find source location for a struct type using debug info
// Returns true if found, false otherwise
bool findStructSourceLocation(Module *M, StructType *STy, string &sourceFile, unsigned &sourceLine) {
	sourceFile = "";
	sourceLine = 0;

	if (!STy || !STy->hasName())
		return false;

	// Get the struct name without "struct." prefix
	string structName = STy->getName().str();
	if (structName.find("struct.") == 0) {
		structName = structName.substr(7);  // Remove "struct." prefix
	}

	// Also try without numeric suffix
	string normalizedName = normalizeStructName(structName);
	bool found = false;
	set<DIType*> visited;  // Track visited types to prevent infinite recursion

	// Search through all functions for debug info
	for (Function &F : *M) {
		if (found) break;

		// Skip declarations
		if (F.isDeclaration()) continue;

		// Search through instructions for debug info
		for (BasicBlock &BB : F) {
			for (Instruction &I : BB) {
				// Check debug intrinsics
				if (DbgDeclareInst *DDI = dyn_cast<DbgDeclareInst>(&I)) {
					if (DILocalVariable *LV = DDI->getVariable()) {
						visited.clear();  // Clear visited set for each new search
						searchForStructDebugInfo(LV->getType(), structName, normalizedName,
						                          sourceFile, sourceLine, found, visited);
						if (found) return true;
					}
				}
				else if (DbgValueInst *DVI = dyn_cast<DbgValueInst>(&I)) {
					if (DILocalVariable *LV = DVI->getVariable()) {
						visited.clear();  // Clear visited set for each new search
						searchForStructDebugInfo(LV->getType(), structName, normalizedName,
						                          sourceFile, sourceLine, found, visited);
						if (found) return true;
					}
				}
			}
		}
	}

	// Also search through all compile units for retained types
	if (NamedMDNode *CU_Nodes = M->getNamedMetadata("llvm.dbg.cu")) {
		for (unsigned i = 0, e = CU_Nodes->getNumOperands(); i != e; ++i) {
			DICompileUnit *CU = cast<DICompileUnit>(CU_Nodes->getOperand(i));

			// Search through retainedTypes
			for (auto *Ty : CU->getRetainedTypes()) {
				visited.clear();  // Clear visited set for each new search
				searchForStructDebugInfo(cast<DIType>(Ty), structName, normalizedName,
				                          sourceFile, sourceLine, found, visited);
				if (found) return true;
			}

			// Search through global variables
			for (auto *GVE : CU->getGlobalVariables()) {
				DIGlobalVariable *GV = GVE->getVariable();
				if (!GV) continue;

				visited.clear();  // Clear visited set for each new search
				searchForStructDebugInfo(GV->getType(), structName, normalizedName,
				                          sourceFile, sourceLine, found, visited);
				if (found) return true;
			}
		}
	}

	return found;
}

// Helper function to normalize type strings by removing numeric suffixes from struct references
// e.g., "%struct.ASN1_TEMPLATE_st.49*" -> "%struct.ASN1_TEMPLATE_st*"
string normalizeTypeString(const string &typeStr) {
	string normalized = typeStr;
	size_t pos = 0;

	// Find all occurrences of %struct.NAME.DIGITS and replace with %struct.NAME
	while ((pos = normalized.find("%struct.", pos)) != string::npos) {
		// Find the end of the struct type name
		size_t endPos = pos + 8; // length of "%struct."

		// Scan forward to find the pattern: ".digits" followed by * or > or space or end
		while (endPos < normalized.length()) {
			if (normalized[endPos] == '.') {
				// Check if this is followed by digits
				size_t digitStart = endPos + 1;
				size_t digitEnd = digitStart;
				while (digitEnd < normalized.length() && isdigit(normalized[digitEnd])) {
					++digitEnd;
				}

				// If we found digits and they're followed by * or > or space or end
				if (digitEnd > digitStart && digitEnd < normalized.length() &&
				    (normalized[digitEnd] == '*' || normalized[digitEnd] == '>' ||
				     normalized[digitEnd] == ' ' || normalized[digitEnd] == ',' ||
				     normalized[digitEnd] == ')')) {
					// Remove the ".digits" part
					normalized.erase(endPos, digitEnd - endPos);
					break;
				}
			}
			++endPos;
			// Stop at delimiters
			if (normalized[endPos] == '*' || normalized[endPos] == '>' ||
			    normalized[endPos] == ' ' || normalized[endPos] == ',' ||
			    normalized[endPos] == ')') {
				break;
			}
		}

		pos = endPos;
	}

	return normalized;
}

bool trimPathSlash(string &path, int slash) {
	while (slash > 0) {
		path = path.substr(path.find('/') + 1);
		--slash;
	}

	return true;
}

string getFileName(DILocation *Loc, DISubprogram *SP) {
	string FN;
	if (Loc)
		FN = Loc->getFilename().str();
	else if (SP)
		FN = SP->getFilename().str();
	else
		return "";

	int slashToTrim = 2;
	char *user = getlogin();
	if (strstr(user, "kjlu")) {
		slashToTrim = 0;
		trimPathSlash(FN, slashToTrim);
		FN = string(LINUX_SOURCE_KASE) + "/" + FN;
		//FN = string(FIREFOX_SOURCE) + "/" + FN;
	} else {
		OP << "== Warning: please specify the path of source code.";
	}

	return FN;
}

/// Check if the value is a constant.
bool isConstant(Value *V) {
	// Invalid input.
	if (!V) 
		return false;

	// The value is a constant.
	Constant *Ct = dyn_cast<Constant>(V);
	if (Ct) 
		return true;

	return false;
}

/// Get the source code line
string getSourceLine(string fn_str, unsigned lineno) {
	std::ifstream sourcefile(fn_str);
	string line;
	sourcefile.seekg(ios::beg);

	for(int n = 0; n < lineno - 1; ++n){
		sourcefile.ignore(std::numeric_limits<streamsize>::max(), '\n');
	}
	getline(sourcefile, line);

	return line;
}

string getSourceFuncName(Instruction *I) {

	DILocation *Loc = getSourceLocation(I);
	if (!Loc)
		return "";
	unsigned lineno = Loc->getLine();
	std::string fn_str = getFileName(Loc);
	string line = getSourceLine(fn_str, lineno);

	while(line[0] == ' ' || line[0] == '\t')
		line.erase(line.begin());
	line = line.substr(0, line.find('('));
	return line;
}

string getValueName(Value* V){
	std::string Str;
	raw_string_ostream OS(Str);
	V->printAsOperand(OS,false);
	return OS.str();
}

string extractMacro(string line, Instruction *I) {
	string macro, word, FnName;
	std::regex caps("[^\\(][_A-Z][_A-Z0-9]+[\\);,]+");
	smatch match;

	// detect function macros
	if (CallInst *CI = dyn_cast<CallInst>(I)) {
		FnName = getCalledFuncName(CI).str();
		caps = "[_A-Z][_A-Z0-9]{2,}";
		std::regex keywords("(\\s*)(for|if|while)(\\s*)(\\()");

		if (regex_search(line, match, keywords))
			line = line.substr(match[0].length());

		if (line.find(FnName) != std::string::npos) {
			if (regex_search(FnName, match, caps))
				return FnName;

		} else {
			//identify non matching functions as macros
			//std::count(line.begin(), line.end(), '"') > 0
			std::size_t eq_pos = line.find_last_of("=");
			if (eq_pos == std::string::npos)
				eq_pos = 0;
			else
				++eq_pos;

			std::size_t paren = line.find('(', eq_pos);
			return line.substr(eq_pos, paren-eq_pos);
		}

	} else {
		// detect macro constant variables
		std::size_t lhs = -1;
		stringstream iss(line.substr(lhs+1));

		while (iss >> word) {
			if (regex_search(word, match, caps)) {
				macro = word;
				return macro;
			}
		}
	}

	return "";
}

/// Get called function name of V.
StringRef getCalledFuncName(CallInst *CI) {

	Value *V;
	V = CI->getCalledOperand();
	assert(V);

	InlineAsm *IA = dyn_cast<InlineAsm>(V);
	if (IA)
		return StringRef(IA->getAsmString());

	User *UV = dyn_cast<User>(V);
	if (UV) {
		if (UV->getNumOperands() > 0) {
			Value *VUV = UV->getOperand(0);
			return VUV->getName();
		}
	}

	return V->getName();
}

DILocation *getSourceLocation(Instruction *I) {
	if (!I)
		return NULL;

	MDNode *N = I->getMetadata("dbg");
	if (!N)
		return NULL;

	DILocation *Loc = dyn_cast<DILocation>(N);
	if (!Loc || Loc->getLine() < 1)
		return NULL;

	return Loc;
}

/// Print out source code information to facilitate manual analyses.
void printSourceCodeInfo(Value *V, string Tag) {
	Instruction *I = dyn_cast<Instruction>(V);
	if (!I)
		return;

	DILocation *Loc = getSourceLocation(I);
	if (!Loc)
		return;

	unsigned LineNo = Loc->getLine();
	std::string FN = getFileName(Loc);
	string line = getSourceLine(FN, LineNo);
	FN = Loc->getFilename().str();
	//FN = FN.substr(FN.find('/') + 1);
	//FN = FN.substr(FN.find('/') + 1);

	while(line[0] == ' ' || line[0] == '\t')
		line.erase(line.begin());
	OP << " ["
		<< "\033[34m" << Tag << "\033[0m" << "] "
		<< FN
		<< " +" << LineNo
		//#ifdef PRINT_SOURCE_LINE
		<< " "
		<< "\033[35m" << line << "\033[0m" <<'\n';
	OP<<*I
		//#endif
		<<"\n";
}

// write src info to file
void WriteSourceInfoIntoFile(Value *V, string file_name) {
	Instruction *I = dyn_cast<Instruction>(V);
	if (!I)
		return;
	DILocation *Loc = getSourceLocation(I);
	if (!Loc)
		return;
	unsigned LineNo = Loc->getLine();
	std::string FN = getFileName(Loc);
	FN = Loc->getFilename().str();
	string srcInfo = FN+" +"+to_string(LineNo)+"\t";
	std::ofstream oFile;
	oFile.open(file_name, std::ios::out | std::ios::app);
	oFile<<srcInfo;
	oFile.close();
}


void printSourceCodeInfo(Function *F, string Tag) {

	DISubprogram *SP = F->getSubprogram();

	if (SP) {
		string FN = getFileName(NULL, SP);
		string line = getSourceLine(FN, SP->getLine());
		while(line[0] == ' ' || line[0] == '\t')
			line.erase(line.begin());

		FN = SP->getFilename().str();
		//FN = FN.substr(FN.find('/') + 1);
		//FN = FN.substr(FN.find('/') + 1);

		OP << " ["
			<< "\033[34m" << Tag << "\033[0m" << "] "
			<< FN
			<< " +" << SP->getLine()
#ifdef PRINT_SOURCE_LINE
			<< " "
			<< F->getName() 
			//<< "\033[35m" << line << "\033[0m" 
#endif
			<<'\n';
	}
#ifdef PRINT_SOURCE_LINE
	else {
		OP << " ["
			<< "\033[34m" << "??" << "\033[0m" << "] "
			//<< F->getParent()->getName()<<": "<<F->getName()<<'\n';
			<< F->getName()<<'\n';
	}
#endif
}

void WriteSourceInfoIntoFile(Function *F, string file_name) {
	DISubprogram *SP = F->getSubprogram();
	string srcInfo = "";
	std::ofstream oFile;
	oFile.open(file_name, std::ios::out | std::ios::app);
	if (SP) {
		string FN = getFileName(NULL, SP);
		string ln = to_string(SP->getLine());
		srcInfo = FN+" +"+ln+"\t";
		oFile<<srcInfo;
	} else {
		oFile<<F->getName().str()<<"\t";
	}
	oFile.close();
}


string getMacroInfo(Value *V) {

	Instruction *I = dyn_cast<Instruction>(V);
	if (!I) return "";

	DILocation *Loc = getSourceLocation(I);
	if (!Loc) return "";

	unsigned LineNo = Loc->getLine();
	std::string FN = getFileName(Loc);
	string line = getSourceLine(FN, LineNo);
	FN = Loc->getFilename().str();
	const char *filename = FN.c_str();
	filename = strchr(filename, '/') + 1;
	filename = strchr(filename, '/') + 1;
	int idx = filename - FN.c_str();

	while(line[0] == ' ' || line[0] == '\t')
		line.erase(line.begin());

	string macro = extractMacro(line, I);

	//clean up the ending and whitespaces
	macro.erase(std::remove (macro.begin(), macro.end(),' '), macro.end());
	unsigned length = 0;
	for (auto it = macro.begin(), e = macro.end(); it != e; ++it)
		if (*it == ')' || *it == ';' || *it == ',') {
			macro = macro.substr(0, length);
			break;
		} else {
			++length;
		}

	return macro;
}

/// Get source code information of this value
void getSourceCodeInfo(Value *V, string &file,
		unsigned &line) {
	file = "";
	line = 0;

	auto I = dyn_cast<Instruction>(V);
	if (!I)
		return;

	MDNode *N = I->getMetadata("dbg");
	if (!N)
		return;

	DILocation *Loc = dyn_cast<DILocation>(N);
	if (!Loc || Loc->getLine() < 1)
		return;

	file = Loc->getFilename().str();
	line = Loc->getLine();
}

int8_t getArgNoInCall(CallInst *CI, Value *Arg) {

	int8_t Idx = 0;
	for (auto AI = CI->arg_begin(), E = CI->arg_end(); 
			AI != E; ++AI) {
		if (*AI == Arg) {
			return Idx;
		}
		++Idx;
	}
	return -1;
}

Argument *getParamByArgNo(Function *F, int8_t ArgNo) {

	if (ArgNo >= F->arg_size())
		return NULL;

	int8_t idx = 0;
	Function::arg_iterator ai = F->arg_begin();
	while (idx != ArgNo) {
		++ai;
		++idx;
	}
	return ai;
}

// elemementStructMap is useful 
void LoadElementsStructNameMap(
		vector<pair<Module*, StringRef>> &Modules) {

	for (auto M : Modules) {
		for (auto STy : M.first->getIdentifiedStructTypes()) {
			assert(STy->hasName());
			if (STy->isOpaque())
				continue;

			string strSTy = structTyStr(STy);
			elementsStructNameMap[strSTy].insert(STy->getName());
		}
	}
}

void CollectStructsWithFunctionPointers(
		vector<pair<Module*, StringRef>> &Modules) {

	for (auto M : Modules) {
		Module *Mod = M.first;
		StringRef ModName = M.second;

		for (auto STy : Mod->getIdentifiedStructTypes()) {
			// Skip opaque struct types (forward declarations without definition)
			if (STy->isOpaque())
				continue;

			// Check if this struct contains function pointers (directly or indirectly)
			if (aggresiveCheckIfFptr(STy)) {
				StructWithFptr structInfo;

				// Get struct name
				string originalName;
				if (STy->hasName()) {
					originalName = STy->getName().str();
					structInfo.name = originalName;
				} else {
					originalName = "<anonymous>";
					structInfo.name = "<anonymous>";
				}

				// Build layout string (concatenation of all field types)
				// Use normalized type strings for deduplication
				string layoutStr;
				unsigned numElements = STy->getNumElements();
				for (unsigned i = 0; i < numElements; ++i) {
					Type *fieldType = STy->getElementType(i);
					string fieldTypeStr;
					raw_string_ostream rso(fieldTypeStr);
					fieldType->print(rso);
					rso.flush();

					// Normalize the type string for deduplication
					string normalizedFieldType = normalizeTypeString(fieldTypeStr);
					layoutStr += normalizedFieldType + ";";

					// Record if this field is a function pointer
					if (fieldType->isPointerTy()) {
						string typeStr;
						raw_string_ostream stream(typeStr);
						fieldType->print(stream);
						stream.flush();
						if (typeStr.find("(") != string::npos && typeStr.find(")*") != string::npos) {
							structInfo.functionPointerFields.push_back(make_pair(i, fieldTypeStr));
						}
					}
				}

				structInfo.layout = layoutStr;
				structInfo.type = STy;
				structInfo.moduleName = ModName.str();
				structInfo.numFields = numElements;

				// Try to find source location from debug info
				string srcFile;
				unsigned srcLine;
				if (findStructSourceLocation(Mod, STy, srcFile, srcLine)) {
					structInfo.sourceFile = srcFile;
					structInfo.sourceLine = srcLine;
				} else {
					structInfo.sourceFile = "";
					structInfo.sourceLine = 0;
				}

				// Create unique key: normalized_struct_name + normalized_layout
				string normalizedName = normalizeStructName(originalName);
				string uniqueKey = normalizedName + "|" + structInfo.layout;

				// Store in ALL structs set (no deduplication)
				allStructsWithFptr.insert(STy);

				// Store only if not already present (deduplication for output)
				if (uniqueStructsWithFptr.find(uniqueKey) == uniqueStructsWithFptr.end()) {
					uniqueStructsWithFptr[uniqueKey] = structInfo;
				}
			}
		}
	}
}

// Helper function to check if a type involves a struct with function pointers
// Unwraps pointers to get to the underlying struct type
bool typeInvolvesStructWithFptr(Type *Ty) {
	if (!Ty) return false;

	// Unwrap pointer types
	while (Ty->isPointerTy()) {
		Ty = Ty->getPointerElementType();
	}

	// Check if it's a struct type with function pointers
	if (StructType *STy = dyn_cast<StructType>(Ty)) {
		return allStructsWithFptr.find(STy) != allStructsWithFptr.end();
	}

	return false;
}

// Function to check and report casts involving structs with function pointers
void checkCastInvolvingStructWithFptr(CastInst *CI, Module *M) {
	if (!CI) return;

	// Stop reporting after reaching the limit
	if (reportedCastsCount >= MAX_REPORTED_CASTS) return;

	Type *srcType = CI->getSrcTy();
	Type *destType = CI->getDestTy();

	bool srcHasFptr = typeInvolvesStructWithFptr(srcType);
	bool destHasFptr = typeInvolvesStructWithFptr(destType);

	// Only report if at least one side involves a struct with function pointers
	if (!srcHasFptr && !destHasFptr) return;

	++reportedCastsCount;

	// Get source location if available
	DILocation *Loc = CI->getDebugLoc();

	OP << "\n" << KRED << "=============== CAST INVOLVING STRUCT WITH FPTR ===============" << KNRM << "\n";

	if (Loc) {
		OP << KMAG << "Source Location: " << KNRM
		   << Loc->getFilename() << ":" << Loc->getLine() << "\n";
	}

	OP << KBLU << "Module: " << KNRM << M->getName() << "\n";
	OP << KYEL << "Cast Instruction: " << KNRM << *CI << "\n";

	OP << KGRN << "From Type: " << KNRM << *srcType;
	if (srcHasFptr) {
		OP << KRED << "  <-- Contains function pointer struct" << KNRM;
	}
	OP << "\n";

	OP << KGRN << "To Type: " << KNRM << *destType;
	if (destHasFptr) {
		OP << KRED << "  <-- Contains function pointer struct" << KNRM;
	}
	OP << "\n";

	// Show the underlying struct types
	Type *srcUnwrapped = srcType;
	while (srcUnwrapped->isPointerTy()) {
		srcUnwrapped = srcUnwrapped->getPointerElementType();
	}
	if (StructType *srcStruct = dyn_cast<StructType>(srcUnwrapped)) {
		if (srcHasFptr) {
			OP << "    Source struct: " << srcStruct->getName() << "\n";
		}
	}

	Type *destUnwrapped = destType;
	while (destUnwrapped->isPointerTy()) {
		destUnwrapped = destUnwrapped->getPointerElementType();
	}
	if (StructType *destStruct = dyn_cast<StructType>(destUnwrapped)) {
		if (destHasFptr) {
			OP << "    Dest struct: " << destStruct->getName() << "\n";
		}
	}

	OP << KRED << "================================================================" << KNRM << "\n";

	// Print summary message if we hit the limit
	if (reportedCastsCount == MAX_REPORTED_CASTS) {
		OP << "\n" << KYEL << "Note: Reached maximum of " << MAX_REPORTED_CASTS
		   << " reported casts. Additional casts not shown." << KNRM << "\n";
	}
}

void PrintStructsWithFunctionPointers() {

	OP << "\n============================================================\n";
	OP << "Structs Containing Function Pointers (Deduplicated)\n";
	OP << "============================================================\n\n";

	unsigned structCount = 0;

	for (auto &entry : uniqueStructsWithFptr) {
		StructWithFptr &structInfo = entry.second;
		++structCount;

		// Output struct name
		OP << "[" << structCount << "] ";
		OP << KGRN << "Struct Name: " << KNRM << structInfo.name << "\n";

		// Output source location if available
		if (!structInfo.sourceFile.empty() && structInfo.sourceLine > 0) {
			OP << "    " << KMAG << "Source Location: " << KNRM
			   << structInfo.sourceFile << ":" << structInfo.sourceLine << "\n";
		}

		// Output module/file location
		OP << "    " << KBLU << "Module: " << KNRM << structInfo.moduleName << "\n";

		// Output struct definition (field types)
		OP << "    " << KYEL << "Definition:\n" << KNRM;
		OP << "    struct " << structInfo.name << " {\n";

		StructType *STy = structInfo.type;
		for (unsigned i = 0; i < structInfo.numFields; ++i) {
			Type *fieldType = STy->getElementType(i);
			string fieldTypeStr;
			raw_string_ostream rso(fieldTypeStr);
			fieldType->print(rso);
			rso.flush();

			OP << "        [" << i << "] " << fieldTypeStr;

			// Check if this field is a function pointer
			bool isFptr = false;
			for (auto &fptrField : structInfo.functionPointerFields) {
				if (fptrField.first == i) {
					isFptr = true;
					break;
				}
			}
			if (isFptr) {
				OP << KRED << "  <-- FUNCTION POINTER" << KNRM;
			}
			OP << "\n";
		}
		OP << "    }\n";

		// Output total size information
		OP << "    " << KCYN << "Number of fields: " << KNRM << structInfo.numFields << "\n";
		OP << "\n";
	}

	OP << "============================================================\n";
	OP << "Total unique structs with function pointers: " << structCount << "\n";
	OP << "============================================================\n\n";
}

void cleanString(string &str) {
	// process string
	// remove c++ class type added by compiler
	size_t pos = str.find("(%class.");
	if (pos != string::npos) {
		//regex pattern1("\\(\\%class\\.[_A-Za-z0-9]+\\*,?");
		regex pattern("^[_A-Za-z0-9]+\\*,?");
		smatch match;
		string str_sub = str.substr(pos + 8);
		if (regex_search(str_sub, match, pattern)) {
			str.replace(pos + 1, 7 + match[0].length(), "");
		}
	}
	string::iterator end_pos = remove(str.begin(), str.end(), ' ');
	str.erase(end_pos, str.end());
}

//#define HASH_SOURCE_INFO
string funcTypeString(FunctionType *FTy) {

	string output;
	for (FunctionType::param_iterator pi = FTy->param_begin();
			pi != FTy->param_end(); ++ pi) {
		Type *PTy = *pi;
		string sig;
		raw_string_ostream rso(sig);
		PTy->print(rso);
		output += rso.str();
		//output += to_string(PTy->getTypeID());
		//output += ","; 
	}
	return output;
}

size_t funcHash(Function *F, bool withName) {

	hash<string> str_hash;
	string output;

#ifdef HASH_SOURCE_INFO
	DISubprogram *SP = F->getSubprogram();

	if (SP) {
		output = SP->getFilename();
		output = output + to_string(uint_hash(SP->getLine()));
	}
	else {
#endif
		string sig;
		raw_string_ostream rso(sig);
		FunctionType *FTy = F->getFunctionType();
		FTy->print(rso);
		output = rso.str();
		//output = funcTypeString(FTy);

		if (withName)
			output += F->getName();
#ifdef HASH_SOURCE_INFO
	}
#endif
	// process string
	cleanString(output);

	return str_hash(output);
}

size_t callHash(CallInst *CI) {

	CallBase *CB = dyn_cast<CallBase>(CI);
	//Value *CO = CI->getCalledOperand();
	//if (CO) {
	//	Function *CF = dyn_cast<Function>(CO);
	//	if (CF)
	//		return funcHash(CF);
	//}
	hash<string> str_hash;
	string sig;
	raw_string_ostream rso(sig);
	FunctionType *FTy = CB->getFunctionType();
	FTy->print(rso);
	string strip_str = rso.str();
	//string strip_str = funcTypeString(FTy);
	cleanString(strip_str);

	return str_hash(strip_str);
}

string structTyStr(StructType *STy) {
	string ty_str;
	string sig;
	for (auto Ty : STy->elements()) {
		ty_str += to_string(Ty->getTypeID());
	}
	return ty_str;
}

void structTypeHash(StructType *STy, set<size_t> &HSet) {
	hash<string> str_hash;
	string sig;
	string ty_str;

	// TODO: Use more but reliable information
	// FIXME: A few cases may not even have a name
	if (STy->hasName()) {
		ty_str = STy->getName().str();
		HSet.insert(str_hash(ty_str));
	}
	else {
		string sstr = structTyStr(STy);
		if (elementsStructNameMap.find(sstr) 
				!= elementsStructNameMap.end()) {
			for (auto SStr : elementsStructNameMap[sstr]) {
				ty_str = SStr.str();
				HSet.insert(str_hash(ty_str));
			}
		}
	}
}

size_t typeHash(Type *Ty) {
	hash<string> str_hash;
	string sig;
	string ty_str;

	if (StructType *STy = dyn_cast<StructType>(Ty)) {
		string layoutSig;
		if (!STy->isOpaque()) {
			layoutSig = structTyStr(STy);
		}

		if (STy->hasName()) {
			ty_str = STy->getName().str();
			if (!layoutSig.empty()) {
				ty_str.push_back('#');
				ty_str += layoutSig;
			}
		} else if (!layoutSig.empty()) {
			ty_str = layoutSig;
			auto It = elementsStructNameMap.find(layoutSig);
			if (It != elementsStructNameMap.end() && !It->second.empty()) {
				ty_str.push_back('#');
				ty_str += It->second.begin()->str();
			}
		}

		if (ty_str.empty()) {
			raw_string_ostream rso(sig);
			STy->print(rso);
			ty_str = rso.str();
			string::iterator end_pos = remove(ty_str.begin(), ty_str.end(), ' ');
			ty_str.erase(end_pos, ty_str.end());
		}
	}
#ifdef SOUND_MODE
	else if (ArrayType *ATy = dyn_cast<ArrayType>(Ty)) {

		// Compiler sometimes fails recoginize size of array (compiler
		// bug?), so let's just use the element type

		//Ty = ATy->getElementType();
		raw_string_ostream rso(sig);
		Ty->print(rso);
		ty_str = rso.str() + "[array]";
		string::iterator end_pos = remove(ty_str.begin(), ty_str.end(), ' ');
		ty_str.erase(end_pos, ty_str.end());
	}
#endif
	else {
		raw_string_ostream rso(sig);
		Ty->print(rso);
		ty_str = rso.str();
		string::iterator end_pos = remove(ty_str.begin(), ty_str.end(), ' ');
		ty_str.erase(end_pos, ty_str.end());
	}
	return str_hash(ty_str);
}

size_t hashIdxHash(size_t Hs, int Idx) {
	hash<string> str_hash;
	return Hs + str_hash(to_string(Idx));
}

size_t typeIdxHash(Type *Ty, int Idx) {
	return hashIdxHash(typeHash(Ty), Idx);
}

size_t strIntHash(string str, int i) {
	hash<string> str_hash;
	// FIXME: remove pos
	size_t pos = str.rfind("/");
	return str_hash(str.substr(0, pos) + to_string(i));
}

size_t moduleTypeHash(Module *M, size_t TyH) {
	hash<string> str_hash;
	return str_hash(M->getName().str() + to_string(TyH));
}

int64_t getGEPOffset(const Value *V, const DataLayout *DL) {

	const GEPOperator *GEP = dyn_cast<GEPOperator>(V);

	int64_t offset = 0;
	const Value *baseValue = GEP->getPointerOperand()->stripPointerCasts();
	// If we have yet another nested GEP const expr, accumulate its offset
	// The reason why we don't accumulate nested GEP instruction's offset is
	// that we aren't required to. Also, it is impossible to do that because
	// we are not sure if the indices of a GEP instruction contains all-consts or not.
	if (const ConstantExpr *cexp = dyn_cast<ConstantExpr>(baseValue))
		if (cexp->getOpcode() == Instruction::GetElementPtr)
		{
			// FIXME: this looks incorrect
			offset += getGEPOffset(cexp, DL);
		}
	Type *ptrTy = GEP->getSourceElementType();

	SmallVector<Value *, 4> indexOps(GEP->op_begin() + 1, GEP->op_end());
	// Make sure all indices are constants
	for (unsigned i = 0, e = indexOps.size(); i != e; ++i)
	{
		if (!isa<ConstantInt>(indexOps[i]))
			indexOps[i] = ConstantInt::get(Type::getInt32Ty(ptrTy->getContext()), 0);
	}
	offset += DL->getIndexedOffsetInType(ptrTy, indexOps);
	return offset;
}
