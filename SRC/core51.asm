; main bc:	drum (oneshot) sample pointer, also c - frame loop counter (till c=0 via overflow)
; main de:	voice1 phase (fixedpoint 8.8)
; ix:		voice2 phase (fixedpoint 8.8)
; iy:		voice3 phase (fixedpoint 8.8)
; shadow bc:	voice4 phase (fixedpoint 8.8)
; shadow de:	voice5 phase (fixedpoint 8.8)

iloop:
	ld      l, a		;= 4
tbl_ptr	equ $ + 1
	ld      h, plstbl0/ 256	;= 7
	ld      a, (hl)		;= 7
	inc     h		;= 4
	ld      h, (hl)		;= 7
	ld      l, a		;= 4
	sub     a		;= 4
	out     (0FEh), a	;= 11, start of pulse 1
	jp	(hl)		;= 4, jump to specific plsvariant

vars:
freq1	dw	100h 		; voice 1 phase delta
freq2	dw	100h		; voice 2 phase delta
freq3	dw	100h		; voice 3 phase delta
freq4	dw	100h		; voice 4 phase delta
freq5	dw	100h		; voice 5 phase delta
wave2	dw	zeros		; voice 2 wave pointer (aligned 256)
wave3	dw	zeros		; voice 3 wave pointer (aligned 256)
wave4	dw	zeros		; voice 4 wave pointer (aligned 256)
wave5	dw	zeros		; voice 5 wave pointer (aligned 256)
wave1	dw	zeros		; voice 1 wave pointer (aligned 256)
frmexit	dw      iloop		; address to exit, when frame finished

	include 'codegen/pulses.asm'

;-----------------------------------------------
;	align   256
;zeros	incbin  'waves/zeros.dat'
;-----------------------------------------------

