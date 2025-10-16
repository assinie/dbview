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
.import recno

; From ndx.s
.importzp ndx_zptr

.import ndx_prev_keynode
.import ndx_header
.import ndx_key
.import _ndx_decimal
.import _ndx_format

; From orix.lib
.import StopOrCont

;----------------------------------------------------------------------
;				exports
;----------------------------------------------------------------------
.export ndx_display_keys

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
; Pour debug
;
; Entrée:
;	AX: numéro de l'enregistrement
;	Y: offset de la clé dans ndx_node
;
; Sortie:
;	C: 1-> Ctrl+C
;
; Variables:
;	Modifiées:
;		_ndx_format
;		_ndx_decimal
;		ndx_key
;	Utilisées:
;		ndx_header
;		ndx_zptr
;		ndx_prev_keynode
;		recno
; Sous-routines:
;	StopOrCont
;	print
;	print_int
;	cputc
;	crlf
;----------------------------------------------------------------------
.proc ndx_display_keys
;		iny

		; recno
		; (Fait par ndx_list)
;		lda	(ndx_zptr),y
;		sta	recno
;		iny
;		lda	(ndx_zptr),y
;		sta	recno+1
;		iny

		; Copie de la clé
		lda	ndx_header+idx_header::key_type
		beq	key_alpha

		; Clé en BCD
	key_num:
		; Format: ND
		; [ Si on gère l'ajout du '.' décimal pendant la lecture
		;   sinon il faudra le faire à l'affichage
		lda	(ndx_zptr),y
		sta	_ndx_format
		and	#$0f
		sta	_ndx_decimal
		; ]
		iny

		ldx	#$00
	loop_num:
		lda	(ndx_zptr),y

		pha
		lsr
		lsr
		lsr
		lsr
		ora	#'0'
		sta	ndx_key,x

		; [ Si on gère l'ajout du '.' décimal pendant la lecture
		;   sinon il faudra le faire à l'affichage
		cpx	_ndx_decimal
		bne	@skip1

		inx
		lda	#'.'
		sta	ndx_key,x

	@skip1:
		; ]
		inx
		pla
		and	#$0f
		ora	#$30
		sta	ndx_key,x

		; [ Si on gère l'ajout du '.' décimal pendant la lecture
		;   sinon il faudra le faire à l'affichage
		cpx	_ndx_decimal
		bne	@skip2

		inx
		lda	#'.'
		sta	ndx_key,x

	@skip2:
		; ]
		inx
		iny
		cpy	ndx_header+idx_header::key_size
		bne	loop_num
		beq	eot

		; Clé Alpha
	key_alpha:
		ldx	#$00
	loop_alpha:
		lda	(ndx_zptr),y
		sta	ndx_key,x
		inx
		iny
		cpy	ndx_header+idx_header::key_size
		bne	loop_alpha

		; Ajoute un \00 à la fin de la clé
	eot:
		lda	#$00
		sta	ndx_key,x

		; Ajuste le pointeur
		; Fait par ndx_list
;		clc
;		tya
;		adc	ndx_zptr
;		sta	ndx_zptr
;		lda	#$00
;		adc	ndx_zptr+1
;		sta	ndx_zptr+1

		; [ Si le '.' décimal est déjà à sa place
		lda	ndx_header+idx_header::key_type
		beq	disp_key

		; Raccourci la taille de la clé en fonction de son format
		; /!\ À faire uniquement si le '.' décimal à été placé pendant
		;     la lecture de la clé
		lda	_ndx_format
		lsr
		lsr
		lsr
		lsr
		; clc
		adc	_ndx_decimal
		tax
		lda	#$00
		sta	ndx_key,x
		; ]

	disp_key:
		print_int	(ndx_prev_keynode),1
		cputc	' '
		print_int	(recno),1
		cputc	' '
		print	ndx_key
		crlf

;		jsr	StopOrCont

		rts
.endproc


