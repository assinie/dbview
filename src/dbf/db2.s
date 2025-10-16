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
.import dbf_fd
.import dbf_display_header
.import nb_fields
.import dbf_header
.import dbf_struct
.import field

;----------------------------------------------------------------------
;				exports
;----------------------------------------------------------------------
.export dBaseII_struct

;----------------------------------------------------------------------
;			Defines / Constantes
;----------------------------------------------------------------------

;----------------------------------------------------------------------
;				Variables
;----------------------------------------------------------------------
.pushseg
	.segment "ZEROPAGE"
		unsigned short zptr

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
;		-
; Sous-routines:
;	-
;----------------------------------------------------------------------
.proc dBaseII_struct
		; print	dbf_version_msg
		; prints	"dBase II"
		; crlf

		lda	#$00
		; sta	field+11
		sta	nb_fields
		sta	nb_fields+1

		; On vérifie que dbf3_header::reclen <= 1000
		lda	dbf_header+dbf2_header::reclen+1
		cmp	#>(1000)
		bcc	good
		bne	error

		lda	dbf_header+dbf2_header::reclen
		cmp	#<(1000)
		bcc	good

	error:
		lda	#EIO
		ldx	#$00
		rts

	good:
		; Converti l'entête dBase II -> dBase III
		jsr	dbf2_to_dbf3

		; À partir de maintenent header est au format dBase III

		; Affiche l'entête
		; jsr	dbf_display_header

		; Lecture de la structure
		; /!\ ATTENTION: le premier octet da la variable qui suit dbf_struct
		; est écrasé
		fread	dbf_struct, .sizeof(dbf2_field_desc)*32+1, 1 , dbf_fd
		cmp	#<$0201
		bne	error

		cpx	#>$0201
		bne	error

		; Adresse de dbf_struct
		lda	#<dbf_struct
		sta	zptr
		lda	#>dbf_struct
		sta	zptr+1

		; Calcul du nombre de champs
		ldy	#$00
	loop:
		lda	(zptr),y
		cmp	#"\r"
		beq	end

		inc	nb_fields
		tya
		clc
		adc	#.sizeof(dbf2_field_desc)
		tay
		bne	loop

		; lda	nb_fields
		; ldx	#$00
		; .byte	$00, XDECIM
		; cputc	' '
		; crlf

	end:
		; fclose	(dbf_fd)

		lda	#EOK
		; ldx	#$00
		rts
.endproc


;----------------------------------------------------------------------
; dbf2_to_dbf3: converti le header dBase II en header dBase III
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
.proc dbf2_to_dbf3
		; Headlen fixe: ($0201+.sizeof(dbf2_header))
		lda	#<($0201+.sizeof(dbf2_header))
		ldy	#>($0201+.sizeof(dbf2_header))
		sta	dbf_header+dbf3_header::headlen
		sty	dbf_header+dbf3_header::headlen+1


		lda	dbf_header+dbf2_header::reclen		; A=reclen_L
		ldx	dbf_header+dbf2_header::reclen+1	; X=reclen_H
		sta	dbf_header+dbf3_header::reclen		; -> reclen_L			dbf2::xx
		stx	dbf_header+dbf3_header::reclen+1	; -> reclen_H			dbf2::xx


		lda	dbf_header+dbf2_header::records		; A=records_L
		ldx	dbf_header+dbf2_header::records+1	; X=records_H
		ldy	dbf_header+dbf2_header::date+1		; Y=MM
		sta	dbf_header+dbf3_header::records		; records_L -> records_L	dbf2::date_DD

		lda	dbf_header+dbf2_header::date+2		; A=YY
		sta	dbf_header+dbf3_header::date		; YY -> YY			dbf2::records L
		stx	dbf_header+dbf3_header::records+1	; records_H -> records_H	dbf2::date_YY

		lda	dbf_header+dbf2_header::date		; A=DD
		sta	dbf_header+dbf3_header::date+2		; ->DD				dbf2::date_MM
		sty	dbf_header+dbf3_header::date+1		; MM->MM			dbf2::records_H

		; Records sur 2 octets pour dBase II et 4 pour dBasee III
		lda	#$00
		sta	dbf_header+dbf3_header::records+2
		sta	dbf_header+dbf3_header::records+3

		rts
.endproc

