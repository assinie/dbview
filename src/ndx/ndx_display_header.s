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
; From ndx.s
.import ndx_header

;----------------------------------------------------------------------
;				exports
;----------------------------------------------------------------------
.export ndx_display_header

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
;		ndx_header
; Sous-routines:
;	prints
;	print_int
;	crlf
;----------------------------------------------------------------------
.proc ndx_display_header
		prints	"Root node: "
		print_int	(ndx_header+idx_header::root_node),2
		crlf

		prints	"Next node: "
		print_int	(ndx_header+idx_header::node_next),2
		crlf

		prints	"Key len: "
		lda	ndx_header+idx_header::key_length
		ldy	#$00
		ldx	#$01
		print_int
		crlf

		prints	"Key size: "
		lda	ndx_header+idx_header::key_size
		ldy	#$00
		ldx	#$01
		print_int
		crlf

		prints	"Keys per node: "
		lda	ndx_header+idx_header::key_node
		ldy	#$00
		ldx	#$01
		print_int
		crlf

		prints	"Key type: "
;		lda	ndx_header+idx_header::key_type
;		ldy	#$00
;		ldx	#$01
;		print_int
		lda	ndx_header+idx_header::key_type
		beq	alpha

		prints	"Numeric"
		jmp	_crlf

	alpha:
		prints	"Character"
	_crlf:
		crlf

		; La clé est terminée par un \00 ou forcé à 100 caractères
		prints	"Key: "
		print	ndx_header+idx_header::key
		crlf

		rts
.endproc

