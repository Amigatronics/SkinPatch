; ventana de prueba con botones de titulo como los de MUI: buttongclass en
; el borde superior, sin resaltado (GADGHNONE), imagen BOOPSI que no es de
; sysiclass (itexticlass con una "M" y frameiclass vacia)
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
	; imagen 1: itexticlass
	move.l #0,%a0
	lea CIt,%a1
	lea ImT1,%a2
	LVO -636                      ; NewObjectA
	move.l %d0,Im1
	beq 9f
	move.l %d0,GaI1
	move.l #0,%a0
	lea CFr,%a1
	lea ImT2,%a2
	LVO -636
	move.l %d0,Im2
	beq 9f
	move.l %d0,GaI2
	move.l #0,%a0
	lea CBt,%a1
	lea GaT1,%a2
	LVO -636
	move.l %d0,G1
	beq 9f
	move.l %d0,GaP2
	move.l %d0,%a0
	or.w #3,(12,%a0)              ; GADGHNONE, como MUI
	move.l #0,%a0
	lea CBt,%a1
	lea GaT2,%a2
	LVO -636
	move.l %d0,G2
	beq 9f
	move.l %d0,%a0
	or.w #3,(12,%a0)
	move.l G1,WGad
	move.l #0,%a0
	lea WinT,%a1
	LVO -606                      ; OpenWindowTagList
	move.l %d0,%d7
	beq 9f
	move.l 4,%a6
	move.l %d7,%a0
	move.l (86,%a0),%a0
	LVO -384                      ; WaitPort
	move.l IBase,%a6
	move.l %d7,%a0
	LVO -72                       ; CloseWindow
9:	move.l IBase,%a6
	move.l G2,%a0
	LVO -642                      ; DisposeObject (admite 0)
	move.l G1,%a0
	LVO -642
	move.l Im2,%a0
	LVO -642
	move.l Im1,%a0
	LVO -642
	movem.l (%sp)+,%d2-%d7/%a2-%a6
	move.l #0,%d0
	rts
	.data
	.p2align 2
IBase:	.long 0
Im1:	.long 0
Im2:	.long 0
G1:	.long 0
G2:	.long 0
ImT1:	.long 0x80020003, 23, 0x80020004, 18, 0x80020005, 1, 0x80020007, ITx, 0, 0
ImT2:	.long 0x80020003, 23, 0x80020004, 18, 0, 0
GaT1:	.long 0x80030002, -130, 0x80030003, 1, 0x80030005, 23, 0x80030007, 18
	.long 0x8003001A, 1, 0x80030016, 1, 0x8003000A
GaI1:	.long 0, 0, 0
GaT2:	.long 0x80030002, -160, 0x80030003, 1, 0x80030005, 23, 0x80030007, 18
	.long 0x8003001A, 1, 0x80030016, 1, 0x8003001F
GaP2:	.long 0, 0x8003000A
GaI2:	.long 0, 0, 0
WinT:	.long 0x80000064, 900, 0x80000065, 350, 0x80000066, 500, 0x80000067, 150
	.long 0x8000006A, 0x200, 0x8000006B, 0x100F, 0x8000006C
WGad:	.long 0, 0x8000006E, Tit, 0, 0
ITx:	.byte 1, 0, 1, 0
	.short 7, 4
	.long 0, TxS, 0
TxS:	.asciz "M"
IName:	.asciz "intuition.library"
CIt:	.asciz "itexticlass"
CFr:	.asciz "frameiclass"
CBt:	.asciz "buttongclass"
Tit:	.asciz "Prueba MUI"
