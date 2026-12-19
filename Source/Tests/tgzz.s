; ventana GIMMEZEROZERO con un boton ancho dentro, anadido tras abrirla
; imagen de sysiclass de un tipo que SkinPatch no sigue
	.macro LVO off
	.short 0x4EAE,\off
	.endm
	.text
	.globl _start
_start:
	.short 0x48E7,0x3F3E
	move.l 4,%a6
	lea IName,%a1
	move.l #39,%d0
	LVO -552
	move.l %d0,IBase
	move.l %d0,%a6
	move.l #0,%a0
	lea WBn,%a0
	LVO -510
	move.l %d0,Scr
	move.l %d0,%a0
	LVO -690
	move.l %d0,Dri
	move.l #0,%a0
	lea Cls,%a1
	lea ImT,%a2
	LVO -636
	move.l %d0,Img
	move.l #0,%a0
	lea WinT,%a1
	LVO -606
	move.l %d0,%d7
	beq 9f
	move.l 4,%a6
	lea GName,%a1
	move.l #39,%d0
	LVO -552
	move.l %d0,%a6
	move.l #100,%d6
1:	LVO -270
	sub.l #1,%d6
	bne 1b
	move.l IBase,%a6
	move.l %d7,%a0
	lea Gad,%a1
	move.l #-1,%d0
	move.l #1,%d1
	move.l #0,%a2
	LVO -438
	move.l 4,%a6
	move.l %d7,%a0
	move.l (86,%a0),%a0
	LVO -384
	move.l IBase,%a6
	move.l %d7,%a0
	LVO -72
9:	move.l IBase,%a6
	move.l Img,%a0
	LVO -642
	move.l #0,%a0
	move.l Scr,%a1
	LVO -516
	movem.l (%sp)+,%d2-%d7/%a2-%a6
	move.l #0,%d0
	rts
	.data
	.p2align 2
IBase:	.long 0
Scr:	.long 0
ImT:	.long 0x8002000D, 0x10, 0x80020018
Dri:	.long 0
	.long 0x80020003, 23, 0x80020004, 18, 0, 0
WinT:	.long 0x80000064, 200, 0x80000065, 300, 0x80000066, 500, 0x80000067, 150
	.long 0x8000006A, 0x200, 0x8000006B, 0x140E, 0x8000006E, Tit, 0x80000072, 300, 0x80000073, 100, 0x80000074, 900, 0x80000075, 500, 0, 0
Img:	.long 0
Gad:	.long 0
	.short 185, 11, 300, 14
	.short 0x0000, 0x0001, 0x0001
	.long 0, 0, 0, 0, 0
	.short 0
	.long 0
GName:	.asciz "graphics.library"
IName:	.asciz "intuition.library"
WBn:	.asciz "Workbench"
Cls:	.asciz "sysiclass"
Tit:	.asciz "Preferencias de Trasfondo"
