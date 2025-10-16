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
.import dbf_struct
.import set_deleted

.import dbf_goto
.import dbf_skip
.import dbf_list_record

.import dbf_display_fields

; From fns.s
.import fn_deleted
.import fn_eof

; From orix.lib
.import StopOrCont

;----------------------------------------------------------------------
;				exports
;----------------------------------------------------------------------
.export dbf_list
.export dbf_set_callback_list
.export dbf_set_callback_filter
.export dbf_filter_callback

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
;
; Variables:
;	Modifiées:
;		-
;	Utilisées:
;		recno
; Sous-routines:
;	fn_deleted
;	dbf_goto
;	dbf_skip
;	dbf_display_record
;	StopOrCont
;	print_int
;	prints
;	crlf
;----------------------------------------------------------------------
.proc dbf_list
;		lda	DEFAFF
;		sta	defaff_save+1
;		lda	#'0'
;		sta	DEFAFF

		; On commence avec l'enregistrement 1
		lda	#$01
		ldx	#$00
		jsr	dbf_goto

		cmp	#EOK
		bne	end

	disp_next:
;		print_int	(recno),1
;		cputc	':'
;		print	record
;		crlf

	; Tranféré dans dbf_display_record
	;	prints	"\x1bBRecord #"
	;	print_int	(recno),1
	;	jsr	fn_deleted
	;	bne	_crlf
	;
	;	prints	" (deleted)"
	;_crlf:
	;	crlf

		; Enregistrement supprimé?
		jsr	fn_deleted
		bne	callback_filter

		; Doit-on sauter les enregistrements supprimés?
		lda	set_deleted
		beq	skip

	callback_filter:
		; l'adresse du jsr est modifiée par dbf_set_callback_filter
		jsr	dbf_no_filter
		beq	skip
		bcs	end

	callback_list:
		; l'adresse du jsr est modifiée par dbf_set_callback_list
		jsr	dbf_list_record
		; jsr	dbf_display_fields
		; /?\ À voir si il faut déplacer StopOrCont dans la fonction callback
		jsr	StopOrCont
		bcs	end

	skip:
		jsr	dbf_skip
	;	cmp	#EOK
	;	beq	disp_next
		jsr	fn_eof
		beq	disp_next

	end:
;	defaff_save:
;		lda	#$ff
;		sta	DEFAFF
		rts
.endproc

;----------------------------------------------------------------------
;
; Entrée:
;	AY: adresse de la routine à exécuter par ndx_list() (A=LSB)
;	    restaure la valeur par défaut si Y=0
;
; Sortie:
;	A: modifié
;	X: inchangé
;	Y: inchangé
;
; Variables:
;	Modifiées:
;		-
;	Utilisées:
;		-
; Sous-routines:
;	-
;----------------------------------------------------------------------
.proc dbf_filter_callback
	callback:
		jmp	dbf_no_filter
.endproc

;----------------------------------------------------------------------
;
; Entrée:
;	AY: adresse de la routine à exécuter par ndx_list() (A=LSB)
;	    restaure la valeur par défaut si Y=0
;
; Sortie:
;	AY: inchangés si Y!=0
;
; Variables:
;	Modifiées:
;		dbf_list::callback
;	Utilisées:
;		-
; Sous-routines:
;	dbf_display_record
;----------------------------------------------------------------------
.proc dbf_set_callback_filter
		cpy	#$00
		bne	set

	default:
		lda	#<dbf_no_filter
		ldy	#>dbf_no_filter

	set:
		sta	dbf_list::callback_filter+1
		sty	dbf_list::callback_filter+2

		sta	dbf_filter_callback::callback+1
		sty	dbf_filter_callback::callback+2

		rts
.endproc

;----------------------------------------------------------------------
;
; Entrée:
;	AY: adresse de la routine à exécuter par ndx_list() (A=LSB)
;	    restaure la valeur par défaut si Y=0
;
; Sortie:
;	AY: inchangés si Y!=0
;
; Variables:
;	Modifiées:
;		dbf_list::callback
;	Utilisées:
;		-
; Sous-routines:
;	dbf_display_record
;----------------------------------------------------------------------
.proc dbf_set_callback_list
		cpy	#$00
		bne	set

	default:
		lda	#<dbf_list_record
		ldy	#>dbf_list_record

	set:
		sta	dbf_list::callback_list+1
		sty	dbf_list::callback_list+2

		rts
.endproc

;----------------------------------------------------------------------
;
; Entrée:
;	AY: adresse de la routine à exécuter par ndx_list() (A=LSB)
;	    restaure la valeur par défaut si Y=0
;
; Sortie:
;	A: $ff
;	X: inchangé
;	Y: inchangé
;
; Variables:
;	Modifiées:
;		-
;	Utilisées:
;		-
; Sous-routines:
;	-
;----------------------------------------------------------------------
.proc dbf_no_filter
		lda	#$ff
		clc
		rts
.endproc

