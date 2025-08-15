//===-- Analyzer.cc - the kernel-analysis framework-------------===//
//
// It constructs a global call-graph based on multi-layer type
// analysis.
//
//===-----------------------------------------------------------===//

#include "llvm/Bitcode/BitcodeReader.h"
#include "llvm/Bitcode/BitcodeWriter.h"
#include "llvm/IR/LLVMContext.h"
#include "llvm/IR/Module.h"
#include "llvm/IR/PassManager.h"
#include "llvm/IR/Verifier.h"
#include "llvm/IRReader/IRReader.h"
#include "llvm/Support/FileSystem.h"
#include "llvm/Support/ManagedStatic.h"
#include "llvm/Support/Path.h"
#include "llvm/Support/PrettyStackTrace.h"
#include "llvm/Support/Signals.h"
#include "llvm/Support/SourceMgr.h"
#include "llvm/Support/SystemUtils.h"
#include "llvm/Support/ToolOutputFile.h"

#include <iomanip>
#include <memory>
#include <sstream>
#include <sys/resource.h>
#include <vector>

#include "Analyzer.h"
#include "CallGraph.h"
#include "Config.h"

using namespace llvm;

// Command line parameters.
cl::list<std::string> InputFilenames(cl::Positional, cl::OneOrMore,
                                     cl::desc("<input bitcode files>"));

cl::opt<unsigned>
    VerboseLevel("verbose-level",
                 cl::desc("Print information at which verbose level"),
                 cl::init(0));

cl::opt<int>
    MLTA("mlta",
         cl::desc("Multi-layer type analysis for refining indirect-call \
		targets"),
         cl::NotHidden, cl::init(0));

cl::opt<int>
    TyPM("typm",
         cl::desc("Type-based dependence analysis for program modularization \
		targets"),
         cl::NotHidden, cl::init(1));
GlobalContext GlobalCtx;

cl::opt<int> PHASE("phase", cl::desc("How many iterations? \
		targets"),
                   cl::NotHidden, cl::init(2));

// helper function to print source code information
DILocation *IterativeModulePass::myGetSourceLocation(User *U) {
  if (!U)
    return NULL;
  if (isa<Instruction>(U)) {
    Instruction *I = cast<Instruction>(U);

    MDNode *N = I->getMetadata("dbg");
    if (!N)
      return NULL;

    DILocation *Loc = dyn_cast<DILocation>(N);
    if (!Loc || Loc->getLine() < 1)
      return NULL;

    return Loc;
  }
  return NULL;
}

DILocation *getGlobalVariableSourceLocation(GlobalVariable *GV) {
  if (!GV)
    return nullptr;

  // Get debug info expressions for the global variable
  SmallVector<DIGlobalVariableExpression *, 1> GVEs;
  GV->getDebugInfo(GVEs);

  if (GVEs.empty()) {
    return nullptr;
  }

  // Get the first debug info expression
  DIGlobalVariableExpression *DGVE = GVEs[0];
  if (!DGVE)
    return nullptr;

  // Get the DIGlobalVariable
  DIGlobalVariable *DIGV = DGVE->getVariable();
  if (!DIGV)
    return nullptr;

  // Extract source information
  DIScope *Scope = DIGV->getScope();
  unsigned Line = DIGV->getLine();

  if (Line > 0 && Scope) {
    // Create a DILocation from the global variable's debug info
    return DILocation::get(GV->getContext(), Line, 0, Scope);
  }

  return nullptr;
}

struct GlobalVariableSourceInfo {
  std::string filename;
  std::string directory;
  unsigned line;
  std::string variableName;
  bool isValid;

  GlobalVariableSourceInfo() : line(0), isValid(false) {}
};

GlobalVariableSourceInfo getGlobalVariableInfo(GlobalVariable *GV) {
  GlobalVariableSourceInfo info;

  if (!GV)
    return info;

  // Get debug info expressions
  SmallVector<DIGlobalVariableExpression *, 1> GVEs;
  GV->getDebugInfo(GVEs);

  if (GVEs.empty()) {
    return info;
  }

  DIGlobalVariableExpression *DGVE = GVEs[0];
  if (!DGVE)
    return info;

  DIGlobalVariable *DIGV = DGVE->getVariable();
  if (!DIGV)
    return info;

  // Extract all available information
  info.variableName = DIGV->getName().str();
  info.line = DIGV->getLine();

  // Get file information from scope - try multiple approaches
  if (DIScope *Scope = DIGV->getScope()) {
    // Try to get the most specific file information
    DIFile *File = nullptr;

    // Method 1: Direct file from scope
    File = Scope->getFile();

    // Method 2: If it's a compile unit, try to get the main file
    if (!File && isa<DICompileUnit>(Scope)) {
      DICompileUnit *CU = cast<DICompileUnit>(Scope);
      File = CU->getFile();
    }

    // Method 3: Traverse scope hierarchy to find file
    if (!File) {
      DIScope *CurrentScope = Scope;
      while (CurrentScope && !File) {
        if (isa<DILexicalBlock>(CurrentScope) ||
            isa<DISubprogram>(CurrentScope) || isa<DINamespace>(CurrentScope)) {
          File = CurrentScope->getFile();
        }
        CurrentScope = CurrentScope->getScope();
      }
    }

    if (File) {
      info.filename = File->getFilename().str();
      info.directory = File->getDirectory().str();
    }
  }

  // Additional check: try to get file info from compile unit
  //   if (info.filename.empty()) {
  //     if (DICompileUnit *CU = DIGV->getUnit()) {
  //       if (DIFile *MainFile = CU->getFile()) {
  //         info.filename = MainFile->getFilename().str();
  //         info.directory = MainFile->getDirectory().str();
  //         // Mark this as potentially inaccurate
  //         info.variableName += " (from CU)";
  //       }
  //     }
  //   }

  info.isValid = (info.line > 0 && !info.filename.empty());
  return info;
}

// Different Handling for global variables and instructions
void IterativeModulePass::printCommandLineSourceInfo(User *V) {
  User *Parent =
      BitCastInstMap[V]; // either a global variable or an instruction
  if (!Parent) {
    OP << "ERROR: No parent found for value: " << *V << " ;With Parent "
       << *Parent << "\n";
    return;
  }

  // get debug info
  DILocation *Loc;
  if (isa<GlobalVariable>(Parent)) {
    GlobalVariable *GV = cast<GlobalVariable>(Parent);
    GlobalVariableSourceInfo info = getGlobalVariableInfo(GV);
    Module *M = GV->getParent();

    if (info.isValid) {
      std::string fullPath = info.filename;
      OP << "Module Info: " << M->getName().str()
         << " Global Variable: " << GV->getName() << "  Source: " << fullPath
         << ":" << info.line << ", GV Casts: " << *V << "\n\n";
    } else {
      if (GV->getName().str() != "llvm.used")
        OP << "Global Variable: " << GV->getName()
           << " - No debug info available\n";
    }

  } else {
    Loc = myGetSourceLocation(Parent);
    if (!Loc) {
      OP << "ERROR: No debug info found for User: " << *Parent << "\n";
      return;
    }
    unsigned LineNo = Loc->getLine();
    std::string FN = getFileName(Loc);
    string line = getSourceLine(FN, LineNo);
    FN = Loc->getFilename().str();

    // Get module name

    llvm::BasicBlock *BB = cast<Instruction>(Parent)->getParent();
    llvm::Function *F = BB->getParent();
    llvm::Module *M2 = F->getParent();
    llvm::StringRef name2 = M2->getName();

    OP << "Module Info: " << name2 << " Source Code Info: " << FN << ":"
       << LineNo << " - " << *Parent << "\n\n";
  }
}

void IterativeModulePass::run(ModuleList &modules) {

  ModuleList::iterator i, e;
  OP << "[" << ID << "] Initializing " << modules.size() << " modules ";
  bool again = true;
  while (again) {
    again = false;
    for (i = modules.begin(), e = modules.end(); i != e; ++i) {
      again |= doInitialization(i->first);
      OP << ".";
    }
  }
  OP << "\n";

  OP << "ConstCastSet Contents (" << ConstCastSet.size() << " elements):\n";
  for (const auto &elem : ConstCastSet) {
    printCommandLineSourceInfo(elem);
  }

  OP << "TypeCastSet Contents (" << TypeCastSet.size() << " elements):\n";
  for (const auto &elem : TypeCastSet) {
    printCommandLineSourceInfo(elem);
  }

  // Print FptrOOBSet
  OP << "FptrOOBSet Contents (" << FptrOOBCastSet.size() << " elements):\n";
  for (const auto &elem : FptrOOBCastSet) {
    printCommandLineSourceInfo(elem);
  }

  // Print StructOOBSet
  OP << "StructOOBSet Contents (" << StructOOBCastSet.size() << " elements):\n";
  // for (const auto &elem : StructOOBCastSet) {
  //     OP << "\t" << *elem << "\n";
  // }

  // unsigned iter = 0, changed = 1;
  // while (changed) {
  // 	++iter;
  // 	changed = 0;
  // 	unsigned counter_modules = 0;
  // 	unsigned total_modules = modules.size();
  // 	for (i = modules.begin(), e = modules.end(); i != e; ++i) {
  // 		OP << "[" << ID << " / " << iter << "] ";
  // 		OP << "[" << ++counter_modules << " / " << total_modules << "]
  // "; 		OP << "[" << i->second << "]\n";

  // 		bool ret = doModulePass(i->first);
  // 		if (ret) {
  // 			++changed;
  // 			OP << "\t [CHANGED]\n";
  // 		} else
  // 			OP << "\n";
  // 	}
  // 	OP << "[" << ID << "] Updated in " << changed << " modules.\n";
  // }

  // OP << "[" << ID << "] Postprocessing ...\n";
  // again = true;
  // while (again) {
  // 	again = false;
  // 	for (i = modules.begin(), e = modules.end(); i != e; ++i) {
  // 		// TODO: Dump the results.
  // 		again |= doFinalization(i->first);
  // 	}
  // }

  OP << "[" << ID << "] Done!\n\n";
}

void PrintResults(GlobalContext *GCtx) {

  int TotalTargets = 0;
  for (auto IC : GCtx->IndirectCallInsts) {
    TotalTargets += GCtx->Callees[IC].size();
  }
  float AveIndirectTargets = 0.0;
  if (GCtx->NumValidIndirectCalls)
    AveIndirectTargets =
        (float)GCtx->NumIndirectCallTargets / GCtx->IndirectCallInsts.size();

  int totalsize = 0;
  for (auto &curEle : GCtx->Callees) {
    if (curEle.first->isIndirectCall()) {
      totalsize += curEle.second.size();
    }
  }
  OP << "\n@@ Total number of final callees: " << totalsize << "\n";

  OP << "############## Result Statistics ##############\n";
  cout << "# Ave. Number of indirect-call targets: \t" << std::setprecision(5)
       << AveIndirectTargets << "\n";
  OP << "# Number of indirect calls: \t\t\t" << GCtx->IndirectCallInsts.size()
     << "\n";
  OP << "# Number of indirect calls with targets: \t"
     << GCtx->NumValidIndirectCalls << "\n";
  OP << "# Number of indirect-call targets: \t\t"
     << GCtx->NumIndirectCallTargets << "\n";
  OP << "# Number of address-taken functions: \t\t"
     << GCtx->AddressTakenFuncs.size() << "\n";
  OP << "# Number of second layer calls: \t\t" << GCtx->NumSecondLayerTypeCalls
     << "\n";
  OP << "# Number of second layer targets: \t\t" << GCtx->NumSecondLayerTargets
     << "\n";
  OP << "# Number of first layer calls: \t\t\t" << GCtx->NumFirstLayerTypeCalls
     << "\n";
  OP << "# Number of first layer targets: \t\t" << GCtx->NumFirstLayerTargets
     << "\n";
}

int main(int argc, char **argv) {

  // Print a stack trace if we signal out.
  sys::PrintStackTraceOnErrorSignal(argv[0]);
  PrettyStackTraceProgram X(argc, argv);

  llvm_shutdown_obj Y; // Call llvm_shutdown() on exit.

  cl::ParseCommandLineOptions(argc, argv, "global analysis\n");
  SMDiagnostic Err;

  // Loading modules
  OP << "Total " << InputFilenames.size() << " file(s)\n";

  for (unsigned i = 0; i < InputFilenames.size(); ++i) {

    LLVMContext *LLVMCtx = new LLVMContext();
    std::unique_ptr<Module> M = parseIRFile(InputFilenames[i], Err, *LLVMCtx);

    if (M == NULL) {
      OP << argv[0] << ": error loading file '" << InputFilenames[i] << "'\n";
      continue;
    }

    Module *Module = M.release();
    StringRef MName = StringRef(strdup(InputFilenames[i].data()));
    GlobalCtx.Modules.push_back(std::make_pair(Module, MName));
    GlobalCtx.ModuleMaps[Module] = InputFilenames[i];
  }

  //
  // Main workflow
  //

  // Build global callgraph.

  ENABLE_MLTA = MLTA;
  ENABLE_TYDM = TyPM;
  MAX_PHASE_CG = PHASE;
  if (!ENABLE_TYDM)
    MAX_PHASE_CG = 1;

  CallGraphPass CGPass(&GlobalCtx);
  CGPass.run(GlobalCtx.Modules);
  // CGPass.processResults();

  // Print final results
  PrintResults(&GlobalCtx);

  return 0;
}
