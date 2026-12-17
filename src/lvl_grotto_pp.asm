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
        beq gr_isbeam_y
        cmp lv_xt+XT_BEAMV
        beq gr_isbeam_y
        cmp lv_xt+XT_BEAMV+1
        beq gr_isbeam_y
        clc
        rts
gr_isbeam_y      sec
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
gr_room_ry     sty gr_y
        jsr gr_row
        ldy #0
gr_room_rx     lda (mp),y
        jsr gr_isbeam
        bcc gr_room_nb
        lda lv_tile_floor
        sta (mp),y
        jmp gr_room_nx
gr_room_nb     cmp lv_xt+XT_LIT
        bne gr_room_ng
        lda lv_xt+XT_GOAL
        sta (mp),y
gr_room_ng     cmp lv_xt+XT_GOAL
        bne gr_room_ns
        ldx gr_rn
        cpx #GR_MAXR
        bcs gr_room_nx
        tya
        sta gr_rx,x
        lda gr_y
        sta gr_ry,x
        inc gr_rn
        bne gr_room_nx
gr_room_ns     cmp lv_xt+XT_SRC
        bne gr_room_nx
        sty gr_sx
        lda gr_y
        sta gr_sy
        inc gr_src
gr_room_nx     iny
        cpy rw
        bne gr_room_rx
        ldy gr_y
        iny
        cpy rh
        bne gr_room_ry
        lda gr_src
        beq gr_room_x
        ; the beam leaves the source away from the wall at its back
        ldy gr_sy
        dey
        jsr gr_row
        ldy gr_sx
        lda (mp),y
        tax
        lda mapclass,x
        cmp #2
        bne gr_room_n1
        lda #0                          ; wall above: shines down
        beq gr_room_d
gr_room_n1     ldy gr_sy
        iny
        jsr gr_row
        ldy gr_sx
        lda (mp),y
        tax
        lda mapclass,x
        cmp #2
        bne gr_room_n2
        lda #1                          ; wall below: up
        bne gr_room_d
gr_room_n2     ldy gr_sy
        jsr gr_row
        ldy gr_sx
        dey
        lda (mp),y
        tax
        lda mapclass,x
        cmp #2
        bne gr_room_n3
        lda #3                          ; wall to the left: right
        bne gr_room_d
gr_room_n3     lda #2                          ; otherwise: left
gr_room_d      sta gr_sd
gr_room_x      rts

; ---------------------------------------------------------------------------
gr_frame
        lda gr_mc                       ; a mirror just turned: let it settle
        beq gr_frame_m
        dec gr_mc
gr_frame_m      lda gr_src
        beq gr_frame_x
        dec gr_tm
        bne gr_frame_x
        lda #GR_RETR
        sta gr_tm
        jsr gr_trace
        jsr gr_same
        bcs gr_frame_x
        jmp gr_apply
gr_frame_x      rts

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
gr_trace_step   inc gr_st
        lda gr_st
        cmp #100
        bcs gr_trace_xx
        ldx gr_d
        lda gr_x
        clc
        adc dxt,x
        sta gr_x
        cmp rw
        bcs gr_trace_xx
        lda gr_y
        clc
        adc dyt,x
        sta gr_y
        cmp rh
        bcc gr_trace_in
gr_trace_xx     rts
gr_trace_in     tay
        jsr gr_row
        ldy gr_x
        lda (mp),y
        cmp lv_xt+XT_SLASH
        bne gr_trace_n1
        ldx gr_d
        lda gr_slt,x
        sta gr_d
        jmp gr_trace_step
gr_trace_n1     cmp lv_xt+XT_BSL
        bne gr_trace_n2
        ldx gr_d
        lda gr_bst,x
        sta gr_d
        jmp gr_trace_step
gr_trace_n2     cmp lv_xt+XT_GOAL
        beq gr_trace_goal
        cmp lv_xt+XT_LIT
        beq gr_trace_goal
        jsr gr_isbeam
        bcs gr_trace_rec
        tax
        lda solid_tab,x
        cmp #3                          ; over water and the abyss
        bcs gr_trace_step
        cmp #0
        bne gr_trace_x
        lda mapclass,x
        cmp #1
        bne gr_trace_x
gr_trace_rec    ldx gr_nn
        cpx #GR_MAXB
        bcs gr_trace_step
        lda gr_x
        sta gr_nx,x
        lda gr_y
        sta gr_ny,x
        lda gr_d
        cmp #2
        bcc gr_trace_v
        lda lv_xt+XT_BEAMH
        bne gr_trace_t
gr_trace_v      lda lv_xt+XT_BEAMV
gr_trace_t      sta gr_nt,x
        inc gr_nn
        jmp gr_trace_step
gr_trace_goal   ldx #0                          ; which receptor?
gr_trace_g      lda gr_rx,x
        cmp gr_x
        bne gr_trace_gn
        lda gr_ry,x
        cmp gr_y
        bne gr_trace_gn
        lda bitv,x
        ora gr_nhit
        sta gr_nhit
gr_trace_gn     inx
        cpx gr_rn
        bcc gr_trace_g
gr_trace_x      rts
; mirror turns: '/' down->left up->right left->down right->up; '\' the others
gr_slt  dta 2, 3, 0, 1
gr_bst  dta 3, 2, 1, 0

; C=1 if the new beam is the one already drawn
gr_same lda gr_nhit
        cmp gr_rhit
        bne gr_same_no
        lda gr_nn
        cmp gr_bn
        bne gr_same_no
        tax
        beq gr_same_yes
gr_same_l      dex
        lda gr_nx,x
        cmp gr_bx,x
        bne gr_same_no
        lda gr_ny,x
        cmp gr_by,x
        bne gr_same_no
        lda gr_nt,x
        cmp gr_bt,x
        bne gr_same_no
        txa
        bne gr_same_l
gr_same_yes    sec
        rts
gr_same_no     clc
        rts

; take the old beam up (last first) and lay the new one down
gr_apply
        ldx gr_bn
gr_apply_r      dex
        bmi gr_apply_rd
        stx gr_i
        ldy gr_by,x
        sty gr_t2
        jsr gr_row
        ldy gr_bx,x
        lda (mp),y
        jsr gr_isbeam
        bcc gr_apply_rn
        lda gr_bo,x
        sta (mp),y
        jsr gr_push
gr_apply_rn     ldx gr_i
        jmp gr_apply_r
gr_apply_rd     ldx #0                          ; the receptors, lit or dark
gr_apply_rc     cpx gr_rn
        bcs gr_apply_lay
        stx gr_i
        lda bitv,x
        and gr_nhit
        beq gr_apply_dk
        lda lv_xt+XT_LIT
        bne gr_apply_st
gr_apply_dk     lda lv_xt+XT_GOAL
gr_apply_st     sta gr_t
        ldy gr_ry,x
        sty gr_t2
        jsr gr_row
        ldy gr_rx,x
        lda (mp),y
        cmp gr_t
        beq gr_apply_rcn
        lda gr_t
        sta (mp),y
        jsr gr_push
gr_apply_rcn    ldx gr_i
        inx
        bne gr_apply_rc
gr_apply_lay    ldx #0
gr_apply_l      cpx gr_nn
        bcs gr_apply_done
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
        bne gr_apply_l
gr_apply_done   lda gr_nn
        sta gr_bn
        lda gr_nhit
        sta gr_rhit
        ; every receptor lit: the room's seal opens
        lda gr_rn
        beq gr_apply_x
        tax
        lda #0
gr_apply_m      ora bitv-1,x
        dex
        bne gr_apply_m
        cmp gr_rhit
        bne gr_apply_x
        jmp gr_open
gr_apply_x      rts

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
gr_open_l      cpx gr_e
        bcs gr_open_x
        lda dr_kind,x
        cmp #3
        bne gr_open_n
        lda door_flag,x
        bne gr_open_n
        stx gr_i
        jsr open_door
        inc gr_t
        ldx gr_i
gr_open_n      inx
        bne gr_open_l
gr_open_x      lda gr_t
        beq gr_open_r
        lda #MSG_BEAM
        jsr msg_show
        lda #SFX_REVEAL
        ldx #1
        jmp sfx_play
gr_open_r      rts

; ---------------------------------------------------------------------------
;  walking into a mirror turns it; walking into the abyss, a hint (once)
gr_bump ldy ty_
        jsr gr_row
        ldy tx_
        lda (mp),y
        cmp lv_xt+XT_SLASH
        beq gr_bump_m
        cmp lv_xt+XT_BSL
        bne gr_bump_ab
gr_bump_m      ldx gr_mc                       ; one turn a second, however long she pushes
        bne gr_bump_x
        ldx #GR_MTURN
        stx gr_mc
        cmp lv_xt+XT_SLASH
        beq gr_bump_sl
        lda lv_xt+XT_SLASH
        bne gr_bump_put
gr_bump_sl     lda lv_xt+XT_BSL
gr_bump_put    sta (mp),y
        lda #0
        jsr fog_push
        lda #1                          ; look at the beam again now
        sta gr_tm
        lda #SFX_CLICK
        ldx #0
        jmp sfx_play
gr_bump_ab     tax
        lda solid_tab,x
        cmp #5
        bne gr_bump_x
        lda gr_hint
        bne gr_bump_x
        inc gr_hint
        lda #MSG_ABYSS
        jmp msg_show
gr_bump_x      rts

; ---------------------------------------------------------------------------
;  Reveal: bridges of light appear over the abyss (and stay)
gr_reveal
        lda #0
        sta gr_t
        ldy #0
gr_reveal_ry     sty gr_y
        jsr gr_row
        ldy #0
gr_reveal_rx     lda (mp),y
        cmp lv_xt+XT_HIDE
        bne gr_reveal_nx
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
gr_reveal_nx     iny
        cpy rw
        bne gr_reveal_rx
        ldy gr_y
        iny
        cpy rh
        bne gr_reveal_ry
        lda gr_t
        beq gr_reveal_x
        lda #MSG_LBRIDGE
        jsr msg_show
        jsr ice_swap
        jsr map_save
        jsr ice_swap
        lda #1                          ; (the save may have taken the beam)
        sta gr_tm
gr_reveal_x      rts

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
