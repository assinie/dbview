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

.import dbf_struct
.import nb_fields
.import version_flg

;----------------------------------------------------------------------
;				exports
;----------------------------------------------------------------------
.export fieldno_to_offset
.export _dbf_calc_offsets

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
		unsigned short field_offset_tbl[MAX_FIELD]
		unsigned short offset

.popseg

;----------------------------------------------------------------------
;			Programme principal
;----------------------------------------------------------------------
.segment "CODE"

;----------------------------------------------------------------------
;
; Entrée:
;	-
;
; Sortie:
;	A: modifié
;	X: nb_fields
;	Y: dbfx_field_desc::len
;
; Variables:
;	Modifiées:
;		dbf_zptr
;		field_value
;		field_offset_tbl
;		offset
;
;	Utilisées:
;		-
; Sous-routines:
;	-
;----------------------------------------------------------------------
.proc _dbf_calc_offsets
		; Offset pour le premier champ: 01 (saute le flag deleted)
		ldx	#$01
		stx	offset
		stx	field_offset_tbl
		dex
		stx	offset+1
		stx	field_offset_tbl+MAX_FIELD

		lda	#<dbf_struct
		sta	dbf_zptr
		lda	#>dbf_struct
		sta	dbf_zptr+1

		; Nombre de champs < 2?
		ldx	nb_fields
		cpx	#$02
		bcc	end

		; Champ = 0 => offset = 0
		; Donc on commence avec l'offset du deuxième champ
		ldx	#$01

		ldy	#dbf2_field_desc::len
		bit	version_flg
		bpl	ok2

		ldy	#dbf3_field_desc::len

	ok2:
		sty	loop+1

	loop:
		ldy	#$ff
		clc
		lda	(dbf_zptr),y
		adc	offset
		sta	offset
		bcc	ok3

		inc	offset+1

	ok3:
		sta	field_offset_tbl,x
		lda	offset+1
		sta	field_offset_tbl+MAX_FIELD,x

		inx
		cpx	nb_fields
		bcs	end

		lda	#.sizeof(dbf2_field_desc)
		bit	version_flg
		bpl	ok4

		lda	#.sizeof(dbf3_field_desc)

	ok4:
		clc
		adc	dbf_zptr
		sta	dbf_zptr
		bcc	loop

		inc	dbf_zptr+1
		bcs	loop

	end:
		rts
.endproc

;----------------------------------------------------------------------
;
; Entrée:
;	X: numéro du champs (base = 1 comme fn_field)
;
; Sortie:
;	AY: offset du champ dans l'enregistrement (field_record_offset)
;	X: inchangé
;	C: 0 -> Ok, 1 -> numéro de champ incorrect
;
; Variables:
;	Modifiées:
;		-
;	Utilisées:
;		field_offset_tbl
;
; Sous-routines:
;	-
;----------------------------------------------------------------------
.proc fieldno_to_offset

		cpx	#$00
		beq	error

		cpx	nb_fields
		bcc	ok

		bne	error

	ok:
		dex

		lda	field_offset_tbl,x
		ldy	field_offset_tbl+MAX_FIELD,x

	end:
		inx
		clc
		rts

	error:
		sec
		rts
.endproc
