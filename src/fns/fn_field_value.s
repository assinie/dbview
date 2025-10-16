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
.import record
.import field_value
.import version_flg

.import fieldno_to_offset
.import fn_field_desc

; From fns.s
.importzp fn_zptr

;----------------------------------------------------------------------
;				exports
;----------------------------------------------------------------------
.export fn_field_value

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
;	X: numéro du champ
;	C: 0-> trouvé, 1-> non trouvé
;	fn_zptr: pointeur vers la donnée
;	field_value: donnée
;
; Variables:
;	Modifiées:
;		fn_zptr
;		field_value
;
;	Utilisées:
;		-
; Sous-routines:
;	fieldno_to_offset
;----------------------------------------------------------------------
.proc fn_field_value
		stx	field_num+1

		jsr	fn_field_desc
		cmp	#EOK
		bne	error

		ldy	#dbf3_field_desc::type
		lda	(fn_zptr),y
		sta	get_type+1

		; Offset pour la longueur du champ
		ldy	#dbf2_field_desc::len
		bit	version_flg
		bpl	get_len
		ldy	#dbf3_field_desc::len

	get_len:
		; Récupère la longueur du champ
		lda	(fn_zptr),y
		sta	get_value+1

		; Offset dans l'enregistrement
	field_num:
		ldx	#$ff
		jsr	fieldno_to_offset
		bcs	error

		adc	#<record
		sta	fn_zptr
		tya
		adc	#>record
		sta	fn_zptr+1

	get_value:
		ldy	#$ff

		; Marqueur de fin
		lda	#$00
		sta	field_value,y

	loop:
		dey
		lda	(fn_zptr),y
		sta	field_value,y
		cpy	#$00
		bne	loop
	end:
		; A: type du champ
		; Y: longueur du champ
		; X: numéro du champ

		; Longueur du champ
		ldy	get_value+1

		; Type
	get_type:
		lda	#$ff

		; Numéro du champ
		ldx	field_num+1

		clc
		rts

	error:
		sec
		rts
.endproc

