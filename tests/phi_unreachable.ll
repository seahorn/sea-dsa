; RUN: %seadsa %s --sea-dsa-dot --sea-dsa-type-aware=true --sea-dsa-dot-print-as --sea-dsa-dot-outdir=%T/phi_unreachable.ll
; RUN: %cmp-graphs %tests/phi_unreachable.ll.dot %T/phi_unreachable.ll/main.mem.dot | OutputCheck %s -d --comment=";"
; CHECK: ^OK$

; An incoming value of a phi that is defined in an unreachable block has no
; cell: the block is not visited.

target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

define i32 @main(i32 %argc, i8** %argv) {
entry:
  %a = alloca [4 x i32], align 4
  %a0 = getelementptr inbounds [4 x i32], [4 x i32]* %a, i64 0, i64 0
  br label %join

dead:
  %d = getelementptr inbounds [4 x i32], [4 x i32]* %a, i64 0, i64 1
  br label %join

join:
  %p = phi i32* [ %a0, %entry ], [ %d, %dead ]
  store i32 1, i32* %p, align 4
  ret i32 0
}
