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
.import dbf_name
.import dbf_fd
.import dbf_header
.import version_flg
.import recno
.import set_fields
.import dbf_record_filter

; From dbf_close.s
.import dbf_close

; From db2.s
.import dBaseII_struct

; From db3.s
.import dBaseIII_struct

.import dbf_display_header
.import _dbf_calc_offsets

; From dbf_list.s
.import dbf_set_callback_filter

;----------------------------------------------------------------------
;				exports
;----------------------------------------------------------------------
.export dbf_open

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
;	AY: pointeur nom de fichier
;
; Sortie:
;	A: code erreur (EOK, EINVAL, ENOENT)
;	X,Y: modifiés
;
; Variables:
;	Modifiées:
;		dbf_zptr
;		dbf_name
;		dbf_fd
;		dbf_header
;		version_flg
;
;	Utilisées:
;		-
; Sous-routines:
;	dBaseII_struct
;	dBaseIII_struct
;	dbf_display_header
;	dbf_close
;	fopen
;	fread
;	fclose
;----------------------------------------------------------------------
.proc dbf_open
		sta	dbf_zptr
		sty	dbf_zptr+1

		; On ferme la base
		jsr	dbf_close

		; SET FIELDS OFF
		lda	#$ff
		sta	set_fields

		; SET FILTER TO
		ldy	#$00
		sty	dbf_record_filter
		jsr	dbf_set_callback_filter

		ldy	#$ff
	loop:
		iny
		lda	(dbf_zptr),y
		sta	dbf_name,y
		bne	loop

;		mfree	(_argv)

;		lda	#<dbf_name
;		ldy	#>dbf_name
;		jsr	ndx_open
;		rts

		fopen	dbf_name, O_RDONLY
		sta	dbf_fd
		stx	dbf_fd+1
		eor	dbf_fd+1
		beq	errFopen

;		prints	"Database file         : "
;		jsr	fn_dbf
;		.byte	$00, XWSTR0
;		crlf

		fread	dbf_header, .sizeof(dbf2_header), 1 , dbf_fd

		lda	dbf_header+dbf3_header::version
		cmp	#$02
		bne	dBaseIII

		jsr	dBaseII_struct
		cmp	#EOK
		bne	errFormat

		ldx	#$00
		stx	version_flg

		; Mise à jour de la table des offsets
		jsr	_dbf_calc_offsets

		; [ Affiche l'entête (debug)
		; jsr	dbf_display_header
		; lda	#EOK
		; ]
		rts

	dBaseIII:
		and	#$7f
		cmp	#$03
		bne	errFormat

		jsr	dBaseIII_struct
		cmp	#EOK
		bne	errFormat

		ldx	#$80
		stx	version_flg

		; Mise à jour de la table des offsets
		jsr	_dbf_calc_offsets

		; [ Affiche l'entête (debug)
		; jsr	dbf_display_header
		; lda	#EOK
		; ]
		rts

	errFormat:
		fclose	(dbf_fd)

		;prints	"Bad file format: "
		;jsr	fn_dbf

		lda	#EINVAL
		rts

	errFopen:
		;prints	"Open error: "
		;jsr	fn_dbf
		;crlf

		lda	#ENOENT
		rts
.endproc

