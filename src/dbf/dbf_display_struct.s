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
.export dbf_display_struct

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
.proc dbf_display_struct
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
		; prints	"Field  Field name  Type       Width    Dec"
		prints	"Field  Field name  Type  Width  Dec"
		crlf

		; Caractère pour la justification: ' '
		lda	DEFAFF
		pha
		lda	#' '
		sta	DEFAFF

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
		lda	fieldno
		ldy	#$00
		ldx	#$03
		.byte	$00, XDECIM
		cputc	' '

		ldy	#$00
		ldx	#$00
	loop:
		lda	(dbf_zptr),y
		; [ remplace  \00 par un espace (pour alignement de l'affichage)
		bne	@next
		lda	#' '
		dey
	@next:
		; ]
		; [ si pas de remplacement des \00
		; beq	set_field
		; ]

		sta	field,x
		iny
		inx
		cpx	#$0b
		bne	loop

	set_field:
		ldx	#' '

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
		beq	field_flg

		ldx	#'>'

	field_flg:
		txa
		cputc

	field_name:
		print	field
		cputc	' '

	field_type:
		ldy	#dbf3_field_desc::type
		lda	(dbf_zptr),y
		pha
		cputc
		prints	"     "

	field_length:
		ldy	#dbf2_field_desc::len
		bit	version_flg
		bpl	fld_len

		ldy	#dbf3_field_desc::len

	fld_len:
		lda	(dbf_zptr),y
		ldy	#$00
		ldx	#$03
		.byte	$00, XDECIM
		cputc	' '
		cputc	' '

	field_decim:
		pla
		cmp	#'N'
		bne	endloop

		ldy	#dbf2_field_desc::decimal
		bit	version_flg
		bpl	fld_decim

		ldy	#dbf3_field_desc::decimal

	fld_decim:
		lda	(dbf_zptr),y
		ldy	#$00
		ldx	#$01
		.byte	$00, XDECIM

	endloop:
		crlf

		; Dernier champ atteint?
		lda	fieldno
		cmp	nb_fields
		beq	end
		inc	fieldno

		jsr	StopOrCont
		bcs	end

		lda	#.sizeof(dbf2_field_desc)
		bit	version_flg
		bpl	adjust

		asl

	adjust:
		; clc inutile, ici C=0 à cause du jsr StopOrCont
		; clc
		adc	dbf_zptr
		sta	dbf_zptr
		bcc	again
		inc	dbf_zptr+1
		; bcs	disp_field
	again:
		jmp	disp_field

	end:
		; Restaure DEFAFF
		pla
		sta	DEFAFF

		lda	#EOK
		rts
.endproc

