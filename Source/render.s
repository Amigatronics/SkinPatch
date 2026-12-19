; render.s - motor de dibujo por codigo (SkinPatch 1.6)
; (C) Amigatronics
;
; Si la skin trae "skin.recipe" (colores en texto), nada sale de imagenes: la
; barra de titulo, los botones, los marcos, las flechas y los tiradores se
; dibujan aqui, una vez por cada tamano que aparezca, y quedan guardados en
; tres tablas (GenTab por altura de barra, FrTab por grosor, ArTab por ancho y
; alto de flecha). Pintar una ventana es solo copiar. Sin receta todo sigue
; como en la 1.5 (imagenes IFF).
;
; Solo genera el proceso principal, con ObjSem en exclusiva. Quien dibuja
; busca con GenPick / FrPick / ArPick; si falta un tamano lo apunta (WantXx) y
; usa el del banco, escalado, hasta que el repintado diferido lo genera.

	.set GN_SLOTS, 8
	.set GN_IMGS, 6               ; barra, cerrar, prof., zoom, iconificar, menu
	.set GN_SIZE, 4+GN_IMGS*BE_SIZE
	.set FR_SLOTS, 12
	.set FR_IMGS, 4               ; marco horizontal y vertical, tirador v. y h.
	.set FR_SIZE, 4+FR_IMGS*BE_SIZE
	.set AR_SLOTS, 8
	.set AR_IMGS, 5               ; tamano, izquierda, derecha, arriba, abajo
	.set AR_SIZE, 4+AR_IMGS*BE_SIZE
	.set GN_BARW, 128             ; largo de un fotograma de barra o marco
	.set GN_KNL, 64               ; largo de un fotograma de tirador
	.set GN_BTNW, 48              ; ancho de un boton (se recorta centrado)
	.set GN_CHUNKY, GN_BARW*3*64
	.set GN_KEYS, 28
	.set GN_COLS, 130
	.set GN_MINH, 8
	.set GN_MAXH, 60
	.set FR_MIN, 6
	.set FR_MAX, 40
	.set GP_EDGE, 64
	.set GP_LIGHT, 66
	.set GP_SHADE, 68
	.set GP_SYM, 70
	.set GP_SYM2, 72
	.set GP_OUT, 74
	.set GP_PRESS, 76
	.set GP_KEDGE, 80
	.set GP_KNOB, 82              ; 16 tonos normal, 16 pulsado, 16 inactivo
	; tabla: 0 base, 4 huecos, 8 imagenes, 12 primer tipo, 16 siguiente
	.set GT_BASE, 0
	.set GT_SLOTS, 4
	.set GT_IMGS, 8
	.set GT_KIND, 12
	.set GT_NEXT, 16

	.text
; ---------------------------------------------------------------------------
; GenRead: lee skin.recipe de la skin en DirBuf -> NewRec; GenNew = 1 si vale
GenRead:
	SAVEALL
	move.l #0,GenNew
	move.b DirBuf,%d0
	beq .Lgr2_ret
	lea GnFile1,%a3               ; carpeta de la skin (encima de la altura)
	jsr GenOpen
	cmpi.l #0,%d0
	bne .Lgr2_got
	lea GnFile2,%a3
	jsr GenOpen
	cmpi.l #0,%d0
	beq .Lgr2_ret
.Lgr2_got:
	move.l %d0,%d6
	move.l %d6,%d1
	move.l #GenBuf,%d2
	move.l #GNBUF-1,%d3
	LVO -42                       ; Read
	move.l %d0,%d5
	move.l %d6,%d1
	LVO -36                       ; Close
	cmpi.l #0,%d5
	ble .Lgr2_ret
	lea GenBuf,%a0
	move.b #0,(0,%a0,%d5)
	jsr GenParse
	move.l %d0,GenNew
.Lgr2_ret:
	RESTALL
	rts

; GenOpen(a3 = nombre) -> d0 = fichero o 0 ; a6 = dos
GenOpen:
	.short 0x48E7,0x3000          ; movem.l d2-d3,-(sp)
	lea DirBuf,%a0
	lea PathBuf2,%a1
	move.l #256,%d0
	jsr StrCpy
	move.l DOSBase,%a6
	move.l #PathBuf2,%d1
	move.l %a3,%d2
	move.l #256,%d3
	LVO -882                      ; AddPart
	cmpi.l #0,%d0
	beq .Lgo_ret
	move.l #PathBuf2,%d1
	move.l #1005,%d2
	LVO -30                       ; Open
.Lgo_ret:
	movem.l (%sp)+,%d2-%d3
	rts

; GenParse: GenBuf -> NewRec. Lineas "clave=RRGGBB"; ';' comentario.
; -> d0 = 1 si estan las 28 claves
GenParse:
	SAVEALL
	lea GenBuf,%a2
	move.l #0,%d7                 ; claves vistas (un bit cada una)
.Lgp_line:
	move.b (%a2),%d0
	beq .Lgp_end
	cmpi.b #0x3B,%d0              ; ';'
	beq .Lgp_skip
	lea GnKeys,%a3
	move.l #0,%d6
.Lgp_key:
	move.l %a2,%a0
	move.l %a3,%a1
.Lgp_cmp:
	move.b (%a1)+,%d1
	beq .Lgp_match
	move.b (%a0)+,%d0
	cmp.b %d1,%d0
	beq .Lgp_cmp
.Lgp_next:
	move.b (%a3)+,%d1             ; a la clave siguiente
	bne .Lgp_next
	add.l #1,%d6
	cmpi.l #GN_KEYS,%d6
	blt .Lgp_key
	bra .Lgp_skip
.Lgp_match:
	move.b (%a0)+,%d0
	cmpi.b #0x3D,%d0              ; '='
	bne .Lgp_next
	move.l #0,%d2
	move.l #6,%d3
.Lgp_hex:
	move.l #0,%d0
	move.b (%a0)+,%d0
	sub.l #0x30,%d0
	blt .Lgp_skip
	cmpi.l #10,%d0
	blt .Lgp_dig
	and.l #0xDF,%d0               ; a mayusculas (ya restado 0x30)
	sub.l #7,%d0
	cmpi.l #10,%d0
	blt .Lgp_skip
	cmpi.l #16,%d0
	bge .Lgp_skip
.Lgp_dig:
	lsl.l #4,%d2
	or.l %d0,%d2
	sub.l #1,%d3
	bne .Lgp_hex
	lea NewRec,%a1
	move.l %d6,%d0
	lsl.l #2,%d0
	move.l %d2,(0,%a1,%d0)
	move.l #1,%d0
	lsl.l %d6,%d0
	or.l %d0,%d7
.Lgp_skip:
	move.b (%a2)+,%d0
	beq .Lgp_end
	cmpi.b #10,%d0
	bne .Lgp_skip
	bra .Lgp_line
.Lgp_end:
	move.l #0,%d0
	cmpi.l #(1<<GN_KEYS)-1,%d7
	bne .Lgp_ret
	move.l #1,%d0
.Lgp_ret:
	RESTALL
	rts

; ---------------------------------------------------------------------------
; GenSwap: (proceso principal, ObjSem en exclusiva, CurBank ya nuevo) tira lo
; generado con la receta vieja y prepara la nueva para la pantalla actual
GenSwap:
	SAVEALL
	jsr GenFree
	move.l GenNew,%d0
	beq .Lgs_ret
	move.l Disabled,%d0
	bne .Lgs_ret
	jsr GenBankFree               ; devuelve antes las plumas de las imagenes
	move.l ArWant,%d0             ; flechas: del lado que pide el ancho de marco
	beq .Lgs_noar
	move.l %d0,%d1
	lsl.l #8,%d1
	lsl.l #8,%d1
	or.l %d0,%d1
	lea GnArSz,%a0
	move.l #5,%d0
.Lgs_ar:
	move.l %d1,(%a0)+
	sub.l #1,%d0
	bne .Lgs_ar
.Lgs_noar:
	; paleta: 32 tonos activos, 32 inactivos, 18 fijos y 3x16 de tiradores
	lea NewRec,%a2
	lea GenPal,%a3
	move.l #32,%d0
	jsr GenGrad
	lea (8,%a2),%a2
	lea (128,%a3),%a3
	jsr GenGrad
	lea NewRec+22*4,%a2
	lea GenPal+GP_KNOB*4,%a3
	move.l #16,%d0
	jsr GenGrad
	lea (8,%a2),%a2
	lea (64,%a3),%a3
	jsr GenGrad
	lea (8,%a2),%a2
	lea (64,%a3),%a3
	jsr GenGrad
	lea NewRec+16,%a0
	lea GenPal+GP_EDGE*4,%a1
	move.l #18,%d1
.Lgs_cp:
	move.l (%a0)+,(%a1)+
	sub.l #1,%d1
	bne .Lgs_cp
	; brillo de la barra: decide si el titulo va en negro o en blanco
	move.l CurBank,%a4
	move.l GenPal+16*4,%d0
	jsr GenLum
	move.l %d0,(BK_LUM,%a4)
	move.l GenPal+48*4,%d0
	jsr GenLum
	move.l %d0,(BK_LUMI,%a4)
	; color real (RTG de 15 bits o mas) o plumas
	move.l #0,GenTrue
	move.l GfxBase,%a6
	move.l RemapScreen,%a0
	move.l (88,%a0),%a0
	move.l #4,%d1                 ; BMA_DEPTH
	LVO -960                      ; GetBitMapAttr
	cmpi.l #15,%d0
	blt .Lgs_pens
	move.l CyberBase,%d0
	bne .Lgs_cyb
	move.l SysBase,%a6
	lea CyberName,%a1
	move.l #40,%d0
	LVO -552                      ; OpenLibrary
	move.l %d0,CyberBase
	beq .Lgs_pens
.Lgs_cyb:
	move.l #1,GenTrue
	bra .Lgs_on
.Lgs_pens:
	move.l SysBase,%a6
	move.l #8+256,%d0
	move.l #0x10001,%d1
	LVO -684                      ; AllocVec
	move.l %d0,GenPens
	beq .Lgs_ret
	move.l %d0,%a2
	move.l RemapScreen,%a0
	move.l (48,%a0),(%a2)         ; ColorMap
	move.l GfxBase,%a6
	lea GenPal,%a3
	move.l #0,%d7
.Lgs_pen:
	move.l (%a3)+,%d4
	move.l %d4,%d0
	and.l #0xFF,%d0
	jsr Rep32
	move.l %d0,%d3                ; azul
	lsr.l #8,%d4
	move.l %d4,%d0
	and.l #0xFF,%d0
	jsr Rep32
	move.l %d0,%d2                ; verde
	lsr.l #8,%d4
	move.l %d4,%d0
	and.l #0xFF,%d0
	jsr Rep32
	move.l %d0,%d1                ; rojo
	move.l (%a2),%a0
	lea PenTags,%a1
	LVO -840                      ; ObtainBestPenA
	cmpi.l #0,%d0
	blt .Lgs_pend                 ; sin plumas: se queda sin receta
	move.b %d0,(8,%a2,%d7)
	add.l #1,%d7
	move.l %d7,(4,%a2)
	cmpi.l #GN_COLS,%d7
	blt .Lgs_pen
	bra .Lgs_on
.Lgs_pend:
	jsr GenFree
	bra .Lgs_ret
.Lgs_on:
	move.l #1,GenOn
	jsr GenBankFill
	jsr GenBarH                   ; ya la altura normal de las ventanas
	lea GenDesc,%a2
	jsr GenMake
.Lgs_ret:
	RESTALL
	rts

; GenBarH -> d0 = altura normal de barra (o la pedida en HOver: vista previa)
GenBarH:
	move.l HOver,%d0
	bne .Lgbh_ret
	move.l WBScreen,%a0
	jsr AutoHeight
.Lgbh_ret:
	rts

; GenLum(d0 = 00RRGGBB) -> d0 = (r+g+b)/3   LEAF
GenLum:
	move.l %d0,%d1
	and.l #0xFF,%d1
	move.l %d1,%a0
	lsr.l #8,%d0
	move.l %d0,%d1
	and.l #0xFF,%d1
	adda.l %d1,%a0
	lsr.l #8,%d0
	and.l #0xFF,%d0
	add.l %a0,%d0
	.short 0x80FC,0x0003          ; divu.w #3,d0
	and.l #0xFFFF,%d0
	rts

; GenGrad(a2 = dos colores, a3 = destino, d0 = tonos 16/32). Conserva d0
GenGrad:
	SAVEALL
	move.l %d0,-(%sp)
	move.l %d0,%d4
	move.l %d4,%d3
	sub.l #1,%d3
	move.l #0,%d7                 ; i
.Lgg_i:
	move.l #0,%d6                 ; resultado
	move.l #16,%d5                ; desplazamiento: r, g, b
.Lgg_c:
	move.l (%a2),%d0
	lsr.l %d5,%d0
	and.l #0xFF,%d0
	move.l (4,%a2),%d1
	lsr.l %d5,%d1
	and.l #0xFF,%d1
	sub.l %d0,%d1
	.short 0xC3C7                 ; muls.w d7,d1
	.short 0x83C3                 ; divs.w d3,d1
	ext.l %d1
	add.l %d1,%d0
	lsl.l #8,%d6
	or.l %d0,%d6
	sub.l #8,%d5
	bge .Lgg_c
	move.l %d6,(%a3)+
	add.l #1,%d7
	cmp.l %d4,%d7
	blt .Lgg_i
	move.l (%sp)+,%d0
	RESTALL
	rts

; GenFree: libera todo lo generado y sus plumas (menos lo que va en el banco)
GenFree:
	SAVEALL
	move.l #0,GenOn
	lea WantAny,%a0               ; y todo lo apuntado
	move.l #(WANTSZ/4),%d0
.Lgf_w:
	move.l #0,(%a0)+
	sub.l #1,%d0
	bne .Lgf_w
	lea GenDesc,%a3
	move.l #3,%d5
.Lgf_t:
	move.l (GT_BASE,%a3),%a2
	move.l (GT_SLOTS,%a3),%d7
.Lgf_s:
	move.l (GT_IMGS,%a3),%d6
	jsr GenFreeSlot
	jsr GenSlotSize
	adda.l %d0,%a2
	sub.l #1,%d7
	bne .Lgf_s
	lea (20,%a3),%a3
	sub.l #1,%d5
	bne .Lgf_t
	move.l GenPens,%d0
	beq .Lgf_ret
	move.l %d0,%a2
	jsr ReleasePens
	move.l #0,GenPens
.Lgf_ret:
	RESTALL
	rts

; GenSlotSize(a3 = descriptor) -> d0 = bytes por hueco   LEAF
GenSlotSize:
	move.l (GT_IMGS,%a3),%d0
	.short 0xC0FC,BE_SIZE         ; mulu.w
	add.l #4,%d0
	rts

; GenFreeSlot(a2 = hueco, d6 = imagenes)
GenFreeSlot:
	SAVEALL
	move.l #0,(%a2)+
.Lgfs_l:
	jsr GenFreeEnt
	lea (BE_SIZE,%a2),%a2
	sub.l #1,%d6
	bne .Lgfs_l
	RESTALL
	rts

; GenFreeEnt(a2 = entrada): su bitmap y, si las tiene, sus plumas
GenFreeEnt:
	SAVEALL
	move.l (BE_BM,%a2),%d0
	beq .Lgfe_p
	move.l GfxBase,%a6
	LVO -228                      ; WaitBlit
	move.l (BE_BM,%a2),%a0
	LVO -924                      ; FreeBitMap
	move.l #0,(BE_BM,%a2)
.Lgfe_p:
	move.l (BE_DTO,%a2),%d0
	beq .Lgfe_ret
	move.l #0,(BE_DTO,%a2)
	move.l %d0,%a2
	jsr ReleasePens
.Lgfe_ret:
	RESTALL
	rts

; GenBankFree: suelta del banco las imagenes que va a sustituir el motor,
; apuntando el tamano de las flechas (los gadgets se hacen a esa medida)
GenBankFree:
	SAVEALL
	lea GnBankTab,%a3
.Lgbf_l:
	move.l (%a3)+,%d0             ; indice
	blt .Lgbf_ret
	move.l (%a3)+,%d1             ; tipo
	.short 0xC0FC,BE_SIZE
	move.l CurBank,%a2
	adda.l %d0,%a2
	cmpi.l #GK_SIZE,%d1
	blt .Lgbf_f
	move.l (BE_BM,%a2),%d2
	beq .Lgbf_f
	sub.l #GK_SIZE,%d1
	lsl.l #2,%d1
	lea GnArSz,%a0
	move.l (BE_FW,%a2),(0,%a0,%d1)
.Lgbf_f:
	jsr GenFreeEnt
	bra .Lgbf_l
.Lgbf_ret:
	RESTALL
	rts

; GenBankFill: pone en el banco una version generada de cada imagen: es la
; que se escala mientras no exista la del tamano exacto
GenBankFill:
	SAVEALL
	jsr GnAlloc
	beq .Lgbi_ret
	jsr GenBarH
	cmpi.l #GN_MINH,%d0
	bge .Lgbi_h
	move.l #GN_MINH,%d0
.Lgbi_h:
	cmpi.l #FR_MAX,%d0
	ble .Lgbi_h2
	move.l #FR_MAX,%d0
.Lgbi_h2:
	move.l %d0,%d5
	lea GnBankTab,%a3
.Lgbi_l:
	move.l (%a3)+,%d0
	blt .Lgbi_end
	move.l (%a3)+,%d7             ; tipo
	.short 0xC0FC,BE_SIZE
	move.l CurBank,%a5
	adda.l %d0,%a5
	move.l %d5,%d0
	cmpi.l #GK_KNV,%d7
	blt .Lgbi_go
	move.l #10,%d0                ; tiradores: 10 de grueso
	cmpi.l #GK_SIZE,%d7
	blt .Lgbi_go
	move.l %d7,%d1
	sub.l #GK_SIZE,%d1
	lsl.l #2,%d1
	lea GnArSz,%a0
	move.l (0,%a0,%d1),%d0
.Lgbi_go:
	jsr GnImage
	bra .Lgbi_l
.Lgbi_end:
	jsr GnFreeC
.Lgbi_ret:
	RESTALL
	rts

; GenForget: la pantalla vieja ya no existe: no devolver sus plumas
GenForget:
	move.l GenPens,%d0
	beq .Lgfo_ret
	move.l %d0,%a0
	move.l #0,(4,%a0)
.Lgfo_ret:
	rts

; GenExit: al terminar SkinPatch
GenExit:
	SAVEALL
	jsr GenFree
	move.l CyberBase,%d0
	beq .Lge_ret
	move.l %d0,%a1
	move.l SysBase,%a6
	LVO -414                      ; CloseLibrary
	move.l #0,CyberBase
.Lge_ret:
	RESTALL
	rts

; GenWanted: genera los tamanos apuntados por quien dibuja (proceso principal)
GenWanted:
	SAVEALL
	move.l WantAny,%d0
	beq .Lgw_ret
	move.l SysBase,%a6
	lea ObjSem,%a0
	LVO -564                      ; ObtainSemaphore
	move.l #0,WantAny
	lea WantHs,%a3
	lea GenDesc,%a2
	jsr GwBytes
	lea WantTs,%a3
	lea FrDesc,%a2
	jsr GwBytes
	lea WantAs,%a3
	lea ArDesc,%a2
	move.l #4,%d6
.Lgw_a:
	move.l (%a3),%d0
	beq .Lgw_an
	move.l #0,(%a3)
	jsr GenMake
.Lgw_an:
	lea (4,%a3),%a3
	sub.l #1,%d6
	bne .Lgw_a
	move.l SysBase,%a6
	lea ObjSem,%a0
	LVO -570                      ; ReleaseSemaphore
.Lgw_ret:
	RESTALL
	rts

; GwBytes(a3 = 64 marcas, a2 = descriptor)
GwBytes:
	SAVEALL
	move.l #0,%d6
.Lgwb_l:
	move.b (0,%a3,%d6),%d0
	beq .Lgwb_n
	move.b #0,(0,%a3,%d6)
	move.l %d6,%d0
	jsr GenMake
.Lgwb_n:
	add.l #1,%d6
	cmpi.l #64,%d6
	blt .Lgwb_l
	RESTALL
	rts

; GenPick(a2 = entrada del banco, d0 = indice de imagen, d1 = altura)
; -> a2 = entrada generada a esa altura, si la hay. Conserva d0/d1/a0/a1.
GenPick:
	.short 0x48E7,0xF0C0          ; movem.l d0-d3/a0-a1,-(sp)
	move.l GenOn,%d2
	beq .Lgk_ret
	move.l #0,%d3                 ; orden en el hueco: barra, 0, 1, 2, 18
	cmpi.l #IDX_BAR,%d0
	beq .Lgk_idx
	move.l #4,%d3
	cmpi.l #IDX_ICONIFY,%d0
	beq .Lgk_idx
	move.l #5,%d3
	cmpi.l #IDX_MENU,%d0
	beq .Lgk_idx
	cmpi.l #2,%d0
	bhi .Lgk_ret
	move.l %d0,%d3
	add.l #1,%d3
.Lgk_idx:
	cmpi.l #GN_MINH,%d1
	blt .Lgk_ret
	cmpi.l #GN_MAXH,%d1
	bgt .Lgk_ret
	lea GenDesc,%a0
	jsr TabFind
	move.l %a0,%d2
	bne .Lgk_hit
	lea WantHs,%a0                ; todavia no: que la haga el principal
	move.b #1,(0,%a0,%d1)
	move.l #1,WantAny
	bra .Lgk_ret
.Lgk_hit:
	move.l %a0,%a2
.Lgk_ret:
	movem.l (%sp)+,%d0-%d3/%a0-%a1
	rts

; TabFind(a0 = descriptor, d1 = clave, d3 = imagen) -> a0 = entrada o 0  (usa d2)
TabFind:
	move.l %a1,-(%sp)
	move.l %d4,-(%sp)
	move.l (GT_IMGS,%a0),%d4
	.short 0xC8FC,BE_SIZE         ; mulu.w #BE_SIZE,d4
	add.l #4,%d4
	move.l (GT_SLOTS,%a0),%d2
	move.l (GT_BASE,%a0),%a0
.Ltf_s:
	cmp.l (%a0),%d1
	beq .Ltf_hit
	adda.l %d4,%a0
	sub.l #1,%d2
	bne .Ltf_s
.Ltf_no:
	move.l #0,%a0
	bra .Ltf_ret
.Ltf_hit:
	move.l %d3,%d2
	.short 0xC4FC,BE_SIZE         ; mulu.w #BE_SIZE,d2
	lea (4,%a0,%d2),%a0
	move.l (BE_BM,%a0),%d2
	beq .Ltf_no
.Ltf_ret:
	move.l (%sp)+,%d4
	move.l (%sp)+,%a1
	rts

; FrPick(d0 = 0 marco h., 1 marco v., 2 tirador v., 3 tirador h.; d1 = grosor)
; -> a0 = entrada de ese grosor exacto o 0. Conserva lo demas.
FrPick:
	.short 0x48E7,0xF040          ; movem.l d0-d3/a1,-(sp)
	move.l #0,%a0
	move.l GenOn,%d2
	beq .Lfk_ret
	cmpi.l #FR_MIN,%d1
	blt .Lfk_ret
	cmpi.l #FR_MAX,%d1
	bgt .Lfk_ret
	move.l %d0,%d3
	lea FrDesc,%a0
	jsr TabFind
	move.l %a0,%d2
	bne .Lfk_ret
	lea WantTs,%a1
	move.b #1,(0,%a1,%d1)
	move.l #1,WantAny
.Lfk_ret:
	movem.l (%sp)+,%d0-%d3/%a1
	rts

; ArPick(a2 = entrada del banco, d0 = indice 4..8, d4 = ancho, d5 = alto)
; -> a2 = entrada de ese tamano exacto, si la hay. Conserva lo demas.
ArPick:
	.short 0x48E7,0xF0C0          ; movem.l d0-d3/a0-a1,-(sp)
	move.l GenOn,%d2
	beq .Lapk_ret
	move.l %d0,%d3
	sub.l #4,%d3
	blt .Lapk_ret
	cmpi.l #4,%d3
	bgt .Lapk_ret
	cmpi.l #8,%d4
	blt .Lapk_ret
	cmpi.l #8,%d5
	blt .Lapk_ret
	cmpi.l #FR_MAX,%d4
	bgt .Lapk_ret
	cmpi.l #FR_MAX,%d5
	bgt .Lapk_ret
	move.l %d4,%d1
	lsl.l #8,%d1
	lsl.l #8,%d1
	or.l %d5,%d1
	lea ArDesc,%a0
	jsr TabFind
	move.l %a0,%d2
	bne .Lapk_hit
	lea WantAs,%a0
	move.l #4,%d2
.Lapk_w:
	move.l (%a0),%d0
	beq .Lapk_put
	cmp.l %d1,%d0
	beq .Lapk_ret
	lea (4,%a0),%a0
	sub.l #1,%d2
	bne .Lapk_w
	bra .Lapk_ret
.Lapk_put:
	move.l %d1,(%a0)
	move.l #1,WantAny
	bra .Lapk_ret
.Lapk_hit:
	move.l %a0,%a2
.Lapk_ret:
	movem.l (%sp)+,%d0-%d3/%a0-%a1
	rts

; FrSet(a3 = bloque de SkinRect, d0 = como FrPick, d1 = grosor): cambia la
; imagen del bloque por la de ese grosor, si la hay. Conserva todo.
FrSet:
	.short 0x48E7,0xC0C0          ; movem.l d0-d1/a0-a1,-(sp)
	jsr FrPick
	move.l %a0,%d0
	beq .Lft_ret
	move.l (BE_BM,%a0),(0,%a3)
	move.l #0,%d0
	move.w (BE_FW,%a0),%d0
	move.l %d0,(4,%a3)
	move.l (104,%a3),%d1
	.short 0xC2C0                 ; mulu.w d0,d1
	move.l %d1,(12,%a3)
	move.w (BE_FH,%a0),%d0
	move.l %d0,(8,%a3)
.Lft_ret:
	movem.l (%sp)+,%d0-%d1/%a0-%a1
	rts

; ---------------------------------------------------------------------------
; GenMake(a2 = descriptor, d0 = clave): dibuja todas las imagenes de un hueco
GenMake:
	SAVEALL
	move.l %a2,%a3
	move.l %d0,%d5                ; clave
	move.l GenOn,%d1
	beq .Lgm_ret
	move.l %d5,%d1
	move.l #0,%d3
	move.l %a3,%a0
	jsr TabFind
	move.l %a0,%d0
	bne .Lgm_ret                  ; ya esta
	; hueco por turno (el mas antiguo)
	move.l (GT_NEXT,%a3),%d1
	move.l %d1,%d2
	add.l #1,%d2
	cmp.l (GT_SLOTS,%a3),%d2
	blt .Lgm_nx
	move.l #0,%d2
.Lgm_nx:
	move.l %d2,(GT_NEXT,%a3)
	jsr GenSlotSize
	.short 0xC0C1                 ; mulu.w d1,d0
	move.l (GT_BASE,%a3),%a4
	adda.l %d0,%a4
	move.l %a4,%a2
	move.l (GT_IMGS,%a3),%d6
	jsr GenFreeSlot
	jsr GnAlloc
	beq .Lgm_ret
	lea (4,%a4),%a5
	move.l (GT_KIND,%a3),%d7
.Lgm_img:
	move.l %d5,%d0
	jsr GnImage
	cmpi.l #0,%d0
	beq .Lgm_fail
	lea (BE_SIZE,%a5),%a5
	add.l #1,%d7
	sub.l #1,%d6
	bne .Lgm_img
	move.l %d5,(%a4)              ; completo: ya se puede usar
	bra .Lgm_free
.Lgm_fail:
	move.l %a4,%a2
	move.l (GT_IMGS,%a3),%d6
	jsr GenFreeSlot
.Lgm_free:
	jsr GnFreeC
.Lgm_ret:
	RESTALL
	rts

; GnAlloc: lienzo de un byte por pixel -> d0 (y Z) ; GnFreeC lo suelta
GnAlloc:
	move.l %a6,-(%sp)
	move.l SysBase,%a6
	move.l #GN_CHUNKY,%d0
	move.l #1,%d1
	LVO -684                      ; AllocVec
	move.l %d0,GnChunky
	move.l (%sp)+,%a6
	cmpi.l #0,%d0
	rts
GnFreeC:
	move.l %a6,-(%sp)
	move.l SysBase,%a6
	move.l GnChunky,%a1
	LVO -690                      ; FreeVec
	move.l (%sp)+,%a6
	rts

; tipos de imagen de GnImage
	.set GK_BAR, 0                ; 1 cerrar, 2 profundidad, 3 zoom, 4 iconificar
	.set GK_MENU, 5               ; menu de ventana (MUI)
	.set GK_FRH, 6
	.set GK_FRV, 7
	.set GK_KNV, 8
	.set GK_KNH, 9
	.set GK_SIZE, 10              ; +1 izquierda, +2 derecha, +3 arriba, +4 abajo
	.set IDX_MENU, 100            ; solo para GenPick: no esta en el banco

; GnImage(d7 = tipo, d0 = altura, grosor o ancho<<16|alto, a5 = entrada):
; dibuja los tres fotogramas y los guarda en la entrada -> d0 = 1/0
GnImage:
	SAVEALL
	move.l %d0,%d1                ; alto
	move.l #GN_BARW,%d0           ; ancho de fotograma
	cmpi.l #GK_BAR,%d7
	beq .Lgi_sz
	cmpi.l #GK_FRH,%d7
	beq .Lgi_sz
	move.l #GN_BTNW,%d0
	cmpi.l #GK_FRH,%d7
	blt .Lgi_sz
	move.l #GN_KNL,%d0
	cmpi.l #GK_KNH,%d7
	beq .Lgi_sz
	move.l %d1,%d0
	move.l #GN_BARW,%d1
	cmpi.l #GK_FRV,%d7
	beq .Lgi_sz
	move.l #GN_KNL,%d1
	cmpi.l #GK_KNV,%d7
	beq .Lgi_sz
	move.l %d0,%d1                ; flechas: ancho y alto en la clave
	and.l #0xFFFF,%d1
	lsr.l #8,%d0
	lsr.l #8,%d0
.Lgi_sz:
	move.l %d0,GnFW
	move.l %d1,GnH
	move.l %d0,%d1
	add.l %d1,%d1
	add.l %d0,%d1
	move.l %d1,GnW                ; tres fotogramas
	move.l #0,%d6                 ; fotograma
.Lgi_fr:
	cmpi.l #GK_FRV,%d7
	beq .Lgi_v
	cmpi.l #GK_SIZE+3,%d7         ; arriba y abajo: sobre el marco derecho
	bge .Lgi_v
	cmpi.l #GK_KNV,%d7
	beq .Lgi_k
	cmpi.l #GK_KNH,%d7
	beq .Lgi_k
	jsr GnBack
	bra .Lgi_sym
.Lgi_v:
	jsr GnBackV
	bra .Lgi_sym
.Lgi_k:
	jsr GnKnob
	bra .Lgi_next
.Lgi_sym:
	cmpi.l #GK_SIZE,%d7
	bge .Lgi_ar
	cmpi.l #GK_FRH,%d7
	bge .Lgi_next
	cmpi.l #GK_BAR,%d7
	beq .Lgi_next
	jsr GnSymbol
	bra .Lgi_next
.Lgi_ar:
	jsr GnArrow
.Lgi_next:
	add.l #1,%d6
	cmpi.l #3,%d6
	blt .Lgi_fr
	jsr GnStore
	RESTALL
	rts

; GnRect(d0 x, d1 y, d2 ancho, d3 alto, d4 color) en el lienzo
GnRect:
	.short 0x48E7,0xFCC0          ; movem.l d0-d5/a0-a1,-(sp)
	cmpi.l #0,%d0                 ; nunca fuera del lienzo
	blt .Lgn_ret
	cmpi.l #0,%d1
	blt .Lgn_ret
	move.l GnH,%d5
	sub.l %d1,%d5
	cmp.l %d5,%d3
	bgt .Lgn_ret
	move.l GnW,%d5
	.short 0xC2C5                 ; mulu.w d5,d1
	add.l %d0,%d1
	move.l GnChunky,%a0
	adda.l %d1,%a0
.Lgn_y:
	cmpi.l #0,%d3
	ble .Lgn_ret
	move.l %a0,%a1
	move.l %d2,%d0
.Lgn_x:
	cmpi.l #0,%d0
	ble .Lgn_xe
	move.b %d4,(%a1)+
	sub.l #1,%d0
	bra .Lgn_x
.Lgn_xe:
	adda.l %d5,%a0
	sub.l #1,%d3
	bra .Lgn_y
.Lgn_ret:
	movem.l (%sp)+,%d0-%d5/%a0-%a1
	rts

; GnProf(d3 = posicion, d5 = grosor, d6 = fotograma) -> d4 = color del marco
; en esa fila o columna: contorno, luz, degradado, sombra y contorno. Usa d0.
GnProf:
	move.l %d7,-(%sp)
	move.l #0,%d7                 ; 0 activa, 1 inactiva
	cmpi.l #2,%d6
	bne .Lgpf_a
	move.l #1,%d7
.Lgpf_a:
	move.l #GP_EDGE,%d4
	cmpi.l #0,%d3
	beq .Lgpf_fix
	move.l %d5,%d0
	sub.l #1,%d0
	cmp.l %d0,%d3
	beq .Lgpf_fix
	move.l #GP_LIGHT,%d4
	cmpi.l #1,%d3
	beq .Lgpf_fix
	move.l #GP_SHADE,%d4
	sub.l #1,%d0
	cmp.l %d0,%d3
	beq .Lgpf_fix
	; degradado: tono = (pos-2)*31/(grosor-5)
	move.l %d3,%d4
	sub.l #2,%d4
	.short 0xC8FC,31              ; mulu.w #31,d4
	move.l %d5,%d0
	sub.l #5,%d0
	.short 0x88C0                 ; divu.w d0,d4
	and.l #0xFFFF,%d4
	move.l %d7,%d0
	lsl.l #5,%d0
	add.l %d0,%d4
	bra .Lgpf_ret
.Lgpf_fix:
	add.l %d7,%d4
.Lgpf_ret:
	move.l (%sp)+,%d7
	rts

; GnBack / GnBackV(d6 = fotograma): fondo de marco, por filas o por columnas
GnBack:
	SAVEALL
	move.l GnH,%d5
	move.l #0,%d3
.Lgb2_y:
	jsr GnProf
	move.l %d3,-(%sp)
	move.l %d3,%d1
	move.l GnFW,%d2
	move.l %d6,%d0
	.short 0xC0C2                 ; mulu.w d2,d0
	move.l #1,%d3
	jsr GnRect
	move.l (%sp)+,%d3
	add.l #1,%d3
	cmp.l %d5,%d3
	blt .Lgb2_y
	RESTALL
	rts
GnBackV:
	SAVEALL
	move.l GnFW,%d5
	move.l #0,%d3
.Lgb3_x:
	jsr GnProf
	move.l %d3,-(%sp)
	move.l %d6,%d0
	.short 0xC0C5                 ; mulu.w d5,d0
	add.l %d3,%d0
	move.l #0,%d1
	move.l #1,%d2
	move.l GnH,%d3
	jsr GnRect
	move.l (%sp)+,%d3
	add.l #1,%d3
	cmp.l %d5,%d3
	blt .Lgb3_x
	RESTALL
	rts

; GnFrame: -> a2 = color de contorno de tirador, a3 = primer tono (d6 = fot.)
GnFrame:
	move.l #GP_KEDGE,%a2
	cmpi.l #2,%d6
	bne .Lgfr_a
	move.l #GP_KEDGE+1,%a2
.Lgfr_a:
	move.l %d6,%d0
	lsl.l #4,%d0
	add.l #GP_KNOB,%d0
	move.l %d0,%a3
	rts

; GnPanel(d0 x, d1 y, d2 ancho, d3 alto, d7 = 1: degradado por columnas;
; a2 contorno, a3 primer tono): panel perfilado con 16 tonos
GnPanel:
	SAVEALL
	lea (-16,%sp),%sp
	move.l %a2,%d4
	jsr GnRect
	add.l #1,%d0
	add.l #1,%d1
	sub.l #2,%d2
	ble .Lgpn_ret
	sub.l #2,%d3
	ble .Lgpn_ret
	move.l %d0,(0,%sp)
	move.l %d1,(4,%sp)
	move.l %d2,(8,%sp)
	move.l %d3,(12,%sp)
	move.l %d3,%d5                ; pasos
	cmpi.l #0,%d7
	beq .Lgpn_n
	move.l %d2,%d5
.Lgpn_n:
	move.l #0,%d6
.Lgpn_l:
	move.l %d6,%d4                ; tono = paso*15/(pasos-1)
	.short 0xC8FC,15              ; mulu.w #15,d4
	move.l %d5,%d0
	sub.l #1,%d0
	beq .Lgpn_one
	.short 0x88C0                 ; divu.w d0,d4
	and.l #0xFFFF,%d4
.Lgpn_one:
	add.l %a3,%d4
	move.l (0,%sp),%d0
	move.l (4,%sp),%d1
	move.l (8,%sp),%d2
	move.l (12,%sp),%d3
	cmpi.l #0,%d7
	beq .Lgpn_row
	add.l %d6,%d0
	move.l #1,%d2
	bra .Lgpn_put
.Lgpn_row:
	add.l %d6,%d1
	move.l #1,%d3
.Lgpn_put:
	jsr GnRect
	add.l #1,%d6
	cmp.l %d5,%d6
	blt .Lgpn_l
.Lgpn_ret:
	lea (16,%sp),%sp
	RESTALL
	rts

; GnKnob(d7 = GK_KNV o GK_KNH, d6 = fotograma): tirador
GnKnob:
	SAVEALL
	jsr GnFrame
	move.l GnFW,%d2
	move.l GnH,%d3
	move.l %d6,%d0
	.short 0xC0C2                 ; mulu.w d2,d0
	move.l #0,%d1
	cmpi.l #GK_KNV,%d7
	beq .Lgkn_v
	move.l #0,%d7
	bra .Lgkn_go
.Lgkn_v:
	move.l #1,%d7
.Lgkn_go:
	jsr GnPanel
	RESTALL
	rts

; GnArrow(d7 = GK_SIZE.., d6 = fotograma): cajita con triangulo sobre el marco
; Locales: 0 x, 4 y, 8 ancho, 12 alto, 16 n, 20 par, 24 direccion
GnArrow:
	SAVEALL
	lea (-28,%sp),%sp
	move.l %sp,%a5
	move.l #0,%d4                 ; inactiva?
	cmpi.l #2,%d6
	bne .Lga_a
	move.l #1,%d4
.Lga_a:
	move.l %d4,%a4
	move.l GnFW,%d2
	move.l GnH,%d3
	move.l %d6,%d0
	.short 0xC0C2                 ; mulu.w d2,d0
	move.l #0,%d1
	sub.l #GK_SIZE,%d7
	move.l %d7,(24,%a5)
	bne .Lga_box
	; --- tamano: triangulo en la esquina; a la derecha, contorno
	move.l %d0,-(%sp)
	add.l %d2,%d0
	sub.l #1,%d0
	move.l #1,%d2
	move.l #GP_EDGE,%d4
	add.l %a4,%d4
	jsr GnRect
	move.l (%sp)+,%d0
	move.l GnFW,%d5               ; lado = menor/2
	cmp.l %d5,%d3
	bge .Lga_s1
	move.l %d3,%d5
.Lga_s1:
	lsr.l #1,%d5
	move.l GnFW,%d2
	add.l %d2,%d0
	sub.l #4,%d0                  ; ultima columna del triangulo
	move.l %d3,%d1
	sub.l #4,%d1                  ; ultima fila
	move.l %d0,%a2
	move.l %d1,%a3
	cmpi.l #6,%d5                 ; muy pequeno: sin contorno
	blt .Lga_s2
	; contorno: lado+3 desde una fila y columna mas alla
	move.l #GP_OUT,%d4
	add.l %a4,%d4
	move.l %d5,%d7
	add.l #3,%d7
	add.l #1,%d1
	add.l #1,%d0
	jsr GnTriSz
.Lga_s2:
	move.l %a2,%d0
	move.l %a3,%d1
	move.l #GP_SYM,%d4
	add.l %a4,%d4
	move.l %d5,%d7
	jsr GnTriSz
	bra .Lga_ret
.Lga_box:
	; --- cajita: deja 1 px de marco alrededor
	move.l #1,%d5
.Lga_in:
	cmpi.l #3,%d7
	bge .Lga_vert
	add.l #1,%d0                  ; izquierda y derecha
	sub.l #2,%d2
	add.l %d5,%d1
	sub.l %d5,%d3
	sub.l %d5,%d3
	bra .Lga_pan
.Lga_vert:
	add.l #1,%d1
	sub.l #2,%d3
	add.l %d5,%d0
	sub.l %d5,%d2
	sub.l %d5,%d2
.Lga_pan:
	move.l %d0,(0,%a5)
	move.l %d1,(4,%a5)
	move.l %d2,(8,%a5)
	move.l %d3,(12,%a5)
	move.l %d0,%d7
	jsr GnFrame
	move.l %d7,%d0
	move.l #0,%d7
	jsr GnPanel
	; --- triangulo: d5 = lado transversal, d4 = lado a lo largo
	move.l (8,%a5),%d5
	move.l (12,%a5),%d4
	cmpi.l #3,(24,%a5)
	bge .Lga_t1
	move.l (12,%a5),%d5
	move.l (8,%a5),%d4
.Lga_t1:
	move.l %d5,%d0                ; punta de 1 o 2 pixeles segun la paridad
	and.l #1,%d0
	move.l #2,%d1
	sub.l %d0,%d1
	move.l %d1,(20,%a5)
	move.l %d5,%d0                ; n = (trans-6-par)/2, sin pasar de largo-5
	sub.l #6,%d0
	sub.l %d1,%d0
	asr.l #1,%d0
	move.l %d4,%d1
	sub.l #5,%d1
	cmp.l %d1,%d0
	ble .Lga_n1
	move.l %d1,%d0
.Lga_n1:
	cmpi.l #3,%d0
	bge .Lga_out
	; pequeno: sin contorno y algo mayor: (trans-2-par)/2, hasta largo-4
	move.l %d5,%d0
	sub.l #2,%d0
	sub.l (20,%a5),%d0
	asr.l #1,%d0
	add.l #1,%d1
	cmp.l %d1,%d0
	ble .Lga_n3
	move.l %d1,%d0
.Lga_n3:
	cmpi.l #2,%d0
	bge .Lga_n2
	move.l #2,%d0
.Lga_n2:
	move.l %d0,(16,%a5)
	move.l %a4,%d0
	beq .Lga_fill
	move.l #GP_OUT+1,%d4
	bra .Lga_fin
.Lga_out:
	move.l %d0,(16,%a5)
	move.l #GP_OUT,%d4
	add.l %a4,%d4
	move.l #1,%d3                 ; una fila mas por cada punta
	jsr GnTri
.Lga_fill:
	move.l #GP_SYM,%d4
	add.l %a4,%d4
.Lga_fin:
	move.l #0,%d3
	jsr GnTri
.Lga_ret:
	lea (28,%sp),%sp
	RESTALL
	rts

; GnTriSz(d0 x, d1 y de la esquina inferior derecha, d7 lado, d4 color)
GnTriSz:
	SAVEALL
	move.l %d0,%d5
	move.l #1,%d3
.Lgts_l:
	move.l %d7,%d2                ; de abajo arriba, cada fila una columna menos
	move.l %d5,%d0
	sub.l %d2,%d0
	add.l #1,%d0
	jsr GnRect
	sub.l #1,%d1
	sub.l #1,%d7
	bne .Lgts_l
	RESTALL
	rts

; GnTri(a5 = locales de GnArrow, d3 = filas de mas en cada punta, d4 color)
; Fila i = 0..n-1+2*mas, de ancho 2*i+par, centrada en la cajita
GnTri:
	SAVEALL
	move.l %d3,%a3                ; de mas
	move.l (16,%a5),%d5
	move.l %d5,%a2                ; n
	add.l %a3,%d5
	add.l %a3,%d5                 ; filas
	move.l #0,%d6                 ; i
.Lgt_i:
	; a lo largo: inicio = (largo-n)/2 - mas + i, o al reves
	move.l (12,%a5),%d7           ; largo y trans segun la direccion
	move.l (8,%a5),%d0
	cmpi.l #3,(24,%a5)
	bge .Lgt_v
	move.l (8,%a5),%d7
	move.l (12,%a5),%d0
.Lgt_v:
	sub.l %a2,%d7
	asr.l #1,%d7
	sub.l %a3,%d7
	move.l %d6,%d1
	cmpi.l #1,(24,%a5)            ; izquierda y arriba: punta al principio
	beq .Lgt_fw
	cmpi.l #3,(24,%a5)
	beq .Lgt_fw
	move.l %d5,%d1
	sub.l #1,%d1
	sub.l %d6,%d1
.Lgt_fw:
	add.l %d1,%d7                 ; posicion a lo largo
	move.l %d6,%d2
	add.l %d2,%d2
	add.l (20,%a5),%d2            ; ancho de la fila
	sub.l %d2,%d0
	asr.l #1,%d0                  ; posicion transversal
	cmpi.l #3,(24,%a5)
	bge .Lgt_pv
	move.l %d0,%d1                ; izquierda y derecha: columnas
	move.l %d7,%d0
	move.l %d2,%d3
	move.l #1,%d2
	bra .Lgt_put
.Lgt_pv:
	move.l %d7,%d1
	move.l #1,%d3
.Lgt_put:
	add.l (0,%a5),%d0
	add.l (4,%a5),%d1
	jsr GnRect
	add.l #1,%d6
	cmp.l %d5,%d6
	blt .Lgt_i
	RESTALL
	rts

; GnBox(d0 x, d1 y, d2 lado, d3 relleno; a2 = contorno): cuadro perfilado
GnBox:
	.short 0x48E7,0xF800          ; movem.l d0-d4,-(sp)
	move.l %d3,-(%sp)
	move.l %d2,%d3
	move.l %a2,%d4
	jsr GnRect
	move.l (%sp)+,%d4
	add.l #1,%d0
	add.l #1,%d1
	sub.l #2,%d2
	move.l %d2,%d3
	jsr GnRect
	movem.l (%sp)+,%d0-%d4
	rts

; GnSymbol(d7 = 1 cerrar, 2 profundidad, 3 zoom, 4 iconificar; d6 = fotograma)
GnSymbol:
	SAVEALL
	move.l GnH,%d5                ; lado del simbolo: H/2, impar, min. 7
	lsr.l #1,%d5
	or.l #1,%d5
	cmpi.l #7,%d5
	bge .Lgy_s
	move.l #7,%d5
.Lgy_s:
	move.l GnH,%d0                ; que quepa entre contornos
	sub.l #4,%d0
	cmp.l %d0,%d5
	ble .Lgy_fit
	move.l %d0,%d5
.Lgy_fit:
	move.l #0,%d4                 ; 1 = inactiva
	cmpi.l #2,%d6
	bne .Lgy_a
	move.l #1,%d4
.Lgy_a:
	move.l #GP_OUT,%a2
	adda.l %d4,%a2
	move.l #GP_SYM,%a3            ; relleno claro
	adda.l %d4,%a3
	move.l #GP_SYM2,%a4           ; relleno de detras
	adda.l %d4,%a4
	cmpi.l #1,%d6
	bne .Lgy_np
	move.l #GP_PRESS-1,%a4        ; pulsado: color propio de cada boton
	adda.l %d7,%a4
	cmpi.l #GK_MENU,%d7
	bne .Lgy_np
	suba.l #1,%a4                 ; menu: el de iconificar
	move.l %a4,%a3
.Lgy_np:
	cmpi.l #1,%d7
	bne .Lgy_pos
	sub.l #2,%d5                  ; cerrar: mas pequeno
	cmpi.l #1,%d6
	bne .Lgy_pos
	move.l %a4,%a3
.Lgy_pos:
	move.l GnFW,%d0               ; centrado en el fotograma
	move.l %d6,%d1
	.short 0xC2C0                 ; mulu.w d0,d1
	sub.l %d5,%d0
	asr.l #1,%d0
	add.l %d1,%d0                 ; x
	move.l GnH,%d1
	sub.l %d5,%d1
	asr.l #1,%d1                  ; y
	cmpi.l #GK_MENU,%d7
	beq .Lgy_menu
	cmpi.l #1,%d7
	bne .Lgy_2
	move.l %d5,%d2
	move.l %a3,%d3
	jsr GnBox
	bra .Lgy_ret
.Lgy_2:
	cmpi.l #2,%d7
	bne .Lgy_3
	move.l %d5,%d2                ; dos cuadros de 2/3 del lado
	add.l %d2,%d2
	.short 0x84FC,3               ; divu.w #3,d2
	and.l #0xFFFF,%d2
	add.l #1,%d2
	move.l %a4,%d3
	jsr GnBox
	move.l %d5,%d4
	sub.l %d2,%d4
	add.l %d4,%d0
	add.l %d4,%d1
	cmpi.l #1,%d6                 ; pulsado: los dos de color
	beq .Lgy_2p
	move.l %a3,%d3
.Lgy_2p:
	jsr GnBox
	bra .Lgy_ret
.Lgy_3:
	move.l %d5,%d2                ; cuadro grande y uno pequeno en la esquina
	move.l %a4,%d3
	jsr GnBox
	asr.l #1,%d2
	add.l #1,%d2
	cmpi.l #3,%d7
	beq .Lgy_sm                   ; zoom: arriba a la izquierda
	add.l %d5,%d1                 ; iconificar: abajo a la izquierda
	sub.l %d2,%d1
.Lgy_sm:
	move.l %a3,%d3
	jsr GnBox
.Lgy_ret:
	RESTALL
	rts
.Lgy_menu:
	; triangulo hacia abajo, perfilado, y una raya debajo (lado d5, impar)
	move.l %d5,%d7
	add.l #1,%d7
	lsr.l #1,%d7                  ; filas del triangulo = (lado+1)/2
	move.l %a2,%d4                ; contorno
	move.l %d5,%d2
	move.l #1,%d3
	move.l %d0,%a0
	move.l %d1,%a1
	move.l %d7,%a4
.Lgy_m1:
	jsr GnRect
	add.l #1,%d0
	add.l #1,%d1
	sub.l #2,%d2
	sub.l #1,%d7
	bne .Lgy_m1
	move.l %a4,%d7                ; relleno: una fila y dos columnas mas adentro
	sub.l #2,%d7
	ble .Lgy_mr
	move.l %a3,%d4
	move.l %a0,%d0
	add.l #2,%d0
	move.l %a1,%d1
	add.l #1,%d1
	move.l %d5,%d2
	sub.l #4,%d2
.Lgy_m2:
	cmpi.l #0,%d2
	ble .Lgy_mr
	jsr GnRect
	add.l #1,%d0
	add.l #1,%d1
	sub.l #2,%d2
	sub.l #1,%d7
	bne .Lgy_m2
.Lgy_mr:
	move.l %a0,%d0                ; raya: 3 filas abajo del todo, perfilada
	move.l %a1,%d1
	add.l %d5,%d1
	sub.l #3,%d1
	move.l %d5,%d2
	move.l #3,%d3
	move.l %a2,%d4
	jsr GnRect
	add.l #1,%d0
	add.l #1,%d1
	sub.l #2,%d2
	move.l #1,%d3
	move.l %a3,%d4
	jsr GnRect
	bra .Lgy_ret

; GnStore(a5 = entrada): lienzo GnW x GnH -> bitmap de la pantalla. d0 = 1/0
GnStore:
	SAVEALL
	move.l #0,(BE_DTO,%a5)
	move.l GfxBase,%a6
	move.l RemapScreen,%a0
	move.l (88,%a0),%a3           ; bitmap de la pantalla
	move.l %a3,%a0
	move.l #4,%d1
	LVO -960                      ; GetBitMapAttr(BMA_DEPTH)
	move.l %d0,%d2
	move.l GnW,%d0
	move.l GnH,%d1
	move.l #1,%d3                 ; BMF_CLEAR
	move.l %a3,%a0
	LVO -918                      ; AllocBitMap
	move.l %d0,(BE_BM,%a5)
	beq .Lgt2_ret                 ; d0 = 0
	lea GnRP,%a1
	LVO -198                      ; InitRastPort
	lea GnRP,%a1
	move.l (BE_BM,%a5),(4,%a1)
	move.l GnFW,%d0
	move.w %d0,(BE_FW,%a5)
	move.l GnH,%d0
	move.w %d0,(BE_FH,%a5)
	move.l GenTrue,%d0
	beq .Lgt2_pens
	move.l CyberBase,%a6
	move.l GnChunky,%a0
	move.l #0,%d0
	move.l #0,%d1
	move.l GnW,%d2
	lea GnRP,%a1
	lea GenPal,%a2
	move.l #0,%d3
	move.l #0,%d4
	move.l GnW,%d5
	move.l GnH,%d6
	move.l #0,%d7                 ; CTABFMT_XRGB8
	LVO -198                      ; WriteLUTPixelArray
	bra .Lgt2_ok
.Lgt2_pens:
	move.l GnChunky,%a0           ; colores -> plumas
	move.l GenPens,%a1
	lea (8,%a1),%a1
	move.l GnW,%d1
	move.l GnH,%d0
	.short 0xC2C0                 ; mulu.w d0,d1
	move.l #0,%d0
.Lgt2_m:
	move.b (%a0),%d0
	move.b (0,%a1,%d0),(%a0)+
	sub.l #1,%d1
	bne .Lgt2_m
	lea GnRP,%a0
	move.l #0,%d0
	move.l #0,%d1
	move.l GnW,%d2
	move.l %d2,%d4
	sub.l #1,%d2
	move.l GnH,%d3
	sub.l #1,%d3
	move.l GnChunky,%a2
	LVO -1056                     ; WriteChunkyPixels
.Lgt2_ok:
	move.l #1,%d0
.Lgt2_ret:
	RESTALL
	rts

	.data
GnFile1:   .asciz "/skin.recipe"
GnFile2:   .asciz "skin.recipe"
CyberName: .asciz "cybergraphics.library"
; claves de la receta, en el orden de NewRec
GnKeys:
	.asciz "bar.top"
	.asciz "bar.bottom"
	.asciz "inactive.bar.top"
	.asciz "inactive.bar.bottom"
	.asciz "edge"
	.asciz "inactive.edge"
	.asciz "light"
	.asciz "inactive.light"
	.asciz "shade"
	.asciz "inactive.shade"
	.asciz "symbol"
	.asciz "inactive.symbol"
	.asciz "symbol.back"
	.asciz "inactive.symbol.back"
	.asciz "outline"
	.asciz "inactive.outline"
	.asciz "pressed.close"
	.asciz "pressed.depth"
	.asciz "pressed.zoom"
	.asciz "pressed.iconify"
	.asciz "knob.edge"
	.asciz "inactive.knob.edge"
	.asciz "knob.top"
	.asciz "knob.bottom"
	.asciz "pressed.knob.top"
	.asciz "pressed.knob.bottom"
	.asciz "inactive.knob.top"
	.asciz "inactive.knob.bottom"
	.p2align 2
GenDesc:   .long GenTab, GN_SLOTS, GN_IMGS, GK_BAR, 0
FrDesc:    .long FrTab, FR_SLOTS, FR_IMGS, GK_FRH, 0
ArDesc:    .long ArTab, AR_SLOTS, AR_IMGS, GK_SIZE, 0
; imagenes del banco que sustituye el motor: indice, tipo
GnBankTab:
	.long IDX_BAR, 0, 0, 1, 1, 2, 2, 3, IDX_ICONIFY, 4
	.long IDX_FRAMEH, GK_FRH, IDX_FRAMEV, GK_FRV, IDX_KNOBV, GK_KNV, IDX_KNOBH, GK_KNH
	.long 4, GK_SIZE, 5, GK_SIZE+1, 6, GK_SIZE+2, 7, GK_SIZE+3, 8, GK_SIZE+4, -1
GnArSz:    .long 0x120012, 0x120012, 0x120012, 0x120012, 0x120012

	.bss
	.p2align 2
	.set GNBUF, 2048
GenBuf:    .space GNBUF
NewRec:    .space GN_KEYS*4
GenPal:    .space GN_COLS*4
GenTab:    .space GN_SLOTS*GN_SIZE ; las tres tablas, seguidas
FrTab:     .space FR_SLOTS*FR_SIZE
ArTab:     .space AR_SLOTS*AR_SIZE
GenEnd:
GenNew:    .space 4
GenOn:     .space 4
GenTrue:   .space 4
GenPens:   .space 4
HOver:     .space 4
ArWant:    .space 4              ; lado de las flechas (0 = el de las imagenes)
WantAny:   .space 4              ; algo apuntado
WantHs:    .space 64             ; alturas de barra
WantTs:    .space 64             ; grosores
WantAs:    .space 16             ; flechas: ancho<<16|alto
	.set WANTSZ, 4+64+64+16
CyberBase: .space 4
GnChunky:  .space 4
GnH:       .space 4
GnW:       .space 4
GnFW:      .space 4
GnRP:      .space 104
	.text
