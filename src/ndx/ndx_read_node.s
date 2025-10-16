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
.import ndx_fd
.import ndx_offset
.import ndx_nodeno
.import ndx_node

;----------------------------------------------------------------------
;				exports
;----------------------------------------------------------------------
.export _ndx_read_node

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
;	AY: node # (A=LSB)
;
; Sortie:
;	A: code erreur
;
; Variables:
;	Modifiées:
;		ndx_nodeno
;		ndx_offset
;		ndx_node
;	Utilisées:
;		ndx_fd
; Sous-routines:
;	fseek
;	prints
;	crlf
;----------------------------------------------------------------------
.proc _ndx_read_node
		sta	ndx_nodeno
		sty	ndx_nodeno+2

		; AY * 512
		sta	ndx_offset+1
		sty	ndx_offset+2
		asl	ndx_offset+1
		rol	ndx_offset+2
		rol	ndx_offset+3

		; on ne conserve que b0 et b1 de ndx_offset+3
		lda	ndx_offset+3
		and	#$03
		sta	ndx_offset+3

		fseek	ndx_fd, ndx_offset, #SEEK_SET
		cmp	#EOK
		bne	error

		fread	ndx_node, 512, 1, ndx_fd
		cmp	#<512
		bne	error
		cpx	#>512
		bne	error

		lda	#EOK
		rts

	error:
		prints	"Error"
		crlf
		lda	#EIO
		rts
.endproc

