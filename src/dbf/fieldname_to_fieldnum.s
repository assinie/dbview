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
.importzp dbf_zptr

.import dbf_header
.import dbf_struct
.import nb_fields
.import field
.import version_flg

;.import version_flg

.import fieldno_to_fieldnum

;----------------------------------------------------------------------
;				exports
;----------------------------------------------------------------------
.export fieldname_to_fieldnum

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
;	field: champ à trouver (en majuscules)
;
; Sortie:
;	AY: offset du champ dans l'enregistrement (field_record_offset)
;	AY: pointeur vers field_desc
;	X : numéro du champ (nb_fields si non trouvé)
;	    (premier champ = 0)
;	C: 0-> trouvé, 1-> non trouvé
;	dbf_zptr: pointeur vers dbfx_field_desc
;
; Variables:
;	Modifiées:
;		dbf_zptr
;		field_record_offset
;	Utilisées:
;		field
;		dbf_struct
; Sous-routines:
;	-
;----------------------------------------------------------------------
.proc fieldname_to_fieldnum
		lda	#<dbf_struct
		sta	dbf_zptr
		lda	#>dbf_struct
		sta	dbf_zptr+1

		; X: numéro du champ
		ldx	#$00

		ldy	#$ff
	loop:
		iny
		cpy	#.sizeof(dbf3_field_desc::name)
		beq	found

		lda	(dbf_zptr),y
		cmp	field,y
		beq	loop

		; field est complété par des ' ' mais dBase III complète par des \0
		cmp	#$00
		bne	next
		lda	field,y
		cmp	#' '
		beq	loop

	next:
		inx
		cpx	nb_fields
		bcs	err_not_found

		; Ajoute la taille de dbfx_field_desc
		lda	#.sizeof(dbf2_field_desc)

		bit	version_flg
		bpl	_add

		lda	#.sizeof(dbf3_field_desc)

	_add:
		adc	dbf_zptr
		sta	dbf_zptr

		bcc	loop-2				; [2/3]

		; inc ne modifie pas C
		inc	dbf_zptr+1			; [5]
		bcs	loop-2				; [3]

	err_not_found:
		; C : 1
		; X : nb_fields
		; AY: modifiés
		rts

	found:
		; C : 0
		; X : numéro du champ (base 1)
		inx

		; AY: adresse field_desc
		lda	dbf_zptr
		ldy	dbf_zptr+1
		clc

		; AY: offset du champ dans l'enregistrement
		; jsr	fieldno_to_offset
		rts
.endproc

