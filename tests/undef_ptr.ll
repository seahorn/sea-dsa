; RUN: %seadsa %s --sea-dsa-dot --sea-dsa-type-aware=true --sea-dsa-dot-print-as --sea-dsa-dot-outdir=%T/undef_ptr.ll
; RUN: %cmp-graphs %tests/undef_ptr.ll.dot %T/undef_ptr.ll/main.mem.dot | OutputCheck %s -d --comment=";"
; CHECK: ^OK$

; A pointer derived from undef has no cell. Instructions that use it are
; skipped; %x, %slot and %buf are not affected (issue #73).

target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

%struct.S = type { i32, i32* }
%struct.P = type { i32*, i32 }

declare void @llvm.memcpy.p0i8.p0i8.i64(i8* nocapture writeonly, i8* nocapture readonly, i64, i1)

define i32 @main(i32 %argc, i8** %argv) {
entry:
  %x = alloca i32, align 4
  %slot = alloca i32*, align 8
  %buf = alloca [8 x i8], align 1
  store i32 0, i32* %x, align 4

  ; gep, then two loads
  %f = getelementptr inbounds %struct.S, %struct.S* undef, i32 0, i32 1
  %p = load i32*, i32** %f, align 8
  %v = load i32, i32* %p, align 4

  ; bitcast, then a store
  %c = bitcast %struct.S* undef to i32*
  store i32 1, i32* %c, align 4

  ; gep, bitcast, then a store
  %g = getelementptr inbounds %struct.S, %struct.S* undef, i32 0, i32 0
  %gc = bitcast i32* %g to i8*
  store i8 1, i8* %gc, align 1

  ; the pointer is stored, loaded back and dereferenced
  store i32* %g, i32** %slot, align 8
  %q = load i32*, i32** %slot, align 8
  store i32 2, i32* %q, align 4

  ; select: no operand has a cell, one operand has a cell
  %t = icmp sgt i32 %argc, 1
  %s0 = select i1 %t, i32* %g, i32* %p
  store i32 3, i32* %s0, align 4
  %s1 = select i1 %t, i32* %x, i32* %g
  store i32 4, i32* %s1, align 4

  ; memcpy, atomicrmw, insertvalue
  %b = getelementptr inbounds [8 x i8], [8 x i8]* %buf, i64 0, i64 0
  call void @llvm.memcpy.p0i8.p0i8.i64(i8* %gc, i8* %b, i64 8, i1 false)
  %old = atomicrmw add i32* %g, i32 1 seq_cst
  %agg = insertvalue %struct.P undef, i32* %g, 0

  ; inttoptr of a loaded integer plus a constant
  %fi = bitcast i32** %f to i64*
  %i = load i64, i64* %fi, align 8
  %j = add i64 %i, 8
  %ip = inttoptr i64 %j to i32*
  store i32 5, i32* %ip, align 4

  %r = load i32, i32* %x, align 4
  ret i32 %r
}
