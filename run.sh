export KA=/home/yantingchi/Desktop/icall_analysis/tools/typm/build/lib/kanalyzer
export TARGET_SMALL=/home/yantingchi/Desktop/icall_analysis/tools/typm/test/test_project/a.list
export LINUX_53=A.list
RESULT=/home/yantingchi/Desktop/icall_analysis/log_result/Linux_bcAnalyzer/analysis_5_3.result
pushd ./


read -p "Has debug information been removed? (y/n): " debug_removed
if [[ "$debug_removed" != "y" && "$debug_removed" != "Y" ]]; then
  echo "Please remove debug information before proceeding."
  exit 1
fi


if [ $1 -eq 0 ]; then
  cd build
  make clean && make -j32
  cd ..
fi

# make clean;make -j32
# cd /home/yantingchi/Desktop/icall_analysis/linux/linux-bitcode/linux-6.5_clang15_ininline_bitcode



if [ $1 -eq 1 ]; then
  $KA @${TARGET_SMALL} 2>&1 | tee test.result
  code test.result
fi

if [ $1 -eq 2 ]; then
    pushd ./
    cd /home/yantingchi/Desktop/icall_analysis/linux/linux-bitcode/linux-5.3.0
    $KA @$LINUX_53 2>&1 | tee $RESULT
    code $RESULT
    popd
fi