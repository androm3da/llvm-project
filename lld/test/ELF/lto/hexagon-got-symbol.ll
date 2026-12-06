; REQUIRES: hexagon
; RUN: llvm-as %s -o %t.o
; RUN: ld.lld -shared %t.o -o %t.so
; RUN: llvm-readelf -S -s %t.so | FileCheck %s
; RUN: llvm-objdump -d --no-show-raw-insn %t.so | FileCheck %s --check-prefix=DIS

;; Hexagon PIC code names _GLOBAL_OFFSET_TABLE_ explicitly. The reference only
;; appears while LTO generates code, after the linker has already decided which
;; reserved symbols to define, so the symbol used to stay undefined.

; CHECK:     .got
; CHECK:     {{[0-9a-f]+}} 0 NOTYPE LOCAL HIDDEN {{[0-9]+}} _GLOBAL_OFFSET_TABLE_

; DIS-LABEL: <bump>:
; DIS:       r0 = add(pc,##

target datalayout = "e-m:e-p:32:32:32-a:0-n16:32-i64:64:64-i32:32:32-i16:16:16-i1:8:8-f32:32:32-f64:64:64-v32:32:32-v64:64:64-v512:512:512-v1024:1024:1024-v2048:2048:2048"
target triple = "hexagon-unknown-linux-musl"

@counter = global i32 0, align 4

define i32 @bump() {
entry:
  %0 = load i32, ptr @counter, align 4
  %inc = add nsw i32 %0, 1
  store i32 %inc, ptr @counter, align 4
  ret i32 %inc
}

!llvm.module.flags = !{!0}
!0 = !{i32 8, !"PIC Level", i32 2}
