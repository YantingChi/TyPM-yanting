; ModuleID = 'globalVar.c'
source_filename = "globalVar.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

@a = dso_local global i32 0, align 4, !dbg !0
@.str = private unnamed_addr constant [13 x i8] c"foo: a = %d\0A\00", align 1
@.str.1 = private unnamed_addr constant [14 x i8] c"foo2: a = %d\0A\00", align 1

; Function Attrs: noinline nounwind optnone uwtable
define dso_local void @foo() #0 !dbg !12 {
  %1 = load i32, i32* @a, align 4, !dbg !16
  %2 = add nsw i32 %1, 1, !dbg !16
  store i32 %2, i32* @a, align 4, !dbg !16
  %3 = load i32, i32* @a, align 4, !dbg !17
  %4 = call i32 (i8*, ...) @printf(i8* noundef getelementptr inbounds ([13 x i8], [13 x i8]* @.str, i64 0, i64 0), i32 noundef %3), !dbg !18
  ret void, !dbg !19
}

declare dso_local i32 @printf(i8* noundef, ...) #1

; Function Attrs: noinline nounwind optnone uwtable
define dso_local void @foo2() #0 !dbg !20 {
  %1 = load i32, i32* @a, align 4, !dbg !21
  %2 = add nsw i32 %1, 2, !dbg !21
  store i32 %2, i32* @a, align 4, !dbg !21
  %3 = load i32, i32* @a, align 4, !dbg !22
  %4 = call i32 (i8*, ...) @printf(i8* noundef getelementptr inbounds ([14 x i8], [14 x i8]* @.str.1, i64 0, i64 0), i32 noundef %3), !dbg !23
  ret void, !dbg !24
}

; Function Attrs: noinline nounwind optnone uwtable
define dso_local i32 @main() #0 !dbg !25 {
  call void @foo(), !dbg !28
  call void @foo2(), !dbg !29
  ret i32 0, !dbg !30
}

attributes #0 = { noinline nounwind optnone uwtable "frame-pointer"="all" "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }

!llvm.dbg.cu = !{!2}
!llvm.module.flags = !{!6, !7, !8, !9, !10}
!llvm.ident = !{!11}

!0 = !DIGlobalVariableExpression(var: !1, expr: !DIExpression())
!1 = distinct !DIGlobalVariable(name: "a", scope: !2, file: !3, line: 2, type: !5, isLocal: false, isDefinition: true)
!2 = distinct !DICompileUnit(language: DW_LANG_C99, file: !3, producer: "clang version 15.0.0 (https://github.com/llvm/llvm-project.git a2601c98873376bbbeff4b6eddf0f4d920535f8b)", isOptimized: false, runtimeVersion: 0, emissionKind: FullDebug, globals: !4, splitDebugInlining: false, nameTableKind: None)
!3 = !DIFile(filename: "globalVar.c", directory: "/home/yantingchi/Desktop/icall_analysis/tools/typm/test", checksumkind: CSK_MD5, checksum: "4fbac9471820cbbd9a9f184229c3de8c")
!4 = !{!0}
!5 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!6 = !{i32 7, !"Dwarf Version", i32 5}
!7 = !{i32 2, !"Debug Info Version", i32 3}
!8 = !{i32 1, !"wchar_size", i32 4}
!9 = !{i32 7, !"uwtable", i32 1}
!10 = !{i32 7, !"frame-pointer", i32 2}
!11 = !{!"clang version 15.0.0 (https://github.com/llvm/llvm-project.git a2601c98873376bbbeff4b6eddf0f4d920535f8b)"}
!12 = distinct !DISubprogram(name: "foo", scope: !3, file: !3, line: 4, type: !13, scopeLine: 4, spFlags: DISPFlagDefinition, unit: !2, retainedNodes: !15)
!13 = !DISubroutineType(types: !14)
!14 = !{null}
!15 = !{}
!16 = !DILocation(line: 5, column: 7, scope: !12)
!17 = !DILocation(line: 6, column: 29, scope: !12)
!18 = !DILocation(line: 6, column: 5, scope: !12)
!19 = !DILocation(line: 7, column: 1, scope: !12)
!20 = distinct !DISubprogram(name: "foo2", scope: !3, file: !3, line: 9, type: !13, scopeLine: 9, spFlags: DISPFlagDefinition, unit: !2, retainedNodes: !15)
!21 = !DILocation(line: 10, column: 7, scope: !20)
!22 = !DILocation(line: 11, column: 30, scope: !20)
!23 = !DILocation(line: 11, column: 5, scope: !20)
!24 = !DILocation(line: 12, column: 1, scope: !20)
!25 = distinct !DISubprogram(name: "main", scope: !3, file: !3, line: 14, type: !26, scopeLine: 14, spFlags: DISPFlagDefinition, unit: !2, retainedNodes: !15)
!26 = !DISubroutineType(types: !27)
!27 = !{!5}
!28 = !DILocation(line: 15, column: 5, scope: !25)
!29 = !DILocation(line: 16, column: 5, scope: !25)
!30 = !DILocation(line: 17, column: 1, scope: !25)
