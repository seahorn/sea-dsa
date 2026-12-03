; RUN: %seadsa %s --sea-dsa-dot --sea-dsa-type-aware=true --sea-dsa-dot-print-as --sea-dsa-dot-outdir=%T/null_derived_ptr.ll
; RUN: %cmp-graphs %tests/null_derived_ptr.ll.dot %T/null_derived_ptr.ll/main.mem.dot | OutputCheck %s -d --comment=";"
; CHECK: ^OK$

; A pointer loaded through a gep of null has no cell, and neither has a
; pointer that is derived from it (issue #128).

target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

%struct.S = type { i32, i32 }

define i32 @main(i32 %argc, i8** %argv) {
entry:
  %x = alloca i32, align 4
  store i32 0, i32* %x, align 4

  ; load through a gep of null, then cast and dereference the result
  %i = sext i32 %argc to i64
  %a = getelementptr inbounds i8*, i8** null, i64 %i
  %b = bitcast i8** %a to float**
  %c = load float*, float** %b, align 8
  %d = bitcast float* %c to i32*
  store i32 1, i32* %d, align 4

  ; two geps on top of a gep of null, then a select of the two
  %e = getelementptr inbounds %struct.S, %struct.S* null, i32 0, i32 1
  %e1 = getelementptr inbounds i32, i32* %e, i64 1
  %e2 = getelementptr inbounds i32, i32* %e, i64 2
  %t = icmp sgt i32 %argc, 1
  %s = select i1 %t, i32* %e1, i32* %e2
  %v = load i32, i32* %s, align 4

  %r = load i32, i32* %x, align 4
  ret i32 %r
}
