; ModuleID = 'All_kind_of_fptr_cast.c'
source_filename = "All_kind_of_fptr_cast.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

%struct.fp_container = type { void (i32)*, double (double)*, i64, double (double)* }
%struct.SA = type { i32 (i32)*, i32 }
%struct.SB = type { double (double)*, double }
%union.UA = type { i32 (i32)* }
%union.UB = type { double (double)* }

@.str = private unnamed_addr constant [24 x i8] c"foo_int called with %d\0A\00", align 1
@.str.1 = private unnamed_addr constant [24 x i8] c"bar_dbl called with %f\0A\00", align 1
@global_f_int = dso_local global void (i32)* @foo_int0, align 8, !dbg !0
@global_f_dbl = dso_local global double (double)* bitcast (void (i32)* @foo_int0 to double (double)*), align 8, !dbg !30
@global_f_addr = dso_local global i64 ptrtoint (double (double)* @bar_dbl to i64), align 8, !dbg !33
@global_f_from_int = dso_local global double (double)* inttoptr (i64 305419896 to double (double)*), align 8, !dbg !38
@global_fp_struct = dso_local global %struct.fp_container { void (i32)* @foo_int0, double (double)* bitcast (void (i32)* @foo_int0 to double (double)*), i64 ptrtoint (double (double)* @bar_dbl to i64), double (double)* inttoptr (i64 3735928559 to double (double)*) }, align 8, !dbg !40
@global_fp_array = dso_local global [2 x %struct.fp_container] [%struct.fp_container { void (i32)* @foo_int0, double (double)* bitcast (void (i32)* @foo_int0 to double (double)*), i64 ptrtoint (double (double)* @bar_dbl to i64), double (double)* inttoptr (i64 4096 to double (double)*) }, %struct.fp_container { void (i32)* @foo_int0, double (double)* @bar_dbl, i64 ptrtoint (void (i32)* @foo_int0 to i64), double (double)* inttoptr (i64 8192 to double (double)*) }], align 16, !dbg !52
@.str.2 = private unnamed_addr constant [13 x i8] c"foo_int: %d\0A\00", align 1
@.str.3 = private unnamed_addr constant [16 x i8] c"foo_double: %f\0A\00", align 1
@.str.4 = private unnamed_addr constant [10 x i8] c"foo_void\0A\00", align 1
@__const.main.a = private unnamed_addr constant %struct.SA { i32 (i32)* @foo_int, i32 10 }, align 8
@__const.main.b = private unnamed_addr constant %struct.SB { double (double)* @foo_double, double 3.500000e+00 }, align 8
@__const.main.ua = private unnamed_addr constant %union.UA { i32 (i32)* @foo_int }, align 8
@.str.5 = private unnamed_addr constant [35 x i8] c"d1=%f, r2=%d, d3=%f, d4=%f, d5=%f\0A\00", align 1

; Function Attrs: noinline nounwind optnone uwtable
define dso_local void @foo_int0(i32 noundef %0) #0 !dbg !63 {
  %2 = alloca i32, align 4
  store i32 %0, i32* %2, align 4
  call void @llvm.dbg.declare(metadata i32* %2, metadata !65, metadata !DIExpression()), !dbg !66
  %3 = load i32, i32* %2, align 4, !dbg !67
  %4 = call i32 (i8*, ...) @printf(i8* noundef getelementptr inbounds ([24 x i8], [24 x i8]* @.str, i64 0, i64 0), i32 noundef %3), !dbg !68
  ret void, !dbg !69
}

; Function Attrs: nofree nosync nounwind readnone speculatable willreturn
declare void @llvm.dbg.declare(metadata, metadata, metadata) #1

declare dso_local i32 @printf(i8* noundef, ...) #2

; Function Attrs: noinline nounwind optnone uwtable
define dso_local double @bar_dbl(double noundef %0) #0 !dbg !70 {
  %2 = alloca double, align 8
  store double %0, double* %2, align 8
  call void @llvm.dbg.declare(metadata double* %2, metadata !71, metadata !DIExpression()), !dbg !72
  %3 = load double, double* %2, align 8, !dbg !73
  %4 = call i32 (i8*, ...) @printf(i8* noundef getelementptr inbounds ([24 x i8], [24 x i8]* @.str.1, i64 0, i64 0), double noundef %3), !dbg !74
  %5 = load double, double* %2, align 8, !dbg !75
  ret double %5, !dbg !76
}

; Function Attrs: noinline nounwind optnone uwtable
define dso_local i32 @foo_int(i32 noundef %0) #0 !dbg !77 {
  %2 = alloca i32, align 4
  store i32 %0, i32* %2, align 4
  call void @llvm.dbg.declare(metadata i32* %2, metadata !78, metadata !DIExpression()), !dbg !79
  %3 = load i32, i32* %2, align 4, !dbg !80
  %4 = call i32 (i8*, ...) @printf(i8* noundef getelementptr inbounds ([13 x i8], [13 x i8]* @.str.2, i64 0, i64 0), i32 noundef %3), !dbg !81
  %5 = load i32, i32* %2, align 4, !dbg !82
  %6 = add nsw i32 %5, 1, !dbg !83
  ret i32 %6, !dbg !84
}

; Function Attrs: noinline nounwind optnone uwtable
define dso_local double @foo_double(double noundef %0) #0 !dbg !85 {
  %2 = alloca double, align 8
  store double %0, double* %2, align 8
  call void @llvm.dbg.declare(metadata double* %2, metadata !86, metadata !DIExpression()), !dbg !87
  %3 = load double, double* %2, align 8, !dbg !88
  %4 = call i32 (i8*, ...) @printf(i8* noundef getelementptr inbounds ([16 x i8], [16 x i8]* @.str.3, i64 0, i64 0), double noundef %3), !dbg !89
  %5 = load double, double* %2, align 8, !dbg !90
  %6 = fmul double %5, 2.000000e+00, !dbg !91
  ret double %6, !dbg !92
}

; Function Attrs: noinline nounwind optnone uwtable
define dso_local void @foo_void() #0 !dbg !93 {
  %1 = call i32 (i8*, ...) @printf(i8* noundef getelementptr inbounds ([10 x i8], [10 x i8]* @.str.4, i64 0, i64 0)), !dbg !94
  ret void, !dbg !95
}

; Function Attrs: noinline nounwind optnone uwtable
define dso_local i32 @main() #0 !dbg !96 {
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
  call void @llvm.dbg.declare(metadata i32 (i32)** %2, metadata !99, metadata !DIExpression()), !dbg !100
  store i32 (i32)* @foo_int, i32 (i32)** %2, align 8, !dbg !100
  call void @llvm.dbg.declare(metadata double (double)** %3, metadata !101, metadata !DIExpression()), !dbg !102
  %20 = load i32 (i32)*, i32 (i32)** %2, align 8, !dbg !103
  %21 = bitcast i32 (i32)* %20 to double (double)*, !dbg !104
  store double (double)* %21, double (double)** %3, align 8, !dbg !102
  call void @llvm.dbg.declare(metadata double* %4, metadata !105, metadata !DIExpression()), !dbg !106
  %22 = load double (double)*, double (double)** %3, align 8, !dbg !107
  %23 = call double %22(double noundef 3.140000e+00), !dbg !107
  store double %23, double* %4, align 8, !dbg !106
  call void @llvm.dbg.declare(metadata i8** %5, metadata !108, metadata !DIExpression()), !dbg !109
  %24 = load i32 (i32)*, i32 (i32)** %2, align 8, !dbg !110
  %25 = bitcast i32 (i32)* %24 to i8*, !dbg !111
  store i8* %25, i8** %5, align 8, !dbg !109
  call void @llvm.dbg.declare(metadata i32 (i32)** %6, metadata !112, metadata !DIExpression()), !dbg !113
  %26 = load i8*, i8** %5, align 8, !dbg !114
  %27 = bitcast i8* %26 to i32 (i32)*, !dbg !115
  store i32 (i32)* %27, i32 (i32)** %6, align 8, !dbg !113
  call void @llvm.dbg.declare(metadata i32* %7, metadata !116, metadata !DIExpression()), !dbg !117
  %28 = load i32 (i32)*, i32 (i32)** %6, align 8, !dbg !118
  %29 = call i32 %28(i32 noundef 42), !dbg !118
  store i32 %29, i32* %7, align 4, !dbg !117
  call void @llvm.dbg.declare(metadata %struct.SA* %8, metadata !119, metadata !DIExpression()), !dbg !124
  %30 = bitcast %struct.SA* %8 to i8*, !dbg !124
  call void @llvm.memcpy.p0i8.p0i8.i64(i8* align 8 %30, i8* align 8 bitcast (%struct.SA* @__const.main.a to i8*), i64 16, i1 false), !dbg !124
  call void @llvm.dbg.declare(metadata %struct.SB* %9, metadata !125, metadata !DIExpression()), !dbg !126
  %31 = bitcast %struct.SB* %9 to i8*, !dbg !126
  call void @llvm.memcpy.p0i8.p0i8.i64(i8* align 8 %31, i8* align 8 bitcast (%struct.SB* @__const.main.b to i8*), i64 16, i1 false), !dbg !126
  call void @llvm.dbg.declare(metadata %struct.SA** %10, metadata !127, metadata !DIExpression()), !dbg !129
  store %struct.SA* %8, %struct.SA** %10, align 8, !dbg !129
  call void @llvm.dbg.declare(metadata %struct.SB** %11, metadata !130, metadata !DIExpression()), !dbg !131
  %32 = load %struct.SA*, %struct.SA** %10, align 8, !dbg !132
  %33 = bitcast %struct.SA* %32 to %struct.SB*, !dbg !133
  store %struct.SB* %33, %struct.SB** %11, align 8, !dbg !131
  call void @llvm.dbg.declare(metadata double* %12, metadata !134, metadata !DIExpression()), !dbg !135
  %34 = load %struct.SB*, %struct.SB** %11, align 8, !dbg !136
  %35 = getelementptr inbounds %struct.SB, %struct.SB* %34, i32 0, i32 0, !dbg !137
  %36 = load double (double)*, double (double)** %35, align 8, !dbg !137
  %37 = call double %36(double noundef 1.230000e+00), !dbg !136
  store double %37, double* %12, align 8, !dbg !135
  call void @llvm.dbg.declare(metadata i8** %13, metadata !138, metadata !DIExpression()), !dbg !139
  %38 = bitcast %struct.SB* %9 to i8*, !dbg !140
  store i8* %38, i8** %13, align 8, !dbg !139
  call void @llvm.dbg.declare(metadata %struct.SB** %14, metadata !141, metadata !DIExpression()), !dbg !142
  %39 = load i8*, i8** %13, align 8, !dbg !143
  %40 = bitcast i8* %39 to %struct.SB*, !dbg !144
  store %struct.SB* %40, %struct.SB** %14, align 8, !dbg !142
  call void @llvm.dbg.declare(metadata double* %15, metadata !145, metadata !DIExpression()), !dbg !146
  %41 = load %struct.SB*, %struct.SB** %14, align 8, !dbg !147
  %42 = getelementptr inbounds %struct.SB, %struct.SB* %41, i32 0, i32 0, !dbg !148
  %43 = load double (double)*, double (double)** %42, align 8, !dbg !148
  %44 = call double %43(double noundef 2.340000e+00), !dbg !147
  store double %44, double* %15, align 8, !dbg !146
  call void @llvm.dbg.declare(metadata void ()** %16, metadata !149, metadata !DIExpression()), !dbg !150
  store void ()* bitcast (i32 (i32)* @foo_int to void ()*), void ()** %16, align 8, !dbg !150
  %45 = load void ()*, void ()** %16, align 8, !dbg !151
  call void %45(), !dbg !151
  call void @llvm.dbg.declare(metadata %union.UA* %17, metadata !152, metadata !DIExpression()), !dbg !156
  %46 = bitcast %union.UA* %17 to i8*, !dbg !156
  call void @llvm.memcpy.p0i8.p0i8.i64(i8* align 8 %46, i8* align 8 bitcast (%union.UA* @__const.main.ua to i8*), i64 8, i1 false), !dbg !156
  call void @llvm.dbg.declare(metadata %union.UB* %18, metadata !157, metadata !DIExpression()), !dbg !158
  %47 = bitcast %union.UA* %17 to %union.UB*, !dbg !159
  %48 = bitcast %union.UB* %18 to i8*, !dbg !159
  %49 = bitcast %union.UB* %47 to i8*, !dbg !159
  call void @llvm.memcpy.p0i8.p0i8.i64(i8* align 8 %48, i8* align 8 %49, i64 8, i1 false), !dbg !159
  call void @llvm.dbg.declare(metadata double* %19, metadata !160, metadata !DIExpression()), !dbg !161
  %50 = bitcast %union.UB* %18 to double (double)**, !dbg !162
  %51 = load double (double)*, double (double)** %50, align 8, !dbg !162
  %52 = call double %51(double noundef 5.500000e+00), !dbg !163
  store double %52, double* %19, align 8, !dbg !161
  %53 = load double, double* %4, align 8, !dbg !164
  %54 = load i32, i32* %7, align 4, !dbg !165
  %55 = load double, double* %12, align 8, !dbg !166
  %56 = load double, double* %15, align 8, !dbg !167
  %57 = load double, double* %19, align 8, !dbg !168
  %58 = call i32 (i8*, ...) @printf(i8* noundef getelementptr inbounds ([35 x i8], [35 x i8]* @.str.5, i64 0, i64 0), double noundef %53, i32 noundef %54, double noundef %55, double noundef %56, double noundef %57), !dbg !169
  ret i32 0, !dbg !170
}

; Function Attrs: argmemonly nofree nounwind willreturn
declare void @llvm.memcpy.p0i8.p0i8.i64(i8* noalias nocapture writeonly, i8* noalias nocapture readonly, i64, i1 immarg) #3

attributes #0 = { noinline nounwind optnone uwtable "frame-pointer"="all" "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { nofree nosync nounwind readnone speculatable willreturn }
attributes #2 = { "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #3 = { argmemonly nofree nounwind willreturn }

!llvm.dbg.cu = !{!2}
!llvm.module.flags = !{!57, !58, !59, !60, !61}
!llvm.ident = !{!62}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(name: "global_f_int", scope: !2, file: !3, line: 26, type: !45, isLocal: false, isDefinition: true)
!2 = distinct !DICompileUnit(language: DW_LANG_C99, file: !3, producer: "clang version 15.0.0 (https://github.com/llvm/llvm-project.git a2601c98873376bbbeff4b6eddf0f4d920535f8b)", isOptimized: false, runtimeVersion: 0, emissionKind: FullDebug, retainedTypes: !4, globals: !29, splitDebugInlining: false, nameTableKind: None)
!3 = !DIFile(filename: "All_kind_of_fptr_cast.c", directory: "/home/yantingchi/Desktop/icall_analysis/tools/typm/test", checksumkind: CSK_MD5, checksum: "c99c187d7410212c3d92b9a20ba75ba3")
!4 = !{!5, !10, !11, !16, !21, !25}
!5 = !DIDerivedType(tag: DW_TAG_typedef, name: "fn_dbl_t", file: !3, line: 66, baseType: !6)
!6 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !7, size: 64)
!7 = !DISubroutineType(types: !8)
!8 = !{!9, !9}
!9 = !DIBasicType(name: "double", size: 64, encoding: DW_ATE_float)
!10 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: null, size: 64)
!11 = !DIDerivedType(tag: DW_TAG_typedef, name: "fn_int_t", file: !3, line: 65, baseType: !12)
!12 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !13, size: 64)
!13 = !DISubroutineType(types: !14)
!14 = !{!15, !15}
!15 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!16 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !17, size: 64)
!17 = distinct !DICompositeType(tag: DW_TAG_structure_type, name: "SB", file: !3, line: 73, size: 128, elements: !18)
!18 = !{!19, !20}
!19 = !DIDerivedType(tag: DW_TAG_member, name: "f2", scope: !17, file: !3, line: 73, baseType: !5, size: 64)
!20 = !DIDerivedType(tag: DW_TAG_member, name: "y", scope: !17, file: !3, line: 73, baseType: !9, size: 64, offset: 64)
!21 = !DIDerivedType(tag: DW_TAG_typedef, name: "fn_void_t", file: !3, line: 67, baseType: !22)
!22 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !23, size: 64)
!23 = !DISubroutineType(types: !24)
!24 = !{null}
!25 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !26, size: 64)
!26 = distinct !DICompositeType(tag: DW_TAG_union_type, name: "UB", file: !3, line: 79, size: 64, elements: !27)
!27 = !{!28}
!28 = !DIDerivedType(tag: DW_TAG_member, name: "u2", scope: !26, file: !3, line: 79, baseType: !5, size: 64)
!29 = !{!0, !30, !33, !38, !40, !52}
!30 = !DIGlobalVariableExpression(var: !31, expr: !DIExpression())
!31 = distinct !DIGlobalVariable(name: "global_f_dbl", scope: !2, file: !3, line: 27, type: !32, isLocal: false, isDefinition: true)
!32 = !DIDerivedType(tag: DW_TAG_typedef, name: "fn_dbl_t1", file: !3, line: 23, baseType: !6)
!33 = !DIGlobalVariableExpression(var: !34, expr: !DIExpression())
!34 = distinct !DIGlobalVariable(name: "global_f_addr", scope: !2, file: !3, line: 30, type: !35, isLocal: false, isDefinition: true)
!35 = !DIDerivedType(tag: DW_TAG_typedef, name: "uintptr_t", file: !36, line: 90, baseType: !37)
!36 = !DIFile(filename: "/usr/include/stdint.h", directory: "", checksumkind: CSK_MD5, checksum: "a48e64edacc5b19f56c99745232c963c")
!37 = !DIBasicType(name: "unsigned long", size: 64, encoding: DW_ATE_unsigned)
!38 = !DIGlobalVariableExpression(var: !39, expr: !DIExpression())
!39 = distinct !DIGlobalVariable(name: "global_f_from_int", scope: !2, file: !3, line: 31, type: !32, isLocal: false, isDefinition: true)
!40 = !DIGlobalVariableExpression(var: !41, expr: !DIExpression())
!41 = distinct !DIGlobalVariable(name: "global_fp_struct", scope: !2, file: !3, line: 42, type: !42, isLocal: false, isDefinition: true)
!42 = distinct !DICompositeType(tag: DW_TAG_structure_type, name: "fp_container", file: !3, line: 34, size: 256, elements: !43)
!43 = !{!44, !49, !50, !51}
!44 = !DIDerivedType(tag: DW_TAG_member, name: "func_int", scope: !42, file: !3, line: 35, baseType: !45, size: 64)
!45 = !DIDerivedType(tag: DW_TAG_typedef, name: "fn_int_t1", file: !3, line: 22, baseType: !46)
!46 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !47, size: 64)
!47 = !DISubroutineType(types: !48)
!48 = !{null, !15}
!49 = !DIDerivedType(tag: DW_TAG_member, name: "func_dbl_cast", scope: !42, file: !3, line: 36, baseType: !32, size: 64, offset: 64)
!50 = !DIDerivedType(tag: DW_TAG_member, name: "func_as_int", scope: !42, file: !3, line: 37, baseType: !35, size: 64, offset: 128)
!51 = !DIDerivedType(tag: DW_TAG_member, name: "func_from_int", scope: !42, file: !3, line: 38, baseType: !32, size: 64, offset: 192)
!52 = !DIGlobalVariableExpression(var: !53, expr: !DIExpression())
!53 = distinct !DIGlobalVariable(name: "global_fp_array", scope: !2, file: !3, line: 50, type: !54, isLocal: false, isDefinition: true)
!54 = !DICompositeType(tag: DW_TAG_array_type, baseType: !42, size: 512, elements: !55)
!55 = !{!56}
!56 = !DISubrange(count: 2)
!57 = !{i32 7, !"Dwarf Version", i32 5}
!58 = !{i32 2, !"Debug Info Version", i32 3}
!59 = !{i32 1, !"wchar_size", i32 4}
!60 = !{i32 7, !"uwtable", i32 1}
!61 = !{i32 7, !"frame-pointer", i32 2}
!62 = !{!"clang version 15.0.0 (https://github.com/llvm/llvm-project.git a2601c98873376bbbeff4b6eddf0f4d920535f8b)"}
!63 = distinct !DISubprogram(name: "foo_int0", scope: !3, file: !3, line: 10, type: !47, scopeLine: 10, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !2, retainedNodes: !64)
!64 = !{}
!65 = !DILocalVariable(name: "a", arg: 1, scope: !63, file: !3, line: 10, type: !15)
!66 = !DILocation(line: 10, column: 19, scope: !63)
!67 = !DILocation(line: 12, column: 40, scope: !63)
!68 = !DILocation(line: 12, column: 5, scope: !63)
!69 = !DILocation(line: 13, column: 5, scope: !63)
!70 = distinct !DISubprogram(name: "bar_dbl", scope: !3, file: !3, line: 16, type: !7, scopeLine: 16, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !2, retainedNodes: !64)
!71 = !DILocalVariable(name: "b", arg: 1, scope: !70, file: !3, line: 16, type: !9)
!72 = !DILocation(line: 16, column: 23, scope: !70)
!73 = !DILocation(line: 18, column: 40, scope: !70)
!74 = !DILocation(line: 18, column: 5, scope: !70)
!75 = !DILocation(line: 19, column: 12, scope: !70)
!76 = !DILocation(line: 19, column: 5, scope: !70)
!77 = distinct !DISubprogram(name: "foo_int", scope: !3, file: !3, line: 58, type: !13, scopeLine: 58, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !2, retainedNodes: !64)
!78 = !DILocalVariable(name: "x", arg: 1, scope: !77, file: !3, line: 58, type: !15)
!79 = !DILocation(line: 58, column: 20, scope: !77)
!80 = !DILocation(line: 58, column: 55, scope: !77)
!81 = !DILocation(line: 58, column: 31, scope: !77)
!82 = !DILocation(line: 58, column: 71, scope: !77)
!83 = !DILocation(line: 58, column: 73, scope: !77)
!84 = !DILocation(line: 58, column: 64, scope: !77)
!85 = distinct !DISubprogram(name: "foo_double", scope: !3, file: !3, line: 59, type: !7, scopeLine: 59, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !2, retainedNodes: !64)
!86 = !DILocalVariable(name: "y", arg: 1, scope: !85, file: !3, line: 59, type: !9)
!87 = !DILocation(line: 59, column: 26, scope: !85)
!88 = !DILocation(line: 59, column: 58, scope: !85)
!89 = !DILocation(line: 59, column: 31, scope: !85)
!90 = !DILocation(line: 59, column: 71, scope: !85)
!91 = !DILocation(line: 59, column: 73, scope: !85)
!92 = !DILocation(line: 59, column: 64, scope: !85)
!93 = distinct !DISubprogram(name: "foo_void", scope: !3, file: !3, line: 60, type: !23, scopeLine: 60, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !2, retainedNodes: !64)
!94 = !DILocation(line: 60, column: 31, scope: !93)
!95 = !DILocation(line: 60, column: 53, scope: !93)
!96 = distinct !DISubprogram(name: "main", scope: !3, file: !3, line: 81, type: !97, scopeLine: 81, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !2, retainedNodes: !64)
!97 = !DISubroutineType(types: !98)
!98 = !{!15}
!99 = !DILocalVariable(name: "p_int", scope: !96, file: !3, line: 85, type: !11)
!100 = !DILocation(line: 85, column: 14, scope: !96)
!101 = !DILocalVariable(name: "p_dbl", scope: !96, file: !3, line: 86, type: !5)
!102 = !DILocation(line: 86, column: 14, scope: !96)
!103 = !DILocation(line: 86, column: 32, scope: !96)
!104 = !DILocation(line: 86, column: 22, scope: !96)
!105 = !DILocalVariable(name: "d1", scope: !96, file: !3, line: 87, type: !9)
!106 = !DILocation(line: 87, column: 12, scope: !96)
!107 = !DILocation(line: 87, column: 17, scope: !96)
!108 = !DILocalVariable(name: "pv", scope: !96, file: !3, line: 92, type: !10)
!109 = !DILocation(line: 92, column: 14, scope: !96)
!110 = !DILocation(line: 92, column: 31, scope: !96)
!111 = !DILocation(line: 92, column: 24, scope: !96)
!112 = !DILocalVariable(name: "p_int2", scope: !96, file: !3, line: 93, type: !11)
!113 = !DILocation(line: 93, column: 14, scope: !96)
!114 = !DILocation(line: 93, column: 34, scope: !96)
!115 = !DILocation(line: 93, column: 24, scope: !96)
!116 = !DILocalVariable(name: "r2", scope: !96, file: !3, line: 94, type: !15)
!117 = !DILocation(line: 94, column: 14, scope: !96)
!118 = !DILocation(line: 94, column: 24, scope: !96)
!119 = !DILocalVariable(name: "a", scope: !96, file: !3, line: 99, type: !120)
!120 = distinct !DICompositeType(tag: DW_TAG_structure_type, name: "SA", file: !3, line: 72, size: 128, elements: !121)
!121 = !{!122, !123}
!122 = !DIDerivedType(tag: DW_TAG_member, name: "f1", scope: !120, file: !3, line: 72, baseType: !11, size: 64)
!123 = !DIDerivedType(tag: DW_TAG_member, name: "x", scope: !120, file: !3, line: 72, baseType: !15, size: 32, offset: 64)
!124 = !DILocation(line: 99, column: 15, scope: !96)
!125 = !DILocalVariable(name: "b", scope: !96, file: !3, line: 100, type: !17)
!126 = !DILocation(line: 100, column: 15, scope: !96)
!127 = !DILocalVariable(name: "pa", scope: !96, file: !3, line: 101, type: !128)
!128 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !120, size: 64)
!129 = !DILocation(line: 101, column: 16, scope: !96)
!130 = !DILocalVariable(name: "pb", scope: !96, file: !3, line: 102, type: !16)
!131 = !DILocation(line: 102, column: 16, scope: !96)
!132 = !DILocation(line: 102, column: 33, scope: !96)
!133 = !DILocation(line: 102, column: 21, scope: !96)
!134 = !DILocalVariable(name: "d3", scope: !96, file: !3, line: 103, type: !9)
!135 = !DILocation(line: 103, column: 12, scope: !96)
!136 = !DILocation(line: 103, column: 17, scope: !96)
!137 = !DILocation(line: 103, column: 21, scope: !96)
!138 = !DILocalVariable(name: "pv2", scope: !96, file: !3, line: 108, type: !10)
!139 = !DILocation(line: 108, column: 15, scope: !96)
!140 = !DILocation(line: 108, column: 21, scope: !96)
!141 = !DILocalVariable(name: "pb2", scope: !96, file: !3, line: 109, type: !16)
!142 = !DILocation(line: 109, column: 16, scope: !96)
!143 = !DILocation(line: 109, column: 34, scope: !96)
!144 = !DILocation(line: 109, column: 22, scope: !96)
!145 = !DILocalVariable(name: "d4", scope: !96, file: !3, line: 110, type: !9)
!146 = !DILocation(line: 110, column: 12, scope: !96)
!147 = !DILocation(line: 110, column: 22, scope: !96)
!148 = !DILocation(line: 110, column: 27, scope: !96)
!149 = !DILocalVariable(name: "p_void", scope: !96, file: !3, line: 115, type: !21)
!150 = !DILocation(line: 115, column: 15, scope: !96)
!151 = !DILocation(line: 116, column: 5, scope: !96)
!152 = !DILocalVariable(name: "ua", scope: !96, file: !3, line: 121, type: !153)
!153 = distinct !DICompositeType(tag: DW_TAG_union_type, name: "UA", file: !3, line: 78, size: 64, elements: !154)
!154 = !{!155}
!155 = !DIDerivedType(tag: DW_TAG_member, name: "u1", scope: !153, file: !3, line: 78, baseType: !11, size: 64)
!156 = !DILocation(line: 121, column: 14, scope: !96)
!157 = !DILocalVariable(name: "ub", scope: !96, file: !3, line: 123, type: !26)
!158 = !DILocation(line: 123, column: 14, scope: !96)
!159 = !DILocation(line: 123, column: 19, scope: !96)
!160 = !DILocalVariable(name: "d5", scope: !96, file: !3, line: 124, type: !9)
!161 = !DILocation(line: 124, column: 12, scope: !96)
!162 = !DILocation(line: 124, column: 20, scope: !96)
!163 = !DILocation(line: 124, column: 17, scope: !96)
!164 = !DILocation(line: 127, column: 51, scope: !96)
!165 = !DILocation(line: 127, column: 55, scope: !96)
!166 = !DILocation(line: 127, column: 59, scope: !96)
!167 = !DILocation(line: 127, column: 63, scope: !96)
!168 = !DILocation(line: 127, column: 67, scope: !96)
!169 = !DILocation(line: 127, column: 5, scope: !96)
!170 = !DILocation(line: 128, column: 5, scope: !96)
