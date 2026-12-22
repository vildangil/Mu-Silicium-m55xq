_Head:
  adr   x1, _Payload    /* Set _Entry address */
  b     _Start          /* Jump to the real code */

#if REQUIRES_KERNEL_HEADER == 1
_StackBase:
#if TEXT_OFFSET_ZERO == 1
  .quad 0               /* Text Offset */
#else
  .quad FD_BASE         /* Text Offset */
#endif

_StackSize:
  .quad FD_SIZE         /* Image Size */
  .quad 0               /* Flags */
  .quad 0               /* Reserved */
  .quad 0               /* Reserved */
  .quad 0               /* Reserved */
  .ascii "ARM\x64"      /* ARM64 Magic */
  .long 0               /* Reserved */
#endif

_Start:
  mov   x4, x1
  ldr   x5, =FD_BASE
  cmp   x4, x5
  beq   _Entry
  ldr   x6,  =FD_SIZE

_CopyLoop:
  ldp   x2, x3, [x4], #16
  stp   x2, x3, [x5], #16
  subs  x6, x6, #16
  b.ne  _CopyLoop
  ldr   x5, =FD_BASE
  ldr   x6, =FD_SIZE
_CleanLoop:
  dc    civac, x5
  add   x5, x5, #64
  subs  x6, x6, #64
  b.gt  _CleanLoop
  ldr   x5, =FD_BASE

_Entry:
  /* Disable MMU (bit 0) and D-cache (bit 2) if ABL left them on */
  mrs   x0, sctlr_el1
  bic   x0, x0, #1
  bic   x0, x0, #4
  msr   sctlr_el1, x0
  dsb   sy
  ic    iallu
  dsb   sy
  isb

  br    x5

_Dead:
  b     _Dead

.ltorg
.text
.align 4

_Payload:
