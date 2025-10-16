;---------------------------------------------------------------------------
; Structures fichers dBase
;---------------------------------------------------------------------------
.ifndef STRUCT_INC
	;Nombre maximal de champs dans un fichier (dbAse II: 32, dBase III: 128)
	.define MAX_FIELD 32

	;---------------------------------------------------------------------------
	;				dBase III
	;---------------------------------------------------------------------------
	.struct dbf3_header
		version .byte
		date    .byte 3			; YY MM DD
		records .dword
		headlen .word			; Offset absolu du début des données
		reclen  .word			; Max 4K pour dBase III et IV
		rsv1    .byte 3
		rsv2    .byte 13
		rsv3    .byte 4
	.endstruct

	; Maximum: 128 champs (128*32+1=4097 octets)
	.struct dbf3_field_desc
		name .byte 11
		type .byte			; C, N, L, D, M
		addr .dword			; Field address in memory (dBase III+)
		len  .byte
		decimal .byte 1
		rsv1 .word			; dBase multi-user
		wrk  .byte			; Work area ID ($01)
		rsv2 .byte 2			; dBase multi-user
		set_field .byte			; Flag for SET FIELDS
		rsv3 .byte 7
		index_flag .byte		; Index field flag (dBase IV)
	.endstruct

	.define recsize dbf_header+dbf3_header::reclen
	.define reccount dbf_header+dbf3_header::records

	;---------------------------------------------------------------------------
	;				dBase II
	;---------------------------------------------------------------------------
	.struct dbf2_header
		version .byte
		records .word
		date    .byte 3			; DD MM DD
		reclen  .word			; Taille totale de tous les champs +1, maximum: 1000
	.endstruct

	; Maximmum: 32 champs (fixe: 512+1 octets)
	.struct dbf2_field_desc
		name .byte 11
		type .byte			; C, N, L
		len  .byte
		addr .word
		decimal .byte 1
	.endstruct

	.struct idx_header
		rsv		.word
		root_node	.word
		node_next	.word
		key_length	.byte
		key_size	.byte		; Taille d'un enregistrement dans un noeud
		key_node	.byte
		key_type	.byte
					; KT: 13 -> expression numérique
					;     04 -> champ numérique
					;     00 -> champ alpha ou expression alpha
					;     08 -> champ numérique
		key		.byte 100
	.endstruct


	;---------------------------------------------------------------------------
	;				Pile pour ndx
	;---------------------------------------------------------------------------
	.struct st_stack
		node	.word			; node #
		ptr	.word			; zptr
		key_num	.byte			; key #
	.endstruct

	; Profondeur maximale de la pile: 6
	.define STACKSIZE	.sizeof(st_stack)*6

	STRUCT_INC = 1
.endif
