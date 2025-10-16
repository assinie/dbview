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
;.importzp dbf_zptr
.importzp fn_zptr
.import set_fields

.import version_flg

; From fns.lib
.import fn_field_desc


;----------------------------------------------------------------------
;				exports
;----------------------------------------------------------------------
.export dbf_set_fields
.export dbf_set_fields_all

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
;	X: numéro du champs (base = 1 comme fn_field)
;
; Sortie:
;	A: code erreur (EOK, ENOENT, EINVAL)
;	Y: modifié
;	X:
;	C: 0-> trouvé, 1-> non trouvé
;
; Variables:
;	Modifiées:
;		dbf_zptr
;		field
;		field_value
;
;	Utilisées:
;		- version_flg
; Sous-routines:
;	fn_field_desc
;
;----------------------------------------------------------------------
.proc dbf_set_fields
		bit	version_flg
		bpl	error_dBaseII

		cpx	#$00
		beq	fields_off

		cpx	#$ff
		beq	fields_on

		; Récupère la descritption du champ
		jsr	fn_field_desc
		cmp	#EOK
		bne	error


		lda	#'>'
		ldy	#dbf3_field_desc::set_field
		sta	(fn_zptr),y

		; SET FIELDS On
	fields_on:
		lda	#$00

	end:
		sta	set_fields

		lda	#EOK
		clc
		rts

	error_dBaseII:
		lda	#EINVAL
		bne	err_end

	error:
		lda	#ENOENT
	err_end:
		sec
		rts

	fields_off:
		lda	#$ff
		bne	end
.endproc

;----------------------------------------------------------------------
;
; Entrée:
;	-
;
; Sortie:
;	A: code erreur (EOK, ENOENT, EINVAL)
;	X:
;	Y:
;
; Variables:
;	Modifiées:
;		-
;
;	Utilisées:
;		-
; Sous-routines:
;	-
;
;----------------------------------------------------------------------
.proc dbf_set_fields_all
		bit	version_flg
		bpl	error_dBaseII

		ldx	#$00
	loop:
		inx
		stx	save_x+1

		jsr	fn_field_desc
		cmp	#EOK
		bne	end

		; lda	#$00
		ldy	#dbf3_field_desc::set_field
		sta	(fn_zptr),y

	save_x:
		ldx	#$ff
		bne	loop

	end:
		;DBF: set_fields flag to OFF
		lda	#$ff
		sta	set_fields

		lda	#EOK
		rts

	error_dBaseII:
		lda	#EINVAL
		bne	err_end

	error:
		lda	#ENOENT
	err_end:
		sec
		rts
.endproc
