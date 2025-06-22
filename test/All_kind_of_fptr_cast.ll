; ModuleID = 'All_kind_of_cast.c'
source_filename = "All_kind_of_cast.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

%struct.SA = type { i32 (i32)*, i32 }
%struct.SB = type { double (double)*, double }
%union.UA = type { i32 (i32)* }
%union.UB = type { double (double)* }

@.str = private unnamed_addr constant [13 x i8] c"foo_int: %d\0A\00", align 1
@.str.1 = private unnamed_addr constant [16 x i8] c"foo_double: %f\0A\00", align 1
@.str.2 = private unnamed_addr constant [10 x i8] c"foo_void\0A\00", align 1
@__const.main.a = private unnamed_addr constant %struct.SA { i32 (i32)* @foo_int, i32 10 }, align 8
@__const.main.b = private unnamed_addr constant %struct.SB { double (double)* @foo_double, double 3.500000e+00 }, align 8
@__const.main.ua = private unnamed_addr constant %union.UA { i32 (i32)* @foo_int }, align 8
@.str.3 = private unnamed_addr constant [35 x i8] c"d1=%f, r2=%d, d3=%f, d4=%f, d5=%f\0A\00", align 1

; Function Attrs: noinline nounwind optnone uwtable
define dso_local i32 @foo_int(i32 noundef %0) #0 !dbg !33 {
  %2 = alloca i32, align 4
  store i32 %0, i32* %2, align 4
  call void @llvm.dbg.declare(metadata i32* %2, metadata !35, metadata !DIExpression()), !dbg !36
  %3 = load i32, i32* %2, align 4, !dbg !37
  %4 = call i32 (i8*, ...) @printf(i8* noundef getelementptr inbounds ([13 x i8], [13 x i8]* @.str, i64 0, i64 0), i32 noundef %3), !dbg !38
  %5 = load i32, i32* %2, align 4, !dbg !39
  %6 = add nsw i32 %5, 1, !dbg !40
  ret i32 %6, !dbg !41
}

; Function Attrs: nofree nosync nounwind readnone speculatable willreturn
declare void @llvm.dbg.declare(metadata, metadata, metadata) #1

declare dso_local i32 @printf(i8* noundef, ...) #2

; Function Attrs: noinline nounwind optnone uwtable
define dso_local double @foo_double(double noundef %0) #0 !dbg !42 {
  %2 = alloca double, align 8
  store double %0, double* %2, align 8
  call void @llvm.dbg.declare(metadata double* %2, metadata !43, metadata !DIExpression()), !dbg !44
  %3 = load double, double* %2, align 8, !dbg !45
  %4 = call i32 (i8*, ...) @printf(i8* noundef getelementptr inbounds ([16 x i8], [16 x i8]* @.str.1, i64 0, i64 0), double noundef %3), !dbg !46
  %5 = load double, double* %2, align 8, !dbg !47
  %6 = fmul double %5, 2.000000e+00, !dbg !48
  ret double %6, !dbg !49
}

; Function Attrs: noinline nounwind optnone uwtable
define dso_local void @foo_void() #0 !dbg !50 {
  %1 = call i32 (i8*, ...) @printf(i8* noundef getelementptr inbounds ([10 x i8], [10 x i8]* @.str.2, i64 0, i64 0)), !dbg !51
  ret void, !dbg !52
}

; Function Attrs: noinline nounwind optnone uwtable
define dso_local i32 @main() #0 !dbg !53 {
  %1 = alloca i32, align 4
  %2 = alloca i32 (i32)*, align 8
  %3 = alloca double (double)*, align 8
  %4 = alloca double, align 8
  %5 = alloca i8*, align 8
  %6 = alloca i32 (i32)*, align 8
  %7 = alloca i32, align 4
  %8 = alloca %struct.SA, align 8
  %9 = alloca %struct.SB, align 8
  %10 = alloca %struct.SA*, align 8
  %11 = alloca %struct.SB*, align 8
  %12 = alloca double, align 8
  %13 = alloca i8*, align 8
  %14 = alloca %struct.SB*, align 8
  %15 = alloca double, align 8
  %16 = alloca void ()*, align 8
  %17 = alloca %union.UA, align 8
  %18 = alloca %union.UB, align 8
  %19 = alloca double, align 8
  store i32 0, i32* %1, align 4
  call void @llvm.dbg.declare(metadata i32 (i32)** %2, metadata !56, metadata !DIExpression()), !dbg !57
  store i32 (i32)* @foo_int, i32 (i32)** %2, align 8, !dbg !57
  call void @llvm.dbg.declare(metadata double (double)** %3, metadata !58, metadata !DIExpression()), !dbg !59
  %20 = load i32 (i32)*, i32 (i32)** %2, align 8, !dbg !60
  %21 = bitcast i32 (i32)* %20 to double (double)*, !dbg !61
  store double (double)* %21, double (double)** %3, align 8, !dbg !59
  call void @llvm.dbg.declare(metadata double* %4, metadata !62, metadata !DIExpression()), !dbg !63
  %22 = load double (double)*, double (double)** %3, align 8, !dbg !64
  %23 = call double %22(double noundef 3.140000e+00), !dbg !64
  store double %23, double* %4, align 8, !dbg !63
  call void @llvm.dbg.declare(metadata i8** %5, metadata !65, metadata !DIExpression()), !dbg !66
  %24 = load i32 (i32)*, i32 (i32)** %2, align 8, !dbg !67
  %25 = bitcast i32 (i32)* %24 to i8*, !dbg !68
  store i8* %25, i8** %5, align 8, !dbg !66
  call void @llvm.dbg.declare(metadata i32 (i32)** %6, metadata !69, metadata !DIExpression()), !dbg !70
  %26 = load i8*, i8** %5, align 8, !dbg !71
  %27 = bitcast i8* %26 to i32 (i32)*, !dbg !72
  store i32 (i32)* %27, i32 (i32)** %6, align 8, !dbg !70
  call void @llvm.dbg.declare(metadata i32* %7, metadata !73, metadata !DIExpression()), !dbg !74
  %28 = load i32 (i32)*, i32 (i32)** %6, align 8, !dbg !75
  %29 = call i32 %28(i32 noundef 42), !dbg !75
  store i32 %29, i32* %7, align 4, !dbg !74
  call void @llvm.dbg.declare(metadata %struct.SA* %8, metadata !76, metadata !DIExpression()), !dbg !81
  %30 = bitcast %struct.SA* %8 to i8*, !dbg !81
  call void @llvm.memcpy.p0i8.p0i8.i64(i8* align 8 %30, i8* align 8 bitcast (%struct.SA* @__const.main.a to i8*), i64 16, i1 false), !dbg !81
  call void @llvm.dbg.declare(metadata %struct.SB* %9, metadata !82, metadata !DIExpression()), !dbg !83
  %31 = bitcast %struct.SB* %9 to i8*, !dbg !83
  call void @llvm.memcpy.p0i8.p0i8.i64(i8* align 8 %31, i8* align 8 bitcast (%struct.SB* @__const.main.b to i8*), i64 16, i1 false), !dbg !83
  call void @llvm.dbg.declare(metadata %struct.SA** %10, metadata !84, metadata !DIExpression()), !dbg !86
  store %struct.SA* %8, %struct.SA** %10, align 8, !dbg !86
  call void @llvm.dbg.declare(metadata %struct.SB** %11, metadata !87, metadata !DIExpression()), !dbg !88
  %32 = load %struct.SA*, %struct.SA** %10, align 8, !dbg !89
  %33 = bitcast %struct.SA* %32 to %struct.SB*, !dbg !90
  store %struct.SB* %33, %struct.SB** %11, align 8, !dbg !88
  call void @llvm.dbg.declare(metadata double* %12, metadata !91, metadata !DIExpression()), !dbg !92
  %34 = load %struct.SB*, %struct.SB** %11, align 8, !dbg !93
  %35 = getelementptr inbounds %struct.SB, %struct.SB* %34, i32 0, i32 0, !dbg !94
  %36 = load double (double)*, double (double)** %35, align 8, !dbg !94
  %37 = call double %36(double noundef 1.230000e+00), !dbg !93
  store double %37, double* %12, align 8, !dbg !92
  call void @llvm.dbg.declare(metadata i8** %13, metadata !95, metadata !DIExpression()), !dbg !96
  %38 = bitcast %struct.SB* %9 to i8*, !dbg !97
  store i8* %38, i8** %13, align 8, !dbg !96
  call void @llvm.dbg.declare(metadata %struct.SB** %14, metadata !98, metadata !DIExpression()), !dbg !99
  %39 = load i8*, i8** %13, align 8, !dbg !100
  %40 = bitcast i8* %39 to %struct.SB*, !dbg !101
  store %struct.SB* %40, %struct.SB** %14, align 8, !dbg !99
  call void @llvm.dbg.declare(metadata double* %15, metadata !102, metadata !DIExpression()), !dbg !103
  %41 = load %struct.SB*, %struct.SB** %14, align 8, !dbg !104
  %42 = getelementptr inbounds %struct.SB, %struct.SB* %41, i32 0, i32 0, !dbg !105
  %43 = load double (double)*, double (double)** %42, align 8, !dbg !105
  %44 = call double %43(double noundef 2.340000e+00), !dbg !104
  store double %44, double* %15, align 8, !dbg !103
  call void @llvm.dbg.declare(metadata void ()** %16, metadata !106, metadata !DIExpression()), !dbg !107
  store void ()* bitcast (i32 (i32)* @foo_int to void ()*), void ()** %16, align 8, !dbg !107
  %45 = load void ()*, void ()** %16, align 8, !dbg !108
  call void %45(), !dbg !108
  call void @llvm.dbg.declare(metadata %union.UA* %17, metadata !109, metadata !DIExpression()), !dbg !113
  %46 = bitcast %union.UA* %17 to i8*, !dbg !113
  call void @llvm.memcpy.p0i8.p0i8.i64(i8* align 8 %46, i8* align 8 bitcast (%union.UA* @__const.main.ua to i8*), i64 8, i1 false), !dbg !113
  call void @llvm.dbg.declare(metadata %union.UB* %18, metadata !114, metadata !DIExpression()), !dbg !115
  %47 = bitcast %union.UA* %17 to %union.UB*, !dbg !116
  %48 = bitcast %union.UB* %18 to i8*, !dbg !116
  %49 = bitcast %union.UB* %47 to i8*, !dbg !116
  call void @llvm.memcpy.p0i8.p0i8.i64(i8* align 8 %48, i8* align 8 %49, i64 8, i1 false), !dbg !116
  call void @llvm.dbg.declare(metadata double* %19, metadata !117, metadata !DIExpression()), !dbg !118
  %50 = bitcast %union.UB* %18 to double (double)**, !dbg !119
  %51 = load double (double)*, double (double)** %50, align 8, !dbg !119
  %52 = call double %51(double noundef 5.500000e+00), !dbg !120
  store double %52, double* %19, align 8, !dbg !118
  %53 = load double, double* %4, align 8, !dbg !121
  %54 = load i32, i32* %7, align 4, !dbg !122
  %55 = load double, double* %12, align 8, !dbg !123
  %56 = load double, double* %15, align 8, !dbg !124
  %57 = load double, double* %19, align 8, !dbg !125
  %58 = call i32 (i8*, ...) @printf(i8* noundef getelementptr inbounds ([35 x i8], [35 x i8]* @.str.3, i64 0, i64 0), double noundef %53, i32 noundef %54, double noundef %55, double noundef %56, double noundef %57), !dbg !126
  ret i32 0, !dbg !127
}

; Function Attrs: argmemonly nofree nounwind willreturn
declare void @llvm.memcpy.p0i8.p0i8.i64(i8* noalias nocapture writeonly, i8* noalias nocapture readonly, i64, i1 immarg) #3

attributes #0 = { noinline nounwind optnone uwtable "frame-pointer"="all" "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { nofree nosync nounwind readnone speculatable willreturn }
attributes #2 = { "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #3 = { argmemonly nofree nounwind willreturn }

!llvm.dbg.cu = !{!0}
!llvm.module.flags = !{!27, !28, !29, !30, !31}
!llvm.ident = !{!32}

!0 = distinct !DICompileUnit(language: DW_LANG_C99, file: !1, producer: "clang version 15.0.0 (https://github.com/llvm/llvm-project.git a2601c98873376bbbeff4b6eddf0f4d920535f8b)", isOptimized: false, runtimeVersion: 0, emissionKind: FullDebug, retainedTypes: !2, splitDebugInlining: false, nameTableKind: None)
!1 = !DIFile(filename: "All_kind_of_cast.c", directory: "/home/yantingchi/Desktop/icall_analysis/tools/typm/test", checksumkind: CSK_MD5, checksum: "afacbeb27da0b4985b13db20b2b623a0")
!2 = !{!3, !8, !9, !14, !19, !23}
!3 = !DIDerivedType(tag: DW_TAG_typedef, name: "fn_dbl_t", file: !1, line: 17, baseType: !4)
!4 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !5, size: 64)
!5 = !DISubroutineType(types: !6)
!6 = !{!7, !7}
!7 = !DIBasicType(name: "double", size: 64, encoding: DW_ATE_float)
!8 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: null, size: 64)
!9 = !DIDerivedType(tag: DW_TAG_typedef, name: "fn_int_t", file: !1, line: 16, baseType: !10)
!10 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !11, size: 64)
!11 = !DISubroutineType(types: !12)
!12 = !{!13, !13}
!13 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!14 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !15, size: 64)
!15 = distinct !DICompositeType(tag: DW_TAG_structure_type, name: "SB", file: !1, line: 24, size: 128, elements: !16)
!16 = !{!17, !18}
!17 = !DIDerivedType(tag: DW_TAG_member, name: "f2", scope: !15, file: !1, line: 24, baseType: !3, size: 64)
!18 = !DIDerivedType(tag: DW_TAG_member, name: "y", scope: !15, file: !1, line: 24, baseType: !7, size: 64, offset: 64)
!19 = !DIDerivedType(tag: DW_TAG_typedef, name: "fn_void_t", file: !1, line: 18, baseType: !20)
!20 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !21, size: 64)
!21 = !DISubroutineType(types: !22)
!22 = !{null}
!23 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !24, size: 64)
!24 = distinct !DICompositeType(tag: DW_TAG_union_type, name: "UB", file: !1, line: 30, size: 64, elements: !25)
!25 = !{!26}
!26 = !DIDerivedType(tag: DW_TAG_member, name: "u2", scope: !24, file: !1, line: 30, baseType: !3, size: 64)
!27 = !{i32 7, !"Dwarf Version", i32 5}
!28 = !{i32 2, !"Debug Info Version", i32 3}
!29 = !{i32 1, !"wchar_size", i32 4}
!30 = !{i32 7, !"uwtable", i32 1}
!31 = !{i32 7, !"frame-pointer", i32 2}
!32 = !{!"clang version 15.0.0 (https://github.com/llvm/llvm-project.git a2601c98873376bbbeff4b6eddf0f4d920535f8b)"}
!33 = distinct !DISubprogram(name: "foo_int", scope: !1, file: !1, line: 9, type: !11, scopeLine: 9, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !0, retainedNodes: !34)
!34 = !{}
!35 = !DILocalVariable(name: "x", arg: 1, scope: !33, file: !1, line: 9, type: !13)
!36 = !DILocation(line: 9, column: 20, scope: !33)
!37 = !DILocation(line: 9, column: 55, scope: !33)
!38 = !DILocation(line: 9, column: 31, scope: !33)
!39 = !DILocation(line: 9, column: 71, scope: !33)
!40 = !DILocation(line: 9, column: 73, scope: !33)
!41 = !DILocation(line: 9, column: 64, scope: !33)
!42 = distinct !DISubprogram(name: "foo_double", scope: !1, file: !1, line: 10, type: !5, scopeLine: 10, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !0, retainedNodes: !34)
!43 = !DILocalVariable(name: "y", arg: 1, scope: !42, file: !1, line: 10, type: !7)
!44 = !DILocation(line: 10, column: 26, scope: !42)
!45 = !DILocation(line: 10, column: 58, scope: !42)
!46 = !DILocation(line: 10, column: 31, scope: !42)
!47 = !DILocation(line: 10, column: 71, scope: !42)
!48 = !DILocation(line: 10, column: 73, scope: !42)
!49 = !DILocation(line: 10, column: 64, scope: !42)
!50 = distinct !DISubprogram(name: "foo_void", scope: !1, file: !1, line: 11, type: !21, scopeLine: 11, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !0, retainedNodes: !34)
!51 = !DILocation(line: 11, column: 31, scope: !50)
!52 = !DILocation(line: 11, column: 53, scope: !50)
!53 = distinct !DISubprogram(name: "main", scope: !1, file: !1, line: 32, type: !54, scopeLine: 32, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !0, retainedNodes: !34)
!54 = !DISubroutineType(types: !55)
!55 = !{!13}
!56 = !DILocalVariable(name: "p_int", scope: !53, file: !1, line: 36, type: !9)
!57 = !DILocation(line: 36, column: 14, scope: !53)
!58 = !DILocalVariable(name: "p_dbl", scope: !53, file: !1, line: 37, type: !3)
!59 = !DILocation(line: 37, column: 14, scope: !53)
!60 = !DILocation(line: 37, column: 32, scope: !53)
!61 = !DILocation(line: 37, column: 22, scope: !53)
!62 = !DILocalVariable(name: "d1", scope: !53, file: !1, line: 38, type: !7)
!63 = !DILocation(line: 38, column: 12, scope: !53)
!64 = !DILocation(line: 38, column: 17, scope: !53)
!65 = !DILocalVariable(name: "pv", scope: !53, file: !1, line: 43, type: !8)
!66 = !DILocation(line: 43, column: 14, scope: !53)
!67 = !DILocation(line: 43, column: 31, scope: !53)
!68 = !DILocation(line: 43, column: 24, scope: !53)
!69 = !DILocalVariable(name: "p_int2", scope: !53, file: !1, line: 44, type: !9)
!70 = !DILocation(line: 44, column: 14, scope: !53)
!71 = !DILocation(line: 44, column: 34, scope: !53)
!72 = !DILocation(line: 44, column: 24, scope: !53)
!73 = !DILocalVariable(name: "r2", scope: !53, file: !1, line: 45, type: !13)
!74 = !DILocation(line: 45, column: 14, scope: !53)
!75 = !DILocation(line: 45, column: 24, scope: !53)
!76 = !DILocalVariable(name: "a", scope: !53, file: !1, line: 50, type: !77)
!77 = distinct !DICompositeType(tag: DW_TAG_structure_type, name: "SA", file: !1, line: 23, size: 128, elements: !78)
!78 = !{!79, !80}
!79 = !DIDerivedType(tag: DW_TAG_member, name: "f1", scope: !77, file: !1, line: 23, baseType: !9, size: 64)
!80 = !DIDerivedType(tag: DW_TAG_member, name: "x", scope: !77, file: !1, line: 23, baseType: !13, size: 32, offset: 64)
!81 = !DILocation(line: 50, column: 15, scope: !53)
!82 = !DILocalVariable(name: "b", scope: !53, file: !1, line: 51, type: !15)
!83 = !DILocation(line: 51, column: 15, scope: !53)
!84 = !DILocalVariable(name: "pa", scope: !53, file: !1, line: 52, type: !85)
!85 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !77, size: 64)
!86 = !DILocation(line: 52, column: 16, scope: !53)
!87 = !DILocalVariable(name: "pb", scope: !53, file: !1, line: 53, type: !14)
!88 = !DILocation(line: 53, column: 16, scope: !53)
!89 = !DILocation(line: 53, column: 33, scope: !53)
!90 = !DILocation(line: 53, column: 21, scope: !53)
!91 = !DILocalVariable(name: "d3", scope: !53, file: !1, line: 54, type: !7)
!92 = !DILocation(line: 54, column: 12, scope: !53)
!93 = !DILocation(line: 54, column: 17, scope: !53)
!94 = !DILocation(line: 54, column: 21, scope: !53)
!95 = !DILocalVariable(name: "pv2", scope: !53, file: !1, line: 59, type: !8)
!96 = !DILocation(line: 59, column: 15, scope: !53)
!97 = !DILocation(line: 59, column: 21, scope: !53)
!98 = !DILocalVariable(name: "pb2", scope: !53, file: !1, line: 60, type: !14)
!99 = !DILocation(line: 60, column: 16, scope: !53)
!100 = !DILocation(line: 60, column: 34, scope: !53)
!101 = !DILocation(line: 60, column: 22, scope: !53)
!102 = !DILocalVariable(name: "d4", scope: !53, file: !1, line: 61, type: !7)
!103 = !DILocation(line: 61, column: 12, scope: !53)
!104 = !DILocation(line: 61, column: 22, scope: !53)
!105 = !DILocation(line: 61, column: 27, scope: !53)
!106 = !DILocalVariable(name: "p_void", scope: !53, file: !1, line: 66, type: !19)
!107 = !DILocation(line: 66, column: 15, scope: !53)
!108 = !DILocation(line: 67, column: 5, scope: !53)
!109 = !DILocalVariable(name: "ua", scope: !53, file: !1, line: 72, type: !110)
!110 = distinct !DICompositeType(tag: DW_TAG_union_type, name: "UA", file: !1, line: 29, size: 64, elements: !111)
!111 = !{!112}
!112 = !DIDerivedType(tag: DW_TAG_member, name: "u1", scope: !110, file: !1, line: 29, baseType: !9, size: 64)
!113 = !DILocation(line: 72, column: 14, scope: !53)
!114 = !DILocalVariable(name: "ub", scope: !53, file: !1, line: 74, type: !24)
!115 = !DILocation(line: 74, column: 14, scope: !53)
!116 = !DILocation(line: 74, column: 19, scope: !53)
!117 = !DILocalVariable(name: "d5", scope: !53, file: !1, line: 75, type: !7)
!118 = !DILocation(line: 75, column: 12, scope: !53)
!119 = !DILocation(line: 75, column: 20, scope: !53)
!120 = !DILocation(line: 75, column: 17, scope: !53)
!121 = !DILocation(line: 78, column: 51, scope: !53)
!122 = !DILocation(line: 78, column: 55, scope: !53)
!123 = !DILocation(line: 78, column: 59, scope: !53)
!124 = !DILocation(line: 78, column: 63, scope: !53)
!125 = !DILocation(line: 78, column: 67, scope: !53)
!126 = !DILocation(line: 78, column: 5, scope: !53)
!127 = !DILocation(line: 79, column: 5, scope: !53)
