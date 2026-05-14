.section .text
.globl _start

_start:
    li sp, 0x000003FC
    call main

1:
    j 1b
