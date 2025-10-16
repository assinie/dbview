
;----------------------------------------------------------------------
;			includes cc65
;----------------------------------------------------------------------
.feature string_escapes, loose_char_term

.include "telestrat.inc"
.include "fcntl.inc"
.include "errno.inc"
.include "stdio.inc"

.macpack longbranch

.ifndef XMAINARGS
XMAINARGS = $2C
XGETARGV = $2E
.endif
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
; From utils.s
.import TypeToStr

; From ndx.s
.import ndx_open

; From fns.s
.import fn_dbf
.import fn_field
.import fn_deleted
.import fn_lupdate
.import fn_reccount
.import fn_recsize

; From dbf.s
.import dbf_fd
.import field
.import recno

.import dbf_open
.import dbf_close
.import dbf_isopen
.import dbf_list
.import dbf_goto
.import dbf_goto_top
.import dbf_goto_bottom
.import dbf_skip
.import dbf_list_ndx
.import dbf_list_record
.import dbf_display_struct
.import dbf_display_record
.import dbf_display_header

.import dbf_display_fields
.import dbf_set_callback_list

.import dbf_get_field
.import dbf_display_field
.import fn_field_value
.import field_value

; From ndx.s
.import ndx_open
.import ndx_close
.import ndx_isopen
.import ndx_list
.import ndx_goto_top
.import ndx_goto_bottom
.import ndx_skip

; [ Pour debug
; From ndx
.import ndx_display_keys
.import ndx_set_callback
.import ndx_display_header

; From dbf
.import set_deleted
; ]

; From export
.import export_csv

;----------------------------------------------------------------------
;				exports
;----------------------------------------------------------------------
.export _main

;----------------------------------------------------------------------
;                       Segments vides
;----------------------------------------------------------------------
.segment "STARTUP"
.segment "INIT"
.segment "ONCE"

;----------------------------------------------------------------------
;			Defines / Constantes
;----------------------------------------------------------------------
VERSION = $20234001
.define PROGNAME "dbview"

.define KERNEL_XVALUES_PATH_FROM_FD $09
.define XVALUES $2d

.macro cpax dest
	; Comparaison non signée 16 bits (A=MSB)
	;	C=0 -> AX < dest
	;	C=1 -> AX >= dest
		cpx	dest
		sbc	dest+1


	;	C=0 -> AX < dest
	;	C=1 -> AX >= dest
	;	Z=1 -> AX == dest
		cmp	dest+1	; compare high bytes
		bne	@label
		cpy	dest	; compare low bytes
	@label:
.endmacro

.macro cpay dest
	; Comparaison non signée 16 bits (A=MSB)
	; Sortie:
	;	C=0 -> AY < dest
	;	C=1 -> AY >= dest
	cpy	dest
	sbc	dest+1
.endmacro

;----------------------------------------------------------------------
;				Variables
;----------------------------------------------------------------------
.pushseg
	.segment "ZEROPAGE"

	.segment "DATA"
		unsigned short _argv
		unsigned char _argc
		unsigned short argn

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
;	-
;----------------------------------------------------------------------
.if 0
	; Test BUG
	fic1:	.asciiz "REPERT.DBF"
	fic2:	.asciiz "NREPERT.ND"

	unsigned short fic1_fd
	unsigned short fic2_fd
	seek: .byte 00,$01,00,00
	ficx_fd: .byte $03, 00
.endif
.proc _main
	.if 0
		; Test BUG
		fopen	fic1, O_RDONLY
		sta	fic1_fd
		stx	fic1_fd+1
		eor	fic1_fd+1
		beq	errFopen

		fopen	fic2, O_RDONLY
		sta	fic2_fd
		stx	fic2_fd+1
		eor	fic2_fd+1
		beq	errFopen

	errFopen:
		fseek	fic1_fd, seek, #SEEK_SET
		crlf
		rts
	.endif
		crlf

	get_args:
		initmainargs _argv, _argc
		dec	_argc
		bne	main

		jsr	cmnd_version

		print	noarg_msg

		mfree	(_argv)

		rts

	main:
		getmainarg #1, (_argv)
		; AY: adresse du parametre
		jsr	dbf_open
		pha

		; [ Affiche l'entête (debug)
		jsr	dbf_display_header
		; ]

		dec	_argc
		beq	no_index

		getmainarg #2, (_argv)
		; AY: adresse du parametre
		jsr	ndx_open

		; Fichier ouvert?
		; cmp	#EOK
		; ...

	no_index:
		mfree	(_argv)

		pla
		cmp	#EOK
		beq	disp_records
		jmp	error

	disp_records:
		; SET DELETED OFF ($ff)
		lda	#$ff
		sta	set_deleted

		jsr	dbf_display_struct

		lda	#$00
		sta	recno
		sta	recno+1

		crlf

		prints	"Database list\r\n=============\r\n\n"
;		lda	#<export_csv
;		ldy	#>export_csv
;		lda	#<dbf_display_fields
;		ldy	#>dbf_display_fields
;		lda	#<dbf_display_record
;		ldy	#>dbf_display_record
		jsr	dbf_set_callback_list

		jsr	dbf_list
		crlf

		; Affiche le champ n°2
		prints	"Field  #2: "
		ldx	#$02
		jsr	fn_field
		cmp	#EOK
		bne	test_index

		print	field
		crlf

		; Enregistrement n°3 supprimé?
		prints	"\r\nGOTO 3\r\n"
		prints	"Record #3: "
		lda	#$03
		ldx	#$00
		jsr	dbf_goto
		cmp	#EOK
		bne	test_index

		jsr	fn_deleted
		bne	present

		prints	"deleted"
		jmp	test_index

	present:
		prints	"Ok"
		crlf
		crlf
		jsr	dbf_list_record
		crlf
		prints	"\r\nSKIP\r\n"
		jsr	dbf_skip
		jsr	dbf_list_record
		crlf

	.if 0
		; Affiche le champ 4 de cet enregistrement
		; Récupère le nom du champ, sa taille, son type et sa valeur
		prints	"get_field(4)\r\ndisplay\r\n"
		ldx	#$04
		jsr	dbf_get_field
		bcs	test_index

		print	field
		cputc	':'
		print	field_value
		crlf

		; La même chose en deux temps
		prints	"field(4)\r\ngetfield(4)\r\ndisplay\r\n"
		ldx	#$04
		jsr	fn_field
		print	field
		cputc	'='
		ldx	#$04
		jsr	fn_field_value
		print	field_value
		crlf

		; La même en une seule instruction
		; mais ne récupère pas la description du champ
		prints	"\r\ndbf_display_field(4)\r\n"
		ldx	#$04
		jsr	dbf_display_field
		crlf
	.endif
		prints	"GOTO TOP\r\n"
		jsr	dbf_goto_top
		jsr	dbf_list_record
		crlf
		prints	"GOTO BOTTOM\r\n"
		jsr	dbf_goto_bottom
		jsr	dbf_list_record
		crlf

	test_index:
		crlf
		crlf

		jsr	ndx_isopen
		bne	end

		; [ Pour debug
		prints	"Index header\r\n============\r\n"
		jsr	ndx_display_header
		crlf

		prints	"Index list\r\n==========\r\n"
		lda	#<ndx_display_keys
		ldy	#>ndx_display_keys
		jsr	ndx_set_callback
		jsr	ndx_list
		; ]

		prints	"\r\nDatabase sorted\r\n===============\r\n"
		jsr	dbf_list_ndx
		crlf

		prints	"GOTO TOP"
		jsr	ndx_goto_top
		jsr	dbf_list_record
		crlf

		prints	"SKIP"
		crlf
		jsr	ndx_skip
		jsr	dbf_list_record
		crlf

		prints	"GOTO BOTTOM\r\n"
		jsr	ndx_goto_bottom
		jsr	dbf_list_record
		crlf

	end:
		crlf
		jsr	dbf_close
		jsr	ndx_close
		ldx	#$00
		rts

	error:
		pha
		cmp	#ENOENT
		bne	err_format

		prints	"Open error: "
		jmp	exit

	err_format:
		cmp	#EINVAL
		bne	err_unknown

		prints	"Bad file format: "
		jmp	exit

	err_unknown:
		prints	"Unknown error: "

	exit:
		jsr	fn_dbf
		.byte	$00, XWSTR0
		crlf
		crlf
		pla
		ldx	#$00
		rts
.endproc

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
;	-
;----------------------------------------------------------------------
.proc cmnd_version
		.out   .sprintf("%s version %x.%x - %x.%x", PROGNAME, (::VERSION & $ff0)>>4, (::VERSION & $0f), ::VERSION >> 16, (::VERSION & $f000)>>12)

		prints	.sprintf("%s version %x.%x - %x.%x", PROGNAME, (::VERSION & $ff0)>>4, (::VERSION & $0f), ::VERSION >> 16, (::VERSION & $f000)>>12)
		crlf

		rts
.endproc

;----------------------------------------------------------------------
;			Chaines statiques
;----------------------------------------------------------------------
.pushseg
	.segment "RODATA"
		noarg_msg:
			.asciiz "Aucun argument\r\n"
.popseg
