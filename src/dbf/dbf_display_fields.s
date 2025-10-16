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

;.import version_flg
;.import dbf_struct
;.import nb_fields
;.import dbf_header
.import field
.import field_value
;.import record
.import dbf_get_field

; From fns.s
;.import fn_field
;.import fn_field_value

;----------------------------------------------------------------------
;				exports
;----------------------------------------------------------------------
.export dbf_display_fields
.export dbf_display_field

;----------------------------------------------------------------------
;			Defines / Constantes
;----------------------------------------------------------------------

;----------------------------------------------------------------------
;				Variables
;----------------------------------------------------------------------
.pushseg
	.segment "ZEROPAGE"

	.segment "DATA"
		; unsigned char set_field[MAX_FIELD]

.popseg

;----------------------------------------------------------------------
;			Chaines statiques
;----------------------------------------------------------------------
.pushseg
	.segment "RODATA"

.popseg

;----------------------------------------------------------------------
;			Programme principal
;----------------------------------------------------------------------
.segment "CODE"

;----------------------------------------------------------------------
;
; Entrée:
;
; Sortie:
;
; Variables:
;	Modifiées:
;		-
;	Utilisées:
;		-
; Sous-routines:
;	display_field
;----------------------------------------------------------------------
.proc dbf_display_fields
		; Prendre la liste set_field
		;	appeler dbf_get_field
		;	appeler la routine de callback

		; Champ n°3
		ldx	#$03
		jsr	dbf_display_field
		cmp	#EOK
		bne	end

		; Champ n°1
		ldx	#$01
		jsr	dbf_display_field

		crlf
	end:
		rts
.endproc

;----------------------------------------------------------------------
;
; Entrée:
;	X: numéro du champ
;
; Sortie:
;	A: code erreur
;	X,Y: modifiés
;
; Variables:
;	Modifiées:
;		dbf_zptr
;		field_value
;	Utilisées:
;		dbf_header
;		version_flg
;		field
;		record
; Sous-routines:
;	fn_field
;	fieldname_to_offset
;	print
;	crlf
;----------------------------------------------------------------------
.proc dbf_display_field
		jsr	dbf_get_field
		bcs	error

		print	field
		cputc	':'
		print	field_value
		crlf

		lda	#EOK
		rts
	error:
		lda	#ERANGE
		rts
.endproc
