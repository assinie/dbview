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

;----------------------------------------------------------------------
;				exports
;----------------------------------------------------------------------
.export fn_field_desc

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
.proc fn_field_desc
		cpx	#$00
		beq	error

		cpx	nb_fields
		bcc	ok
		bne	error
	ok:

		dex
		txa

		ldx	#$00
		stx	fn_zptr+1

		ldx	dbf_header+dbf2_header::version

		; 16 octets par champ pour dBaseII
		; *2
		asl
		rol	fn_zptr+1
		; *4
		asl
		rol	fn_zptr+1
		; *8
		asl
		rol	fn_zptr+1
		; *16
		asl
		rol	fn_zptr+1

		cpx	#$03
		bcc	dBaseII

	dBaseIII:
		; 32 octets par champ pour dBaseIII
		; *32
		asl
		rol	fn_zptr+1

	dBaseII:
		; clc inutile, C=0
		adc	#<dbf_struct
		sta	fn_zptr
		tax

		lda	#>dbf_struct
		adc	fn_zptr+1
		sta	fn_zptr+1
		tay

		lda	#EOK
		rts

	error:
		lda	#ERANGE
		rts
.endproc
