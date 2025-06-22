#!/bin/bash

# Compile all C files in the current directory with clang
for file in *.c; do
    if [ -f "$file" ]; then
        echo "Compiling $file..."
        clang -S -emit-llvm -g "$file" -o "${file%.c}.ll"
    fi
done

echo "Compilation complete!"


TARGET=/home/yantingchi/Desktop/icall_analysis/tools/typm/test/All_kind_of_fptr_cast.ll