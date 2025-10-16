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
.import recno
.import dbf_header
.import record

; From mult60.s
.importzp multiplicand
.importzp multiplier
.importzp result

.import mult

;----------------------------------------------------------------------
;				exports
;----------------------------------------------------------------------
.export dbf_goto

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
;			Chaines statiques
;----------------------------------------------------------------------
.pushseg
	.segment "RODATA"

.popseg

;----------------------------------------------------------------------
;			Programme principal
;----------------------------------------------------------------------
.segment "CODE"

;----------------------------------------------------------------------
;
; Entrée:
;	AX: Record number
;
; Sortie:
;
; Variables:
;	Modifiées:
;		multiplicand
;		multiplier
;		result
;		record
;		recno
;
;	Utilisées:
;		reccount
;		recsize
;		dbf_header
;		dbf_fd
;
; Sous-routines:
;	mult
;	fseek
;	fread
;----------------------------------------------------------------------
; GOTO n     : déplacement vers l'enregistrement physique n du fichier.
; GOTO TOP   : idem GOTO 1 si pas d'index, sinon vers la première clé.
; GOTO BOTTOM: déplacement vers le dernier enregistrement physique du
;              fichier si pas d'index, sinon vers la dernière clé
;----------------------------------------------------------------------
.proc dbf_goto
		pha
		lda	#EOK
		sta	status+1
		pla

		; Si n<=0, on force n=1 et on remonre une erreur
	check_min:
		cpx	#$00
		bne	check_max
		cmp	#$00
		beq	errorRange0

		; Si > reccount, on force n=reccount+1 et on remonte une erreur
	check_max:
		; Au delà du dernier enregistrement?
		cpx	reccount+1
		bcc	ok
		bne	errorRange1
		cmp	reccount
		bcc	ok
		beq	ok

	errorRange1:
		; Ici C=1

		; Il faut remonter une erreur
		lda	#ERANGE
		sta	status+1

		; On force à reccount+1
		ldx	reccount+1
		lda	reccount
		adc	#$00
		bcc	ok
		inx
		bne	ok

	errorRange0:
		; Il faut remonter une erreur
		lda	#ERANGE
		sta	status+1

		; On force à 1
		lda	#$01
		ldx	#$00
		; rts

	ok:
		; Initialise result
		ldy	#$00
		sty	result+2
		sty	result+3

		sta	cur_recL+1
		stx	cur_recH+1

		; On compte à partir de 1 donc il faut retrancher 1 pour
		; calculer le bon offset
		sec
		sbc	#$01
		sta	multiplier
		bcs	@skip
		dex
	@skip:
		stx	multiplier+1

		; Si record=0 => on saute la multiplication
		; (initialise result+2/result+3 à zéro si multiplier=0,
		;  sinon mult refera la bonne onitialisation)
		ora	multiplier+1
		; sta	result+2
		; sta	result+3
		beq	add_header_size

;		lda	dbf_header+dbf2_header::version
;		cmp	#$02
;		bne	dBaseIII
;	dBaseII:
;		ldx	#dbf2_header::reclen
;		bcs	offset_calc
;
;	dBaseIII:
		ldx	#dbf3_header::reclen

	offset_calc:
		lda	dbf_header,x
		sta	multiplicand
		lda	dbf_header+1,x
		sta	multiplicand+1
		jsr	mult

	add_header_size:
;		lda	dbf_header+dbf2_header::version
;		cmp	#$02
;		bne	dBaseIII_header
;
;	dBaseII_header:
;		lda	#<($0201+.sizeof(dbf2_header))
;		ldx	#>($0201+.sizeof(dbf2_header))
;		bne	header_skip
;
;	dBaseIII_header:
		ldy	#dbf3_header::headlen
		lda	dbf_header,y
		ldx	dbf_header+1,y

	header_skip:
		clc
		adc	result
		sta	result
		txa
		adc	result+1
		sta	result+1
		bcc	seek

		inc	result+2
		bne	seek

		inc	result+3

	seek:
		fseek	dbf_fd, result, #SEEK_SET
		cmp	#EOK
		bne	error

		; On vérifie si onest hors limites
		lda	status+1
		cmp	#ERANGE
		beq	cur_recL

	get_record_next:
		fread	record, (recsize), 1 , dbf_fd
		cmp	recsize
		bne	error

		cpx	recsize+1
		bne	error

		; Mise à jour du numéro d'enreistrement courant
	cur_recL:
		lda	#$ff
		sta	recno
	cur_recH:
		lda	#$ff
		sta	recno+1

	status:
		lda	#EOK
		; ldx	#$00
		rts

	error:
		; prints	"Read error"
		; crlf
		lda	#EIO
		; ldx	#$00
		rts
.endproc


