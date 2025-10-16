;----------------------------------------------------------------------
;			includes cc65
;----------------------------------------------------------------------
.feature string_escapes, loose_char_term

.include "telestrat.inc"
.include "fcntl.inc"
.include "errno.inc"
.include "stdio.inc"

.macpack longbranch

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
.export dBaseIII_struct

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
		unsigned char page_nb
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
.proc dBaseIII_struct
		; print	dbf_version_msg
		; prints	"dBase III"
		; crlf

;	error:
;		; fclose	(dbf_fd)
;		lda	#EIO
;		ldx	#$00
;		rts

		; On lit le reste du header
		fread	dbf_header+8, .sizeof(dbf3_header)-.sizeof(dbf2_header), 1 , dbf_fd
		cmp	#<$0018
		bne	error
		cpx	#$00
		bne	error

		lda	#$00
		; sta	field+11
		sta	nb_fields
		sta	nb_fields+1

		; On vérifie que dbf3_header::reclen <= 4096
		lda	dbf_header+dbf3_header::reclen+1
		cmp	#>($4096)
		bcc	good
		bne	error

		lda	dbf_header+dbf3_header::reclen
		bne	error

	good:
		; Affiche l'entête
		; jsr	dbf_display_header

		; Calcul du nombre de champs
		ldy	dbf_header+dbf3_header::headlen+1
		sec
		lda	dbf_header+dbf3_header::headlen
		sbc	#(.sizeof(dbf3_header)+1)
		bcs	get_nbfields
		dey

		; Division de l'offset par 32
		; [
	get_nbfields:
	.if 0
			sta	nb_fields	; [4]
			sty	nb_fields+1	; [4]

			; Division par 2
			lsr	nb_fields+1	; [6]
			ror	nb_fields	; [6]
			; Division par 4
			lsr	nb_fields+1	; [6]
			ror	nb_fields	; [6]
			; Division par 8
			lsr	nb_fields+1	; [6]
			ror	nb_fields	; [6]
			; Division par 16
			lsr	nb_fields+1	; [6]
			ror	nb_fields	; [6]
			; Division par 32
			lsr	nb_fields+1	; [6]
			ror	nb_fields	: [6]
						; ----
						; [68]
			; ]

			; [ Optimisation 1
			sty	nb_fields+1	; [4]

			; Division par 2
			lsr	nb_fields+1	; [6]
			ror			; [2]
			; Division par 4
			lsr	nb_fields+1	; [6]
			ror			; [2]
			; Division par 8
			lsr	nb_fields+1	; [6]
			ror			; [2]
			; Division par 16
			lsr	nb_fields+1	; [6]
			ror			; [2]
			; Division par 32
			lsr	nb_fields+1	; [6]
			ror			; [2]

			sta	nb_fields	; [4]
						; ----
						; [48]
			; ]
	.endif
		; [ Optimisation 2
		; Il y a au maximum 128 champs pour dBase III -> 128*32 = 4096
		; 4096 = $1000
		; headlen - 33 = 000x xxxx   yyy0 0000
		;                  MSB          LSB
		; donc au lieu de diviser par 32 on peut multiplier par 8
		; => xxxx xyyy
		sty	nb_fields	; [4]

		; *2
		asl			; [2]
		rol	nb_fields	; [6]
		; *4
		asl			; [2]
		rol	nb_fields	; [6]
		; *8
		asl			; [2]
		rol	nb_fields	; [6]

		; A=0
		sta	nb_fields+1	; [4]
					; ----
					; [32]

		; prints	"Nbfields: "
		; print_int	(nb_fields),1
		; crlf

		; Lecture de la structure
	get_page:
		; /!\ ATTENTION: le premier octet da la variable qui suit dbf_struct
		; est écrasé
		fread	dbf_struct, .sizeof(dbf3_field_desc)*16+1, 1 , dbf_fd

		; /!\ Pas de vérification au cas où la taille du fichier est
		; inférieure à celle du dbf_struct
		; Sinon il faut lire (dbf3_header::headlen -32) octets
		; cmp	#<$0200
		; jne	error
		; cpx	#>$0200
		; jne	error
	.if 0
			lda	#(16+1)
			sta	page_nb

			lda	#<dbf_struct
			sta	zptr
			lda	#>dbf_struct
			sta	zptr+1

		disp_field:
			ldy	#$00
			lda	(zptr),y
			cmp	#"\r"
			beq	end

			inc	nb_fields
			lda	nb_fields
			ldx	#$00
			.byte	$00, XDECIM
			cputc	' '
			ldy	#$00

			; dBase II, 32 champs maximum (16 octets par champs)
			; 00: field name
			; 0b: field type
			; 0c: dummy (adresse dans le tampon)
			; 10: field length
			; 11: decimal
			; 12...1f: reserved
			ldx	#$00
		loop:
			lda	(zptr),y
			; [ remplace  \00 par un espace (pour alignement de l'affichage)
			bne	@next
			lda	#' '
			;   on reste sur le \00 (dBase III ne complète pas avec des \00
			;   mais met simplement un seul \00 à la fin du nom
			dey
		@next:
			; ]

			sta	field,x
			; [ si pas de remplacement des \00
			; beq	field_name
			; ]
			iny
			inx
			cpx	#$0b
			bne	loop

			; Ajoute le \00 final
			; Inutile, field est initialisé à 0
			; lda	#$00
			; sta	field,x

		field_name:
			print	field
			cputc	' '

		field_type:
			ldy	#dbf3_field_desc::type
			lda	(zptr),y
			pha

			cputc
			; jsr	TypeToStr
			; .byte	$00, XWSTR0

			cputc	' '

		field_length:
			ldy	#dbf3_field_desc::len
			lda	(zptr),y
			ldy	#$00
			ldx	#$01
			.byte	$00, XDECIM

		field_decim:
			pla
			cmp	#'N'
			bne	endloop
			ldy	#dbf3_field_desc::decimal
			lda	(zptr),y
			ldy	#$00
			ldx	#$01
			.byte	$00, XDECIM

		endloop:
			crlf

			jsr	StopOrCont
			bcs	end

			dec	page_nb
			jeq	get_page

			clc
			lda	zptr
			adc	#$20
			sta	zptr
			bcc	disp_field
			inc	zptr+1
			bcs	disp_field
	.endif
	end:
		; fclose	(dbf_fd)
		lda	#EOK
		; ldx	#$00
		rts

	error:
		; fclose	(dbf_fd)
		lda	#EIO
		; ldx	#$00
		rts
.endproc


