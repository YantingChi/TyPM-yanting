; ModuleID = 'All_casting_operations.c'
source_filename = "All_casting_operations.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

; Function Attrs: noinline nounwind optnone uwtable
define dso_local void @foo_int(i32 noundef %0) #0 !dbg !31 {
  %2 = alloca i32, align 4
  store i32 %0, i32* %2, align 4
  call void @llvm.dbg.declare(metadata i32* %2, metadata !35, metadata !DIExpression()), !dbg !36
  %3 = load i32, i32* %2, align 4, !dbg !37
  ret void, !dbg !38
}

; Function Attrs: nofree nosync nounwind readnone speculatable willreturn
declare void @llvm.dbg.declare(metadata, metadata, metadata) #1

; Function Attrs: noinline nounwind optnone uwtable
define dso_local double @bar_dbl(double noundef %0) #0 !dbg !39 {
  %2 = alloca double, align 8
  store double %0, double* %2, align 8
  call void @llvm.dbg.declare(metadata double* %2, metadata !40, metadata !DIExpression()), !dbg !41
  %3 = load double, double* %2, align 8, !dbg !42
  ret double %3, !dbg !43
}

; Function Attrs: noinline nounwind optnone uwtable
define dso_local void @conversions() #0 !dbg !44 {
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
  call void @llvm.dbg.declare(metadata i64* %1, metadata !47, metadata !DIExpression()), !dbg !51
  store i64 -42, i64* %1, align 8, !dbg !51
  call void @llvm.dbg.declare(metadata i32* %2, metadata !52, metadata !DIExpression()), !dbg !53
  %20 = load i64, i64* %1, align 8, !dbg !54
  %21 = trunc i64 %20 to i32, !dbg !55
  store i32 %21, i32* %2, align 4, !dbg !56
  call void @llvm.dbg.declare(metadata i16* %3, metadata !57, metadata !DIExpression()), !dbg !61
  store i16 42, i16* %3, align 2, !dbg !61
  call void @llvm.dbg.declare(metadata i32* %4, metadata !62, metadata !DIExpression()), !dbg !63
  %22 = load i16, i16* %3, align 2, !dbg !64
  %23 = zext i16 %22 to i32, !dbg !65
  store i32 %23, i32* %4, align 4, !dbg !63
  call void @llvm.dbg.declare(metadata i16* %5, metadata !66, metadata !DIExpression()), !dbg !70
  store i16 -30000, i16* %5, align 2, !dbg !70
  call void @llvm.dbg.declare(metadata i32* %6, metadata !71, metadata !DIExpression()), !dbg !72
  %24 = load i16, i16* %5, align 2, !dbg !73
  %25 = sext i16 %24 to i32, !dbg !74
  store i32 %25, i32* %6, align 4, !dbg !72
  call void @llvm.dbg.declare(metadata double* %7, metadata !75, metadata !DIExpression()), !dbg !76
  store double 3.141590e+00, double* %7, align 8, !dbg !76
  call void @llvm.dbg.declare(metadata float* %8, metadata !77, metadata !DIExpression()), !dbg !78
  %26 = load double, double* %7, align 8, !dbg !79
  %27 = fptrunc double %26 to float, !dbg !80
  store float %27, float* %8, align 4, !dbg !78
  call void @llvm.dbg.declare(metadata double* %9, metadata !81, metadata !DIExpression()), !dbg !82
  %28 = load float, float* %8, align 4, !dbg !83
  %29 = fpext float %28 to double, !dbg !84
  store double %29, double* %9, align 8, !dbg !82
  call void @llvm.dbg.declare(metadata i32* %10, metadata !85, metadata !DIExpression()), !dbg !86
  %30 = load double, double* %7, align 8, !dbg !87
  %31 = fptoui double %30 to i32, !dbg !88
  store i32 %31, i32* %10, align 4, !dbg !86
  call void @llvm.dbg.declare(metadata i32* %11, metadata !89, metadata !DIExpression()), !dbg !90
  %32 = load double, double* %7, align 8, !dbg !91
  %33 = fptosi double %32 to i32, !dbg !92
  store i32 %33, i32* %11, align 4, !dbg !90
  call void @llvm.dbg.declare(metadata float* %12, metadata !93, metadata !DIExpression()), !dbg !94
  %34 = load i32, i32* %4, align 4, !dbg !95
  %35 = uitofp i32 %34 to float, !dbg !96
  store float %35, float* %12, align 4, !dbg !94
  call void @llvm.dbg.declare(metadata float* %13, metadata !97, metadata !DIExpression()), !dbg !98
  %36 = load i32, i32* %6, align 4, !dbg !99
  %37 = sitofp i32 %36 to float, !dbg !100
  store float %37, float* %13, align 4, !dbg !98
  call void @llvm.dbg.declare(metadata i8** %14, metadata !101, metadata !DIExpression()), !dbg !102
  %38 = bitcast i64* %1 to i8*, !dbg !103
  store i8* %38, i8** %14, align 8, !dbg !102
  call void @llvm.dbg.declare(metadata i64* %15, metadata !104, metadata !DIExpression()), !dbg !105
  %39 = load i8*, i8** %14, align 8, !dbg !106
  %40 = ptrtoint i8* %39 to i64, !dbg !107
  store i64 %40, i64* %15, align 8, !dbg !105
  call void @llvm.dbg.declare(metadata i8** %16, metadata !108, metadata !DIExpression()), !dbg !109
  %41 = load i64, i64* %15, align 8, !dbg !110
  %42 = inttoptr i64 %41 to i8*, !dbg !111
  store i8* %42, i8** %16, align 8, !dbg !109
  call void @llvm.dbg.declare(metadata float** %17, metadata !112, metadata !DIExpression()), !dbg !113
  %43 = load i8*, i8** %14, align 8, !dbg !114
  %44 = bitcast i8* %43 to float*, !dbg !115
  store float* %44, float** %17, align 8, !dbg !113
  call void @llvm.dbg.declare(metadata i32 addrspace(1)** %18, metadata !116, metadata !DIExpression()), !dbg !117
  %45 = load i8*, i8** %14, align 8, !dbg !118
  %46 = addrspacecast i8* %45 to i32 addrspace(1)*, !dbg !119
  store i32 addrspace(1)* %46, i32 addrspace(1)** %18, align 8, !dbg !117
  call void @llvm.dbg.declare(metadata i32** %19, metadata !120, metadata !DIExpression()), !dbg !121
  %47 = load i32 addrspace(1)*, i32 addrspace(1)** %18, align 8, !dbg !122
  %48 = addrspacecast i32 addrspace(1)* %47 to i32*, !dbg !123
  store i32* %48, i32** %19, align 8, !dbg !121
  ret void, !dbg !124
}

; Function Attrs: noinline nounwind optnone uwtable
define dso_local void @fp_casts() #0 !dbg !125 {
  %1 = alloca void (i32)*, align 8
  %2 = alloca double (double)*, align 8
  %3 = alloca i64, align 8
  %4 = alloca double (double)*, align 8
  call void @llvm.dbg.declare(metadata void (i32)** %1, metadata !126, metadata !DIExpression()), !dbg !129
  store void (i32)* @foo_int, void (i32)** %1, align 8, !dbg !129
  call void @llvm.dbg.declare(metadata double (double)** %2, metadata !130, metadata !DIExpression()), !dbg !131
  %5 = load void (i32)*, void (i32)** %1, align 8, !dbg !132
  %6 = bitcast void (i32)* %5 to double (double)*, !dbg !133
  store double (double)* %6, double (double)** %2, align 8, !dbg !131
  call void @llvm.dbg.declare(metadata i64* %3, metadata !134, metadata !DIExpression()), !dbg !135
  store i64 ptrtoint (double (double)* @bar_dbl to i64), i64* %3, align 8, !dbg !135
  call void @llvm.dbg.declare(metadata double (double)** %4, metadata !136, metadata !DIExpression()), !dbg !137
  %7 = load i64, i64* %3, align 8, !dbg !138
  %8 = inttoptr i64 %7 to double (double)*, !dbg !139
  store double (double)* %8, double (double)** %4, align 8, !dbg !137
  ret void, !dbg !140
}

attributes #0 = { noinline nounwind optnone uwtable "frame-pointer"="all" "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { nofree nosync nounwind readnone speculatable willreturn }

!llvm.dbg.cu = !{!0}
!llvm.module.flags = !{!25, !26, !27, !28, !29}
!llvm.ident = !{!30}

!0 = distinct !DICompileUnit(language: DW_LANG_C99, file: !1, producer: "clang version 15.0.0 (https://github.com/llvm/llvm-project.git a2601c98873376bbbeff4b6eddf0f4d920535f8b)", isOptimized: false, runtimeVersion: 0, emissionKind: FullDebug, retainedTypes: !2, splitDebugInlining: false, nameTableKind: None)
!1 = !DIFile(filename: "All_casting_operations.c", directory: "/home/yantingchi/Desktop/icall_analysis/tools/typm/test", checksumkind: CSK_MD5, checksum: "92aa48b8acb29670663708bc8aac1763")
!2 = !{!3, !8, !12, !13, !14, !17, !18, !19, !20, !21}
!3 = !DIDerivedType(tag: DW_TAG_typedef, name: "int32_t", file: !4, line: 26, baseType: !5)
!4 = !DIFile(filename: "/usr/include/x86_64-linux-gnu/bits/stdint-intn.h", directory: "", checksumkind: CSK_MD5, checksum: "55bcbdc3159515ebd91d351a70d505f4")
!5 = !DIDerivedType(tag: DW_TAG_typedef, name: "__int32_t", file: !6, line: 41, baseType: !7)
!6 = !DIFile(filename: "/usr/include/x86_64-linux-gnu/bits/types.h", directory: "", checksumkind: CSK_MD5, checksum: "d108b5f93a74c50510d7d9bc0ab36df9")
!7 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!8 = !DIDerivedType(tag: DW_TAG_typedef, name: "uint32_t", file: !9, line: 26, baseType: !10)
!9 = !DIFile(filename: "/usr/include/x86_64-linux-gnu/bits/stdint-uintn.h", directory: "", checksumkind: CSK_MD5, checksum: "2bf2ae53c58c01b1a1b9383b5195125c")
!10 = !DIDerivedType(tag: DW_TAG_typedef, name: "__uint32_t", file: !6, line: 42, baseType: !11)
!11 = !DIBasicType(name: "unsigned int", size: 32, encoding: DW_ATE_unsigned)
!12 = !DIBasicType(name: "float", size: 32, encoding: DW_ATE_float)
!13 = !DIBasicType(name: "double", size: 64, encoding: DW_ATE_float)
!14 = !DIDerivedType(tag: DW_TAG_typedef, name: "uintptr_t", file: !15, line: 90, baseType: !16)
!15 = !DIFile(filename: "/usr/include/stdint.h", directory: "", checksumkind: CSK_MD5, checksum: "a48e64edacc5b19f56c99745232c963c")
!16 = !DIBasicType(name: "unsigned long", size: 64, encoding: DW_ATE_unsigned)
!17 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: null, size: 64)
!18 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !12, size: 64)
!19 = !DIDerivedType(tag: DW_TAG_typedef, name: "int_ptr_as1", file: !1, line: 6, baseType: !20)
!20 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !7, size: 64)
!21 = !DIDerivedType(tag: DW_TAG_typedef, name: "fn_dbl_t", file: !1, line: 54, baseType: !22)
!22 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !23, size: 64)
!23 = !DISubroutineType(types: !24)
!24 = !{!13, !13}
!25 = !{i32 7, !"Dwarf Version", i32 5}
!26 = !{i32 2, !"Debug Info Version", i32 3}
!27 = !{i32 1, !"wchar_size", i32 4}
!28 = !{i32 7, !"uwtable", i32 1}
!29 = !{i32 7, !"frame-pointer", i32 2}
!30 = !{!"clang version 15.0.0 (https://github.com/llvm/llvm-project.git a2601c98873376bbbeff4b6eddf0f4d920535f8b)"}
!31 = distinct !DISubprogram(name: "foo_int", scope: !1, file: !1, line: 11, type: !32, scopeLine: 11, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !0, retainedNodes: !34)
!32 = !DISubroutineType(types: !33)
!33 = !{null, !7}
!34 = !{}
!35 = !DILocalVariable(name: "x", arg: 1, scope: !31, file: !1, line: 11, type: !7)
!36 = !DILocation(line: 11, column: 20, scope: !31)
!37 = !DILocation(line: 11, column: 33, scope: !31)
!38 = !DILocation(line: 11, column: 36, scope: !31)
!39 = distinct !DISubprogram(name: "bar_dbl", scope: !1, file: !1, line: 12, type: !23, scopeLine: 12, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !0, retainedNodes: !34)
!40 = !DILocalVariable(name: "y", arg: 1, scope: !39, file: !1, line: 12, type: !13)
!41 = !DILocation(line: 12, column: 23, scope: !39)
!42 = !DILocation(line: 12, column: 34, scope: !39)
!43 = !DILocation(line: 12, column: 27, scope: !39)
!44 = distinct !DISubprogram(name: "conversions", scope: !1, file: !1, line: 15, type: !45, scopeLine: 15, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !0, retainedNodes: !34)
!45 = !DISubroutineType(types: !46)
!46 = !{null}
!47 = !DILocalVariable(name: "i64", scope: !44, file: !1, line: 16, type: !48)
!48 = !DIDerivedType(tag: DW_TAG_typedef, name: "int64_t", file: !4, line: 27, baseType: !49)
!49 = !DIDerivedType(tag: DW_TAG_typedef, name: "__int64_t", file: !6, line: 44, baseType: !50)
!50 = !DIBasicType(name: "long", size: 64, encoding: DW_ATE_signed)
!51 = !DILocation(line: 16, column: 14, scope: !44)
!52 = !DILocalVariable(name: "i32", scope: !44, file: !1, line: 17, type: !3)
!53 = !DILocation(line: 17, column: 14, scope: !44)
!54 = !DILocation(line: 20, column: 28, scope: !44)
!55 = !DILocation(line: 20, column: 19, scope: !44)
!56 = !DILocation(line: 20, column: 17, scope: !44)
!57 = !DILocalVariable(name: "u16", scope: !44, file: !1, line: 21, type: !58)
!58 = !DIDerivedType(tag: DW_TAG_typedef, name: "uint16_t", file: !9, line: 25, baseType: !59)
!59 = !DIDerivedType(tag: DW_TAG_typedef, name: "__uint16_t", file: !6, line: 40, baseType: !60)
!60 = !DIBasicType(name: "unsigned short", size: 16, encoding: DW_ATE_unsigned)
!61 = !DILocation(line: 21, column: 14, scope: !44)
!62 = !DILocalVariable(name: "u32", scope: !44, file: !1, line: 22, type: !8)
!63 = !DILocation(line: 22, column: 14, scope: !44)
!64 = !DILocation(line: 22, column: 30, scope: !44)
!65 = !DILocation(line: 22, column: 20, scope: !44)
!66 = !DILocalVariable(name: "i16", scope: !44, file: !1, line: 23, type: !67)
!67 = !DIDerivedType(tag: DW_TAG_typedef, name: "int16_t", file: !4, line: 25, baseType: !68)
!68 = !DIDerivedType(tag: DW_TAG_typedef, name: "__int16_t", file: !6, line: 39, baseType: !69)
!69 = !DIBasicType(name: "short", size: 16, encoding: DW_ATE_signed)
!70 = !DILocation(line: 23, column: 14, scope: !44)
!71 = !DILocalVariable(name: "s32", scope: !44, file: !1, line: 24, type: !3)
!72 = !DILocation(line: 24, column: 14, scope: !44)
!73 = !DILocation(line: 24, column: 29, scope: !44)
!74 = !DILocation(line: 24, column: 20, scope: !44)
!75 = !DILocalVariable(name: "d", scope: !44, file: !1, line: 27, type: !13)
!76 = !DILocation(line: 27, column: 12, scope: !44)
!77 = !DILocalVariable(name: "f", scope: !44, file: !1, line: 28, type: !12)
!78 = !DILocation(line: 28, column: 12, scope: !44)
!79 = !DILocation(line: 28, column: 25, scope: !44)
!80 = !DILocation(line: 28, column: 18, scope: !44)
!81 = !DILocalVariable(name: "d2", scope: !44, file: !1, line: 29, type: !13)
!82 = !DILocation(line: 29, column: 12, scope: !44)
!83 = !DILocation(line: 29, column: 26, scope: !44)
!84 = !DILocation(line: 29, column: 18, scope: !44)
!85 = !DILocalVariable(name: "u_from_d", scope: !44, file: !1, line: 32, type: !8)
!86 = !DILocation(line: 32, column: 14, scope: !44)
!87 = !DILocation(line: 32, column: 35, scope: !44)
!88 = !DILocation(line: 32, column: 25, scope: !44)
!89 = !DILocalVariable(name: "i_from_d", scope: !44, file: !1, line: 33, type: !3)
!90 = !DILocation(line: 33, column: 14, scope: !44)
!91 = !DILocation(line: 33, column: 34, scope: !44)
!92 = !DILocation(line: 33, column: 25, scope: !44)
!93 = !DILocalVariable(name: "f_from_u", scope: !44, file: !1, line: 36, type: !12)
!94 = !DILocation(line: 36, column: 11, scope: !44)
!95 = !DILocation(line: 36, column: 29, scope: !44)
!96 = !DILocation(line: 36, column: 22, scope: !44)
!97 = !DILocalVariable(name: "f_from_i", scope: !44, file: !1, line: 37, type: !12)
!98 = !DILocation(line: 37, column: 11, scope: !44)
!99 = !DILocation(line: 37, column: 29, scope: !44)
!100 = !DILocation(line: 37, column: 22, scope: !44)
!101 = !DILocalVariable(name: "p", scope: !44, file: !1, line: 40, type: !17)
!102 = !DILocation(line: 40, column: 11, scope: !44)
!103 = !DILocation(line: 40, column: 21, scope: !44)
!104 = !DILocalVariable(name: "ip", scope: !44, file: !1, line: 41, type: !14)
!105 = !DILocation(line: 41, column: 15, scope: !44)
!106 = !DILocation(line: 41, column: 32, scope: !44)
!107 = !DILocation(line: 41, column: 21, scope: !44)
!108 = !DILocalVariable(name: "p2", scope: !44, file: !1, line: 42, type: !17)
!109 = !DILocation(line: 42, column: 15, scope: !44)
!110 = !DILocation(line: 42, column: 28, scope: !44)
!111 = !DILocation(line: 42, column: 21, scope: !44)
!112 = !DILocalVariable(name: "fp", scope: !44, file: !1, line: 45, type: !18)
!113 = !DILocation(line: 45, column: 12, scope: !44)
!114 = !DILocation(line: 45, column: 29, scope: !44)
!115 = !DILocation(line: 45, column: 21, scope: !44)
!116 = !DILocalVariable(name: "p_as1", scope: !44, file: !1, line: 48, type: !19)
!117 = !DILocation(line: 48, column: 17, scope: !44)
!118 = !DILocation(line: 48, column: 38, scope: !44)
!119 = !DILocation(line: 48, column: 25, scope: !44)
!120 = !DILocalVariable(name: "p0", scope: !44, file: !1, line: 49, type: !20)
!121 = !DILocation(line: 49, column: 15, scope: !44)
!122 = !DILocation(line: 49, column: 29, scope: !44)
!123 = !DILocation(line: 49, column: 23, scope: !44)
!124 = !DILocation(line: 50, column: 1, scope: !44)
!125 = distinct !DISubprogram(name: "fp_casts", scope: !1, file: !1, line: 56, type: !45, scopeLine: 56, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !0, retainedNodes: !34)
!126 = !DILocalVariable(name: "f_int", scope: !125, file: !1, line: 58, type: !127)
!127 = !DIDerivedType(tag: DW_TAG_typedef, name: "fn_int_t", file: !1, line: 53, baseType: !128)
!128 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !32, size: 64)
!129 = !DILocation(line: 58, column: 15, scope: !125)
!130 = !DILocalVariable(name: "f_dbl", scope: !125, file: !1, line: 59, type: !21)
!131 = !DILocation(line: 59, column: 15, scope: !125)
!132 = !DILocation(line: 59, column: 33, scope: !125)
!133 = !DILocation(line: 59, column: 23, scope: !125)
!134 = !DILocalVariable(name: "f_i", scope: !125, file: !1, line: 62, type: !14)
!135 = !DILocation(line: 62, column: 15, scope: !125)
!136 = !DILocalVariable(name: "f2", scope: !125, file: !1, line: 63, type: !21)
!137 = !DILocation(line: 63, column: 14, scope: !125)
!138 = !DILocation(line: 63, column: 32, scope: !125)
!139 = !DILocation(line: 63, column: 22, scope: !125)
!140 = !DILocation(line: 64, column: 1, scope: !125)
