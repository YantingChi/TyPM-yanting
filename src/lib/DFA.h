#include "Common.h"
#include "llvm/ADT/SmallPtrSet.h"
#include "llvm/ADT/SmallVector.h"
#include "llvm/Analysis/CallGraph.h"
#include "llvm/IR/Function.h"
#include "llvm/IR/Instructions.h"
#include "llvm/IR/Type.h"
#include "llvm/Pass.h"
#include "llvm/Passes/PassBuilder.h"
#include "llvm/Passes/PassPlugin.h"
#include "llvm/Support/raw_ostream.h"
#include <llvm/IR/Instruction.h>
#include <llvm/IR/Operator.h>
#include <llvm/IR/User.h>
#include <queue>
#include <set>
#include <unordered_map>
#include <vector>

using namespace llvm;

struct CastAnalysisResult {
  struct FunctionTypePair {
    FunctionType *sourceFuncType;
    FunctionType *targetFuncType;
    Instruction *castLocation;
    Module *sourceModule; // Track which module the cast is from
  };

  SmallVector<FunctionTypePair, 4> castBacks;
  SmallVector<Instruction *, 4> escapePoints;
  bool hasMismatchedCasts = false;
};

// Extended inter-procedural state for multi-module analysis
struct InterModuleState {
  // Map from function argument to the cast values that flow into it
  std::unordered_map<Argument *, std::set<User *>> argumentToCasts;

  // Map from function to cast values that it can return
  std::unordered_map<const Function *, std::set<User *>> functionReturnCasts;

  // Map from global variable to cast values stored in it (cross-module)
  std::unordered_map<const GlobalVariable *, std::set<User *>> globalToCasts;

  // Track which functions have been analyzed for each cast
  std::unordered_map<User *, std::set<const Function *>>
      castAnalyzedInFunctions;

  // Worklist for inter-procedural propagation
  std::queue<std::pair<Value *, const Function *>> interProcWorklist;

  // Cross-module function resolution
  std::unordered_map<std::string, const Function *> globalFunctionMap;

  // Cross-module global variable resolution
  std::unordered_map<std::string, const GlobalVariable *> globalVariableMap;

  // Track all modules being analyzed
  std::vector<const Module *> allModules;

  // Map from module to its casts
  std::unordered_map<const Module *, std::vector<User *>> moduleToCasts;
};

struct DFAPass : public PassInfoMixin<DFAPass> {

  InterModuleState globalState;

  // Phase 1: Build global symbol tables across all modules
  void buildGlobalSymbolTable(const Module *M);

  // Resolve cross-module function calls
  const Function *resolveFunction(const std::string &funcName);

  CastAnalysisResult analyzeValueFlow(Value *startValue,
                                      Function *startFunction,
                                      User *originalCast);

  CastAnalysisResult analyzeInterProcedural(Instruction *initialCast,
                                            User *castOperator);

  // Main analysis entry point for multiple modules
  void analyze(set<User *> CastToBeAnalyzed,
               DenseMap<User *, User *> BitCastInstMap);
  /*
    // Single module entry point (maintains compatibility)
    PreservedAnalyses run(Module &M, ModuleAnalysisManager &AM) {
      std::vector<Module *> singleModule = {&M};
      performMultiModuleAnalysis(singleModule);
      return PreservedAnalyses::all();
    }

    static bool isRequired() { return true; }
  };

  // Function to analyze multiple modules (to be called externally)
  void analyzeMultipleModules(const std::vector<Module *> &modules) {
    DFAPass pass;
    pass.performMultiModuleAnalysis(modules);
  }

   // namespace
  */
};