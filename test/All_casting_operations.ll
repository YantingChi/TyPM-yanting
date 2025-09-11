; ModuleID = 'All_casting_operations.c'
source_filename = "All_casting_operations.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

%struct.fp_container = type { void (i32)*, double (double)*, i64, double (double)* }

@.str = private unnamed_addr constant [24 x i8] c"foo_int called with %d\0A\00", align 1
@.str.1 = private unnamed_addr constant [24 x i8] c"bar_dbl called with %f\0A\00", align 1
@global_f_int = dso_local global void (i32)* @foo_int, align 8, !dbg !0
@global_f_dbl = dso_local global double (double)* bitcast (void (i32)* @foo_int to double (double)*), align 8, !dbg !28
@global_f_addr = dso_local global i64 ptrtoint (double (double)* @bar_dbl to i64), align 8, !dbg !31
@global_f_from_int = dso_local global double (double)* inttoptr (i64 305419896 to double (double)*), align 8, !dbg !33
@global_fp_struct = dso_local global %struct.fp_container { void (i32)* @foo_int, double (double)* bitcast (void (i32)* @foo_int to double (double)*), i64 ptrtoint (double (double)* @bar_dbl to i64), double (double)* inttoptr (i64 3735928559 to double (double)*) }, align 8, !dbg !35
@global_fp_array = dso_local global [2 x %struct.fp_container] [%struct.fp_container { void (i32)* @foo_int, double (double)* bitcast (void (i32)* @foo_int to double (double)*), i64 ptrtoint (double (double)* @bar_dbl to i64), double (double)* inttoptr (i64 4096 to double (double)*) }, %struct.fp_container { void (i32)* @foo_int, double (double)* @bar_dbl, i64 ptrtoint (void (i32)* @foo_int to i64), double (double)* inttoptr (i64 8192 to double (double)*) }], align 16, !dbg !47

; Function Attrs: noinline nounwind optnone uwtable
define dso_local void @foo_int(i32 noundef %0) #0 !dbg !58 {
  %2 = alloca i32, align 4
  store i32 %0, i32* %2, align 4
  call void @llvm.dbg.declare(metadata i32* %2, metadata !60, metadata !DIExpression()), !dbg !61
  %3 = load i32, i32* %2, align 4, !dbg !62
  %4 = call i32 (i8*, ...) @printf(i8* noundef getelementptr inbounds ([24 x i8], [24 x i8]* @.str, i64 0, i64 0), i32 noundef %3), !dbg !63
  ret void, !dbg !64
}

; Function Attrs: nofree nosync nounwind readnone speculatable willreturn
declare void @llvm.dbg.declare(metadata, metadata, metadata) #1

declare dso_local i32 @printf(i8* noundef, ...) #2

; Function Attrs: noinline nounwind optnone uwtable
define dso_local double @bar_dbl(double noundef %0) #0 !dbg !65 {
  %2 = alloca double, align 8
  store double %0, double* %2, align 8
  call void @llvm.dbg.declare(metadata double* %2, metadata !66, metadata !DIExpression()), !dbg !67
  %3 = load double, double* %2, align 8, !dbg !68
  %4 = call i32 (i8*, ...) @printf(i8* noundef getelementptr inbounds ([24 x i8], [24 x i8]* @.str.1, i64 0, i64 0), double noundef %3), !dbg !69
  %5 = load double, double* %2, align 8, !dbg !70
  ret double %5, !dbg !71
}

; Function Attrs: noinline nounwind optnone uwtable
define dso_local void @conversions() #0 !dbg !72 {
  %1 = alloca i64, align 8
  %2 = alloca i32, align 4
  %3 = alloca i16, align 2
  %4 = alloca i32, align 4
  %5 = alloca i16, align 2
  %6 = alloca i32, align 4
  %7 = alloca double, align 8
  %8 = alloca float, align 4
  %9 = alloca double, align 8
  %10 = alloca i32, align 4
  %11 = alloca i32, align 4
  %12 = alloca float, align 4
  %13 = alloca float, align 4
  %14 = alloca i8*, align 8
  %15 = alloca i64, align 8
  %16 = alloca i8*, align 8
  %17 = alloca float*, align 8
  %18 = alloca i32 addrspace(1)*, align 8
  %19 = alloca i32*, align 8
  call void @llvm.dbg.declare(metadata i64* %1, metadata !75, metadata !DIExpression()), !dbg !79
  store i64 -42, i64* %1, align 8, !dbg !79
  call void @llvm.dbg.declare(metadata i32* %2, metadata !80, metadata !DIExpression()), !dbg !81
  %20 = load i64, i64* %1, align 8, !dbg !82
  %21 = trunc i64 %20 to i32, !dbg !83
  store i32 %21, i32* %2, align 4, !dbg !84
  call void @llvm.dbg.declare(metadata i16* %3, metadata !85, metadata !DIExpression()), !dbg !89
  store i16 42, i16* %3, align 2, !dbg !89
  call void @llvm.dbg.declare(metadata i32* %4, metadata !90, metadata !DIExpression()), !dbg !91
  %22 = load i16, i16* %3, align 2, !dbg !92
  %23 = zext i16 %22 to i32, !dbg !93
  store i32 %23, i32* %4, align 4, !dbg !91
  call void @llvm.dbg.declare(metadata i16* %5, metadata !94, metadata !DIExpression()), !dbg !98
  store i16 -30000, i16* %5, align 2, !dbg !98
  call void @llvm.dbg.declare(metadata i32* %6, metadata !99, metadata !DIExpression()), !dbg !100
  %24 = load i16, i16* %5, align 2, !dbg !101
  %25 = sext i16 %24 to i32, !dbg !102
  store i32 %25, i32* %6, align 4, !dbg !100
  call void @llvm.dbg.declare(metadata double* %7, metadata !103, metadata !DIExpression()), !dbg !104
  store double 3.141590e+00, double* %7, align 8, !dbg !104
  call void @llvm.dbg.declare(metadata float* %8, metadata !105, metadata !DIExpression()), !dbg !106
  %26 = load double, double* %7, align 8, !dbg !107
  %27 = fptrunc double %26 to float, !dbg !108
  store float %27, float* %8, align 4, !dbg !106
  call void @llvm.dbg.declare(metadata double* %9, metadata !109, metadata !DIExpression()), !dbg !110
  %28 = load float, float* %8, align 4, !dbg !111
  %29 = fpext float %28 to double, !dbg !112
  store double %29, double* %9, align 8, !dbg !110
  call void @llvm.dbg.declare(metadata i32* %10, metadata !113, metadata !DIExpression()), !dbg !114
  %30 = load double, double* %7, align 8, !dbg !115
  %31 = fptoui double %30 to i32, !dbg !116
  store i32 %31, i32* %10, align 4, !dbg !114
  call void @llvm.dbg.declare(metadata i32* %11, metadata !117, metadata !DIExpression()), !dbg !118
  %32 = load double, double* %7, align 8, !dbg !119
  %33 = fptosi double %32 to i32, !dbg !120
  store i32 %33, i32* %11, align 4, !dbg !118
  call void @llvm.dbg.declare(metadata float* %12, metadata !121, metadata !DIExpression()), !dbg !122
  %34 = load i32, i32* %4, align 4, !dbg !123
  %35 = uitofp i32 %34 to float, !dbg !124
  store float %35, float* %12, align 4, !dbg !122
  call void @llvm.dbg.declare(metadata float* %13, metadata !125, metadata !DIExpression()), !dbg !126
  %36 = load i32, i32* %6, align 4, !dbg !127
  %37 = sitofp i32 %36 to float, !dbg !128
  store float %37, float* %13, align 4, !dbg !126
  call void @llvm.dbg.declare(metadata i8** %14, metadata !129, metadata !DIExpression()), !dbg !130
  %38 = bitcast i64* %1 to i8*, !dbg !131
  store i8* %38, i8** %14, align 8, !dbg !130
  call void @llvm.dbg.declare(metadata i64* %15, metadata !132, metadata !DIExpression()), !dbg !133
  %39 = load i8*, i8** %14, align 8, !dbg !134
  %40 = ptrtoint i8* %39 to i64, !dbg !135
  store i64 %40, i64* %15, align 8, !dbg !133
  call void @llvm.dbg.declare(metadata i8** %16, metadata !136, metadata !DIExpression()), !dbg !137
  %41 = load i64, i64* %15, align 8, !dbg !138
  %42 = inttoptr i64 %41 to i8*, !dbg !139
  store i8* %42, i8** %16, align 8, !dbg !137
  call void @llvm.dbg.declare(metadata float** %17, metadata !140, metadata !DIExpression()), !dbg !141
  %43 = load i8*, i8** %14, align 8, !dbg !142
  %44 = bitcast i8* %43 to float*, !dbg !143
  store float* %44, float** %17, align 8, !dbg !141
  call void @llvm.dbg.declare(metadata i32 addrspace(1)** %18, metadata !144, metadata !DIExpression()), !dbg !145
  %45 = load i8*, i8** %14, align 8, !dbg !146
  %46 = addrspacecast i8* %45 to i32 addrspace(1)*, !dbg !147
  store i32 addrspace(1)* %46, i32 addrspace(1)** %18, align 8, !dbg !145
  call void @llvm.dbg.declare(metadata i32** %19, metadata !148, metadata !DIExpression()), !dbg !149
  %47 = load i32 addrspace(1)*, i32 addrspace(1)** %18, align 8, !dbg !150
  %48 = addrspacecast i32 addrspace(1)* %47 to i32*, !dbg !151
  store i32* %48, i32** %19, align 8, !dbg !149
  ret void, !dbg !152
}

; Function Attrs: noinline nounwind optnone uwtable
define dso_local void @fp_casts() #0 !dbg !153 {
  %1 = alloca void (i32)*, align 8
  %2 = alloca double (double)*, align 8
  %3 = alloca i64, align 8
  %4 = alloca double (double)*, align 8
  call void @llvm.dbg.declare(metadata void (i32)** %1, metadata !154, metadata !DIExpression()), !dbg !156
  store void (i32)* @foo_int, void (i32)** %1, align 8, !dbg !156
  call void @llvm.dbg.declare(metadata double (double)** %2, metadata !157, metadata !DIExpression()), !dbg !158
  %5 = load void (i32)*, void (i32)** %1, align 8, !dbg !159
  %6 = bitcast void (i32)* %5 to double (double)*, !dbg !160
  store double (double)* %6, double (double)** %2, align 8, !dbg !158
  call void @llvm.dbg.declare(metadata i64* %3, metadata !161, metadata !DIExpression()), !dbg !162
  store i64 ptrtoint (double (double)* @bar_dbl to i64), i64* %3, align 8, !dbg !162
  call void @llvm.dbg.declare(metadata double (double)** %4, metadata !163, metadata !DIExpression()), !dbg !164
  %7 = load i64, i64* %3, align 8, !dbg !165
  %8 = inttoptr i64 %7 to double (double)*, !dbg !166
  store double (double)* %8, double (double)** %4, align 8, !dbg !164
  ret void, !dbg !167
}

attributes #0 = { noinline nounwind optnone uwtable "frame-pointer"="all" "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { nofree nosync nounwind readnone speculatable willreturn }
attributes #2 = { "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }

!llvm.dbg.cu = !{!2}
!llvm.module.flags = !{!52, !53, !54, !55, !56}
!llvm.ident = !{!57}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(name: "global_f_int", scope: !2, file: !3, line: 25, type: !40, isLocal: false, isDefinition: true)
!2 = distinct !DICompileUnit(language: DW_LANG_C99, file: !3, producer: "clang version 15.0.0 (https://github.com/llvm/llvm-project.git a2601c98873376bbbeff4b6eddf0f4d920535f8b)", isOptimized: false, runtimeVersion: 0, emissionKind: FullDebug, retainedTypes: !4, globals: !27, splitDebugInlining: false, nameTableKind: None)
!3 = !DIFile(filename: "All_casting_operations.c", directory: "/home/yantingchi/Desktop/icall_analysis/tools/typm/test", checksumkind: CSK_MD5, checksum: "e7b1cef96ac935ef86489358b3212417")
!4 = !{!5, !10, !14, !15, !16, !19, !20, !21, !22, !23}
!5 = !DIDerivedType(tag: DW_TAG_typedef, name: "int32_t", file: !6, line: 26, baseType: !7)
!6 = !DIFile(filename: "/usr/include/x86_64-linux-gnu/bits/stdint-intn.h", directory: "", checksumkind: CSK_MD5, checksum: "55bcbdc3159515ebd91d351a70d505f4")
!7 = !DIDerivedType(tag: DW_TAG_typedef, name: "__int32_t", file: !8, line: 41, baseType: !9)
!8 = !DIFile(filename: "/usr/include/x86_64-linux-gnu/bits/types.h", directory: "", checksumkind: CSK_MD5, checksum: "d108b5f93a74c50510d7d9bc0ab36df9")
!9 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!10 = !DIDerivedType(tag: DW_TAG_typedef, name: "uint32_t", file: !11, line: 26, baseType: !12)
!11 = !DIFile(filename: "/usr/include/x86_64-linux-gnu/bits/stdint-uintn.h", directory: "", checksumkind: CSK_MD5, checksum: "2bf2ae53c58c01b1a1b9383b5195125c")
!12 = !DIDerivedType(tag: DW_TAG_typedef, name: "__uint32_t", file: !8, line: 42, baseType: !13)
!13 = !DIBasicType(name: "unsigned int", size: 32, encoding: DW_ATE_unsigned)
!14 = !DIBasicType(name: "float", size: 32, encoding: DW_ATE_float)
!15 = !DIBasicType(name: "double", size: 64, encoding: DW_ATE_float)
!16 = !DIDerivedType(tag: DW_TAG_typedef, name: "uintptr_t", file: !17, line: 90, baseType: !18)
!17 = !DIFile(filename: "/usr/include/stdint.h", directory: "", checksumkind: CSK_MD5, checksum: "a48e64edacc5b19f56c99745232c963c")
!18 = !DIBasicType(name: "unsigned long", size: 64, encoding: DW_ATE_unsigned)
!19 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: null, size: 64)
!20 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !14, size: 64)
!21 = !DIDerivedType(tag: DW_TAG_typedef, name: "int_ptr_as1", file: !3, line: 56, baseType: !22)
!22 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !9, size: 64)
!23 = !DIDerivedType(tag: DW_TAG_typedef, name: "fn_dbl_t", file: !3, line: 100, baseType: !24)
!24 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !25, size: 64)
!25 = !DISubroutineType(types: !26)
!26 = !{!15, !15}
!27 = !{!0, !28, !31, !33, !35, !47}
!28 = !DIGlobalVariableExpression(var: !29, expr: !DIExpression())
!29 = distinct !DIGlobalVariable(name: "global_f_dbl", scope: !2, file: !3, line: 26, type: !30, isLocal: false, isDefinition: true)
!30 = !DIDerivedType(tag: DW_TAG_typedef, name: "fn_dbl_t", file: !3, line: 22, baseType: !24)
!31 = !DIGlobalVariableExpression(var: !32, expr: !DIExpression())
!32 = distinct !DIGlobalVariable(name: "global_f_addr", scope: !2, file: !3, line: 29, type: !16, isLocal: false, isDefinition: true)
!33 = !DIGlobalVariableExpression(var: !34, expr: !DIExpression())
!34 = distinct !DIGlobalVariable(name: "global_f_from_int", scope: !2, file: !3, line: 30, type: !30, isLocal: false, isDefinition: true)
!35 = !DIGlobalVariableExpression(var: !36, expr: !DIExpression())
!36 = distinct !DIGlobalVariable(name: "global_fp_struct", scope: !2, file: !3, line: 41, type: !37, isLocal: false, isDefinition: true)
!37 = distinct !DICompositeType(tag: DW_TAG_structure_type, name: "fp_container", file: !3, line: 33, size: 256, elements: !38)
!38 = !{!39, !44, !45, !46}
!39 = !DIDerivedType(tag: DW_TAG_member, name: "func_int", scope: !37, file: !3, line: 34, baseType: !40, size: 64)
!40 = !DIDerivedType(tag: DW_TAG_typedef, name: "fn_int_t", file: !3, line: 21, baseType: !41)
!41 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !42, size: 64)
!42 = !DISubroutineType(types: !43)
!43 = !{null, !9}
!44 = !DIDerivedType(tag: DW_TAG_member, name: "func_dbl_cast", scope: !37, file: !3, line: 35, baseType: !30, size: 64, offset: 64)
!45 = !DIDerivedType(tag: DW_TAG_member, name: "func_as_int", scope: !37, file: !3, line: 36, baseType: !16, size: 64, offset: 128)
!46 = !DIDerivedType(tag: DW_TAG_member, name: "func_from_int", scope: !37, file: !3, line: 37, baseType: !30, size: 64, offset: 192)
!47 = !DIGlobalVariableExpression(var: !48, expr: !DIExpression())
!48 = distinct !DIGlobalVariable(name: "global_fp_array", scope: !2, file: !3, line: 49, type: !49, isLocal: false, isDefinition: true)
!49 = !DICompositeType(tag: DW_TAG_array_type, baseType: !37, size: 512, elements: !50)
!50 = !{!51}
!51 = !DISubrange(count: 2)
!52 = !{i32 7, !"Dwarf Version", i32 5}
!53 = !{i32 2, !"Debug Info Version", i32 3}
!54 = !{i32 1, !"wchar_size", i32 4}
!55 = !{i32 7, !"uwtable", i32 1}
!56 = !{i32 7, !"frame-pointer", i32 2}
!57 = !{!"clang version 15.0.0 (https://github.com/llvm/llvm-project.git a2601c98873376bbbeff4b6eddf0f4d920535f8b)"}
!58 = distinct !DISubprogram(name: "foo_int", scope: !3, file: !3, line: 10, type: !42, scopeLine: 10, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !2, retainedNodes: !59)
!59 = !{}
!60 = !DILocalVariable(name: "a", arg: 1, scope: !58, file: !3, line: 10, type: !9)
!61 = !DILocation(line: 10, column: 18, scope: !58)
!62 = !DILocation(line: 12, column: 40, scope: !58)
!63 = !DILocation(line: 12, column: 5, scope: !58)
!64 = !DILocation(line: 13, column: 1, scope: !58)
!65 = distinct !DISubprogram(name: "bar_dbl", scope: !3, file: !3, line: 15, type: !25, scopeLine: 15, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !2, retainedNodes: !59)
!66 = !DILocalVariable(name: "b", arg: 1, scope: !65, file: !3, line: 15, type: !15)
!67 = !DILocation(line: 15, column: 23, scope: !65)
!68 = !DILocation(line: 17, column: 40, scope: !65)
!69 = !DILocation(line: 17, column: 5, scope: !65)
!70 = !DILocation(line: 18, column: 12, scope: !65)
!71 = !DILocation(line: 18, column: 5, scope: !65)
!72 = distinct !DISubprogram(name: "conversions", scope: !3, file: !3, line: 61, type: !73, scopeLine: 61, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !2, retainedNodes: !59)
!73 = !DISubroutineType(types: !74)
!74 = !{null}
!75 = !DILocalVariable(name: "i64", scope: !72, file: !3, line: 62, type: !76)
!76 = !DIDerivedType(tag: DW_TAG_typedef, name: "int64_t", file: !6, line: 27, baseType: !77)
!77 = !DIDerivedType(tag: DW_TAG_typedef, name: "__int64_t", file: !8, line: 44, baseType: !78)
!78 = !DIBasicType(name: "long", size: 64, encoding: DW_ATE_signed)
!79 = !DILocation(line: 62, column: 14, scope: !72)
!80 = !DILocalVariable(name: "i32", scope: !72, file: !3, line: 63, type: !5)
!81 = !DILocation(line: 63, column: 14, scope: !72)
!82 = !DILocation(line: 66, column: 28, scope: !72)
!83 = !DILocation(line: 66, column: 19, scope: !72)
!84 = !DILocation(line: 66, column: 17, scope: !72)
!85 = !DILocalVariable(name: "u16", scope: !72, file: !3, line: 67, type: !86)
!86 = !DIDerivedType(tag: DW_TAG_typedef, name: "uint16_t", file: !11, line: 25, baseType: !87)
!87 = !DIDerivedType(tag: DW_TAG_typedef, name: "__uint16_t", file: !8, line: 40, baseType: !88)
!88 = !DIBasicType(name: "unsigned short", size: 16, encoding: DW_ATE_unsigned)
!89 = !DILocation(line: 67, column: 14, scope: !72)
!90 = !DILocalVariable(name: "u32", scope: !72, file: !3, line: 68, type: !10)
!91 = !DILocation(line: 68, column: 14, scope: !72)
!92 = !DILocation(line: 68, column: 30, scope: !72)
!93 = !DILocation(line: 68, column: 20, scope: !72)
!94 = !DILocalVariable(name: "i16", scope: !72, file: !3, line: 69, type: !95)
!95 = !DIDerivedType(tag: DW_TAG_typedef, name: "int16_t", file: !6, line: 25, baseType: !96)
!96 = !DIDerivedType(tag: DW_TAG_typedef, name: "__int16_t", file: !8, line: 39, baseType: !97)
!97 = !DIBasicType(name: "short", size: 16, encoding: DW_ATE_signed)
!98 = !DILocation(line: 69, column: 14, scope: !72)
!99 = !DILocalVariable(name: "s32", scope: !72, file: !3, line: 70, type: !5)
!100 = !DILocation(line: 70, column: 14, scope: !72)
!101 = !DILocation(line: 70, column: 29, scope: !72)
!102 = !DILocation(line: 70, column: 20, scope: !72)
!103 = !DILocalVariable(name: "d", scope: !72, file: !3, line: 73, type: !15)
!104 = !DILocation(line: 73, column: 12, scope: !72)
!105 = !DILocalVariable(name: "f", scope: !72, file: !3, line: 74, type: !14)
!106 = !DILocation(line: 74, column: 12, scope: !72)
!107 = !DILocation(line: 74, column: 25, scope: !72)
!108 = !DILocation(line: 74, column: 18, scope: !72)
!109 = !DILocalVariable(name: "d2", scope: !72, file: !3, line: 75, type: !15)
!110 = !DILocation(line: 75, column: 12, scope: !72)
!111 = !DILocation(line: 75, column: 26, scope: !72)
!112 = !DILocation(line: 75, column: 18, scope: !72)
!113 = !DILocalVariable(name: "u_from_d", scope: !72, file: !3, line: 78, type: !10)
!114 = !DILocation(line: 78, column: 14, scope: !72)
!115 = !DILocation(line: 78, column: 35, scope: !72)
!116 = !DILocation(line: 78, column: 25, scope: !72)
!117 = !DILocalVariable(name: "i_from_d", scope: !72, file: !3, line: 79, type: !5)
!118 = !DILocation(line: 79, column: 14, scope: !72)
!119 = !DILocation(line: 79, column: 34, scope: !72)
!120 = !DILocation(line: 79, column: 25, scope: !72)
!121 = !DILocalVariable(name: "f_from_u", scope: !72, file: !3, line: 82, type: !14)
!122 = !DILocation(line: 82, column: 11, scope: !72)
!123 = !DILocation(line: 82, column: 29, scope: !72)
!124 = !DILocation(line: 82, column: 22, scope: !72)
!125 = !DILocalVariable(name: "f_from_i", scope: !72, file: !3, line: 83, type: !14)
!126 = !DILocation(line: 83, column: 11, scope: !72)
!127 = !DILocation(line: 83, column: 29, scope: !72)
!128 = !DILocation(line: 83, column: 22, scope: !72)
!129 = !DILocalVariable(name: "p", scope: !72, file: !3, line: 86, type: !19)
!130 = !DILocation(line: 86, column: 11, scope: !72)
!131 = !DILocation(line: 86, column: 21, scope: !72)
!132 = !DILocalVariable(name: "ip", scope: !72, file: !3, line: 87, type: !16)
!133 = !DILocation(line: 87, column: 15, scope: !72)
!134 = !DILocation(line: 87, column: 32, scope: !72)
!135 = !DILocation(line: 87, column: 21, scope: !72)
!136 = !DILocalVariable(name: "p2", scope: !72, file: !3, line: 88, type: !19)
!137 = !DILocation(line: 88, column: 15, scope: !72)
!138 = !DILocation(line: 88, column: 28, scope: !72)
!139 = !DILocation(line: 88, column: 21, scope: !72)
!140 = !DILocalVariable(name: "fp", scope: !72, file: !3, line: 91, type: !20)
!141 = !DILocation(line: 91, column: 12, scope: !72)
!142 = !DILocation(line: 91, column: 29, scope: !72)
!143 = !DILocation(line: 91, column: 21, scope: !72)
!144 = !DILocalVariable(name: "p_as1", scope: !72, file: !3, line: 94, type: !21)
!145 = !DILocation(line: 94, column: 17, scope: !72)
!146 = !DILocation(line: 94, column: 38, scope: !72)
!147 = !DILocation(line: 94, column: 25, scope: !72)
!148 = !DILocalVariable(name: "p0", scope: !72, file: !3, line: 95, type: !22)
!149 = !DILocation(line: 95, column: 15, scope: !72)
!150 = !DILocation(line: 95, column: 29, scope: !72)
!151 = !DILocation(line: 95, column: 23, scope: !72)
!152 = !DILocation(line: 96, column: 1, scope: !72)
!153 = distinct !DISubprogram(name: "fp_casts", scope: !3, file: !3, line: 102, type: !73, scopeLine: 102, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !2, retainedNodes: !59)
!154 = !DILocalVariable(name: "f_int", scope: !153, file: !3, line: 104, type: !155)
!155 = !DIDerivedType(tag: DW_TAG_typedef, name: "fn_int_t", file: !3, line: 99, baseType: !41)
!156 = !DILocation(line: 104, column: 15, scope: !153)
!157 = !DILocalVariable(name: "f_dbl", scope: !153, file: !3, line: 105, type: !23)
!158 = !DILocation(line: 105, column: 15, scope: !153)
!159 = !DILocation(line: 105, column: 33, scope: !153)
!160 = !DILocation(line: 105, column: 23, scope: !153)
!161 = !DILocalVariable(name: "f_i", scope: !153, file: !3, line: 108, type: !16)
!162 = !DILocation(line: 108, column: 15, scope: !153)
!163 = !DILocalVariable(name: "f2", scope: !153, file: !3, line: 109, type: !23)
!164 = !DILocation(line: 109, column: 14, scope: !153)
!165 = !DILocation(line: 109, column: 32, scope: !153)
!166 = !DILocation(line: 109, column: 22, scope: !153)
!167 = !DILocation(line: 110, column: 1, scope: !153)
