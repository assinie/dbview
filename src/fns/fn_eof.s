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
.import dbf_header

;----------------------------------------------------------------------
;				exports
;----------------------------------------------------------------------
.export fn_eof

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
; dBase II : .T. si sur le dernier enregistrement
; dBase III: .T. si après le dernier enregistrement
;
; Entrée:
;
; Sortie:
;
; Variables:
;	Modifiées:
;		-
;	Utilisées:
;		-
; Sous-routines:
;	-
;----------------------------------------------------------------------
; NOTE: dBase ne semble faire la mise à jour de ces flags que lors
;       d'un déplacement et non à chaque appel de la fonction.
;       (si on ferme le fichier, on reste sur les valeurs précédentes)
;----------------------------------------------------------------------
.proc fn_eof
		; recno == 0? (fichier fermé)
		lda	recno
		ora	recno+1
	;	beq	true
		beq	false

		; recno == reccount?
		; [ dBase II
	;	lda	recno+1
	;	cmp	reccount+1
	;	bne	false
	;	lda	recno
	;	cmp	reccount
	;	beq	true
		; ]
		; [ dBase III
		sec
		lda	reccount+1
		sbc	recno+1
		lda	reccount
		sbc	recno
		bcc	true
		; ]
	false:
		lda	#$00
		tax
		rts

	true:
		lda	#$ff
		tax
		rts
.endproc


