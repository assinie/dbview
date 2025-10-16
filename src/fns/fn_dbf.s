;----------------------------------------------------------------------
;			includes cc65
;----------------------------------------------------------------------
.feature string_escapes, loose_char_term

.include "telestrat.inc"
.include "fcntl.inc"
.include "errno.inc"
.include "stdio.inc"

;----------------------------------------------------------------------
;			includes SDK
;----------------------------------------------------------------------
.include "SDK.mac"
.include "types.mac"

;----------------------------------------------------------------------
;			include application
;----------------------------------------------------------------------
.include "include/struct.inc"

;----------------------------------------------------------------------
;				imports
;----------------------------------------------------------------------
; From dbf.s
.import dbf_name

; From fns.s
.importzp fn_zptr

;----------------------------------------------------------------------
;				exports
;----------------------------------------------------------------------
.export fn_dbf

;----------------------------------------------------------------------
;                       Segments vides
;----------------------------------------------------------------------

;----------------------------------------------------------------------
;			Defines / Constantes
;----------------------------------------------------------------------

;----------------------------------------------------------------------
;				Variables
;----------------------------------------------------------------------
.pushseg
	.segment "ZEROPAGE"

	.segment "DATA"
.popseg

;----------------------------------------------------------------------
;			Programme principal
;----------------------------------------------------------------------
.segment "CODE"


;----------------------------------------------------------------------
;
; Entrée:
;	-
; Sortie:
;	- AY: adresse du nom du fichier
;
; Variables:
;	Modifiées:
;		-
;	Utilisées:
;		- dbf_name
; Sous-routines:
;	- basename
;----------------------------------------------------------------------
.proc fn_dbf
;		print	dbf_name

		lda	#<dbf_name
		ldy	#>dbf_name

;		ldx	#KERNEL_XVALUES_PATH_FROM_FD
;		ldy	fp
;		.byte	$00, XVALUES

		jsr	basename
	;	.byte	$00, XWSTR0
	;	crlf
		rts
.endproc

;----------------------------------------------------------------------
;
; Entrée:
;	AY: adresse du nom de fichier (A=LSB)
;
; Sortie:
;	AY: adresse basename(file)
;	X : inchangé
;
; Variables:
;	Modifiées:
;		zptr
;	Utilisées:
;		-
; Sous-routines:
;	-
;----------------------------------------------------------------------
.proc basename
		sta	fn_zptr
		sty	fn_zptr+1
		ldy	#$ff
	loop:
		iny
		lda	(fn_zptr),y
		bne	loop

	loop2:
		cpy	#$00
		beq	end
		dey

		lda	(fn_zptr),y
		cmp	#'/'
		bne	loop2

		iny

	end:
		; Ici Y = offset de basename(file)

		; On calcule l'adresse du nom du fichier
		clc
		tya
		adc	fn_zptr
		pha

		; tay
		lda	fn_zptr+1
		adc	#$00
		tay

		pla
		rts
.endproc

