#include "DFA.h"
#include <llvm/ADT/StringRef.h>
#include <llvm/IR/Operator.h>
#include <llvm/Support/raw_ostream.h>

void DFAPass::buildGlobalSymbolTable(const Module *M) {
  errs() << "\n=== Building Global Symbol Tables ===\n";
  globalState.allModules.push_back(M);

  // Build global function map
  // TO DO: Should be mapping declaration to function body?
  for (const Function &F : *M) {
    if (!F.isDeclaration()) {
      std::string funcName = F.getName().str();
      globalState.globalFunctionMap[funcName] = &F;
    }
  }

  // Build global variable map

  for (const GlobalVariable &GV : M->globals()) {
    std::string globalName = GV.getName().str();
    globalState.globalVariableMap[globalName] = &GV;
  }
}

const Function *DFAPass::resolveFunction(
    const std::string &funcName) { // handle cross-module calls
  auto it = globalState.globalFunctionMap.find(funcName);
  return (it != globalState.globalFunctionMap.end()) ? it->second : nullptr;
}

CastAnalysisResult DFAPass::analyzeValueFlow(Value *startValue,
                                             Function *startFunction,
                                             User *castOperator) {

  OP << "Analyzing value flow in function: " << startFunction->getName()
     << "\n";
  CastAnalysisResult result;
  BitCastOperator *originalCast = dyn_cast<BitCastOperator>(castOperator);
  // Get the original function type from the cast
  Type *srcType = originalCast->getSrcTy();
  if (!srcType->isPointerTy())
    return result;

  PointerType *srcPtrType = cast<PointerType>(srcType);

  // Two layered function pointer problem
  Type *pointeeType=srcPtrType;
  while(pointeeType){
    if(pointeeType->isPointerTy()){
      pointeeType=cast<PointerType>(pointeeType)->getPointerElementType();
    }else{
      break;
    }
  }
  if (!pointeeType->isFunctionTy())
    return result;

  FunctionType *originalFuncType = cast<FunctionType>(pointeeType);

  // Intra-procedural analysis within the current function
  SmallPtrSet<Value *, 32> visited;
  std::queue<Value *> worklist;

  worklist.push(startValue);
  visited.insert(startValue);
  int steps = 0;
  while (!worklist.empty()) {
    if (steps > 500) {
      OP << "INFO:  Stopping analysis after 500 steps to avoid infinite "
            "loop.\n";
      break;
    }

    Value *currentValue = worklist.front();
    OP << "WORKLIST: Processing value: " << *currentValue << "\n";
    worklist.pop();

    for (Use &use : currentValue->uses()) {

      if (use.getUser()->getName().startswith("llvm.")) {

        continue; // Skip debug intrinsics
      }
      ++steps;
      OP << "Uses of value: " << *currentValue << " in: " << *use.getUser()
         << "\n";
      User *user = use.getUser();

      Instruction *userInst = dyn_cast<Instruction>(user);
      if (!userInst || userInst->getParent()->getParent() != startFunction) {
        continue;
      }

      // Case 1: Another bitcast instruction
      if (BitCastInst *castInst = dyn_cast<BitCastInst>(userInst)) {
        Type *targetType = castInst->getDestTy();

        if (targetType->isPointerTy()) {
          PointerType *targetPtrType = cast<PointerType>(targetType);
          Type *targetPointeeType = targetPtrType->getElementType();

          if (targetPointeeType->isFunctionTy()) {
            // Found a cast back to function pointer
            FunctionType *targetFuncType =
                cast<FunctionType>(targetPointeeType);

            CastAnalysisResult::FunctionTypePair pair;
            pair.sourceFuncType = originalFuncType;
            pair.targetFuncType = targetFuncType;
            pair.castLocation = castInst;
            pair.sourceModule = castInst->getParent()->getParent()->getParent();

            result.castBacks.push_back(pair);

            if (originalFuncType != targetFuncType) {
              result.hasMismatchedCasts = true;
            }
          }
          // Continue propagating through this cast
          if (visited.insert(castInst).second) {
            worklist.push(castInst);
          }
        }
      }
      // Case 2: Store instruction - INTER-MODULE handling
      else if (StoreInst *storeInst = dyn_cast<StoreInst>(userInst)) {
        if (storeInst->getValueOperand() == currentValue) {
          Value *pointerOperand = storeInst->getPointerOperand();

          // Check if storing to a global variable (potentially cross-module)
          if (GlobalVariable *globalVar =
                  dyn_cast<GlobalVariable>(pointerOperand)) {
            // Record this cast flows to the global variable
            globalState.globalToCasts[globalVar].insert(originalCast);

            // Use LLVM's built-in use iteration (O(uses) instead of O(all
            // instructions))
            for (Use &globalUse : globalVar->uses()) {
              User *user = globalUse.getUser();

              if (LoadInst *load = dyn_cast<LoadInst>(user)) {
                Function *loadFunction = load->getParent()->getParent();

                // Skip if already analyzed
                if (globalState.castAnalyzedInFunctions[originalCast].find(
                        loadFunction) ==
                    globalState.castAnalyzedInFunctions[originalCast].end()) {
                  globalState.interProcWorklist.push({load, loadFunction});
                }
              }
              // Handle other global uses (GEP, etc.)
              else if (GetElementPtrInst *gep =
                           dyn_cast<GetElementPtrInst>(user)) {
                // Recursively check GEP uses
                for (Use &gepUse : gep->uses()) {
                  if (LoadInst *load = dyn_cast<LoadInst>(gepUse.getUser())) {
                    Function *loadFunction = load->getParent()->getParent();
                    if (globalState.castAnalyzedInFunctions[originalCast].find(
                            loadFunction) ==
                        globalState.castAnalyzedInFunctions[originalCast]
                            .end()) {
                      globalState.interProcWorklist.push({load, loadFunction});
                    }
                  }
                }
              }
            }

            result.escapePoints.push_back(storeInst);
          }
          // Handle other store cases...
          else if (GetElementPtrInst *gep =
                       dyn_cast<GetElementPtrInst>(pointerOperand)) {
            if (gep->getNumIndices() > 1) {
              result.escapePoints.push_back(storeInst);
            } else {
              if (visited.insert(pointerOperand).second) {
                worklist.push(pointerOperand);
              }
            }
          } else if (isa<AllocaInst>(pointerOperand) ||
                     isa<Argument>(pointerOperand)) {
            if (visited.insert(pointerOperand).second) {
              worklist.push(pointerOperand);
            }
          } else {
            result.escapePoints.push_back(storeInst);
          }
        }
      }

      // Case 3: Return instruction - INTER-MODULE handling
      else if (ReturnInst *retInst = dyn_cast<ReturnInst>(userInst)) {
        OP << "Found return instruction: " << *retInst << "\n";
        // Record that this function can return this cast
        globalState.functionReturnCasts[startFunction].insert(originalCast);

        // Use LLVM's built-in use iteration (O(uses) instead of O(all
        // instructions))
        for (Use &functionUse : startFunction->uses()) {
          User *user = functionUse.getUser();

          if (CallBase *callSite = dyn_cast<CallBase>(user)) {
            // Direct function call
            Function *callerFunction = callSite->getParent()->getParent();
            if (globalState.castAnalyzedInFunctions[originalCast].find(
                    callerFunction) ==
                globalState.castAnalyzedInFunctions[originalCast].end()) {
              globalState.interProcWorklist.push({callSite, callerFunction});
            }
          }
          // Handle function pointer assignments
          else if (StoreInst *store = dyn_cast<StoreInst>(user)) {
            // Function stored to a variable, need to find where it's
            // loaded
            // and called
            Value *pointer = store->getPointerOperand();
            for (Use &pointerUse : pointer->uses()) {
              if (LoadInst *load = dyn_cast<LoadInst>(pointerUse.getUser())) {
                // Find calls through this loaded function pointer
                for (Use &loadUse : load->uses()) {
                  if (CallBase *indirectCall =
                          dyn_cast<CallBase>(loadUse.getUser())) {
                    if (indirectCall->getCalledOperand() == load) {
                      Function *callerFunction =
                          indirectCall->getParent()->getParent();
                      if (globalState.castAnalyzedInFunctions[originalCast]
                              .find(callerFunction) ==
                          globalState.castAnalyzedInFunctions[originalCast]
                              .end()) {
                        globalState.interProcWorklist.push(
                            {indirectCall, callerFunction});
                      }
                    }
                  }
                }
              }
            }
          }

          // Handle other uses (bitcasts, GEPs, etc.)
          else if (BitCastInst *cast = dyn_cast<BitCastInst>(user)) {
            // Function cast to different type, continue following uses
            for (Use &castUse : cast->uses()) {
              if (CallBase *callSite = dyn_cast<CallBase>(castUse.getUser())) {
                Function *callerFunction = callSite->getParent()->getParent();
                if (globalState.castAnalyzedInFunctions[originalCast].find(
                        callerFunction) ==
                    globalState.castAnalyzedInFunctions[originalCast].end()) {
                  globalState.interProcWorklist.push(
                      {callSite, callerFunction});
                }
              }
            }
          }
        }

        result.escapePoints.push_back(retInst);
      }

      // Case 4: Call instruction - INTER-MODULE handling
      else if (CallBase *callBase = dyn_cast<CallBase>(userInst)) {

        Function *calledFunction = callBase->getCalledFunction();

        // Handle direct calls
        if (calledFunction) {
          StringRef funcName = calledFunction->getName();
          if (funcName.startswith("llvm.")) {
            continue; // Skip LLVM intrinsics
          }
          OP << "Found call instruction: " << *callBase << "\n";
          const Function *resolvedFunction = resolveFunction(funcName.str());
          if (resolvedFunction && !resolvedFunction->isVarArg()) {
            
            // Get the number of actual arguments (excluding the called function operand)
            unsigned numArgs = callBase->getNumOperands() - 1; // Subtract 1 for the called function
            
            for (unsigned i = 0; i < numArgs; ++i) {
              if (callBase->getArgOperand(i) == currentValue) {
                // Check bounds to prevent assertion failure
                if (i < resolvedFunction->arg_size()) {
                  Argument *param = resolvedFunction->getArg(i);
                  globalState.argumentToCasts[param].insert(originalCast);

                  if (globalState.castAnalyzedInFunctions[originalCast].find(
                          resolvedFunction) ==
                      globalState.castAnalyzedInFunctions[originalCast].end()) {
                    globalState.interProcWorklist.push({param, resolvedFunction});
                  }
                } else {
                  OP << "WARNING: Argument index " << i << " out of range for function " 
                     << funcName << " (has " << resolvedFunction->arg_size() << " args)\n";
                }
                break;
              }
            }
          } else {
            // If dealing with varargs, just return
            if (resolvedFunction && resolvedFunction->isVarArg()) {
              OP << "Skipping varargs function: " << funcName << "\n";
            } else {
                // Handle case where function resolution failed
                OP << "Failed to resolve function: " << funcName << "\n";
            }
            // Treat as escape
            result.escapePoints.push_back(userInst);
          }
        }

        // Handle indirect calls (function name resolution)
        else if (!calledFunction) {
          OP << "Indirect call escape found: " << *callBase << "\n";
          result.escapePoints.push_back(userInst);
        }
      }
      // Continue with other cases (PHI, GEP, Select, etc.)
      else if (PHINode *phi = dyn_cast<PHINode>(userInst)) {
        if (visited.insert(phi).second) {
          worklist.push(phi);
        }
      } else if (GetElementPtrInst *gep =
                     dyn_cast<GetElementPtrInst>(userInst)) {
        if (visited.insert(gep).second) {
          worklist.push(gep);
        }
      } else if (SelectInst *select = dyn_cast<SelectInst>(userInst)) {
        if (visited.insert(select).second) {
          worklist.push(select);
        }
      } else if (LoadInst *load = dyn_cast<LoadInst>(userInst)) {
        if (load->getPointerOperand() == currentValue) {
          if (visited.insert(load).second) {
            worklist.push(load);
          }
        }
      } else if (isa<IntToPtrInst>(userInst) || isa<PtrToIntInst>(userInst)) {
        if (visited.insert(userInst).second) {
          worklist.push(userInst);
        }
      }
    }
  }

  return result;
}

CastAnalysisResult DFAPass::analyzeInterProcedural(Instruction *initialCast,
                                                   User *castOperator) {
  OP << "Starting inter-procedural analysis from cast: ";
  initialCast->print(OP);
  OP << "\n";

  CastAnalysisResult totalResult;

  // Start analysis from the initial cast location
  Function *startFunction = initialCast->getParent()->getParent();
  globalState.interProcWorklist.push({castOperator, startFunction});

  // Process inter-procedural worklist
  while (!globalState.interProcWorklist.empty()) {
    auto [value, function] = globalState.interProcWorklist.front();
    globalState.interProcWorklist.pop();

    // Skip if already analyzed this cast in this function
    if (globalState.castAnalyzedInFunctions[castOperator].find(function) !=
        globalState.castAnalyzedInFunctions[castOperator].end()) {
      OP << "Skipping already analyzed cast in function: "
         << function->getName() << "\n";
      continue;
    }

    // Mark as analyzed
    globalState.castAnalyzedInFunctions[castOperator].insert(function);

    // Perform analysis in this function starting from this value
    CastAnalysisResult localResult =
        analyzeValueFlow(value, const_cast<Function *>(function), castOperator);

    // Merge results
    totalResult.castBacks.insert(totalResult.castBacks.end(),
                                 localResult.castBacks.begin(),
                                 localResult.castBacks.end());
    totalResult.escapePoints.insert(totalResult.escapePoints.end(),
                                    localResult.escapePoints.begin(),
                                    localResult.escapePoints.end());
    totalResult.hasMismatchedCasts |= localResult.hasMismatchedCasts;
  }

  return totalResult;
}

void DFAPass::analyze(set<User *> CastToBeAnalyzed,
                      DenseMap<User *, User *> BitCastInstMap) {

  // Initialize bitcastInstMap
  // Print bitcastInstMap for debugging

  // Clear global state
  errs() << "\n--- Multi-module analysis for cast ---\n";
  errs() << "\n";
  for (User *castOperator : CastToBeAnalyzed) {
    Instruction *cast = dyn_cast<Instruction>(BitCastInstMap[castOperator]);


    // BitCastInst *cast = dyn_cast<BitCastInst>(inst);
    if (!cast) {
      errs() << "interprocedural analysis: cast is not an Instruction\t";
      castOperator->print(errs());
      errs() << "\n";
      continue;
    }

    // Clear per-cast state
    globalState.castAnalyzedInFunctions[castOperator].clear();
    while (!globalState.interProcWorklist.empty()) {
      globalState.interProcWorklist.pop();
    }

    CastAnalysisResult result = analyzeInterProcedural(cast, castOperator);

    // Print results with module information
    if (!result.castBacks.empty()) {
      errs() << "  Multi-module cast-backs: " << result.castBacks.size()
             << "\n";
      for (const auto &castBack : result.castBacks) {
        errs() << "    - ";
        castBack.castLocation->print(errs());
        errs() << " (in module: " << castBack.sourceModule->getName()
               << ", function: "
               << castBack.castLocation->getParent()->getParent()->getName()
               << ")\n";

        if (castBack.sourceFuncType != castBack.targetFuncType) {
          errs() << "      WARNING: Cross-module type mismatch!\n";
        }
      }
    }

    if (!result.escapePoints.empty()) {
      errs() << "  Multi-module escape points: " << result.escapePoints.size()
             << "\n";
      for (Instruction *escape : result.escapePoints) {
        errs() << "    - ";
        if (isa<StoreInst>(escape)) {
          errs() << "[STORE] ";
        } else if (isa<ReturnInst>(escape)) {
          errs() << "[RETURN] ";
        } else if (isa<CallBase>(escape)) {
          errs() << "[CALL] ";
        }
        escape->print(errs());
        errs() << " (in module: "
               << escape->getParent()->getParent()->getParent()->getName()
               << ", function: " << escape->getParent()->getParent()->getName()
               << ")\n";
      }
    }
    errs() << "\n";
  }
}