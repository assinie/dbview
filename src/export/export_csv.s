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

; From fns
.import fn_field_value

;----------------------------------------------------------------------
;				exports
;----------------------------------------------------------------------
.export export_csv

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
;		dbf_zptr
;		field
;		field_value
;		cur_field_num
;	Utilisées:
;		dbf_header
;		dbf_struct
;		record
;		nb_fields
; Sous-routines:
;	print
;	cputc
;----------------------------------------------------------------------
; TODO: Optimiser
;----------------------------------------------------------------------
.proc export_csv
		lda	nb_fields
		beq	empty

		ldx	#$00
	loop:
		inx
		stx	cur_field_num
		jsr	fn_field_value
		cmp	#'C'
		php
		bne	disp_value

		cputc	'"'

	disp_value:
		print	field_value
		plp
		bne	save_x
		cputc	'"'

	save_x:
		ldx	cur_field_num
		cpx	nb_fields
		beq	end

		cputc	','
		ldx	cur_field_num
		bne	loop

	end:
		crlf

	empty:
		rts

	; Version plus rapide?
	.if 0
			; C=1: version >=3
			lda	dbf_header
			cmp	#$03
			php

			lda	#<dbf_struct
	;		sta	loop+1
			sta	disp_value+1
			lda	#>dbf_struct
	;		sta	loop+2
			sta	disp_value+2

			; record+1 pour sauter le flag deteletd
			lda	#<(record+1)
			sta	dbf_zptr
			lda	#>(record+1)
			sta	dbf_zptr+1

			lda	nb_fields
			beq	end
			sta	cur_field_num

		disp_field:
	;		ldy	#$00
	;		sty	field+11
	;		ldx	#$00
	;	loop:
	;		lda	dbf_struct,x
	;		bne	putc
	;		lda	#' '
	;		dex
	;	putc:
	;		; Dernier champ atteint?
	;		cmp	#$0d
	;		beq	end

	;		sta	field,y
	;		inx
	;		iny
	;		cpy	#11
	;		bne	loop

	;		print	field
	;		cputc	':'
	;		cputc	' '

			plp
			php
			bcs	@dBaseIII

			ldx	#dbf2_field_desc::len
			bcc	disp_value

		@dBaseIII:
			ldx	#dbf3_field_desc::len

		disp_value:
			; Longueur nulle?
			ldy	dbf_struct,x
			beq	next

			; Sauvegarde la longueur de champs dans X et Y
			sty	save_x+1

			; Marqueur de fin
			lda	#$00
			sta	field_value,y

		loop1:
			dey
			lda	(dbf_zptr),y
			sta	field_value,y
			cpy	#$00
			bne	loop1

			print	field_value
	;		crlf
	;		cputc	','

		next:
			dec	cur_field_num
			beq	end

			cputc	','

			plp
			php
			bcs	@dBaseIII
			lda	#.sizeof(dbf2_field_desc)
			bcc	update_ptr

		@dBaseIII:
			lda	#.sizeof(dbf3_field_desc)

		update_ptr:
			; Mise à jour pointeur dans la structure
			clc
			adc	disp_value+1
			sta	disp_value+1
	;		sta	loop+1
	;		lda	#$00
	;		adc	disp_value+2
	;		sta	disp_value+2
	;		sta	loop+2
			bcc	save_x
			inc	disp_value+2
	;		inc	loop+2

		save_x:
			lda	#$ff
			adc	dbf_zptr
			sta	dbf_zptr
	;		lda	#$00
	;		adc	dbf_zptr+1
	;		sta	dbf_zptr+1
	;		; En principe dbf_zptr+1 ne peut pas être nul
	;		bne	disp_field
			bcc	disp_field
			inc	dbf_zptr+1
			bne	disp_field

		end:
			plp

			crlf
			rts
	.endif
.endproc

