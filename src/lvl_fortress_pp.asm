; ===========================================================================
;  SHADOWS OF THE DEEP - level overlay: the Obsidian Fortress (Milestone 12)
;  Loaded with the level to BOSS_OVL.
;  - Arrow slits: in a wall face (shooting down) or the side of a wall
;    (shooting across); each looses an arrow on a beat of its own.  A Shield
;    turns arrows aside (the main program).
;  - Spike floors: step on one and the room's spikes tremble, then rise for
;    a while (anyone standing on them is hurt), then sink and rest.
;  - Force barriers (crimson and violet) and the crystal switch that swaps
;    them, as in the labyrinth.
;  - Obsidian Knights are main-program creatures (ty_refl 2: the shield).
;  - The Knight Captain (the boss): his tower shield turns every blow and every
;    shot, but for the moment after his great cleave, when he is spent and
;    open.  Lightning gets past any shield and staggers him.  Below half
;    health he is quicker and calls one more knight.
; ===========================================================================
        opt h-
        icl '../build/main_syms.inc'
        org BOSS_OVL
        jmp cp_enter                    ; +0  boss: on entering a room
        jmp cp_update                   ; +3  boss: every frame
        jmp cp_sword                    ; +6  boss: the blade box
        jmp cp_proj                     ; +9  boss: projectile check
        jmp cp_sprites                  ; +12 boss: sprites
        jmp fs_room                     ; +15 entering a room
        jmp fr_frame                    ; +18 every frame
        jmp fr_bump                     ; +21 she walked into (tx_, ty_)
        jmp fr_rts                      ; +24 the level's own sprites
        jmp fr_rts                      ; +27 creatures with ai 4 and up
        jmp cp_zap                      ; +30 Lightning (boss)
        jmp fr_rts                      ; +33 Reveal
        jmp fr_pwall                    ; +36 a shot struck a wall

fr_rts  rts

XT_CUP   = 10                           ; crimson barrier standing
XT_CDN   = 11                           ; ... down
XT_MUP   = 12                           ; violet standing
XT_MDN   = 13
XT_SW0   = 14                           ; the switch (crimson standing)
XT_SW1   = 15                           ; (violet standing)

;  traps shared by the Obsidian Fortress and the Obsidian Throne: arrow slits
;  and spike floors.  Include after the jump table; call fr_room on entering a
;  room and tr_frame every frame.
XT_SPK0  = 2                            ; spikes: down, trembling, up
XT_SPK1  = 3
XT_SPK2  = 4
XT_SLD   = 5                            ; a slit shooting down
XT_SLL   = 8                            ; ... left
XT_SLR   = 9                            ; ... right

SL_MAX   = 8                            ; slits in a room
SL_STAG  = 40                           ; each slit's beat, offset from the last
SPK_ARM  = 22                           ; frames the spikes tremble
SPK_UP   = 50                           ; ... stand
SPK_CD   = 44                           ; ... rest before they can rise again
SPK_DMG  = 8

fr_row  lda maprow_lo,y
        sta mp
        lda maprow_hi,y
        sta mp+1
        rts

; ---------------------------------------------------------------------------
fr_room lda #0
        sta fr_won
        sta fr_sn
        sta fr_spk
        sta fr_ss
        lda #88                         ; (a breath before the first volley)
        sta fr_bt
        ldy #0
fr_room_ry     sty fr_y
        jsr fr_row
        ldy #0
fr_room_rx     lda (mp),y
        cmp lv_xt+XT_SPK0
        bne fr_room_ns
        inc fr_spk
        bne fr_room_nx
fr_room_ns     ldx #0
        cmp lv_xt+XT_SLD
        beq fr_room_sl
        ldx #2
        cmp lv_xt+XT_SLL
        beq fr_room_sl
        inx
        cmp lv_xt+XT_SLR
        bne fr_room_nx
fr_room_sl     txa
        ldx fr_sn
        cpx #SL_MAX
        bcs fr_room_nx
        sta fr_sd,x
        tya
        sta fr_sx,x
        lda fr_y
        sta fr_sy,x
        inc fr_sn
fr_room_nx     iny
        cpy rw
        bne fr_room_rx
        ldy fr_y
        iny
        cpy rh
        bne fr_room_ry
        rts

; ---------------------------------------------------------------------------
;  every frame: the slits, the spikes (and a swap in progress)
tr_frame
        lda hst
        cmp #HS_DEAD
        beq tr_frame_x
        jsr fr_swrow
        jsr fr_feet
        jsr fr_slits
        jmp fr_spikes
tr_frame_x      jmp fr_swrow

; her feet tile -> fr_hx, fr_hy; the tile there in A
fr_feet lda hx
        clc
        adc #8
        pha
        lda hx+1
        adc #0
        tax
        pla
        jsr shr4
        sta fr_hx
        lda hy
        clc
        adc #20
        pha
        lda hy+1
        adc #0
        tax
        pla
        jsr shr4
        sta fr_hy
        tay
        jsr fr_row
        ldy fr_hx
        lda (mp),y
        sta fr_ht
        rts

; ---------------------------------------------------------------------------
;  arrow slits, each on its own beat
fr_slits
        lda fr_sn
        beq fr_slits_x
        lda fr_bt
        beq fr_slits_go
        dec fr_bt
fr_slits_x      rts
fr_slits_go     inc fr_beat
        ldx #0
        lda #0
        sta fr_off
fr_slits_l      lda fr_beat
        clc
        adc fr_off
        and #$7F
        bne fr_slits_n
        stx fr_i
        jsr fr_shoot
        ldx fr_i
fr_slits_n      lda fr_off
        clc
        adc #SL_STAG
        sta fr_off
        inx
        cpx fr_sn
        bne fr_slits_l
        rts

; slit X looses an arrow
fr_shoot
        stx fr_i
        ldy #0
fr_shoot_f      lda p_t,y
        beq fr_shoot_s
        iny
        cpy #MAXP
        bne fr_shoot_f
        rts
fr_shoot_s      sty fr_p
        lda fr_sx,x
        jsr fr_x16
        sta fr_px
        lda tmp2
        sta fr_px+1
        ldx fr_i
        lda fr_sy,x
        jsr fr_x16
        sta fr_py
        lda tmp2
        sta fr_py+1
        ldx fr_i
        ldy fr_sd,x                     ; Y: which way (0 down, 2 left, 3 right)
        ldx fr_p                        ; X: the arrow
        lda #PT_EARROW
        sta p_t,x
        tya
        sta p_dir,x
        lda #90
        sta p_life,x
        lda fr_px
        clc
        adc fr_ox,y
        sta p_xl,x
        lda fr_px+1
        adc fr_oxh,y
        sta p_xh,x
        lda fr_py
        clc
        adc fr_oy,y
        sta p_yl,x
        lda fr_py+1
        adc #0
        sta p_yh,x
        lda fr_hint                     ; the first one: a hint
        bne fr_shoot_snd
        inc fr_hint
        lda #MSG_SLITS
        jsr msg_show
fr_shoot_snd    lda #SFX_BOW
        ldx #1
        jmp sfx_play

; where an arrow leaves a slit, by the way it flies (down, -, left, right)
fr_ox   dta 8, 0, 254, 18
fr_oxh  dta 0, 0, $FF, 0
fr_oy   dta 18, 0, 6, 6

; tile A -> pixels: A low, tmp2 high
fr_x16  ldx #0
        stx tmp2
        asl @
        rol tmp2
        asl @
        rol tmp2
        asl @
        rol tmp2
        asl @
        rol tmp2
        rts

; ---------------------------------------------------------------------------
;  spike floors: tread on one, and they tremble, rise, sink and rest
fr_spikes
        lda fr_spk
        beq fr_spikes_x
        lda fr_ss
        bne fr_spikes_s1
        lda fr_ht                       ; resting: she treads on one
        cmp lv_xt+XT_SPK0
        bne fr_spikes_x
        lda #1
        sta fr_ss
        lda #SPK_ARM
        sta fr_tm
        ldx #XT_SPK0
        ldy #XT_SPK1
        jsr fr_swap
        lda #SFX_CLICK
        ldx #1
        jmp sfx_play
fr_spikes_x      rts
fr_spikes_s1     cmp #2
        beq fr_spikes_up
        dec fr_tm
        bne fr_spikes_x
        lda fr_ss
        cmp #1
        bne fr_spikes_rest
        lda #2                          ; they rise
        sta fr_ss
        lda #SPK_UP
        sta fr_tm
        ldx #XT_SPK1
        ldy #XT_SPK2
        jsr fr_swap
        lda #SFX_UNLOCK
        ldx #1
        jmp sfx_play
fr_spikes_rest   lda #0                          ; rested: ready again
        sta fr_ss
        rts
fr_spikes_up     lda fr_ht                       ; standing on them hurts
        cmp lv_xt+XT_SPK2
        bne fr_spikes_nh
        lda hinv
        bne fr_spikes_nh
        lda #SPK_DMG
        sta edmg
        lda dir                         ; (thrown back the way she came)
        and #3
        eor #1
        jsr hurt_hero
fr_spikes_nh     dec fr_tm
        bne fr_spikes_x2
        lda #3                          ; they sink, and rest a while
        sta fr_ss
        lda #SPK_CD
        sta fr_tm
        ldx #XT_SPK2
        ldy #XT_SPK0
        jmp fr_swap
fr_spikes_x2     rts

; every tile lv_xt+X in the room becomes lv_xt+Y: a row a frame (fr_swrow)
fr_swap lda lv_xt,x
        sta fr_from
        lda lv_xt,y
        sta fr_to
        lda #0
        sta fr_wy
        lda #1
        sta fr_won
        rts

fr_swrow
        lda fr_won
        beq fr_swrow_x
        ldy fr_wy
        cpy rh
        bcc fr_swrow_go
        lda #0
        sta fr_won
fr_swrow_x      rts
fr_swrow_go     sty fr_y
        inc fr_wy
        jsr fr_row
        ldy #0
fr_swrow_rx     lda (mp),y
        cmp fr_from
        bne fr_swrow_nx
        lda fr_to
        sta (mp),y
        sty fr_i2
        sty tx_
        lda fr_y
        sta ty_
        lda #0
        jsr fog_push
        ldy fr_y
        jsr fr_row
        ldy fr_i2
fr_swrow_nx     iny
        cpy rw
        bne fr_swrow_rx
        rts


fr_sn   dta 0
fr_sx   :SL_MAX dta 0
fr_sy   :SL_MAX dta 0
fr_sd   :SL_MAX dta 0
fr_spk  dta 0
fr_ss   dta 0
fr_bt   dta 0
fr_beat dta 0
fr_off  dta 0
fr_i    dta 0
fr_y    dta 0
fr_hx   dta 0
fr_hy   dta 0
fr_ht   dta 0
fr_p    dta 0
fr_px   dta a(0)
fr_py   dta a(0)
fr_hint dta 0
fr_tm   dta 0
fr_from dta 0
fr_to   dta 0
fr_i2   dta 0
fr_wy   dta 0
fr_won  dta 0


; ---------------------------------------------------------------------------
fs_room lda #0
        sta fr_fcd
        jmp fr_room

fr_frame
        lda fr_fcd                      ; (a switch takes one strike at a time)
        beq fr_frame_f
        dec fr_fcd
        lda fr_fcd
        cmp #10
        bne fr_frame_f
        lda fr_swx                      ; its tile drawn again once she steps back
        sta tx_
        lda fr_swy
        sta ty_
        lda #0
        jsr fog_push
fr_frame_f      jmp tr_frame

; ---------------------------------------------------------------------------
;  walking into a switch, or shooting one, swaps the barriers
fr_bump ldy ty_
        jsr fr_row
        ldy tx_
        lda (mp),y
        cmp lv_xt+XT_SW0
        beq fr_flip
        cmp lv_xt+XT_SW1
        beq fr_flip
        rts

fr_pwall
        lda cx
        ldx cx+1
        jsr shr4
        sta tx_
        lda cy
        ldx cy+1
        jsr shr4
        sta ty_
        jmp fr_bump

fr_flip lda fr_fcd                      ; (one swap per strike: leaning on it
        beq fr_flip_go                         ;  doesn't swap it back and forth)
        lda #20
        sta fr_fcd
        rts
fr_flip_go     lda #20
        sta fr_fcd
        lda tx_
        sta fr_swx
        lda ty_
        sta fr_swy
        ; would a rising barrier come up where she stands?
        jsr fr_corners
        ldy #0
fr_flip_ry     sty fr_y
        jsr fr_row
        ldy #0
fr_flip_rx     lda (mp),y
        cmp lv_xt+XT_CDN
        beq fr_flip_rise
        cmp lv_xt+XT_MDN
        bne fr_flip_nx
fr_flip_rise   ldx #3
fr_flip_c      tya
        cmp fr_cx,x
        bne fr_flip_cn
        lda fr_y
        cmp fr_cy,x
        beq fr_flip_no
fr_flip_cn     dex
        bpl fr_flip_c
fr_flip_nx     iny
        cpy rw
        bne fr_flip_rx
        ldy fr_y
        iny
        cpy rh
        bne fr_flip_ry
        ; swap them all
        ldy #0
fr_flip_sy     sty fr_y
        jsr fr_row
        ldy #0
fr_flip_sx     lda (mp),y
        ldx #5
fr_flip_m      cmp fr_fromt,x
        beq fr_flip_sw
        dex
        bpl fr_flip_m
        bmi fr_flip_sn
fr_flip_sw     lda fr_to_i,x
        tax
        lda lv_xt,x
        sta (mp),y
        sty fr_i2
        sty tx_
        lda fr_y
        sta ty_
        lda #0
        jsr fog_push
        ldy fr_y
        jsr fr_row
        ldy fr_i2
fr_flip_sn     iny
        cpy rw
        bne fr_flip_sx
        ldy fr_y
        iny
        cpy rh
        bne fr_flip_sy
        lda #SFX_ZAP
        ldx #1
        jmp sfx_play
fr_flip_no     lda #SFX_FIZZLE                 ; she's in the way
        ldx #1
        jmp sfx_play

; the tiles each swaps from and to (filled in on first use: lv_xt indices)
fr_to_i dta XT_CDN, XT_CUP, XT_MDN, XT_MUP, XT_SW1, XT_SW0
fr_fromt dta 0, 0, 0, 0, 0, 0

; her four foot-box corner tiles -> fr_cx, fr_cy; and the swap table
fr_corners
        ldy #3
fr_corners_c      sty fr_i2
        lda hx
        clc
        adc ice_bx,y
        pha
        lda hx+1
        adc #0
        tax
        pla
        jsr shr4
        ldy fr_i2
        sta fr_cx,y
        lda hy
        clc
        adc ice_by,y
        pha
        lda hy+1
        adc #0
        tax
        pla
        jsr shr4
        ldy fr_i2
        sta fr_cy,y
        dey
        bpl fr_corners_c
        lda lv_xt+XT_CUP
        sta fr_fromt
        lda lv_xt+XT_CDN
        sta fr_fromt+1
        lda lv_xt+XT_MUP
        sta fr_fromt+2
        lda lv_xt+XT_MDN
        sta fr_fromt+3
        lda lv_xt+XT_SW0
        sta fr_fromt+4
        lda lv_xt+XT_SW1
        sta fr_fromt+5
        rts

; ===========================================================================
;  THE KNIGHT CAPTAIN (32 x 40).  Plods after her behind his tower shield,
;  raises his great blade and cleaves all round him; then he is spent for a
;  moment, shield down - the only time a blade or a shot gets through.
;  Lightning gets past any shield, and staggers him (open again).
; ===========================================================================
CPS_SLEEP = 1
CPS_WALK  = 2
CPS_WIND  = 3
CPS_DIE   = 4
CPS_REST  = 5
CPS_OPEN  = 6
CP_TDMG  = 8                            ; walking into him
CP_SDMG  = 14                           ; his cleave
CP_IVT   = 16                           ; frames between wounds
CP_OPT   = 72                           ; open this long after a cleave (enraged 52)
CP_STAG  = 64                           ; ... after Lightning
CP_DIET  = 96

cp_enter
        lda #0
        sta bs_st
        lda room
        cmp lv_boss_room
        bne cp_enter_x
        lda boss_dead
        bne cp_enter_x
        lda #CPS_SLEEP
        sta bs_st
        lda lv_boss_hp
        sta bs_hp
        lda #0
        sta bs_fl
        sta bs_seq
        sta bs_hit
        sta bs_iv
        sta cp_msg
        sta cp_ft
        lda lv_boss_x                   ; (the header places a 40x36 boss)
        clc
        adc #4
        sta cp_x
        lda lv_boss_x+1
        adc #0
        sta cp_x+1
        lda lv_boss_y
        sec
        sbc #6
        sta cp_y
        lda lv_boss_y+1
        sbc #0
        sta cp_y+1
        jmp cp_sync
cp_enter_x      rts

; the pseudo enemy MAXE (sight tests) follows him about
cp_sync lda cp_x
        clc
        adc #8
        sta e_xl+MAXE
        lda cp_x+1
        adc #0
        sta e_xh+MAXE
        lda cp_y
        clc
        adc #18
        sta e_yl+MAXE
        lda cp_y+1
        adc #0
        sta e_yh+MAXE
        rts

; C=1 below half health (A is kept)
cp_p2   pha
        lda lv_boss_hp
        lsr @
        cmp bs_hp
        pla
        rts

; cp_ox/cp_oy = Kira's middle - his middle; adx/ady their sizes (255 = far)
cp_delta
        lda hx
        clc
        adc #8
        sta tmp
        lda hx+1
        adc #0
        sta tmp2
        lda tmp
        sec
        sbc cp_x
        sta tmp
        lda tmp2
        sbc cp_x+1
        sta tmp2
        lda tmp
        sec
        sbc #16
        sta tmp
        sta cp_ox
        lda tmp2
        sbc #0
        sta cp_ox+1
        jsr abs_small
        sta adx
        lda hy
        clc
        adc #18
        sta tmp
        lda hy+1
        adc #0
        sta tmp2
        lda tmp
        sec
        sbc cp_y
        sta tmp
        lda tmp2
        sbc cp_y+1
        sta tmp2
        lda tmp
        sec
        sbc #26
        sta tmp
        sta cp_oy
        lda tmp2
        sbc #0
        sta cp_oy+1
        jsr abs_small
        sta ady
        rts

cp_update
        lda bs_st
        bne cp_update_on
        rts
cp_update_on     lda bs_fl
        beq cp_update_nf
        dec bs_fl
cp_update_nf     lda bs_iv
        beq cp_update_ni
        dec bs_iv
cp_update_ni     lda cp_ft
        beq cp_update_nt
        dec cp_ft
cp_update_nt     lda bs_st
        cmp #CPS_DIE
        bne cp_update_nd
        jmp cp_dying
cp_update_nd     lda hst
        cmp #HS_DEAD
        bne cp_update_alive
cp_update_x      rts
cp_update_alive  jsr cp_delta
        lda bs_st
        cmp #CPS_SLEEP
        bne cp_update_aw
        lda adx                         ; he waits until she comes near
        cmp #120
        bcs cp_update_x
        lda ady
        cmp #88
        bcs cp_update_x
        jmp cp_wake
cp_update_aw     lda bs_seq                      ; half health: he calls a knight
        bne cp_update_ns
        jsr cp_p2
        bcc cp_update_ns
        inc bs_seq
        jsr cp_summon
cp_update_ns     jsr cp_touch
        lda bs_st
        cmp #CPS_WALK
        bne cp_update_nw
        jmp cp_walk
cp_update_nw     dec bs_tm
        bne cp_update_x
        lda bs_st
        cmp #CPS_WIND
        beq cp_cleave
        ; rest over, or no longer open: walk again
cp_towalk
        lda #CPS_WALK
        sta bs_st
        lda #150
        sta bs_tm
        rts

cp_wake lda #CPS_REST
        sta bs_st
        lda #50
        sta bs_tm
        lda #MSG_CAPT
        jsr msg_show
        lda #SFX_WARN
        ldx #0
        jmp sfx_play

; the cleave: the great blade sweeps all round him; then he is open
cp_cleave
        lda #CPS_OPEN
        sta bs_st
        lda #CP_OPT
        jsr cp_p2
        bcc cp_cleave_r
        lda #CP_OPT*3/4
cp_cleave_r      sta bs_tm
        lda #12
        sta cp_ft
        lda cp_x                        ; sparks where the blade bites the floor
        sta px
        lda cp_x+1
        sta px+1
        lda cp_y
        clc
        adc #34
        sta py
        lda cp_y+1
        adc #0
        sta py+1
        jsr spawn_spark
        lda px
        clc
        adc #28
        sta px
        bcc cp_cleave_p
        inc px+1
cp_cleave_p      jsr spawn_spark
        lda #SFX_SKDIE
        ldx #1
        jsr sfx_play
        lda hst
        cmp #HS_DEAD
        beq cp_cleave_x
        lda adx
        cmp #46
        bcs cp_cleave_x
        lda ady
        cmp #40
        bcs cp_cleave_x
        lda #CP_SDMG
        sta edmg
        lda #0
        sta hinv
        jsr cp_away
        jmp hurt_hero
cp_cleave_x      rts

; A = the way to throw her: away from his middle
cp_away lda ady
        cmp adx
        bcc cp_away_h
        lda cp_oy+1
        bmi cp_away_u
        lda #0
        rts
cp_away_u      lda #1
        rts
cp_away_h      lda cp_ox+1
        bmi cp_away_l
        lda #3
        rts
cp_away_l      lda #2
        rts

; walking into him hurts
cp_touch
        lda hinv
        bne cp_touch_x
        lda adx
        cmp #18
        bcs cp_touch_x
        lda ady
        cmp #20
        bcs cp_touch_x
        lda #CP_TDMG
        sta edmg
        jsr cp_away
        jmp hurt_hero
cp_touch_x      rts

; plod after her; close enough, raise the blade
cp_walk lda adx
        cmp #40
        bcs cp_walk_far
        lda ady
        cmp #38
        bcc cp_wind
cp_walk_far    dec bs_tm                       ; (and now and then from afar, too)
        beq cp_wind
        jsr cp_p2
        bcs cp_walk_go
        lda frame
        and #3
        beq cp_walk_x
cp_walk_go     lda adx
        cmp ady
        bcc cp_walk_v
        jsr cp_mx
        bcc cp_walk_ok
        jsr cp_my
        jmp cp_walk_ok
cp_walk_v      jsr cp_my
        bcc cp_walk_ok
        jsr cp_mx
cp_walk_ok     jmp cp_sync
cp_walk_x      rts

cp_wind lda #CPS_WIND
        sta bs_st
        lda #36
        jsr cp_p2
        bcc cp_wind_w
        lda #26
cp_wind_w      sta bs_tm
        lda #SFX_WARN
        ldx #1
        jmp sfx_play

; a pixel across toward her: C=1 if the way is blocked
cp_mx   lda adx
        beq cp_mx_blk
        ldy #26                         ; the leading edge of his feet
        lda cp_ox+1
        bpl cp_mx_r
        ldy #5
cp_mx_r      sty cp_e
        lda #32
        sta cp_i
        jsr cp_free
        bcs cp_mx_blk
        lda #39
        sta cp_i
        jsr cp_free
        bcs cp_mx_blk
        lda cp_ox+1
        bmi cp_mx_l
        inc cp_x
        bne cp_mx_d
        inc cp_x+1
        bne cp_mx_d
cp_mx_l      lda cp_x
        bne cp_mx_l2
        dec cp_x+1
cp_mx_l2     dec cp_x
cp_mx_d      clc
        rts
cp_mx_blk    sec
        rts

cp_my   lda ady
        beq cp_my_blk
        ldy #40                         ; feet: y+32..y+39
        lda cp_oy+1
        bpl cp_my_d0
        ldy #31
cp_my_d0     sty cp_i
        lda #6
        sta cp_e
        jsr cp_free
        bcs cp_my_blk
        lda #25
        sta cp_e
        jsr cp_free
        bcs cp_my_blk
        lda cp_oy+1
        bmi cp_my_u
        inc cp_y
        bne cp_my_d
        inc cp_y+1
        bne cp_my_d
cp_my_u      lda cp_y
        bne cp_my_u2
        dec cp_y+1
cp_my_u2     dec cp_y
cp_my_d      clc
        rts
cp_my_blk    sec
        rts

; C=1 if the point (cp_x+cp_e, cp_y+cp_i) is solid
cp_free lda cp_x
        clc
        adc cp_e
        sta cx
        lda cp_x+1
        adc #0
        sta cx+1
        lda cp_y
        clc
        adc cp_i
        sta cy
        lda cp_y+1
        adc #0
        sta cy+1
        lda #0
        sta sol_p
        jmp is_solid

; Lightning: past any shield, and he staggers (open)
cp_zap  lda bs_st
        beq cp_zap_x
        cmp #CPS_DIE
        beq cp_zap_x
        cmp #CPS_SLEEP
        bne cp_zap_aw
        jsr cp_wake
cp_zap_aw     lda cp_x
        clc
        adc #8
        sta px
        lda cp_x+1
        adc #0
        sta px+1
        lda cp_y
        sta py
        lda cp_y+1
        sta py+1
        lda #SPR_ZAP
        sta fxid
        lda #14
        sta fxt
        lda #0
        sta fxo
        jsr spawn_fx
        lda #0
        sta bs_iv
        lda #LIGHT_DMG
        jsr cp_hurt
        lda bs_st
        cmp #CPS_DIE
        beq cp_zap_x
        lda #CPS_OPEN
        sta bs_st
        lda #CP_STAG
        sta bs_tm
        lda #0
        sta cp_ft
        lda #MSG_STAG
        jmp msg_show
cp_zap_x      rts

; he takes A damage at px,py - if open; otherwise the shield turns it
cp_damage
        ldx bs_st
        cpx #CPS_OPEN
        beq cp_hurt
        jsr spawn_spark
        lda #SFX_CLICK
        ldx #1
        jsr sfx_play
        lda bs_st
        cmp #CPS_SLEEP
        bne cp_damage_m
        jsr cp_wake
cp_damage_m      inc cp_msg                      ; a hint, after a few wasted blows
        lda cp_msg
        cmp #3
        bne cp_damage_x
        lda #MSG_BLOCK
        jmp msg_show
cp_damage_x      rts

cp_hurt ldx bs_iv
        beq cp_hurt_dmg
        rts
cp_hurt_dmg    sta tmp
        lda #CP_IVT
        sta bs_iv
        lda bs_hp
        sec
        sbc tmp
        bcs cp_hurt_ok
        lda #0
cp_hurt_ok     sta bs_hp
        lda #6
        sta bs_fl
        jsr spawn_spark
        lda bs_hp
        bne cp_hurt_snd
        lda #CPS_DIE
        sta bs_st
        lda #CP_DIET
        sta bs_tm
        ldx #MAXE-1                     ; his knights fall with him
cp_hurt_k      lda e_sum,x
        beq cp_hurt_kn
        lda e_st,x
        jsr e_hittable
        bcc cp_hurt_kn
        lda #ES_DYING
        sta e_st,x
        lda #T_DYING
        sta e_tm,x
cp_hurt_kn     dex
        bpl cp_hurt_k
        lda #SFX_SKDIE
        ldx #1
        jmp sfx_play
cp_hurt_snd    lda #SFX_HIT
        ldx #1
        jmp sfx_play

cp_dying
        dec bs_tm
        beq cp_dying_gone
        lda bs_tm
        and #7
        bne cp_dying_x
        lda bs_tm
        and #$18
        clc
        adc cp_x
        adc #4
        sta px
        lda cp_x+1
        adc #0
        sta px+1
        lda bs_tm
        asl @
        and #$1C
        clc
        adc cp_y
        adc #8
        sta py
        lda cp_y+1
        adc #0
        sta py+1
        jsr spawn_spark
        lda #SFX_HIT
        ldx #1
        jmp sfx_play
cp_dying_gone   lda #0
        sta bs_st
        lda #1
        sta boss_dead
        ldx lv_boss_door
        jsr open_door
        lda #MSG_CPDEAD
        jsr msg_show
        lda #SFX_SHRINE
        ldx #0
        jmp sfx_play
cp_dying_x      rts

; a knight steps out beside him
cp_summon
        ldx #0
cp_summon_l      stx ei
        lda e_st,x
        cmp #ES_NONE
        beq cp_summon_use
        cmp #ES_DEAD
        bne cp_summon_n
cp_summon_use    lda lv_boss_minion
        sta e_type,x
        lda #1
        sta e_sum,x
        lda cp_x
        clc
        adc #36
        sta e_sxl,x
        lda cp_x+1
        adc #0
        sta e_sxh,x
        lda cp_y
        clc
        adc #16
        sta e_syl,x
        lda cp_y+1
        adc #0
        sta e_syh,x
        jsr enemy_spawn
        ldx ei
        lda #ES_CHASE
        sta e_st,x
        lda #0
        sta e_hit,x
        lda #SFX_REVEAL
        ldx #1
        jmp sfx_play
cp_summon_n      ldx ei
        inx
        cpx #MAXE
        bne cp_summon_l
        rts

; his body box in rb (for blades and bolts)
cp_box  lda cp_x
        clc
        adc #2
        sta rb_x0
        lda cp_x+1
        adc #0
        sta rb_x0+1
        lda cp_x
        clc
        adc #29
        sta rb_x1
        lda cp_x+1
        adc #0
        sta rb_x1+1
        lda cp_y
        clc
        adc #4
        sta rb_y0
        lda cp_y+1
        adc #0
        sta rb_y0+1
        lda cp_y
        clc
        adc #38
        sta rb_y1
        lda cp_y+1
        adc #0
        sta rb_y1+1
        rts

cp_sword
        lda bs_st
        beq cp_sword_no
        cmp #CPS_DIE
        beq cp_sword_no
        lda bs_hit
        beq cp_sword_go
cp_sword_no     rts
cp_sword_go     jsr cp_box
        jsr rect_overlap
        bcc cp_sword_no
        lda #1
        sta bs_hit
        lda ra_x0                       ; spark in the middle of the blade box
        clc
        adc ra_x1
        sta px
        lda ra_x0+1
        adc ra_x1+1
        lsr @
        sta px+1
        ror px
        lda ra_y0
        clc
        adc ra_y1
        sta py
        lda ra_y0+1
        adc ra_y1+1
        lsr @
        sta py+1
        ror py
        lda swdmg
        jmp cp_damage

; projectile pi at cx,cy: C=1 if it struck (and is gone)
cp_proj lda bs_st
        beq cp_proj_no
        cmp #CPS_DIE
        beq cp_proj_no
        lda cx
        sec
        sbc cp_x
        sta tmp
        lda cx+1
        sbc cp_x+1
        bne cp_proj_no
        lda tmp
        cmp #2
        bcc cp_proj_no
        cmp #30
        bcs cp_proj_no
        lda cy
        sec
        sbc cp_y
        sta tmp
        lda cy+1
        sbc cp_y+1
        bne cp_proj_no
        lda tmp
        cmp #4
        bcc cp_proj_no
        cmp #38
        bcs cp_proj_no
        lda cx
        sta px
        lda cx+1
        sta px+1
        lda cy
        sta py
        lda cy+1
        sta py+1
        ldy pi
        lda p_t,y
        tay
        lda pt_dmg,y
        jsr cp_damage
        ldx pi
        lda #0
        sta p_t,x
        sec
        rts
cp_proj_no     clc
        rts

cp_sprites
        lda bs_st
        beq cp_sprites_x
        ldx #MAXE
        jsr e_visible
        bcc cp_sprites_x
        lda cp_x
        sta px
        lda cp_x+1
        sta px+1
        lda cp_y
        sta py
        clc
        adc #40
        sta fy
        lda cp_y+1
        sta py+1
        adc #0
        sta fy+1
        lda #0
        sta smode
        lda bs_st
        cmp #CPS_DIE
        bne cp_sprites_alive
        lda bs_tm                       ; dying: flickers white and spent
        and #4
        beq cp_sprites_w
        lda #5
        bne cp_sprites_put
cp_sprites_w      lda #2
        bne cp_sprites_put
cp_sprites_alive  lda bs_fl
        beq cp_sprites_nw
        lda #2                          ; just hit: white
        bne cp_sprites_put
cp_sprites_nw     lda bs_st
        cmp #CPS_WIND
        bne cp_sprites_nwd
        lda #3                          ; blade raised, glowing
        bne cp_sprites_put
cp_sprites_nwd    cmp #CPS_OPEN
        bne cp_sprites_nop
        lda cp_ft                       ; the follow-through, then spent
        beq cp_sprites_sp
        lda #4
        bne cp_sprites_put
cp_sprites_sp     lda #5
        bne cp_sprites_put
cp_sprites_nop    cmp #CPS_WALK
        bne cp_sprites_idle
        lda frame
        lsr @
        lsr @
        lsr @
        lsr @
        and #1
        bne cp_sprites_put
cp_sprites_idle   lda #0
cp_sprites_put    clc
        adc lv_boss_spr
        sta sid
        jmp add_sprite
cp_sprites_x      rts

cp_x    dta a(0)
cp_y    dta a(0)
cp_ox   dta a(0)
cp_oy   dta a(0)
cp_e    dta 0
cp_i    dta 0
cp_ft   dta 0
cp_msg  dta 0

; ---------------------------------------------------------------------------
fr_fcd  dta 0
fr_swx  dta 0
fr_swy  dta 0
fr_cx   :4 dta 0
fr_cy   :4 dta 0

        .if * > BOSS_OVL_END
        .error "fortress overlay too big"
        .endif
