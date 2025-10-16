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
.import set_deleted

.import dbf_goto

; From ndx.s
.importzp ndx_zptr

.import ndx_fd
.import ndx_prev_keynode
.import ndx_header
.import ndx_nodeno
.import ndx_node
.import ndx_key
.import _ndx_decimal
.import _ndx_format

.import _ndx_read_node
.import ndx_prev_keynode

; From ndx_display_keys.s
.import ndx_display_keys

; From fns
.import fn_deleted

; From  orix.lib
.import StopOrCont

;----------------------------------------------------------------------
;				exports
;----------------------------------------------------------------------
.export ndx_goto_top
.export ndx_goto_bottom
.export ndx_list
.export ndx_skip
.export ndx_set_callback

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
		unsigned char nodestack[STACKSIZE]
		unsigned char stack_ptr

.popseg

;----------------------------------------------------------------------
;			Programme principal
;----------------------------------------------------------------------
.segment "CODE"

;----------------------------------------------------------------------
;
; Entrée:
;	-
; Sortie:
;	A: code erreur
;
; Variables:
;	Modifiées:
;		ndx_zptr
;		ndx_prev_keynode
;	Utilisées:
;		ndx_fd
;		ndx_header
;		ndx_nodeno
;		ndx_node
; Sous-routines:
;	push
;	pop
;	_ndx_display_key
;	_ndx_read_node
;	crlf
;	prints
;	print_int
;----------------------------------------------------------------------
.if 0
	.proc ndx_list
			lda	ndx_fd
			ora	ndx_fd+1
			bne	list

			lda	#EBADF
			; ldx	#$00
			rts

		list:
			; vide la pile au cas où on est sorti par un CTRL+C
			lda	#$00
			sta	stack_ptr

			; On commence par le root node
			lda	ndx_header+idx_header::root_node
			ldy	ndx_header+idx_header::root_node+1

		node_load:
			jsr	_ndx_read_node

			; [ pour debug
			crlf
			prints	"Node: "
			print_int	(ndx_nodeno),1
			crlf

			; 00: nombre de clé
			prints	"Keys: "
			lda	ndx_node+0
			ldy	#$00
			ldx	#$01
			print_int
			crlf
			; ]

			; initialise ndx_zptr
			lda	#<(ndx_node+1)
			sta	ndx_zptr
			lda	#>(ndx_node+1)
			sta	ndx_zptr+1

			; Nombre de clés dans le noeud
			ldx	ndx_node+0

		key_loop:
			stx	save_x+1

			; 00-01: ptinf
			; 02-03: record number
			; 04..key_size: clé
			ldy	#$00

			; ndx_prev_keynode
			lda	(ndx_zptr),y
			sta	ndx_prev_keynode
			iny
			lda	(ndx_zptr),y
			sta	ndx_prev_keynode+1

			; Lien vers une autre page?
			ora	ndx_prev_keynode
			beq	get_key

			; Il faut lire une nouvelle page pour les clés inférieures à la
			; clé lue
			clc
			lda	ndx_zptr
			adc	ndx_header+idx_header::key_size
			sta	ndx_zptr
			bcc	@cont
			inc	ndx_zptr+1
		@cont:
			lda	ndx_prev_keynode
			ldy	ndx_prev_keynode+1
			jsr	push
			bcc	node_load

			lda	#ENOMEM
			rts

		get_key:
			iny

			; recno
			; Compatibilité dbf.s (record dans AX)
			; La mise à jour de recno ne devrait pas être faite ici,
			; normaelemnt la fonction de callback inclu un dbf_goto(AX)
			iny
			lda	(ndx_zptr),y
			sta	recno+1
			tax
			dey
			lda	(ndx_zptr),y
			sta	recno
			iny
	;
	;		; Pour ndx_display_key
			iny
			sty	save_y+1

			jsr	dbf_goto
			cmp	#EOK
			bne	end

			; Enregistrement supprimé?
			jsr	fn_deleted
			bne	display

			; Doit-on sauter les enregistrements supprimés?
			lda	set_deleted
			beq	ndx_skip

		display:
			; Remet recno dans AX
			; lda	recno
			; ldx	recno+1

		save_y:
			; Restaure Y au cas où callback = ndx_display_keys
			ldy	#$ff

		callback:
			jsr	ndx_list_dummy

			; /?\ À voir si il faut déplacer StopOrCont dans la fonction callback
			jsr	StopOrCont
			bcs	end_ok

	;
		::ndx_skip:
			; Ajuste le pointeur
			clc
			lda	ndx_header+idx_header::key_size
			adc	ndx_zptr
			sta	ndx_zptr
			lda	#$00
			adc	ndx_zptr+1
			sta	ndx_zptr+1
	;

		save_x:
			ldx	#$ff
		again:
			dex
			beq	end
			jmp	key_loop

		end:
			; On dépile
			jsr	pop

			; On boucle si pile non vide
			bcc	again

		end_ok:
			lda	#EOK
			rts
	.endproc
.endif

;----------------------------------------------------------------------
;
; Entrée:
;	-
; Sortie:
;	A: code erreur
;
; Variables:
;	Modifiées:
;		stack_ptr
;
;	Utilisées:
;		ndx_fd
;		ndx_header
;
; Sous-routines:
;	key_load
;	ndx_list_dummy
;	StopOrCont
;	ndx_skip
;----------------------------------------------------------------------
.proc ndx_list
		lda	ndx_fd
		ora	ndx_fd+1
		bne	goto_top

		lda	#EBADF
		; ldx	#$00
		rts

	goto_top:
		jsr	ndx_goto_top
		bcs	error

	callback:
		jsr	ndx_list_dummy

		; /?\ À voir si il faut déplacer StopOrCont dans la fonction callback
		jsr	StopOrCont
		bcs	end

		jsr	ndx_skip
		bcc	callback

	end:

	error:
		rts
.endproc

;----------------------------------------------------------------------
;
; Entrée:
;	AY: adresse de la routine à exécuter par ndx_list() (A=LSB)
;	    restaure la valeur par défaut si Y=0
;
; Sortie:
;	AY: inchangés si Y!=0
;
; Variables:
;	Modifiées:
;		ndx_list::callback
;	Utilisées:
;		-
; Sous-routines:
;	ndx_display_key
;----------------------------------------------------------------------
.proc ndx_set_callback
		cpy	#$00
		bne	set

	default:
		lda	#<ndx_list_dummy
		ldy	#>ndx_list_dummy

	set:
		sta	ndx_list::callback+1
		sty	ndx_list::callback+2

		rts

.endproc

;----------------------------------------------------------------------
;
; Entrée:
;	AY: adresse de la routine à exécuter par ndx_list() (A=LSB)
;	    restaure la valeur par défaut si Y=0
;
; Sortie:
;	AY: inchangés si Y!=0
;
; Variables:
;	Modifiées:
;		ndx_list::callback
;	Utilisées:
;		-
; Sous-routines:
;	ndx_display_key
;----------------------------------------------------------------------
.proc ndx_list_dummy
;		jmp	StopOrCont
		rts
.endproc

;----------------------------------------------------------------------
;
; Entrée:
;	-
; Sortie:
;	C: 0->ok, 1->erreur
;	A: code erreur
;
; Variables:
;	Modifiées:
;		stack_ptr
;
;	Utilisées:
;		ndx_header
;
; Sous-routines:
;	key_load
;----------------------------------------------------------------------
.proc ndx_goto_top
		; vide la pile au cas où on est sorti par un CTRL+C
		lda	#$00
		sta	stack_ptr

		; On commence par le root node
		lda	ndx_header+idx_header::root_node
		ldy	ndx_header+idx_header::root_node+1

		jsr	key_load
		rts
.endproc

;----------------------------------------------------------------------
;
; Entrée:
;	-
; Sortie:
;	C: 0->ok, 1->erreur
;	A: code erreur
;
; Variables:
;	Modifiées:
;		stack_ptr
;		ndx_zptr
;
;	Utilisées:
;		ndx_header
;		ndx_node
;
; Sous-routines:
;	_ndx_read_node
;	dbf_goto
;----------------------------------------------------------------------
.proc ndx_goto_bottom
		; vide la pile au cas où on est sorti par un CTRL+C
		lda	#$00
		sta	stack_ptr

		; Lecture du root node
		lda	ndx_header+idx_header::root_node
		ldy	ndx_header+idx_header::root_node+1

		jsr	_ndx_read_node

		; initialise ndx_zptr
		lda	#<(ndx_node+1)
		sta	ndx_zptr
		lda	#>(ndx_node+1)
		sta	ndx_zptr+1

		; Nombre de clés dans le noeud
		ldx	ndx_node+0
		cpx	#$01
		beq	end

		dex

	get_key:
		; Ajuste le pointeur
		clc
		lda	ndx_header+idx_header::key_size
		adc	ndx_zptr
		sta	ndx_zptr
		lda	#$00
		adc	ndx_zptr+1
		sta	ndx_zptr+1

		dex
		bne	get_key

	end:
		; 00-01: ptinf
		; 02-03: record number
		; 04..key_size: clé
		ldy	#$03
		lda	(ndx_zptr),y
		; sta	recno+1
		tax
		dey
		lda	(ndx_zptr),y
		; sta	recno

		jsr	dbf_goto
		rts
.endproc

;----------------------------------------------------------------------
;
; Entrée:
;	AY: offset root_node
;
; Sortie:
;	C: 0-> ok, 1-> erreur
;	A: code erreur si C=1
;	X: modifié
;	Y: offset pour ndx_display_keys si C=0
;
; Variables:
;	Modifiées:
;		ndx_zptr
;		ndx_prev_keynode
;	Utilisées:
;		ndx_header
;		ndx_nodeno
;		ndx_node
; Sous-routines:
;	push
;	pop
;	_ndx_display_key
;	_ndx_read_node
;	crlf
;	prints
;	print_int
;----------------------------------------------------------------------
.proc key_load
		jsr	_ndx_read_node

		; [ pour debug
		crlf
		prints	"Node: "
		print_int	(ndx_nodeno),1
		crlf

		; 00: nombre de clé
		prints	"Keys: "
		lda	ndx_node+0
		ldy	#$00
		ldx	#$01
		print_int
		crlf
		; ]

		; initialise ndx_zptr
		lda	#<(ndx_node+1)
		sta	ndx_zptr
		lda	#>(ndx_node+1)
		sta	ndx_zptr+1

		; Nombre de clés dans le noeud
		ldx	ndx_node+0

	key_loop:
		stx	save_x+1

		; 00-01: ptinf
		; 02-03: record number
		; 04..key_size: clé
		ldy	#$00

		; ndx_prev_keynode
		lda	(ndx_zptr),y
		sta	ndx_prev_keynode
		iny
		lda	(ndx_zptr),y
		sta	ndx_prev_keynode+1

		; Lien vers une autre page?
		ora	ndx_prev_keynode
		beq	get_key

		; Il faut lire une nouvelle page pour les clés inférieures à la
		; clé lue
		clc
		lda	ndx_zptr
		adc	ndx_header+idx_header::key_size
		sta	ndx_zptr
		bcc	@cont
		inc	ndx_zptr+1
	@cont:
		lda	ndx_prev_keynode
		ldy	ndx_prev_keynode+1
		jsr	push
		bcc	key_load

		; C=1
		lda	#ENOMEM
	error:
		rts

	get_key:
		iny

		; recno
		; Compatibilité dbf.s (record dans AX)
		; La mise à jour de recno ne devrait pas être faite ici,
		; normalemnt la fonction de callback inclu un dbf_goto(AX)
		iny
		lda	(ndx_zptr),y
		sta	recno+1
		tax
		dey
		lda	(ndx_zptr),y
		sta	recno
		iny
;
;		; Pour ndx_display_key
		iny
		sty	save_y+1

		jsr	dbf_goto
		cmp	#EOK

		; Enregistrment non trouvé dans le fichier (index incorrect?)
		; EOK ==0 donc le cmp #EOK a laissé C=1
		bne	error

		; Enregistrement supprimé?
		jsr	fn_deleted
		bne	display

		; Doit-on sauter les enregistrements supprimés?
		lda	set_deleted
		beq	ndx_skip

	display:
		; Remet recno dans AX
		; lda	recno
		; ldx	recno+1

	save_y:
		; Restaure Y au cas où callback = ndx_display_keys
		ldy	#$ff

		clc
		rts

;
	::ndx_skip:
		; Ajuste le pointeur
		clc
		lda	ndx_header+idx_header::key_size
		adc	ndx_zptr
		sta	ndx_zptr
		lda	#$00
		adc	ndx_zptr+1
		sta	ndx_zptr+1
;

	save_x:
		ldx	#$ff
	again:
		dex
		beq	pop_node
		jmp	key_loop

	pop_node:
		; On dépile
		jsr	pop

		; On boucle si pile non vide
		bcc	again
		; C=1

	; end_ok:
		lda	#EOK
		rts
.endproc

;----------------------------------------------------------------------
;
; Entrée:
;
; Sortie:
;	A: inchangé
;	X: inchagé
;	Y: inchangé
;	C: 0->Ok, 1->pile pleine
;
; Variables:
;	Modifiées:
;		stack_ptr
;		nodestack
;	Utilisées:
;		ndx_nodeno
;		ndx_zptr
; Sous-routines:
;	-
;----------------------------------------------------------------------
.proc push
		; Push ndx_nodeno
		; Push X
		; Push ndx_zptr

		; Sauvegarde A
		pha

		; Récupère le pointeur de pile
		lda	stack_ptr
		cmp	#STACKSIZE
		bcs	full

		; Sauvegarde X
		stx	save_x+1

		; Pointeur de pilz
		tax

		; Push ndx_nodeno
		lda	ndx_nodeno
		sta	nodestack+st_stack::node,x
		lda	ndx_nodeno+1
		sta	nodestack+st_stack::node+1,x

		; Push ndx_zptr
		lda	ndx_zptr
		sta	nodestack+st_stack::ptr,x
		lda	ndx_zptr+1
		sta	nodestack+st_stack::ptr+1,x

		; Push X
	save_x:
		lda	#$ff
		sta	nodestack+st_stack::key_num,x

		; Restaure le registre X
		tax

		; Ajuste le pointeur de pile
		clc
		lda	stack_ptr
		adc	#.sizeof(st_stack)
		sta	stack_ptr

		; Resature A
		; C=0
		pla
		rts

	full:
		; Restaure A
		; C=1
		pla
		; sec
		rts
.endproc

;----------------------------------------------------------------------
;
; Entrée:
;
; Sortie:
;	A: inchangé
;	Y: inchangé
;	X: récupéré de la pime
;	C: 0->OK, 1->pile vide
;
; Variables:
;	Modifiées:
;		stack_ptr
;		ndx_nodeno
;	Utilisées:
;		nodestack
; Sous-routines:
;	_ndx_read_node
;----------------------------------------------------------------------
.proc pop
		; Pop ndx_nodeno
		; Pop X
		; Pop ndx_zptr

		; Sauvegarde A
		pha

		; Récupère le pointeur de pile
		lda	stack_ptr
		beq	empty

		; Pointeur de pilz
		sec
		sbc	#.sizeof(st_stack)
		sta	stack_ptr
		tax

		; Pop ndx_zptr
		lda	nodestack+st_stack::ptr,x
		sta	ndx_zptr
		lda	nodestack+st_stack::ptr+1,x
		sta	ndx_zptr+1

		; Sauvegarde X
		lda	nodestack+st_stack::key_num,x
		; tax
		pha

		; Pop ndx_nodeno
		lda	nodestack+st_stack::node,x
		sta	ndx_nodeno
		ldy	nodestack+st_stack::node+1,x
		sty	ndx_nodeno+1

		; Recharge le node
		jsr	_ndx_read_node
		; TODO: testé le code de retour?

		; Restaure X
		pla
		tax

		; Restaure A
		pla

		clc
		rts

	empty:
		; Restaure A
		pla
		sec
		rts
.endproc

