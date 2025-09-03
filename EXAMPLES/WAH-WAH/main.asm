	device	zxspectrum48

	org     8000h
start:
	di
	
	ld      bc, 0		; init voice 4 phase
	ld      de, 0		; init voice 5 phase
	exx
	ld      de, 0		; init voice 1 phase
	ld      ix, 0		; init voice 2 phase
	ld      iy, 0		; init voice 3 phase
	
	ld      bc, zeros	; init drum pointer and loop counter
	
	ld	hl, 631h	; G3
	ld	(freq1), hl
	ld	hl, 844h	; C4
	ld	(freq2), hl
	ld	hl, 0A6Ah	; E4
	ld	(freq3), hl
	
	ld	hl, zeros
	ld	(wave1), hl
	ld	(wave2), hl
	ld	(wave3), hl
	ld	(wave4), hl
	ld	(wave5), hl
	
	ld      hl, nextframe
	ld      (frmexit), hl
	
	ld	hl, frame0
	ld	(frmptr), hl
	
	sub     a
	ex      af, af'
	sub     a
	jp      nextframe

frame0	dw      wavebp0, frame1
frame1	dw      wavebp1, frame2
frame2	dw      wavebp2, frame3
frame3	dw      wavebp3, frame4
frame4	dw      wavebp4, frame5
frame5	dw      wavebp5, frame6
frame6	dw      wavebp6, frame7
frame7	dw      wavebp7, frame8
frame8	dw      wavebp8, frame9
frame9	dw      wavebp7, frame10
frame10	dw      wavebp6, frame11
frame11	dw      wavebp5, frame12
frame12	dw      wavebp4, frame13
frame13	dw      wavebp3, frame14
frame14	dw      wavebp2, frame15
frame15	dw      wavebp1, frame0

; Since interframe logic is too long, forming fake pulse, corresponding to the zero-level (86 tacts)
nextframe:
	ex      af, af'		;= 4, save previous sample value
frmptr	equ $ + 1
	ld      sp, frame0	;= 10, frame descriptor
	nop			;= 4, =balance
	sub     a		;= 4
	ret nz			;= 5, =balance
	out     (0FEh), a	;= 11, start fake pulse
	pop     af		;= 10, read waveform pointer
	ld      (wave1 + 1), a	;= 13, set voice 1 waveform
	ld      (wave2 + 1), a	;= 13, set voice 2 waveform
	ld      (wave3 + 1), a	;= 13, set voice 3 waveform
	add     hl, hl		;= 11, =balance
	nop			;= 4, =balance
	nop			;= 4, =balance
	ld      a, 0FFh		;= 7
	out     (0FEh), a	;= 11, end fake pulse
	pop     hl		;= 10, read address of next frame descriptor
	ld      (frmptr), hl	;= 16, store address of next frame descriptor
	add     hl, hl		;= 11, =balance
	add     hl, hl		;= 11, =balance
	add     hl, hl		;= 11, =balance
	add     hl, hl		;= 11, =balance
	nop			;= 4, =balance
	nop			;= 4, =balance
	ex      af, af'		;= 4, restore previous sample value
	
	include core51.asm
	
	align   256
wavebp0	incbin  'waves/wavebp0.dat'
wavebp1	incbin  'waves/wavebp1.dat'
wavebp2	incbin  'waves/wavebp2.dat'
wavebp3	incbin  'waves/wavebp3.dat'
wavebp4	incbin  'waves/wavebp4.dat'
wavebp5	incbin  'waves/wavebp5.dat'
wavebp6	incbin  'waves/wavebp6.dat'
wavebp7	incbin  'waves/wavebp7.dat'
wavebp8	incbin  'waves/wavebp8.dat'
zeros	incbin  'waves/zeros.dat'
	
end:
	emptytap 'wahwah.tap'
	savetap  'wahwah.tap', CODE, 'wahwah', start, end-start
