export KA=/home/yantingchi/Desktop/icall_analysis/tools/typm/build/lib/kanalyzer
export TARGET_SMALL=/home/yantingchi/Desktop/icall_analysis/tools/typm/test/All_casting_operations.ll

make clean;make -j32
$KA @/home/yantingchi/Desktop/icall_analysis/linux/linux-bitcode/linux-6.5_clang15_ininline_bitcode/A.list 2>&1 | tee analysis.result