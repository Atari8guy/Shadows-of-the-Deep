; ===========================================================================
;  SHADOWS OF THE DEEP - level overlay: the Abandoned Mines (Milestone 8a)
;  Loaded with the level to BOSS_OVL.  The boss entries are empty for now
;  (the Iron Guardian arrives in 8b); the level hooks run the mine's own
;  machinery: mine carts on rails, steam vents and the cave bats.
; ===========================================================================
        opt h-
        icl '../build/main_syms.inc'
        org BOSS_OVL
        jmp ig_enter                    ; +0  boss: on entering a room
        jmp ig_update                   ; +3  boss: every frame
        jmp ig_sword                    ; +6  boss: the blade box
        jmp ig_proj                     ; +9  boss: projectile check (C=1: hit)
        jmp ig_sprites                  ; +12 boss: sprites
        jmp mn_room                     ; +15 entering a room
        jmp mn_frame                    ; +18 every frame
        jmp mn_bump                     ; +21 she walked into (tx_, ty_)
        jmp mn_sprites                  ; +24 steam
        jmp mn_ai                       ; +27 bats (ai 4)
        jmp ig_zap                      ; +30 Lightning was cast (boss about)
        jmp mn_xrts                     ; +33 Reveal was cast
        jmp mn_xrts                     ; +36 a shot struck a wall
mn_xrts rts

; lv_xt: the overlay's tiles
XT_RAILH = 0
XT_RAILV = 1
XT_CARTH = 2
XT_CARTV = 3
XT_VENT  = 5

MN_CSPD  = 4                            ; frames per tile for a rolling cart
MN_CDMG  = 20                           ; what a cart does to a creature
MN_VMAX  = 8                            ; vents per room
MN_VCYC  = 120                          ; a vent's beat
MN_VWISP = 70                           ; ...a warning wisp from here
MN_VPUFF = 90                           ; ...and the blast from here to the end
MN_VDMG  = 6

; ---------------------------------------------------------------------------
mn_room lda #0
        sta mn_con
        sta mn_smsg
        sta mn_vn
        ; find the vents
        ldy #0
mn_room_ry     sty mn_y
        lda maprow_lo,y
        sta mp
        lda maprow_hi,y
        sta mp+1
        ldy #0
mn_room_rx     lda (mp),y
        cmp lv_xt+XT_VENT
        bne mn_room_nx
        ldx mn_vn
        cpx #MN_VMAX
        bcs mn_room_nx
        tya
        sta mn_vx,x
        lda mn_y
        sta mn_vy,x
        clc                             ; neighbours blow in turn
        adc mn_vx,x
        and #1
        beq mn_room_p0
        lda #MN_VCYC/2
mn_room_p0     sta mn_vo,x
        inc mn_vn
mn_room_nx     iny
        cpy rw
        bne mn_room_rx
        ldy mn_y
        iny
        cpy rh
        bne mn_room_ry
        rts

; ---------------------------------------------------------------------------
mn_frame
        inc mn_vt                       ; the vents' beat
        lda mn_vt
        cmp #MN_VCYC
        bcc mn_frame_t
        lda #0
        sta mn_vt
mn_frame_t      jsr mn_vents
        lda mn_con
        beq mn_frame_x
        dec mn_ct
        bne mn_frame_x
        lda #MN_CSPD
        sta mn_ct
        jmp mn_roll
mn_frame_x      rts

; A = vent X's phase (0..MN_VCYC-1)
mn_phase
        lda mn_vt
        clc
        adc mn_vo,x
        cmp #MN_VCYC
        bcc mn_phase_x
        sbc #MN_VCYC
mn_phase_x      rts

mn_vents
        lda hx                          ; her feet tile
        clc
        adc #8
        pha
        lda hx+1
        adc #0
        tax
        pla
        jsr shr4
        sta mn_hx
        lda hy
        clc
        adc #20
        pha
        lda hy+1
        adc #0
        tax
        pla
        jsr shr4
        sta mn_hy
        lda mn_vn
        bne mn_vents_go
        rts
mn_vents_go     ldx #0
mn_vents_l      stx mn_i
        jsr mn_phase
        cmp #MN_VPUFF
        bcc mn_vents_n
        bne mn_vents_on
        jsr mn_hiss
mn_vents_on     lda mn_vx,x
        cmp mn_hx
        bne mn_vents_n
        lda mn_vy,x
        cmp mn_hy
        bne mn_vents_n
        lda shield_t                    ; a Shield keeps the steam off
        bne mn_vents_n
        lda hst
        cmp #HS_DEAD
        beq mn_vents_n
        lda hinv
        bne mn_vents_n
        lda #MN_VDMG
        sta edmg
        lda dir                         ; thrown back the way she came
        eor #1
        and #3
        jsr hurt_hero
        lda mn_smsg
        bne mn_vents_n0
        inc mn_smsg
        lda #MSG_STEAM
        jsr msg_show
mn_vents_n0     ldx mn_i
mn_vents_n      ldx mn_i
        inx
        cpx mn_vn
        bne mn_vents_l
        lda #0
        sta mn_snd
        rts

; a hiss as vent X blows: one a frame, and only near her
mn_hiss
        lda mn_snd                      ; a hiss as it blows: one a frame,
        bne mn_hiss_x                         ; and only near her
        lda mn_vx,x
        sec
        sbc mn_hx
        bcs mn_hiss_sx
        eor #$FF
        adc #1
mn_hiss_sx     cmp #7
        bcs mn_hiss_x
        lda mn_vy,x
        sec
        sbc mn_hy
        bcs mn_hiss_sy
        eor #$FF
        adc #1
mn_hiss_sy     cmp #5
        bcs mn_hiss_x
        inc mn_snd
        lda #SFX_STEAM
        ldx #1
        jsr sfx_play
mn_hiss_x      ldx mn_i
        rts

; ---- steam: a wisp to warn, then the plume
mn_sprites
        lda mn_vn
        bne mn_sprites_go
        rts
mn_sprites_go     ldx #0
mn_sprites_l      stx mn_i
        jsr mn_phase
        cmp #MN_VWISP
        bcc mn_sprites_n
        cmp #MN_VPUFF
        bcs mn_sprites_pf
        lda #2
        bne mn_sprites_sid
mn_sprites_pf     lda frame
        lsr @
        lsr @
        and #1
mn_sprites_sid    clc
        adc lv_xs
        sta sid
        ; only where she can see
        ldy mn_vy,x
        lda visrow_lo,y
        sta mp
        lda visrow_hi,y
        sta mp+1
        ldy mn_vx,x
        lda (mp),y
        cmp stamp
        bne mn_sprites_n
        lda #0
        sta smode
        sta fy
        lda mn_vx,x
        jsr mn_x16
        sta px
        stx px+1
        ldx mn_i
        lda mn_vy,x
        jsr mn_x16
        sec
        sbc #8
        sta py
        txa
        sbc #0
        sta py+1
        lda #$FF                        ; over everything
        sta fy+1
        jsr add_sprite
mn_sprites_n      ldx mn_i
        inx
        cpx mn_vn
        bne mn_sprites_l
        rts

; ---------------------------------------------------------------------------
;  MINE CARTS: walk into a cart along its rails and it rolls away from her
mn_bump lda mn_con                      ; one at a time
        bne mn_bump_x
        ldy ty_
        lda maprow_lo,y
        sta mp
        lda maprow_hi,y
        sta mp+1
        ldy tx_
        lda (mp),y
        cmp lv_xt+XT_CARTH
        beq mn_bump_h
        cmp lv_xt+XT_CARTV
        bne mn_bump_x
        lda dir                         ; up/down rails: pushed up or down
        cmp #2
        bcs mn_bump_x
        lda lv_xt+XT_RAILV
        bne mn_bump_go
mn_bump_h      lda dir                         ; across: pushed left or right
        cmp #2
        bcc mn_bump_x
        cmp #4
        bcs mn_bump_x
        lda lv_xt+XT_RAILH
mn_bump_go     sta mn_rail
        sta mn_und
        lda (mp),y
        sta mn_cart
        lda tx_
        sta mn_cx
        lda ty_
        sta mn_cy
        lda dir
        sta mn_cd
        lda #1
        sta mn_con
        lda #1                          ; (first step next frame)
        sta mn_ct
        lda #SFX_LOCKED
        ldx #1
        jmp sfx_play
mn_bump_x      rts

; one tile along the rails
mn_roll ldx mn_cd
        lda mn_cx
        clc
        adc dxt,x
        sta mn_nx
        cmp rw
        bcs mn_roll_stop
        lda mn_cy
        clc
        adc dyt,x
        sta mn_ny
        cmp rh
        bcc mn_roll_in
mn_roll_stop   jmp mn_stop
mn_roll_in     tay
        lda maprow_lo,y
        sta k
        lda maprow_hi,y
        sta k+1
        ldy mn_nx
        lda (k),y
        cmp mn_rail
        beq mn_roll_rail
        cmp lv_tile_sunk                ; over a filled shaft tile, as on rails
        beq mn_roll_rail
        tax
        lda solid_tab,x
        cmp #5                          ; over the edge of a shaft
        beq mn_roll_fall
        cmp #3                          ; (or into still water)
        beq mn_roll_fall
        jsr mn_wall                     ; a cracked wall?
        bcs mn_roll_crash
        jmp mn_stop
mn_roll_rail   lda mn_nx                       ; she is in the way: it stops
        cmp mn_hx
        bne mn_roll_free
        lda mn_ny
        cmp mn_hy
        beq mn_stop
mn_roll_free   jsr mn_hits
        ldy mn_nx                       ; move it
        lda (k),y
        pha
        lda mn_cart
        sta (k),y
        jsr mn_unrail
        pla                             ; (what is under it now)
        sta mn_und
        lda mn_nx
        sta mn_cx
        sta tx_
        lda mn_ny
        sta mn_cy
        sta ty_
        lda #0
        jmp fog_push
mn_roll_fall   ldy mn_nx                       ; it fills the shaft, for good
        lda lv_tile_sunk
        sta (k),y
        lda mn_nx
        sta tx_
        lda mn_ny
        sta ty_
        lda #0
        jsr fog_push
        jsr mn_unrail
        lda #MSG_FILL
        jsr msg_show
        lda #SFX_SKDIE
        ldx #1
        jsr sfx_play
        jmp mn_save
mn_roll_crash  jsr open_door                   ; X = the wall: it is smashed open
        jsr mn_unrail                   ; and the cart with it
        lda #MSG_CRASH
        jsr msg_show
        lda #SFX_DOOR
        ldx #1
        jsr sfx_play
mn_save lda #0
        sta mn_con
        jsr ice_swap                    ; (ice is not for keeping)
        jsr map_save
        jmp ice_swap

mn_stop lda #0
        sta mn_con
        lda #SFX_CLICK
        ldx #1
        jmp sfx_play

; rails where the cart was
mn_unrail
        ldy mn_cy
        lda maprow_lo,y
        sta mp
        lda maprow_hi,y
        sta mp+1
        ldy mn_cx
        lda mn_und
        sta (mp),y
        lda mn_cx
        sta tx_
        lda mn_cy
        sta ty_
        lda #0
        jmp fog_push

; C=1, X = door: a cracked wall (secret, kind 2, still shut) at (mn_nx, mn_ny)
mn_wall ldx room
        lda dr_first+1,x
        sta mn_e
        lda dr_first,x
        tax
mn_wall_l      cpx mn_e
        bcs mn_wall_no
        lda dr_tx,x
        cmp mn_nx
        bne mn_wall_n
        lda dr_ty,x
        cmp mn_ny
        bne mn_wall_n
        lda dr_kind,x
        cmp #2
        bne mn_wall_no
        lda door_flag,x
        cmp #1
        beq mn_wall_no
        sec
        rts
mn_wall_n      inx
        bne mn_wall_l
mn_wall_no     clc
        rts

; knock down any creature standing on (mn_nx, mn_ny)
mn_hits ldx #0
mn_hits_l      stx ei
        lda e_st,x
        beq mn_hits_n
        cmp #ES_DYING
        beq mn_hits_n
        cmp #ES_NONE
        beq mn_hits_n
        lda e_xl,x                      ; its feet tile
        clc
        adc #8
        pha
        lda e_xh,x
        adc #0
        tax
        pla
        jsr shr4
        cmp mn_nx
        bne mn_hits_n0
        ldx ei
        lda e_yl,x
        clc
        adc #20
        pha
        lda e_yh,x
        adc #0
        tax
        pla
        jsr shr4
        cmp mn_ny
        bne mn_hits_n0
        lda #MN_CDMG
        sta hitdmg
        lda mn_cd
        sta hitdir
        jsr mn_rabox
        jsr hit_enemy2
mn_hits_n0     ldx ei
mn_hits_n      inx
        cpx #MAXE
        bne mn_hits_l
        rts

; the hit box (for the spark) = the tile the cart rolls into
mn_rabox
        lda mn_nx
        jsr mn_x16
        sta ra_x0
        stx ra_x0+1
        ora #15
        sta ra_x1
        stx ra_x1+1
        lda mn_ny
        jsr mn_x16
        sta ra_y0
        stx ra_y0+1
        ora #15
        sta ra_y1
        stx ra_y1+1
        rts

; tile A -> pixels: A low, X high
mn_x16  ldx #0
        stx mn_h
        asl @
        rol mn_h
        asl @
        rol mn_h
        asl @
        rol mn_h
        asl @
        rol mn_h
        ldx mn_h
        rts

; ---------------------------------------------------------------------------
;  CAVE BATS (ai 4): flit at her over water and shafts, bite, and flutter off
MN_BREACH_X = 16
MN_BREACH_Y = 18
MN_BRET     = 22                        ; frames it flies off after a bite

mn_ai   lda e_st,x
        cmp #ES_IDLE
        bne mn_ai_c
        inc e_an,x                      ; hanging there, wings going
        jmp e_idle
mn_ai_c      cmp #ES_COOL
        bne mn_ai_ch
        jmp mn_bcool
mn_ai_ch     cmp #ES_CHASE
        beq mn_bchase
        lda #ES_CHASE                   ; (it has no wind-up or strike)
        sta e_st,x
        rts

mn_bchase
        lda hst
        cmp #HS_DEAD
        bne mn_bchase_alive
        lda #ES_IDLE
        sta e_st,x
        rts
mn_bchase_alive  inc e_an,x
        jsr e_delta
        lda adx
        cmp #MN_BREACH_X
        bcs mn_bchase_fly
        lda ady
        cmp #MN_BREACH_Y
        bcs mn_bchase_fly
        ldx ei                          ; the bite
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
mn_bchase_fly    lda frame                       ; three steps in four
        and #3
        beq mn_brts
        lda frame                       ; and now and then a sideways flutter
        clc
        adc ei
        and #$18
        bne mn_bchase_to
        lda adx
        cmp ady
        bcc mn_bchase_side
        jsr e_dir_v
        jmp mn_bstep
mn_bchase_side   jsr e_dir_h
        jmp mn_bstep
mn_bchase_to     lda adx
        cmp ady
        bcc mn_bchase_v
        jsr e_dir_h
        jmp mn_bstep
mn_bchase_v      jsr e_dir_v
mn_bstep
        lda #1                          ; on the wing: water and shafts are open
        sta sol_p
        jsr e_step
        lda #0
        sta sol_p
mn_brts rts

mn_bcool
        inc e_an,x
        dec e_tm,x
        bne mn_bcool_r
        lda #ES_CHASE
        sta e_st,x
        rts
mn_bcool_r      ldy e_type,x                    ; flies off for a moment
        lda ty_cool,y
        sec
        sbc e_tm,x
        cmp #MN_BRET
        bcs mn_bcool_x
        lda e_dir,x
        eor #1
        ldy #1
        sty sol_p
        jsr e_stepd
        ldx ei
        lda e_dir,x
        eor #1
        jsr e_stepd
        lda #0
        sta sol_p
mn_bcool_x      rts

; ===========================================================================
;  THE IRON GUARDIAN (the Forge): a walking furnace in riveted plate, 32x40.
;  It plods after Kira, winds up (glows red) and slams the floor, throwing
;  her back.  Sword, arrows and spells glance off its iron.  Lightning
;  overloads it: for a few seconds it stands crackling blue and every blow
;  lands.  Below half health it is quicker and calls the bats down.
;  While it is awake and she is short of mana, the forge's heat feeds it back
;  a little at a time, so Lightning never runs out for good.
; ===========================================================================
IGS_SLEEP = 1
IGS_WALK  = 2
IGS_WIND  = 3
IGS_DIE   = 4
IGS_REST  = 5
IGS_OVER  = 6
IG_TDMG  = 8                            ; walking into it
IG_SDMG  = 12                           ; its slam
IG_IVT   = 30                           ; frames between wounds (overloaded)
IG_OVT   = 200                          ; overloaded this long (150 enraged)
IG_DIET  = 96

ig_enter
        lda #0
        sta bs_st
        lda room
        cmp lv_boss_room
        bne ig_enter_x
        lda boss_dead
        bne ig_enter_x
        lda #IGS_SLEEP
        sta bs_st
        lda lv_boss_hp
        sta bs_hp
        lda #0
        sta bs_fl
        sta bs_seq
        sta bs_hit
        sta bs_iv
        sta ig_msg
        lda #24
        sta ig_mt
        lda lv_boss_x                   ; (the header places a 40x36 boss)
        clc
        adc #4
        sta ig_x
        lda lv_boss_x+1
        adc #0
        sta ig_x+1
        lda lv_boss_y
        sec
        sbc #6
        sta ig_y
        lda lv_boss_y+1
        sbc #0
        sta ig_y+1
        jmp ig_sync
ig_enter_x      rts

; the pseudo enemy MAXE (sight tests) follows it about
ig_sync lda ig_x
        clc
        adc #8
        sta e_xl+MAXE
        lda ig_x+1
        adc #0
        sta e_xh+MAXE
        lda ig_y
        clc
        adc #18
        sta e_yl+MAXE
        lda ig_y+1
        adc #0
        sta e_yh+MAXE
        rts

; C=1 below half health
ig_p2   pha                             ; (A is kept)
        lda lv_boss_hp
        lsr @
        cmp bs_hp
        pla
        rts

; mn_ox/mn_oy = Kira's middle - its middle; adx/ady their sizes (255 = far)
ig_delta
        lda hx
        clc
        adc #8
        sta tmp
        lda hx+1
        adc #0
        sta tmp2
        lda tmp
        sec
        sbc ig_x
        sta tmp
        lda tmp2
        sbc ig_x+1
        sta tmp2
        lda tmp
        sec
        sbc #16
        sta tmp
        sta mn_ox
        lda tmp2
        sbc #0
        sta mn_ox+1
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
        sbc ig_y
        sta tmp
        lda tmp2
        sbc ig_y+1
        sta tmp2
        lda tmp
        sec
        sbc #26
        sta tmp
        sta mn_oy
        lda tmp2
        sbc #0
        sta mn_oy+1
        jsr abs_small
        sta ady
        rts

ig_update
        lda bs_st
        bne ig_update_on
        rts
ig_update_on     lda bs_fl
        beq ig_update_nf
        dec bs_fl
ig_update_nf     lda bs_iv
        beq ig_update_ni
        dec bs_iv
ig_update_ni     lda bs_st
        cmp #IGS_DIE
        bne ig_update_nd
        jmp ig_dying
ig_update_nd     lda hst
        cmp #HS_DEAD
        bne ig_update_alive
ig_update_x      rts
ig_update_alive  jsr ig_delta
        lda bs_st
        cmp #IGS_SLEEP
        bne ig_update_aw
        lda adx                         ; asleep until she comes near
        cmp #120
        bcs ig_update_x
        lda ady
        cmp #88
        bcs ig_update_x
        jmp ig_wake
ig_update_aw     jsr ig_mana
        lda bs_st
        cmp #IGS_OVER
        bne ig_update_no
        jmp ig_over
ig_update_no     jsr ig_touch
        lda bs_st
        cmp #IGS_WALK
        bne ig_update_nw
        jmp ig_walk
ig_update_nw     dec bs_tm
        bne ig_update_x
        lda bs_st
        cmp #IGS_WIND
        beq ig_slam
        ; rest over: walk again
ig_towalk
        lda #IGS_WALK
        sta bs_st
        lda #150
        sta bs_tm
        rts

ig_wake lda #IGS_REST
        sta bs_st
        lda #50
        sta bs_tm
        lda #MSG_IRON
        jsr msg_show
        lda #SFX_WARN
        ldx #0
        jmp sfx_play

; the slam: a shock through the floor all round it
ig_slam lda #IGS_REST
        sta bs_st
        lda #44
        jsr ig_p2
        bcc ig_slam_r
        lda #28
ig_slam_r      sta bs_tm
        inc bs_seq
        jsr ig_feet                     ; dust and sparks under its fists
        jsr spawn_spark
        lda px
        clc
        adc #20
        sta px
        bcc ig_slam_p
        inc px+1
ig_slam_p      jsr spawn_spark
        lda #SFX_SKDIE
        ldx #1
        jsr sfx_play
        lda bs_seq                      ; enraged: every third slam calls bats
        and #3
        cmp #3
        bne ig_slam_sh
        jsr ig_p2
        bcc ig_slam_sh
        jsr ig_summon
ig_slam_sh     lda hst
        cmp #HS_DEAD
        beq ig_slam_x
        lda adx
        cmp #44
        bcs ig_slam_x
        lda ady
        cmp #40
        bcs ig_slam_x
        lda #IG_SDMG
        sta edmg
        lda #0
        sta hinv
        jsr ig_away
        jmp hurt_hero
ig_slam_x      rts

; px,py = its feet (left fist)
ig_feet lda ig_x
        clc
        adc #2
        sta px
        lda ig_x+1
        adc #0
        sta px+1
        lda ig_y
        clc
        adc #28
        sta py
        lda ig_y+1
        adc #0
        sta py+1
        rts

; A = the way to throw her: away from its middle
ig_away lda ady
        cmp adx
        bcc ig_away_h
        lda mn_oy+1
        bmi ig_away_u
        lda #0
        rts
ig_away_u      lda #1
        rts
ig_away_h      lda mn_ox+1
        bmi ig_away_l
        lda #3
        rts
ig_away_l      lda #2
        rts

; walking into it hurts
ig_touch
        lda hinv
        bne ig_touch_x
        lda adx
        cmp #18
        bcs ig_touch_x
        lda ady
        cmp #20
        bcs ig_touch_x
        lda #IG_TDMG
        sta edmg
        jsr ig_away
        jmp hurt_hero
ig_touch_x      rts

; plod after her; close enough, wind up
ig_walk lda adx
        cmp #40
        bcs ig_walk_far
        lda ady
        cmp #38
        bcc ig_wind
ig_walk_far    dec bs_tm                       ; (and now and then from afar, too)
        beq ig_wind
        jsr ig_p2
        bcs ig_walk_go
        lda frame
        and #3
        beq ig_walk_x
ig_walk_go     lda adx
        cmp ady
        bcc ig_walk_v
        jsr ig_mx
        bcc ig_walk_ok
        jsr ig_my
        jmp ig_walk_ok
ig_walk_v      jsr ig_my
        bcc ig_walk_ok
        jsr ig_mx
ig_walk_ok     jmp ig_sync
ig_walk_x      rts

ig_wind lda #IGS_WIND
        sta bs_st
        lda #30
        jsr ig_p2
        bcc ig_wind_w
        lda #20
ig_wind_w      sta bs_tm
        lda #SFX_WARN
        ldx #1
        jmp sfx_play

; a pixel across toward her: C=1 if the way is blocked
ig_mx   lda adx
        beq ig_mx_blk
        ldy #26                         ; the leading edge of its feet
        lda mn_ox+1
        bpl ig_mx_r
        ldy #5
ig_mx_r      sty mn_e
        lda #32
        sta mn_i
        jsr ig_free
        bcs ig_mx_blk
        lda #39
        sta mn_i
        jsr ig_free
        bcs ig_mx_blk
        lda mn_ox+1
        bmi ig_mx_l
        inc ig_x
        bne ig_mx_d
        inc ig_x+1
        bne ig_mx_d
ig_mx_l      lda ig_x
        bne ig_mx_l2
        dec ig_x+1
ig_mx_l2     dec ig_x
ig_mx_d      clc
        rts
ig_mx_blk    sec
        rts

ig_my   lda ady
        beq ig_my_blk
        ldy #40                         ; feet: y+32..y+39
        lda mn_oy+1
        bpl ig_my_d0
        ldy #31
ig_my_d0     sty mn_i
        lda #6
        sta mn_e
        jsr ig_free
        bcs ig_my_blk
        lda #25
        sta mn_e
        jsr ig_free
        bcs ig_my_blk
        lda mn_oy+1
        bmi ig_my_u
        inc ig_y
        bne ig_my_d
        inc ig_y+1
        bne ig_my_d
ig_my_u      lda ig_y
        bne ig_my_u2
        dec ig_y+1
ig_my_u2     dec ig_y
ig_my_d      clc
        rts
ig_my_blk    sec
        rts

; C=1 if the point (ig_x+mn_e, ig_y+mn_i) is solid
ig_free lda ig_x
        clc
        adc mn_e
        sta cx
        lda ig_x+1
        adc #0
        sta cx+1
        lda ig_y
        clc
        adc mn_i
        sta cy
        lda ig_y+1
        adc #0
        sta cy+1
        lda #0
        sta sol_p
        jmp is_solid

; short of mana for Lightning: the forge's heat trickles some back
ig_mana lda mana
        cmp #8
        bcs ig_mana_x
        dec ig_mt
        bne ig_mana_x
        lda #24
        sta ig_mt
        inc mana
        lda #2
        jmp set_dirty
ig_mana_x      rts

; overloaded: stands crackling; every blow lands
ig_over dec ig_ov
        bne ig_over_c
        lda #SFX_LOCKED                 ; the plates seal again
        ldx #1
        jsr sfx_play
        lda #IGS_REST
        sta bs_st
        lda #30
        sta bs_tm
        rts
ig_over_c      lda ig_ov
        and #15
        bne ig_over_x
        lda frame                       ; a spark somewhere on it
        and #$18
        clc
        adc ig_x
        sta px
        lda ig_x+1
        adc #0
        sta px+1
        lda ig_ov
        and #$10
        clc
        adc ig_y
        adc #6
        sta py
        lda ig_y+1
        adc #0
        sta py+1
        jmp spawn_spark
ig_over_x      rts

; Lightning: overloads it (and the bolt itself counts)
ig_zap  lda bs_st
        beq ig_zap_x
        cmp #IGS_DIE
        beq ig_zap_x
        cmp #IGS_SLEEP
        bne ig_zap_aw
        jsr ig_wake
ig_zap_aw     lda #IGS_OVER
        sta bs_st
        lda #IG_OVT
        jsr ig_p2
        bcc ig_zap_t
        lda #IG_OVT*3/4
ig_zap_t      sta ig_ov
        lda #0
        sta bs_iv
        lda ig_x
        clc
        adc #8
        sta px
        lda ig_x+1
        adc #0
        sta px+1
        lda ig_y
        sta py
        lda ig_y+1
        sta py+1
        lda #SPR_ZAP
        sta fxid
        lda #14
        sta fxt
        lda #0
        sta fxo
        jsr spawn_fx
        lda #MSG_OVERL
        jsr msg_show
        lda #SFX_REVEAL
        ldx #0
        jsr sfx_play
        lda #LIGHT_DMG
        jmp ig_damage
ig_zap_x      rts

; it takes A damage at px,py - if overloaded; otherwise the blow glances off
ig_damage
        ldx bs_st
        cpx #IGS_OVER
        beq ig_damage_ov
        jsr spawn_spark
        lda #SFX_CLICK
        ldx #1
        jsr sfx_play
        lda bs_st
        cmp #IGS_SLEEP
        bne ig_damage_m
        jsr ig_wake
ig_damage_m      inc ig_msg                      ; a hint, after a few wasted blows
        lda ig_msg
        cmp #3
        bne ig_damage_x
        lda #MSG_IRONX
        jmp msg_show
ig_damage_ov     ldx bs_iv
        beq ig_damage_dmg
ig_damage_x      rts
ig_damage_dmg    sta tmp
        lda #IG_IVT
        sta bs_iv
        lda bs_hp
        sec
        sbc tmp
        bcs ig_damage_ok
        lda #0
ig_damage_ok     sta bs_hp
        lda #6
        sta bs_fl
        jsr spawn_spark
        lda bs_hp
        bne ig_damage_snd
        lda #IGS_DIE
        sta bs_st
        lda #IG_DIET
        sta bs_tm
        ldx #MAXE-1                     ; its bats fall with it
ig_damage_k      lda e_sum,x
        beq ig_damage_kn
        lda e_st,x
        jsr e_hittable
        bcc ig_damage_kn
        lda #ES_DYING
        sta e_st,x
        lda #T_DYING
        sta e_tm,x
ig_damage_kn     dex
        bpl ig_damage_k
        lda #SFX_SKDIE
        ldx #1
        jmp sfx_play
ig_damage_snd    lda #SFX_HIT
        ldx #1
        jmp sfx_play

ig_dying
        dec bs_tm
        beq ig_dying_gone
        lda bs_tm
        and #7
        bne ig_dying_x
        lda bs_tm
        and #$18
        clc
        adc ig_x
        adc #4
        sta px
        lda ig_x+1
        adc #0
        sta px+1
        lda bs_tm
        asl @
        and #$1C
        clc
        adc ig_y
        adc #8
        sta py
        lda ig_y+1
        adc #0
        sta py+1
        jsr spawn_spark
        lda #SFX_HIT
        ldx #1
        jmp sfx_play
ig_dying_gone   lda #0
        sta bs_st
        lda #1
        sta boss_dead
        ldx lv_boss_door
        jsr open_door
        lda #MSG_IRDEAD
        jsr msg_show
        lda #SFX_SHRINE
        ldx #0
        jmp sfx_play
ig_dying_x      rts

; bats drop from the roof beside it
ig_summon
        lda #0
        sta bs_n
        ldx #0
ig_summon_l      stx ei
        lda e_st,x
        cmp #ES_NONE
        beq ig_summon_use
        cmp #ES_DEAD
        bne ig_summon_n
ig_summon_use    lda lv_boss_minion
        sta e_type,x
        lda #1
        sta e_sum,x
        ldy bs_n
        lda ig_x
        clc
        adc ig_sumx,y
        sta e_sxl,x
        lda ig_x+1
        adc ig_sumxh,y
        sta e_sxh,x
        lda ig_y
        sta e_syl,x
        lda ig_y+1
        sta e_syh,x
        jsr enemy_spawn
        ldx ei
        lda #ES_CHASE
        sta e_st,x
        lda #0
        sta e_hit,x
        inc bs_n
        lda bs_n
        cmp #2
        beq ig_summon_snd
ig_summon_n      ldx ei
        inx
        cpx #MAXE
        bne ig_summon_l
ig_summon_snd    lda #SFX_REVEAL
        ldx #1
        jmp sfx_play
ig_sumx  dta 256-20, 36
ig_sumxh dta $FF, 0

; its body box in rb (for blades and bolts)
ig_box  lda ig_x
        clc
        adc #4
        sta rb_x0
        lda ig_x+1
        adc #0
        sta rb_x0+1
        lda ig_x
        clc
        adc #27
        sta rb_x1
        lda ig_x+1
        adc #0
        sta rb_x1+1
        lda ig_y
        clc
        adc #4
        sta rb_y0
        lda ig_y+1
        adc #0
        sta rb_y0+1
        lda ig_y
        clc
        adc #38
        sta rb_y1
        lda ig_y+1
        adc #0
        sta rb_y1+1
        rts

ig_sword
        lda bs_st
        beq ig_sword_no
        cmp #IGS_DIE
        beq ig_sword_no
        lda bs_hit
        beq ig_sword_go
ig_sword_no     rts
ig_sword_go     jsr ig_box
        jsr rect_overlap
        bcc ig_sword_no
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
        jmp ig_damage

; projectile pi at cx,cy: C=1 if it struck (and is gone)
ig_proj lda bs_st
        beq ig_proj_no
        cmp #IGS_DIE
        beq ig_proj_no
        lda cx
        sec
        sbc ig_x
        sta tmp
        lda cx+1
        sbc ig_x+1
        bne ig_proj_no
        lda tmp
        cmp #4
        bcc ig_proj_no
        cmp #28
        bcs ig_proj_no
        lda cy
        sec
        sbc ig_y
        sta tmp
        lda cy+1
        sbc ig_y+1
        bne ig_proj_no
        lda tmp
        cmp #4
        bcc ig_proj_no
        cmp #38
        bcs ig_proj_no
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
        jsr ig_damage
        ldx pi
        lda #0
        sta p_t,x
        sec
        rts
ig_proj_no     clc
        rts

ig_sprites
        lda bs_st
        beq ig_sprites_x
        ldx #MAXE
        jsr e_visible
        bcc ig_sprites_x
        lda ig_x
        sta px
        lda ig_x+1
        sta px+1
        lda ig_y
        sta py
        clc
        adc #38
        sta fy
        lda ig_y+1
        sta py+1
        adc #0
        sta fy+1
        lda #0
        sta smode
        lda bs_st
        cmp #IGS_DIE
        bne ig_sprites_alive
        lda bs_tm                       ; dying: flickers white and red
        and #4
        lsr @
        lsr @
        clc
        adc #2
        bne ig_sprites_put
ig_sprites_alive  lda bs_fl
        beq ig_sprites_nw
        lda #2                          ; just hit: white
        bne ig_sprites_put
ig_sprites_nw     lda bs_st
        cmp #IGS_OVER
        bne ig_sprites_nov
        lda frame                       ; overloaded: crackling blue
        and #4
        beq ig_sprites_put
        lda #4
        bne ig_sprites_put
ig_sprites_nov    cmp #IGS_WIND
        bne ig_sprites_nwd
        lda bs_tm
        and #4
        beq ig_sprites_idle
        lda #3                          ; winding up: glows red
        bne ig_sprites_put
ig_sprites_nwd    cmp #IGS_WALK
        bne ig_sprites_idle
        lda frame
        lsr @
        lsr @
        lsr @
        lsr @
        and #1
        bne ig_sprites_put
ig_sprites_idle   lda #0
ig_sprites_put    clc
        adc lv_boss_spr
        sta sid
        jmp add_sprite
ig_sprites_x      rts

; ---------------------------------------------------------------------------
ig_x    dta a(0)
ig_y    dta a(0)
ig_ov   dta 0
ig_mt   dta 0
ig_msg  dta 0
mn_ox   dta a(0)
mn_oy   dta a(0)
mn_vt   dta 0
mn_vn   dta 0
mn_vx   :MN_VMAX dta 0
mn_vy   :MN_VMAX dta 0
mn_vo   :MN_VMAX dta 0
mn_i    dta 0
mn_y    dta 0
mn_h    dta 0
mn_e    dta 0
mn_hx   dta 0
mn_hy   dta 0
mn_snd  dta 0
mn_smsg dta 0
mn_con  dta 0
mn_ct   dta 0
mn_cx   dta 0
mn_cy   dta 0
mn_cd   dta 0
mn_nx   dta 0
mn_ny   dta 0
mn_rail dta 0
mn_cart dta 0
mn_und  dta 0

        .if * > BOSS_OVL_END
        .error "mines overlay too big"
        .endif
