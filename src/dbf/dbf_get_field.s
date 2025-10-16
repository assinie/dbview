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
.importzp dbf_zptr

.import version_flg

.import fn_field_value
.import fn_field

;----------------------------------------------------------------------
;				exports
;----------------------------------------------------------------------
.export dbf_get_field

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
;	A: type du champ
;	Y: longueur du champ
;	X: inchangé
;	C: 0-> trouvé, 1-> non trouvé
;	field: nom du champ
;	field_value: donnée
;
; Variables:
;	Modifiées:
;		dbf_zptr
;		field
;		field_value
;
;	Utilisées:
;		-
; Sous-routines:
;	fn_field
;	fn_field_value
;----------------------------------------------------------------------
.proc dbf_get_field
		stx	field_num+1

		; Récupère le nom du champ
		jsr	fn_field
		cmp	#EOK
		bne	error

	field_num:
		ldx	#$ff
		jsr	fn_field_value

	end:
		rts

	error:
		sec
		rts
.endproc


