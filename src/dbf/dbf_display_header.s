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
.import version_flg
.import dbf_record_filter

; From fns.s
.import fn_recsize
.import fn_reccount
.import fn_lupdate
.import fn_dbf

;----------------------------------------------------------------------
;				exports
;----------------------------------------------------------------------
.export dbf_display_header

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
		dbf_version_msg:
			.asciiz "Database version      : "

		reccount_msg:
			.asciiz "Number of data records: "

		reclen_msg:
			.asciiz "Record length         : "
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
;	A: EOK
;	X,Y: modifiés
;
; Variables:
;	Modifiées:
;		-
;	Utilisées:
;		verion_flg
;		dbf_record_filter
; Sous-routines:
;	fn_dbf
;	fn_lupdate
;	display_date
;	fn_reccount
;	fn_recsize
;	prints
;	print
;	cputc
;	crlf
;	XDECIM
;	XWSTR0
;----------------------------------------------------------------------
.proc dbf_display_header
		prints	"Database file         : "
		jsr	fn_dbf
		.byte	$00, XWSTR0
		crlf

		print	dbf_version_msg
		prints	"dBase II"

;		lda	dbf_header+dbf3_header::version
;		and	#$7f
;		cmp	#$03
;		bcc	cont
		bit	version_flg
		bpl	cont

	dBase_III:
		cputc	'I'

	cont:
		crlf

		jsr	fn_lupdate
		jsr	display_date

		; Nb enregistrements
		print	reccount_msg

		; /!\ On ne prend que 2 octets sur les 4
		jsr	fn_reccount
		ldx	#$03
		.byte	$00, XDECIM
		crlf

		; Longueur enregistrement
		print	reclen_msg
		jsr	fn_recsize
		ldx	#$03
		.byte	$00, XDECIM
		crlf

		lda	dbf_record_filter
		beq	end
		prints	"Filter: "
		print	dbf_record_filter
		crlf

	end:
		crlf

		lda	#EOK
		rts
.endproc

;----------------------------------------------------------------------
;
; Entrée:
;	A: Day
;	X: Month
;	Y: Year
; Sortie:
;
; Variables:
;	Modifiées:
;		-
;	Utilisées:
;		-
; Sous-routines:
;	prints
;	cputc
;	XDECIM
;----------------------------------------------------------------------
.proc display_date
		sta	day+1
		stx	month+1
		sty	year+1

		prints	"Date of last update   : "
		; DD
	day:
		lda	#23
		ldy	#$00
		ldx	#$00
		.byte	$00, XDECIM
		cputc	'/'

		; MM
	month:
		lda	#10
		ldy	#$00
		ldx	#$00
		.byte	$00, XDECIM
		cputc	'/'

		; YY
	year:
		lda	#23
		adc	#$6c
		ldy	#$07
		bcc	disp_year

		iny

	disp_year:
		ldx	#$02
		.byte	$00, XDECIM
		crlf

		rts
.endproc

