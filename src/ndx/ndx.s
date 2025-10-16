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

;----------------------------------------------------------------------
;				exports
;----------------------------------------------------------------------
.exportzp ndx_zptr

.export ndx_header
.export ndx_fd
.export ndx_name_ptr
.export ndx_offset
.export ndx_nodeno
.export ndx_node

.export _ndx_format
.export _ndx_decimal
.export ndx_key
.export ndx_prev_keynode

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
		unsigned short ndx_zptr

	.segment "DATA"
		unsigned char ndx_node[512]
		unsigned char ndx_key[256]				; dBase II: 100 max, dBase III: 500 max
		unsigned char ndx_header[.sizeof(idx_header)]


		unsigned short ndx_fd
		unsigned short ndx_name_ptr
		unsigned long ndx_offset

		unsigned short ndx_prev_keynode
		; unsigned short recno

		unsigned short ndx_nodeno

		unsigned char _ndx_format
		unsigned char _ndx_decimal
.popseg

;----------------------------------------------------------------------
;			Programme principal
;----------------------------------------------------------------------
.segment "CODE"

