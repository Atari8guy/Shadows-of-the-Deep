; ===========================================================================
;  SHADOWS OF THE DEEP - level overlay: the Sorcerer's Labyrinth (Milestone 11)
;  Loaded with the level to BOSS_OVL (the labyrinth has no boss).
;  - Teleport pads: stepping onto a pad puts Kira on its twin (the other pad
;    of the same kind in the room).  She must step off before it works again.
;  - Force barriers: cyan and magenta.  Walking into a crystal switch, or
;    shooting it, swaps every barrier in the room (standing ones drop, dropped
;    ones rise) - unless one would rise where she stands.
;  - Illusions: walls you can walk through; Reveal shows them (for good).
;  - Shadow Spirits (ai 4) drift through walls.  Dark Mages are archers (in
;    the main program) that blink away when she comes close.
; ===========================================================================
        opt h-
        icl '../build/main_syms.inc'
        org BOSS_OVL
        jmp lb_rts                      ; +0  boss: on entering a room
        jmp lb_rts                      ; +3  boss: every frame
        jmp lb_rts                      ; +6  boss: the blade box
        jmp lb_noproj                   ; +9  boss: projectile check
        jmp lb_rts                      ; +12 boss: sprites
        jmp lb_room                     ; +15 entering a room
        jmp lb_frame                    ; +18 every frame
        jmp lb_bump                     ; +21 she walked into (tx_, ty_)
        jmp lb_rts                      ; +24 the level's own sprites
        jmp lb_ai                       ; +27 Shadow Spirits
        jmp lb_rts                      ; +30 Lightning (boss)
        jmp lb_reveal                   ; +33 Reveal was cast
        jmp lb_pwall                    ; +36 a shot struck a wall

lb_noproj
        clc
lb_rts  rts

XT_PAD1  = 2                            ; three pairs of pads: 2, 3, 4
XT_PAD3  = 4
XT_CUP   = 5                            ; cyan barrier standing
XT_CDN   = 8                            ; ... down
XT_MUP   = 9                            ; magenta standing
XT_MDN   = 10
XT_SW0   = 11                           ; the switch (cyan standing)
XT_SW1   = 12                           ; (magenta standing)
XT_ILLR  = 13                           ; an illusion, shown up

LB_MAGE  = 3                            ; the Dark Mage's kind (ENEMY_KINDS)
LB_BLNK  = 150                          ; frames between a mage's blinks
LB_NEAR  = 44                           ; it blinks when she comes this close
LB_MAXP  = 8                            ; pads in a room

lb_row  lda maprow_lo,y
        sta mp
        lda maprow_hi,y
        sta mp+1
        rts

; ---------------------------------------------------------------------------
lb_room lda #0
        sta lb_pn
        lda #1                          ; (no teleport the moment she arrives)
        sta lb_lock
        ldx #MAXE-1
        lda #60
lb_room_c      sta lb_cd,x
        dex
        bpl lb_room_c
        ldy #0                          ; find the pads
lb_room_ry     sty lb_y
        jsr lb_row
        ldy #0
lb_room_rx     lda (mp),y                      ; (the three pads' tiles need not
        cmp lv_xt+XT_PAD1               ;  be numbered in a row)
        beq lb_room_pad
        cmp lv_xt+XT_PAD1+1
        beq lb_room_pad
        cmp lv_xt+XT_PAD3
        bne lb_room_nx
lb_room_pad    ldx lb_pn
        cpx #LB_MAXP
        bcs lb_room_nx
        sta lb_pt,x
        tya
        sta lb_px,x
        lda lb_y
        sta lb_py,x
        inc lb_pn
lb_room_nx     iny
        cpy rw
        bne lb_room_rx
        ldy lb_y
        iny
        cpy rh
        bne lb_room_ry
        rts

; ---------------------------------------------------------------------------
lb_frame
        lda lb_fcd                      ; (a switch takes one strike at a time)
        beq lb_frame_f
        dec lb_fcd
        lda lb_fcd                      ; and its tile is drawn again once she
        cmp #10                         ; has stepped back from it
        bne lb_frame_f
        lda lb_swx
        sta tx_
        lda lb_swy
        sta ty_
        lda #0
        jsr fog_push
lb_frame_f      jsr lb_pads
        jmp lb_mages

; her feet tile -> lb_hx, lb_hy
lb_feet lda hx
        clc
        adc #8
        pha
        lda hx+1
        adc #0
        tax
        pla
        jsr shr4
        sta lb_hx
        lda hy
        clc
        adc #20
        pha
        lda hy+1
        adc #0
        tax
        pla
        jsr shr4
        sta lb_hy
        rts

; on a pad (and not just arrived)?  to its twin
lb_pads lda lb_pn
        beq lb_pads_x
        lda hst
        cmp #HS_DEAD
        beq lb_pads_x
        jsr lb_feet
        ldx #0
lb_pads_f      lda lb_px,x
        cmp lb_hx
        bne lb_pads_n
        lda lb_py,x
        cmp lb_hy
        beq lb_pads_on
lb_pads_n      inx
        cpx lb_pn
        bne lb_pads_f
        lda #0                          ; off every pad: ready again
        sta lb_lock
lb_pads_x      rts
lb_pads_on     lda lb_lock
        bne lb_pads_x
        lda lb_pt,x                     ; its twin: the same pad, elsewhere
        sta lb_t
        stx lb_i
        ldx #0
lb_pads_t      cpx lb_i
        beq lb_pads_tn
        lda lb_pt,x
        cmp lb_t
        beq lb_pads_go
lb_pads_tn     inx
        cpx lb_pn
        bne lb_pads_t
        rts
lb_pads_go     stx lb_i
        jsr lb_sparkher
        ldx lb_i
        lda lb_px,x                     ; hx = x*16, hy = y*16 - 8
        jsr lb_x16
        sta hx
        stx hx+1
        ldx lb_i
        lda lb_py,x
        jsr lb_x16
        sec
        sbc #8
        sta hy
        txa
        sbc #0
        sta hy+1
        lda #0
        sta hkb
        lda #1
        sta lb_lock
        jsr lb_sparkher
        jsr lb_sight
        lda #SFX_REVEAL
        ldx #0
        jmp sfx_play

; what she sees from where she now stands
lb_sight
        lda #0                          ; (exactly as on entering a room:
        tax                             ;  nothing in sight, the room drawn
lb_sight_cv     sta visa,x                      ;  afresh, then what she sees)
        sta visa+256,x
        sta visa+384,x
        inx
        bne lb_sight_cv
        lda #1
        sta stamp
        lda #0
        sta nold
        sta lhalf
        sta oldpend
        sta vstage
        sta fq_h
        sta fq_t
        jsr clear_buffers
        jsr draw_explored
        jsr hero_tile
        lda ftx
        sta lftx
        lda fty
        sta lfty
        jsr vis_recompute
lb_sight_vf     jsr vis_finish
        lda vstage
        bne lb_sight_vf
        jsr vis_oldpass
        jsr vis_oldpass
        jsr fog_flush
        jmp cam_update

lb_sparkher
        lda hx
        clc
        adc #8
        sta px
        lda hx+1
        adc #0
        sta px+1
        lda hy
        clc
        adc #12
        sta py
        lda hy+1
        adc #0
        sta py+1
        jmp spawn_spark

; tile A -> pixels (A low, X high)
lb_x16  ldx #0
        stx lb_h
        asl @
        rol lb_h
        asl @
        rol lb_h
        asl @
        rol lb_h
        asl @
        rol lb_h
        ldx lb_h
        rts

; ---------------------------------------------------------------------------
;  Dark Mages blink away when she comes close (and then go on as archers)
lb_mages
        jsr lb_feet
        ldx #0
lb_mages_l      stx ei
        lda e_type,x
        cmp #LB_MAGE
        bne lb_mages_n
        lda e_st,x
        cmp #ES_IDLE
        bcc lb_mages_n
        cmp #ES_HURT                    ; (idle .. cool)
        bcs lb_mages_n
        lda lb_cd,x
        beq lb_mages_rdy
        dec lb_cd,x
        jmp lb_mages_n
lb_mages_rdy    jsr e_delta
        lda adx
        cmp #LB_NEAR
        bcs lb_mages_n
        lda ady
        cmp #LB_NEAR
        bcs lb_mages_n
        jsr lb_blink
lb_mages_n      ldx ei
        inx
        cpx #MAXE
        bne lb_mages_l
        rts

; somewhere open, well away from her
lb_blink
        lda #12
        sta lb_t
lb_blink_try    jsr lb_rand
        and #$1F
        cmp rw
        bcs lb_blink_no
        cmp #2
        bcc lb_blink_no
        sta lb_nx
        jsr lb_rand
        and #$1F
        cmp rh
        bcs lb_blink_no
        cmp #2
        bcc lb_blink_no
        sta lb_ny
        sec                             ; far enough (5 tiles, either way)?
        sbc lb_hy
        bcs lb_blink_dy
        eor #$FF
        adc #1
lb_blink_dy     cmp #5
        bcs lb_blink_far
        lda lb_nx
        sec
        sbc lb_hx
        bcs lb_blink_dx
        eor #$FF
        adc #1
lb_blink_dx     cmp #5
        bcc lb_blink_no
lb_blink_far    ldy lb_ny                       ; open floor (not a pad)?
        jsr lb_row
        ldy lb_nx
        lda (mp),y
        tax
        lda solid_tab,x
        bne lb_blink_no
        lda mapclass,x
        cmp #1
        bne lb_blink_no
        txa
        cmp lv_xt+XT_PAD1
        beq lb_blink_no
        cmp lv_xt+XT_PAD1+1
        beq lb_blink_no
        cmp lv_xt+XT_PAD3
        beq lb_blink_no
        jmp lb_blink_move
lb_blink_no     dec lb_t
        bne lb_blink_try
        ldx ei                          ; nowhere: try again later
        lda #20
        sta lb_cd,x
        rts
lb_blink_move   jsr lb_sparkit
        ldx ei
        lda lb_nx
        jsr lb_x16
        txa
        ldx ei
        sta e_xh,x
        lda lb_nx
        jsr lb_x16
        ldx ei
        sta e_xl,x
        lda lb_ny
        jsr lb_x16
        sec
        sbc #8
        pha
        txa
        sbc #0
        ldx ei
        sta e_yh,x
        pla
        sta e_yl,x
        lda #LB_BLNK
        sta lb_cd,x
        jsr lb_sparkit
        lda #SFX_REVEAL
        ldx #1
        jmp sfx_play

lb_sparkit
        ldx ei
        lda e_xl,x
        clc
        adc #8
        sta px
        lda e_xh,x
        adc #0
        sta px+1
        lda e_yl,x
        clc
        adc #12
        sta py
        lda e_yh,x
        adc #0
        sta py+1
        jmp spawn_spark

lb_rand lda lb_rng
        asl @
        bcc lb_rand_n
        eor #$1D
lb_rand_n      sta lb_rng
        eor frame
        rts

; ---------------------------------------------------------------------------
;  walking into a switch, or shooting one, swaps the barriers
lb_bump ldy ty_
        jsr lb_row
        ldy tx_
        lda (mp),y
        cmp lv_xt+XT_SW0
        beq lb_flip
        cmp lv_xt+XT_SW1
        beq lb_flip
        rts

lb_pwall
        lda cx
        ldx cx+1
        jsr shr4
        sta tx_
        lda cy
        ldx cy+1
        jsr shr4
        sta ty_
        jmp lb_bump

lb_flip lda lb_fcd                      ; (one swap per strike: leaning on it
        beq lb_flip_go                         ;  doesn't swap it back and forth)
        lda #20
        sta lb_fcd
        rts
lb_flip_go     lda #20
        sta lb_fcd
        lda tx_
        sta lb_swx
        lda ty_
        sta lb_swy
        jsr lb_feet
        ; would a rising barrier come up where she stands?
        jsr lb_corners
        ldy #0
lb_flip_ry     sty lb_y
        jsr lb_row
        ldy #0
lb_flip_rx     lda (mp),y
        cmp lv_xt+XT_CDN
        beq lb_flip_rise
        cmp lv_xt+XT_MDN
        bne lb_flip_nx
lb_flip_rise   ldx #3
lb_flip_c      tya
        cmp lb_cx,x
        bne lb_flip_cn
        lda lb_y
        cmp lb_cy,x
        beq lb_flip_no
lb_flip_cn     dex
        bpl lb_flip_c
lb_flip_nx     iny
        cpy rw
        bne lb_flip_rx
        ldy lb_y
        iny
        cpy rh
        bne lb_flip_ry
        ; swap them all
        ldy #0
lb_flip_sy     sty lb_y
        jsr lb_row
        ldy #0
lb_flip_sx     lda (mp),y
        ldx #5
lb_flip_m      cmp lb_from,x
        beq lb_flip_sw
        dex
        bpl lb_flip_m
        bmi lb_flip_sn
lb_flip_sw     lda lb_to_i,x
        tax
        lda lv_xt,x
        sta (mp),y
        sty lb_i
        sty tx_
        lda lb_y
        sta ty_
        lda #0
        jsr fog_push
        ldy lb_y
        jsr lb_row
        ldy lb_i
lb_flip_sn     iny
        cpy rw
        bne lb_flip_sx
        ldy lb_y
        iny
        cpy rh
        bne lb_flip_sy
        lda #SFX_ZAP
        ldx #1
        jmp sfx_play
lb_flip_no     lda #SFX_FIZZLE                 ; she's in the way
        ldx #1
        jmp sfx_play

; the tiles each swaps from and to (filled in on first use: lv_xt indices)
lb_to_i dta XT_CDN, XT_CUP, XT_MDN, XT_MUP, XT_SW1, XT_SW0
lb_from dta 0, 0, 0, 0, 0, 0

; her four foot-box corner tiles -> lb_cx, lb_cy; and the swap table
lb_corners
        ldy #3
lb_corners_c      sty lb_i
        lda hx
        clc
        adc ice_bx,y
        pha
        lda hx+1
        adc #0
        tax
        pla
        jsr shr4
        ldy lb_i
        sta lb_cx,y
        lda hy
        clc
        adc ice_by,y
        pha
        lda hy+1
        adc #0
        tax
        pla
        jsr shr4
        ldy lb_i
        sta lb_cy,y
        dey
        bpl lb_corners_c
        lda lv_xt+XT_CUP
        sta lb_from
        lda lv_xt+XT_CDN
        sta lb_from+1
        lda lv_xt+XT_MUP
        sta lb_from+2
        lda lv_xt+XT_MDN
        sta lb_from+3
        lda lv_xt+XT_SW0
        sta lb_from+4
        lda lv_xt+XT_SW1
        sta lb_from+5
        rts

; ---------------------------------------------------------------------------
;  Reveal: illusions (the only walls you can walk into) are shown for good
lb_reveal
        lda #0
        sta lb_t
        ldy #0
lb_reveal_ry     sty lb_y
        jsr lb_row
        ldy #0
lb_reveal_rx     lda (mp),y
        tax
        lda solid_tab,x
        bne lb_reveal_nx
        lda mapclass,x
        cmp #2
        bne lb_reveal_nx
        lda lv_xt+XT_ILLR
        sta (mp),y
        sty lb_i
        sty tx_
        lda lb_y
        sta ty_
        lda #0
        jsr fog_push
        inc lb_t
        ldy lb_y
        jsr lb_row
        ldy lb_i
lb_reveal_nx     iny
        cpy rw
        bne lb_reveal_rx
        ldy lb_y
        iny
        cpy rh
        bne lb_reveal_ry
        lda lb_t
        beq lb_reveal_x
        lda #MSG_ILLU
        jsr msg_show
        jsr ice_swap
        jsr map_save
        jmp ice_swap
lb_reveal_x      rts

; ---------------------------------------------------------------------------
;  SHADOW SPIRITS (ai 4): drift straight at her, through anything; touch, and
;  drift off again
LB_SREACH_X = 12
LB_SREACH_Y = 14
LB_SRET     = 24

lb_ai   lda e_st,x
        cmp #ES_IDLE
        bne lb_ai_c
        inc e_an,x
        jmp e_idle
lb_ai_c      cmp #ES_COOL
        bne lb_ai_ch
        jmp lb_scool
lb_ai_ch     cmp #ES_CHASE
        beq lb_schase
        lda #ES_CHASE
        sta e_st,x
        rts

lb_schase
        lda hst
        cmp #HS_DEAD
        bne lb_schase_alive
        lda #ES_IDLE
        sta e_st,x
        rts
lb_schase_alive  inc e_an,x
        jsr e_delta
        lda adx
        cmp #LB_SREACH_X
        bcs lb_schase_drift
        lda ady
        cmp #LB_SREACH_Y
        bcs lb_schase_drift
        ldx ei                          ; its cold touch
        ldy e_type,x
        lda ty_dmg,y
        sta edmg
        lda e_dir,x
        jsr hurt_hero
        ldx ei
        lda #ES_COOL
        sta e_st,x
        ldy e_type,x
        lda ty_cool,y
        sta e_tm,x
        rts
lb_schase_drift  lda frame                       ; two steps in three
        and #3
        beq lb_schase_x
        lda #0
        sta lb_sgn
        jmp lb_sstep
lb_schase_x      rts

; a pixel along each axis toward her (lb_sgn = 0), or away (lb_sgn = $FF)
lb_sstep
        ldx ei
        lda ddx+1                       ; across
        eor lb_sgn
        bmi lb_sstep_l
        lda adx
        beq lb_sstep_v
        inc e_xl,x
        bne lb_sstep_f1
        inc e_xh,x
lb_sstep_f1     lda #3
        sta e_dir,x
        jmp lb_sstep_v
lb_sstep_l      lda adx
        beq lb_sstep_v
        lda e_xl,x
        bne lb_sstep_l2
        dec e_xh,x
lb_sstep_l2     dec e_xl,x
        lda #2
        sta e_dir,x
lb_sstep_v      lda ddy+1                       ; up and down
        eor lb_sgn
        bmi lb_sstep_u
        lda ady
        beq lb_sstep_x
        inc e_yl,x
        bne lb_sstep_x
        inc e_yh,x
        rts
lb_sstep_u      lda ady
        beq lb_sstep_x
        lda e_yl,x
        bne lb_sstep_u2
        dec e_yh,x
lb_sstep_u2     dec e_yl,x
lb_sstep_x      rts

lb_scool
        inc e_an,x
        dec e_tm,x
        bne lb_scool_r
        lda #ES_CHASE
        sta e_st,x
        rts
lb_scool_r      ldy e_type,x                    ; drifts off for a moment
        lda ty_cool,y
        sec
        sbc e_tm,x
        cmp #LB_SRET
        bcs lb_scool_x
        jsr e_delta
        lda #$FF
        sta lb_sgn
        jmp lb_sstep
lb_scool_x      rts

; ---------------------------------------------------------------------------
lb_pn   dta 0
lb_px   :LB_MAXP dta 0
lb_py   :LB_MAXP dta 0
lb_pt   :LB_MAXP dta 0
lb_lock dta 0
lb_hx   dta 0
lb_hy   dta 0
lb_y    dta 0
lb_i    dta 0
lb_t    dta 0
lb_h    dta 0
lb_nx   dta 0
lb_ny   dta 0
lb_sgn  dta 0
lb_fcd  dta 0
lb_swx  dta 0
lb_swy  dta 0
lb_rng  dta $A7
lb_cx   :4 dta 0
lb_cy   :4 dta 0
lb_cd   :MAXE dta 0

        .if * > BOSS_OVL_END
        .error "labyrinth overlay too big"
        .endif
