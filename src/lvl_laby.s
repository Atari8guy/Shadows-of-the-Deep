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
@c      sta lb_cd,x
        dex
        bpl @c
        ldy #0                          ; find the pads
@ry     sty lb_y
        jsr lb_row
        ldy #0
@rx     lda (mp),y                      ; (the three pads' tiles need not
        cmp lv_xt+XT_PAD1               ;  be numbered in a row)
        beq @pad
        cmp lv_xt+XT_PAD1+1
        beq @pad
        cmp lv_xt+XT_PAD3
        bne @nx
@pad    ldx lb_pn
        cpx #LB_MAXP
        bcs @nx
        sta lb_pt,x
        tya
        sta lb_px,x
        lda lb_y
        sta lb_py,x
        inc lb_pn
@nx     iny
        cpy rw
        bne @rx
        ldy lb_y
        iny
        cpy rh
        bne @ry
        rts

; ---------------------------------------------------------------------------
lb_frame
        lda lb_fcd                      ; (a switch takes one strike at a time)
        beq @f
        dec lb_fcd
        lda lb_fcd                      ; and its tile is drawn again once she
        cmp #10                         ; has stepped back from it
        bne @f
        lda lb_swx
        sta tx_
        lda lb_swy
        sta ty_
        lda #0
        jsr fog_push
@f      jsr lb_pads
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
        beq @x
        lda hst
        cmp #HS_DEAD
        beq @x
        jsr lb_feet
        ldx #0
@f      lda lb_px,x
        cmp lb_hx
        bne @n
        lda lb_py,x
        cmp lb_hy
        beq @on
@n      inx
        cpx lb_pn
        bne @f
        lda #0                          ; off every pad: ready again
        sta lb_lock
@x      rts
@on     lda lb_lock
        bne @x
        lda lb_pt,x                     ; its twin: the same pad, elsewhere
        sta lb_t
        stx lb_i
        ldx #0
@t      cpx lb_i
        beq @tn
        lda lb_pt,x
        cmp lb_t
        beq @go
@tn     inx
        cpx lb_pn
        bne @t
        rts
@go     stx lb_i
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
@cv     sta visa,x                      ;  afresh, then what she sees)
        sta visa+256,x
        sta visa+384,x
        inx
        bne @cv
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
@vf     jsr vis_finish
        lda vstage
        bne @vf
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
@l      stx ei
        lda e_type,x
        cmp #LB_MAGE
        bne @n
        lda e_st,x
        cmp #ES_IDLE
        bcc @n
        cmp #ES_HURT                    ; (idle .. cool)
        bcs @n
        lda lb_cd,x
        beq @rdy
        dec lb_cd,x
        jmp @n
@rdy    jsr e_delta
        lda adx
        cmp #LB_NEAR
        bcs @n
        lda ady
        cmp #LB_NEAR
        bcs @n
        jsr lb_blink
@n      ldx ei
        inx
        cpx #MAXE
        bne @l
        rts

; somewhere open, well away from her
lb_blink
        lda #12
        sta lb_t
@try    jsr lb_rand
        and #$1F
        cmp rw
        bcs @no
        cmp #2
        bcc @no
        sta lb_nx
        jsr lb_rand
        and #$1F
        cmp rh
        bcs @no
        cmp #2
        bcc @no
        sta lb_ny
        sec                             ; far enough (5 tiles, either way)?
        sbc lb_hy
        bcs @dy
        eor #$FF
        adc #1
@dy     cmp #5
        bcs @far
        lda lb_nx
        sec
        sbc lb_hx
        bcs @dx
        eor #$FF
        adc #1
@dx     cmp #5
        bcc @no
@far    ldy lb_ny                       ; open floor (not a pad)?
        jsr lb_row
        ldy lb_nx
        lda (mp),y
        tax
        lda solid_tab,x
        bne @no
        lda mapclass,x
        cmp #1
        bne @no
        txa
        cmp lv_xt+XT_PAD1
        beq @no
        cmp lv_xt+XT_PAD1+1
        beq @no
        cmp lv_xt+XT_PAD3
        beq @no
        jmp @move
@no     dec lb_t
        bne @try
        ldx ei                          ; nowhere: try again later
        lda #20
        sta lb_cd,x
        rts
@move   jsr lb_sparkit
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
        bcc @n
        eor #$1D
@n      sta lb_rng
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
        beq @go                         ;  doesn't swap it back and forth)
        lda #20
        sta lb_fcd
        rts
@go     lda #20
        sta lb_fcd
        lda tx_
        sta lb_swx
        lda ty_
        sta lb_swy
        jsr lb_feet
        ; would a rising barrier come up where she stands?
        jsr lb_corners
        ldy #0
@ry     sty lb_y
        jsr lb_row
        ldy #0
@rx     lda (mp),y
        cmp lv_xt+XT_CDN
        beq @rise
        cmp lv_xt+XT_MDN
        bne @nx
@rise   ldx #3
@c      tya
        cmp lb_cx,x
        bne @cn
        lda lb_y
        cmp lb_cy,x
        beq @no
@cn     dex
        bpl @c
@nx     iny
        cpy rw
        bne @rx
        ldy lb_y
        iny
        cpy rh
        bne @ry
        ; swap them all
        ldy #0
@sy     sty lb_y
        jsr lb_row
        ldy #0
@sx     lda (mp),y
        ldx #5
@m      cmp lb_from,x
        beq @sw
        dex
        bpl @m
        bmi @sn
@sw     lda lb_to_i,x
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
@sn     iny
        cpy rw
        bne @sx
        ldy lb_y
        iny
        cpy rh
        bne @sy
        lda #SFX_ZAP
        ldx #1
        jmp sfx_play
@no     lda #SFX_FIZZLE                 ; she's in the way
        ldx #1
        jmp sfx_play

; the tiles each swaps from and to (filled in on first use: lv_xt indices)
lb_to_i dta XT_CDN, XT_CUP, XT_MDN, XT_MUP, XT_SW1, XT_SW0
lb_from dta 0, 0, 0, 0, 0, 0

; her four foot-box corner tiles -> lb_cx, lb_cy; and the swap table
lb_corners
        ldy #3
@c      sty lb_i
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
        bpl @c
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
@ry     sty lb_y
        jsr lb_row
        ldy #0
@rx     lda (mp),y
        tax
        lda solid_tab,x
        bne @nx
        lda mapclass,x
        cmp #2
        bne @nx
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
@nx     iny
        cpy rw
        bne @rx
        ldy lb_y
        iny
        cpy rh
        bne @ry
        lda lb_t
        beq @x
        lda #MSG_ILLU
        jsr msg_show
        jsr ice_swap
        jsr map_save
        jmp ice_swap
@x      rts

; ---------------------------------------------------------------------------
;  SHADOW SPIRITS (ai 4): drift straight at her, through anything; touch, and
;  drift off again
LB_SREACH_X = 12
LB_SREACH_Y = 14
LB_SRET     = 24

lb_ai   lda e_st,x
        cmp #ES_IDLE
        bne @c
        inc e_an,x
        jmp e_idle
@c      cmp #ES_COOL
        bne @ch
        jmp lb_scool
@ch     cmp #ES_CHASE
        beq lb_schase
        lda #ES_CHASE
        sta e_st,x
        rts

lb_schase
        lda hst
        cmp #HS_DEAD
        bne @alive
        lda #ES_IDLE
        sta e_st,x
        rts
@alive  inc e_an,x
        jsr e_delta
        lda adx
        cmp #LB_SREACH_X
        bcs @drift
        lda ady
        cmp #LB_SREACH_Y
        bcs @drift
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
@drift  lda frame                       ; two steps in three
        and #3
        beq @x
        lda #0
        sta lb_sgn
        jmp lb_sstep
@x      rts

; a pixel along each axis toward her (lb_sgn = 0), or away (lb_sgn = $FF)
lb_sstep
        ldx ei
        lda ddx+1                       ; across
        eor lb_sgn
        bmi @l
        lda adx
        beq @v
        inc e_xl,x
        bne @f1
        inc e_xh,x
@f1     lda #3
        sta e_dir,x
        jmp @v
@l      lda adx
        beq @v
        lda e_xl,x
        bne @l2
        dec e_xh,x
@l2     dec e_xl,x
        lda #2
        sta e_dir,x
@v      lda ddy+1                       ; up and down
        eor lb_sgn
        bmi @u
        lda ady
        beq @x
        inc e_yl,x
        bne @x
        inc e_yh,x
        rts
@u      lda ady
        beq @x
        lda e_yl,x
        bne @u2
        dec e_yh,x
@u2     dec e_yl,x
@x      rts

lb_scool
        inc e_an,x
        dec e_tm,x
        bne @r
        lda #ES_CHASE
        sta e_st,x
        rts
@r      ldy e_type,x                    ; drifts off for a moment
        lda ty_cool,y
        sec
        sbc e_tm,x
        cmp #LB_SRET
        bcs @x
        jsr e_delta
        lda #$FF
        sta lb_sgn
        jmp lb_sstep
@x      rts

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
