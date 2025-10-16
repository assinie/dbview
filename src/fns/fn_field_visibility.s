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
.importzp fn_zptr
.import field_value
.import nb_fields
.import recno
.import set_fields

; From fns
.import fn_deleted
.import fn_field_value
.import fn_field_desc

;----------------------------------------------------------------------
;				exports
;----------------------------------------------------------------------
.export fn_field_visibility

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
;	- X: numéro du champs
;
; Sortie:
;	A: inchangé
;	X: inchangé
;	Y: inchangé
;	Z: 0-> champ visible, 1-> champ invisible
;
; Variables:
;	Modifiées:
;		- fn_zptr
;	Utilisées:
;		- set_fields
; Sous-routines:
;	- fn_fields_desc
;----------------------------------------------------------------------
.proc fn_field_visibility
		sta	save_a+1
		stx	save_x+1
		sty	save_y+1

		; SET FIELDS ON?
		lda	set_fields
		bne	end

		; Ici SET FIELDS ON
		; Champ visible?
		jsr	fn_field_desc
		ldy	#dbf3_field_desc::set_field
		lda	(fn_zptr),y
		; beq	skip
		; Ici
		;     Z=1 si champ invisible
		;     Z=0 si champ visible

	end:
		; Si arrivé par le test SET FIELDS ON
		; Z=0: SET FIELDS OFF
		php

	save_a:
		lda	#$ff
	save_x:
		ldx	#$ff
	save_y:
		ldy	#$ff

		plp
		rts
.endproc

