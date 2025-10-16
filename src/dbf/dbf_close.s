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
.import nb_fields
.import recno
.import dbf_record_filter

;----------------------------------------------------------------------
;				exports
;----------------------------------------------------------------------
.export dbf_close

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
;	-
; Sortie:
;	A: EOK
;	XY: modifiés
;
; Variables:
;	Modifiées:
;		dbf_fd
;		dbf_header
;		nb_fields
;		recno
;
;	Utilisées:
;		-
; Sous-routines:
;	fclose
;----------------------------------------------------------------------
.proc dbf_close
		lda	dbf_fd
		ora	dbf_fd+1
		beq	end_ok

		fclose	(dbf_fd)

	end:
		lda	#$00
		sta	dbf_fd
		sta	dbf_fd+1

	end_ok:
		sta	nb_fields

		sta	recno
		sta	recno+1

		sta	reccount
		sta	reccount+1

		sta	dbf_record_filter

		lda	#EOK
		rts
.endproc

