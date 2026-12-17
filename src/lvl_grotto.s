; ===========================================================================
;  SHADOWS OF THE DEEP - level overlay: the Crystal Grotto (Milestone 9)
;  Loaded with the level to BOSS_OVL (the grotto has no boss).
;  - Light beams: a room's source crystal shines a beam across the floor.
;    Mirrors ('/' and '\') turn it; walk into a mirror to turn it the other
;    way.  Blocks and walls stop it; it shines over the abyss.  When the beam
;    lights every receptor in the room, the room's seal opens (for good).
;  - Bridges of light: some of the abyss hides a walkway that only Reveal
;    shows.  Once shown, it stays.
; ===========================================================================
        opt h-
        icl '../build/main_syms.inc'
        org BOSS_OVL
        jmp gr_rts                      ; +0  boss: on entering a room
        jmp gr_rts                      ; +3  boss: every frame
        jmp gr_rts                      ; +6  boss: the blade box
        jmp gr_noproj                   ; +9  boss: projectile check
        jmp gr_rts                      ; +12 boss: sprites
        jmp gr_room                     ; +15 entering a room
        jmp gr_frame                    ; +18 every frame
        jmp gr_bump                     ; +21 she walked into (tx_, ty_)
        jmp gr_rts                      ; +24 the level's own sprites
        jmp gr_rts                      ; +27 creatures with ai 4 and up
        jmp gr_rts                      ; +30 Lightning (boss)
        jmp gr_reveal                   ; +33 Reveal was cast
        jmp gr_rts                     ; +36 a shot struck a wall

gr_noproj
        clc
gr_rts  rts

; lv_xt: the grotto's tiles
XT_SLASH = 2                            ; mirror '/'
XT_BSL   = 3                            ; mirror '\'
XT_SRC   = 4                            ; the beam's source
XT_GOAL  = 5                            ; a receptor, dark
XT_LIT   = 8                            ; ... lit
XT_BEAMH = 9
XT_BEAMV = 10
XT_HIDE  = 12                           ; looks like the abyss
XT_LBR   = 13                           ; a bridge of light

GR_MAXB  = 56                           ; beam tiles
GR_MAXR  = 4                            ; receptors in a room
GR_RETR  = 8                            ; frames between beam checks
GR_MTURN = 60                           ; frames between a mirror's turns (a second)

; mp -> row Y of the room map
gr_row  lda maprow_lo,y
        sta mp
        lda maprow_hi,y
        sta mp+1
        rts

; C=1 if tile A is a beam tile
gr_isbeam
        cmp lv_xt+XT_BEAMH
        beq @y
        cmp lv_xt+XT_BEAMV
        beq @y
        cmp lv_xt+XT_BEAMV+1
        beq @y
        clc
        rts
@y      sec
        rts

; ---------------------------------------------------------------------------
;  entering a room: find the source and the receptors; clean up any beam
;  (or lit receptor) left in the saved map
gr_room lda #0
        sta gr_src
        sta gr_rn
        sta gr_bn
        sta gr_rhit
        sta gr_hint
        lda #1                          ; (the grotto has its own abyss hint)
        sta wmsg
        sta gr_tm                       ; trace on the first frame
        ldy #0
@ry     sty gr_y
        jsr gr_row
        ldy #0
@rx     lda (mp),y
        jsr gr_isbeam
        bcc @nb
        lda lv_tile_floor
        sta (mp),y
        jmp @nx
@nb     cmp lv_xt+XT_LIT
        bne @ng
        lda lv_xt+XT_GOAL
        sta (mp),y
@ng     cmp lv_xt+XT_GOAL
        bne @ns
        ldx gr_rn
        cpx #GR_MAXR
        bcs @nx
        tya
        sta gr_rx,x
        lda gr_y
        sta gr_ry,x
        inc gr_rn
        bne @nx
@ns     cmp lv_xt+XT_SRC
        bne @nx
        sty gr_sx
        lda gr_y
        sta gr_sy
        inc gr_src
@nx     iny
        cpy rw
        bne @rx
        ldy gr_y
        iny
        cpy rh
        bne @ry
        lda gr_src
        beq @x
        ; the beam leaves the source away from the wall at its back
        ldy gr_sy
        dey
        jsr gr_row
        ldy gr_sx
        lda (mp),y
        tax
        lda mapclass,x
        cmp #2
        bne @n1
        lda #0                          ; wall above: shines down
        beq @d
@n1     ldy gr_sy
        iny
        jsr gr_row
        ldy gr_sx
        lda (mp),y
        tax
        lda mapclass,x
        cmp #2
        bne @n2
        lda #1                          ; wall below: up
        bne @d
@n2     ldy gr_sy
        jsr gr_row
        ldy gr_sx
        dey
        lda (mp),y
        tax
        lda mapclass,x
        cmp #2
        bne @n3
        lda #3                          ; wall to the left: right
        bne @d
@n3     lda #2                          ; otherwise: left
@d      sta gr_sd
@x      rts

; ---------------------------------------------------------------------------
gr_frame
        lda gr_mc                       ; a mirror just turned: let it settle
        beq @m
        dec gr_mc
@m      lda gr_src
        beq @x
        dec gr_tm
        bne @x
        lda #GR_RETR
        sta gr_tm
        jsr gr_trace
        jsr gr_same
        bcs @x
        jmp gr_apply
@x      rts

; follow the beam from the source into gr_n* (and gr_nhit)
gr_trace
        lda #0
        sta gr_nn
        sta gr_nhit
        sta gr_st
        lda gr_sx
        sta gr_x
        lda gr_sy
        sta gr_y
        lda gr_sd
        sta gr_d
@step   inc gr_st
        lda gr_st
        cmp #100
        bcs @xx
        ldx gr_d
        lda gr_x
        clc
        adc dxt,x
        sta gr_x
        cmp rw
        bcs @xx
        lda gr_y
        clc
        adc dyt,x
        sta gr_y
        cmp rh
        bcc @in
@xx     rts
@in     tay
        jsr gr_row
        ldy gr_x
        lda (mp),y
        cmp lv_xt+XT_SLASH
        bne @n1
        ldx gr_d
        lda gr_slt,x
        sta gr_d
        jmp @step
@n1     cmp lv_xt+XT_BSL
        bne @n2
        ldx gr_d
        lda gr_bst,x
        sta gr_d
        jmp @step
@n2     cmp lv_xt+XT_GOAL
        beq @goal
        cmp lv_xt+XT_LIT
        beq @goal
        jsr gr_isbeam
        bcs @rec
        tax
        lda solid_tab,x
        cmp #3                          ; over water and the abyss
        bcs @step
        cmp #0
        bne @x
        lda mapclass,x
        cmp #1
        bne @x
@rec    ldx gr_nn
        cpx #GR_MAXB
        bcs @step
        lda gr_x
        sta gr_nx,x
        lda gr_y
        sta gr_ny,x
        lda gr_d
        cmp #2
        bcc @v
        lda lv_xt+XT_BEAMH
        bne @t
@v      lda lv_xt+XT_BEAMV
@t      sta gr_nt,x
        inc gr_nn
        jmp @step
@goal   ldx #0                          ; which receptor?
@g      lda gr_rx,x
        cmp gr_x
        bne @gn
        lda gr_ry,x
        cmp gr_y
        bne @gn
        lda bitv,x
        ora gr_nhit
        sta gr_nhit
@gn     inx
        cpx gr_rn
        bcc @g
@x      rts
; mirror turns: '/' down->left up->right left->down right->up; '\' the others
gr_slt  dta 2, 3, 0, 1
gr_bst  dta 3, 2, 1, 0

; C=1 if the new beam is the one already drawn
gr_same lda gr_nhit
        cmp gr_rhit
        bne @no
        lda gr_nn
        cmp gr_bn
        bne @no
        tax
        beq @yes
@l      dex
        lda gr_nx,x
        cmp gr_bx,x
        bne @no
        lda gr_ny,x
        cmp gr_by,x
        bne @no
        lda gr_nt,x
        cmp gr_bt,x
        bne @no
        txa
        bne @l
@yes    sec
        rts
@no     clc
        rts

; take the old beam up (last first) and lay the new one down
gr_apply
        ldx gr_bn
@r      dex
        bmi @rd
        stx gr_i
        ldy gr_by,x
        sty gr_t2
        jsr gr_row
        ldy gr_bx,x
        lda (mp),y
        jsr gr_isbeam
        bcc @rn
        lda gr_bo,x
        sta (mp),y
        jsr gr_push
@rn     ldx gr_i
        jmp @r
@rd     ldx #0                          ; the receptors, lit or dark
@rc     cpx gr_rn
        bcs @lay
        stx gr_i
        lda bitv,x
        and gr_nhit
        beq @dk
        lda lv_xt+XT_LIT
        bne @st
@dk     lda lv_xt+XT_GOAL
@st     sta gr_t
        ldy gr_ry,x
        sty gr_t2
        jsr gr_row
        ldy gr_rx,x
        lda (mp),y
        cmp gr_t
        beq @rcn
        lda gr_t
        sta (mp),y
        jsr gr_push
@rcn    ldx gr_i
        inx
        bne @rc
@lay    ldx #0
@l      cpx gr_nn
        bcs @done
        stx gr_i
        lda gr_nx,x
        sta gr_bx,x
        lda gr_ny,x
        sta gr_by,x
        lda gr_nt,x
        sta gr_bt,x
        ldy gr_ny,x
        sty gr_t2
        jsr gr_row
        ldy gr_nx,x
        lda (mp),y
        sta gr_bo,x
        lda gr_nt,x
        sta (mp),y
        jsr gr_push
        ldx gr_i
        inx
        bne @l
@done   lda gr_nn
        sta gr_bn
        lda gr_nhit
        sta gr_rhit
        ; every receptor lit: the room's seal opens
        lda gr_rn
        beq @x
        tax
        lda #0
@m      ora bitv-1,x
        dex
        bne @m
        cmp gr_rhit
        bne @x
        jmp gr_open
@x      rts

; redraw tile (Y, gr_t2)
gr_push sty tx_
        lda gr_t2
        sta ty_
        lda #0
        jmp fog_push

; open the room's seals (sealed doors, kind 3, still shut)
gr_open ldx room
        lda dr_first+1,x
        sta gr_e
        lda dr_first,x
        tax
        lda #0
        sta gr_t
@l      cpx gr_e
        bcs @x
        lda dr_kind,x
        cmp #3
        bne @n
        lda door_flag,x
        bne @n
        stx gr_i
        jsr open_door
        inc gr_t
        ldx gr_i
@n      inx
        bne @l
@x      lda gr_t
        beq @r
        lda #MSG_BEAM
        jsr msg_show
        lda #SFX_REVEAL
        ldx #1
        jmp sfx_play
@r      rts

; ---------------------------------------------------------------------------
;  walking into a mirror turns it; walking into the abyss, a hint (once)
gr_bump ldy ty_
        jsr gr_row
        ldy tx_
        lda (mp),y
        cmp lv_xt+XT_SLASH
        beq @m
        cmp lv_xt+XT_BSL
        bne @ab
@m      ldx gr_mc                       ; one turn a second, however long she pushes
        bne @x
        ldx #GR_MTURN
        stx gr_mc
        cmp lv_xt+XT_SLASH
        beq @sl
        lda lv_xt+XT_SLASH
        bne @put
@sl     lda lv_xt+XT_BSL
@put    sta (mp),y
        lda #0
        jsr fog_push
        lda #1                          ; look at the beam again now
        sta gr_tm
        lda #SFX_CLICK
        ldx #0
        jmp sfx_play
@ab     tax
        lda solid_tab,x
        cmp #5
        bne @x
        lda gr_hint
        bne @x
        inc gr_hint
        lda #MSG_ABYSS
        jmp msg_show
@x      rts

; ---------------------------------------------------------------------------
;  Reveal: bridges of light appear over the abyss (and stay)
gr_reveal
        lda #0
        sta gr_t
        ldy #0
@ry     sty gr_y
        jsr gr_row
        ldy #0
@rx     lda (mp),y
        cmp lv_xt+XT_HIDE
        bne @nx
        lda lv_xt+XT_LBR
        sta (mp),y
        sty tx_
        lda gr_y
        sta ty_
        lda #0
        jsr fog_push
        inc gr_t
        ldy gr_y
        jsr gr_row
        ldy tx_
@nx     iny
        cpy rw
        bne @rx
        ldy gr_y
        iny
        cpy rh
        bne @ry
        lda gr_t
        beq @x
        lda #MSG_LBRIDGE
        jsr msg_show
        jsr ice_swap
        jsr map_save
        jsr ice_swap
        lda #1                          ; (the save may have taken the beam)
        sta gr_tm
@x      rts

; ---------------------------------------------------------------------------
gr_src  dta 0
gr_sx   dta 0
gr_sy   dta 0
gr_sd   dta 0
gr_tm   dta 0
gr_mc   dta 0
gr_hint dta 0
gr_rn   dta 0
gr_rx   :GR_MAXR dta 0
gr_ry   :GR_MAXR dta 0
gr_rhit dta 0
gr_nhit dta 0
gr_x    dta 0
gr_y    dta 0
gr_d    dta 0
gr_st   dta 0
gr_i    dta 0
gr_t    dta 0
gr_e    dta 0
gr_t2   dta 0
gr_nn   dta 0
gr_bn   dta 0
gr_nx   :GR_MAXB dta 0
gr_ny   :GR_MAXB dta 0
gr_nt   :GR_MAXB dta 0
gr_bx   :GR_MAXB dta 0
gr_by   :GR_MAXB dta 0
gr_bt   :GR_MAXB dta 0
gr_bo   :GR_MAXB dta 0

        .if * > BOSS_OVL_END
        .error "grotto overlay too big"
        .endif
