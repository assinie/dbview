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
.import field_value
.import nb_fields
.import recno

; From fns
.import fn_deleted
.import fn_field_value
.import fn_field_desc
.import fn_field_visibility

;----------------------------------------------------------------------
;				exports
;----------------------------------------------------------------------
.export dbf_list_record

;----------------------------------------------------------------------
;			Defines / Constantes
;----------------------------------------------------------------------

;----------------------------------------------------------------------
;				Variables
;----------------------------------------------------------------------
.pushseg
	.segment "ZEROPAGE"

	.segment "DATA"
		unsigned char cur_field_num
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
;		DEFAFF
;		cur_field_num
;	Utilisées:
;		recno
;		nb_fields
;		field_value
; Sous-routines:
;	fn_deleted
;	fn_field_value
;	print
;	print_int
;	cputc
;	crlf
;----------------------------------------------------------------------
;
;----------------------------------------------------------------------
.proc dbf_list_record
		lda	DEFAFF
		sta	defaff_save+1
		lda	#'0'
		sta	DEFAFF

		lda	nb_fields
		beq	empty

;		prints	"\x1bBRecord #"
;		print_int	(recno),1
;		jsr	fn_deleted
;		beq	_crlf
;
;		prints	" (deleted)"
;	_crlf:
;		crlf

		cputc	' '
		cputc	' '

		; Ne pas afficher recno si LIST OFF
		; [
		print_int	(recno),3
		cputc	' '
		; ]

		; fn_deleted revient avec A='*' ou ' '
		jsr	fn_deleted
		; beq	disp_fields
		; lda	#'*'
		cputc

	disp_fields:
		ldx	#$00
	loop:
		inx
		stx	cur_field_num

		; [ Gestion SET FIELDS
		jsr	fn_field_visibility
		bne	disp

		; Aucun registre mofidifié par fn_field_visibility

		; Champ suivant
		; ldx	cur_field_num
		cpx	nb_fields
		bne	loop
		beq	end
		; ]

	disp:
		; ldx	cur_field_num
		jsr	fn_field_value
		print	field_value

	next:
		ldx	cur_field_num
		cpx	nb_fields
		beq	end

		cputc	' '
		ldx	cur_field_num
		bne	loop

	end:
		crlf

	empty:
	defaff_save:
		lda	#$ff
		sta	DEFAFF
		rts
.endproc

