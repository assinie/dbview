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
.import ndx_name_ptr
.import ndx_fd
.import ndx_header
.import ndx_offset
.import _ndx_read_node

;----------------------------------------------------------------------
;				exports
;----------------------------------------------------------------------
.export ndx_open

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
;	AY: nom du fichier index (A=LSB)
;
; Sortie:
;	A: code erreur
;
; Variables:
;	Modifiées:
;		ndx_name_ptr
;		ndx_fd
;		ndx_header
;		ndx_offset
;	Utilisées:
;		-
; Sous-routines:
;	_ndx_read_node
;----------------------------------------------------------------------
.proc ndx_open
		sta	ndx_name_ptr
		sty	ndx_name_ptr+1

		fopen	(ndx_name_ptr), O_RDONLY
		sta	ndx_fd
		stx	ndx_fd+1
		eor	ndx_fd+1
		beq	errFopen

		; Lecture de la structure
		fread	ndx_header, .sizeof(idx_header), 1 , ndx_fd
		cmp	#<.sizeof(idx_header)
		bne	error

		cpx	#>.sizeof(idx_header)
		bne	error

		; 1er octet de offset toujours à 0
		lda	#$00
		sta	ndx_offset

;		jsr	ndx_display_header

		lda	ndx_header+idx_header::root_node
		ldy	ndx_header+idx_header::root_node+1
		jsr	_ndx_read_node
;		jmp	ndx_list

;		jsr	ndx_display_node

		lda	#EOK
		rts
	error:
		lda	#EIO
		rts

	errFopen:
		lda	#ENOENT
		rts
.endproc

