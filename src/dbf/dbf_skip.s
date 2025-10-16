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
.import dbf_fd
.import dbf_header
.import recno
.import record
.import set_deleted

.import dbf_filter_callback

; From fns.lib
.import fn_deleted

;----------------------------------------------------------------------
;				exports
;----------------------------------------------------------------------
.export dbf_skip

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
; TODO: accepter un paramètre +n ou -n (défaut: +1)
; Entrée:
;
; Sortie:
;	A: code erreur (EOK, ERANGE, RIO)
;	X,Y: modifiés
;
; Variables:
;	Modifiées:
;		recno
;	Utilisées:
;		reccount
;		recsize
;		dbf_fd
; Sous-routines:
;	fread
;----------------------------------------------------------------------
.proc dbf_skip
		ldx	recno+1
		lda	recno

		cpx	reccount+1
		bcc	get
		bne	errorRange
		cmp	reccount
	;	beq	get
		beq	eof
		bcc	get

	errorRange:
		lda	#ERANGE
		; ldx	#$00
		rts

	get:
		fread	record, (recsize), 1 , dbf_fd
		cmp	recsize
		bne	error

		cpx	recsize+1
		bne	error

	;eof:
		inc	recno
		; bne	end
		bne	check
		inc	recno+1

		; [ Modif pour SET DELETED et SET FILTER
		; Enregistrement supprimé?
	check:
		jsr	fn_deleted
		bne	callback_filter

		; Doit-on sauter les enregistrements supprimés?
		lda	set_deleted
		beq	dbf_skip

	callback_filter:
		jsr	dbf_filter_callback
		beq	dbf_skip
		; ]

	end:
		lda	#EOK
		; ldx	#$00
		rts

		; [ Modif pour SET DELETED et SET FILTER
	eof:
		inc	recno
		bne	end
		inc	recno+1
		jmp	end

		; ]
	error:
		; prints	"Read error"
		; crlf
		lda	#EIO
		; ldx	#$00
		rts
.endproc

