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
.import dbf_header
.import dbf_struct
.import nb_fields
.import field

; From fns.s
.importzp fn_zptr

.import fn_field_desc

;----------------------------------------------------------------------
;				exports
;----------------------------------------------------------------------
.export fn_field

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
;	X: numéro de champ
;	field: nom du champ
;
; Sortie:
;	A: code ereur (EOK, ERANGE)
;	XY: fn_zptr (X=LSB)
;	fn_zptr: pointeur vers dbfx_field_desc
;
; Variables:
;	Modifiées:
;		fn_zptr
;		field
;
;	Utilisées:
;		nb_fields
;		dbf_header
;		dbf_struct
;
; Sous-routines:
;	-
;----------------------------------------------------------------------
.proc fn_field
		jsr	fn_field_desc
		cmp	#EOK
		bne	error

		; Ici (fn_zptr),y => début description du champ
		ldy	#$00

		; Copie le nom du champs dans field
		ldx	#$00
		stx	field+11

	loop:
		lda	(fn_zptr),y
		; [ remplace  \00 par un espace (pour alignement de l'affichage)
		bne	@next
		lda	#' '
		;   on reste sur le \00 (dBase III ne complète pas avec des \00
		;   mais met simplement un seul \00 à la fin du nom
		dey
	@next:
		; ]

		sta	field,x
		; [ si pas de remplacement des \00
		; beq	field_type
		; ]
		iny
		inx
		cpx	#$0b
		bne	loop

		lda	#EOK
		ldx	fn_zptr
		ldy	fn_zptr+1
		rts

	error:
		lda	#ERANGE
		ldx	#$00
		rts
.endproc
