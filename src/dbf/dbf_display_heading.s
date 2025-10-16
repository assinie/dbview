;----------------------------------------------------------------------
;			includes cc65
;----------------------------------------------------------------------
.feature string_escapes, loose_char_term

.include "telestrat.inc"
.include "errno.inc"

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
.import field
.import nb_fields
.import dbf_fd
.import dbf_header
.import dbf_struct
.import version_flg
.import set_fields

; From orix.lib
.import StopOrCont

;----------------------------------------------------------------------
;				exports
;----------------------------------------------------------------------
.export dbf_display_headings

;----------------------------------------------------------------------
;			Defines / Constantes
;----------------------------------------------------------------------

;----------------------------------------------------------------------
;				Variables
;----------------------------------------------------------------------
.pushseg
	.segment "ZEROPAGE"

	.segment "DATA"
		unsigned char fieldno
		unsigned char field_len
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
;	A: code erreur (EOK)
;	X,Y: modifiés
;
; Variables:
;	Modifiées:
;		dbf_zptr
;		version_flg
;		fieldno
;		field
;
;	Utilisées:
;		dbf_fd
;		nb_fields
;		dbf_header
;		dbf_struct
;		version_flg
;
; Sous-routines:
;	StopOrCont
;	cputc
;	print
;	crlf
;	XDECIM
;----------------------------------------------------------------------
.proc dbf_display_headings
		lda	dbf_fd
		ora	dbf_fd+1
		beq	error

		lda	nb_fields
		bne	display_struct

	error:
		lda	#ENOENT
		rts

	display_struct:
		; En-tête
		prints	"Record# "

		lda	#<dbf_struct
		sta	dbf_zptr
		lda	#>dbf_struct
		sta	dbf_zptr+1

;		; Place b0 dans b7 => 0->dBase II, 1->dBase III
;		lda	dbf_header+dbf3_header::version
;		ror
;		ror
;		sta	version_flg

		lda	#$01
		sta	fieldno

	disp_field:

	set_field:
		; [ dBase: si SET FIELDS OFF on n'affiche pas la sélection '>'
		;   supprimer les 2 lignes suivantes si on veut afficher les
		;   champs sélectionnées dans tous les cas
		lda	set_fields
		bne	field_flg
		; ]

		bit	version_flg
		bpl	field_flg

		ldy	#dbf3_field_desc::set_field
		lda	(dbf_zptr),y
		beq	endloop

		; Champ visible
	field_flg:
		ldy	#$00
	loop:
		lda	(dbf_zptr),y
		sta	field,y
		beq	field_name

		cmp	#' '
		beq	field_name

		iny
		cpy	#$0b
		bne	loop


	field_name:
		lda	#$00
		sta	field,y

		iny
		tya

	field_length:
		ldy	#dbf2_field_desc::len
		bit	version_flg
		bpl	fld_len

		ldy	#dbf3_field_desc::len

	fld_len:
		sec
		sbc	(dbf_zptr),y
		sta	field_len

		; Si résultat >=, len(field_name) >= len(field_value)
		; Sinon, il faut ajouter des ' ' après le nom du champ

		php

	print_field:
		cputc	' '
		print	field

		plp
		bcs	endloop

		; field_len contient une valeur négative
	loop_space:
		cputc	' '
		inc	field_len
		bne	loop_space

	endloop:
		; Dernier champ atteint?
		lda	fieldno
		cmp	nb_fields
		beq	end
		inc	fieldno

		lda	#.sizeof(dbf2_field_desc)
		bit	version_flg
		bpl	adjust

		asl

	adjust:
		clc
		adc	dbf_zptr
		sta	dbf_zptr
	;	bcc	again
		bcc	disp_field
		inc	dbf_zptr+1
		bcs	disp_field
	;again:
	;	jmp	disp_field

	end:
		crlf
		lda	#EOK
		rts
.endproc

