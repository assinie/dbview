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
.import recno

; .import dbf_goto
; .import dbf_display_record
.import dbf_list_record

; From fns.s
.import fn_deleted

; From ndx.s
.import ndx_list
.import ndx_set_callback

; From orix.lib
.import StopOrCont

;----------------------------------------------------------------------
;				exports
;----------------------------------------------------------------------
.export dbf_list_ndx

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
;
; Sortie:
;	A: code erreur
;	X,Y: modifiés
;
; Variables:
;	Modifiées:
;		-
;	Utilisées:
;		-
; Sous-routines:
;	callback
;	ndx_set_callback
;	ndx_list
;----------------------------------------------------------------------
.proc dbf_list_ndx
		lda	#<dbf_list_record
		ldy	#>dbf_list_record
		jsr	ndx_set_callback

		jmp	ndx_list

.endproc

;----------------------------------------------------------------------
;
; Entrée:
;	AX: numéro d'enregistrement
;
; Sortie:
;	AX: code erreur
;	X,Y: modifiés
;
; Variables:
;	Modifiées:
;		-
;	Utilisées:
;		recno
; Sous-routines:
;	dbf_goto
;	fn_deleted
;	dbf_display_record
;	StopOrCont
;	prints
;	print_int
;	crlf
;----------------------------------------------------------------------
.proc callback
;		jsr	dbf_goto
;		cmp	#EOK
;		bne	end

;		prints	"\x1bBRecord #"
;		print_int	(recno),1
;		jsr	fn_deleted
;		bne	_crlf
;
;		prints	" (deleted)"
;	_crlf:
;		crlf
;
;		jsr	dbf_list_record
;		crlf
;
;		jsr	StopOrCont
;	end:
;		rts
;		jmp	dbf_list_record
.endproc

