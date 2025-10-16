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
.exportzp dbf_zptr

.export dbf_name
.export dbf_fd
.export nb_fields
.export recno
.export dbf_header
.export dbf_struct
.export field
.export field_value
.export record
.export dbf_record_filter
.export version_flg
.export set_deleted
.export set_fields

;----------------------------------------------------------------------
;			Defines / Constantes
;----------------------------------------------------------------------

;----------------------------------------------------------------------
;				Variables
;----------------------------------------------------------------------
.pushseg
	.segment "ZEROPAGE"
		unsigned short dbf_zptr

	.segment "DATA"
		unsigned char dbf_name[80]
		unsigned short dbf_fd

		unsigned char dbf_header[.sizeof(dbf3_header)]

		; dBase II maximum 32 champs -> 32*16 = 512
		; /!\ ATTENTION: le premier octet da la variable qui suit dbf_struct
		; est écrasé lors de l'ouverture du fichier .dbf
		unsigned char dbf_struct[32*.sizeof(dbf2_field_desc)]

		; Faire un malloc?
		; 1er caractère de record = deleted flag
		unsigned char record[512]

		unsigned char field_value[256]
		unsigned char dbf_record_filter[128]
		unsigned char field[12]
		unsigned short nb_fields
		unsigned short recno

		unsigned char set_deleted
		unsigned char set_fields
		unsigned char version_flg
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

