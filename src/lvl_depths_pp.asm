; ===========================================================================
;  SHADOWS OF THE DEEP - level overlay: the Burning Depths (Milestone 10a)
;  Loaded with the level to BOSS_OVL.  (The Flame Serpent comes in 10b.)
;  - Lava is the depths' water: Frost cools it to a crust for a while, and
;    blocks pushed in make a lasting step.  (The main program does both.)
;  - Stone slabs over the lava hold Kira once: they crack as she steps on and
;    fall into the lava a moment after she steps off.  Leaving the room puts
;    them back.
;  - Lava tides: in a room with a lava source (Q), the lava rises soon after
;    she enters and creeps across the floor.  Molten floor burns.
; ===========================================================================
        opt h-
        icl '../build/main_syms.inc'
        org BOSS_OVL
        jmp sv_enter                    ; +0  boss: on entering a room
        jmp sv_update                   ; +3  boss: every frame
        jmp sv_sword                    ; +6  boss: the blade box
        jmp sv_proj                     ; +9  boss: projectile check
        jmp sv_sprites                  ; +12 boss: sprites
        jmp dp_room                     ; +15 entering a room
        jmp dp_frame                    ; +18 every frame
        jmp dp_bump                     ; +21 she walked into (tx_, ty_)
        jmp dp_rts                      ; +24 the level's own sprites
        jmp dp_rts                      ; +27 creatures with ai 4 and up
        jmp sv_zap                      ; +30 Lightning (boss)
        jmp dp_rts                      ; +33 Reveal
        jmp dp_rts                     ; +36 a shot struck a wall

dp_rts  rts

XT_SLAB  = 2                            ; a stone slab over the lava
XT_SLABC = 3                            ; ... cracking
XT_LAVA  = 4                            ; lava (where a slab fell)
XT_MAGMA = 5                            ; molten floor (a lava tide)
XT_SRC   = 8                            ; a lava source (a tide room)

DP_MAXF  = 8                            ; slabs waiting to fall
DP_FALLT = 18                           ; frames after she steps off
DP_TDLY  = 75                           ; the tide waits this long
DP_TSPD  = 26                           ; frames per column it creeps
DP_BURN  = 30                           ; molten floor's bite (it hurts)

; mp -> row Y
dp_row  lda maprow_lo,y
        sta mp
        lda maprow_hi,y
        sta mp+1
        rts

; ---------------------------------------------------------------------------
dp_room lda #1                          ; (the depths give their own lava hints)
        sta wmsg
        lda #0
        sta dp_hint
        sta dp_fn
        sta dp_ton
        sta dp_src
        lda #$FF
        sta dp_px
        ldy #0                          ; a lava source?
dp_room_ry     sty dp_y
        jsr dp_row
        ldy #0
dp_room_rx     lda (mp),y
        cmp lv_xt+XT_SRC
        bne dp_room_nx
        sty dp_tf
        inc dp_src
dp_room_nx     iny
        cpy rw
        bne dp_room_rx
        ldy dp_y
        iny
        cpy rh
        bne dp_room_ry
        lda dp_src
        beq dp_room_x
        lda #DP_TDLY
        sta dp_td
        lda rw                          ; it creeps away from its side
        lsr @
        cmp dp_tf
        bcc dp_room_w
        lda #1
        bne dp_room_d
dp_room_w      lda #$FF
dp_room_d      sta dp_tdir
dp_room_x      rts

; ---------------------------------------------------------------------------
dp_frame
        jsr dp_feet
        jsr dp_slabs
        jsr dp_falls
        jmp dp_tide

; her feet tile -> dp_hx, dp_hy
dp_feet lda hx
        clc
        adc #8
        pha
        lda hx+1
        adc #0
        tax
        pla
        jsr shr4
        sta dp_hx
        lda hy
        clc
        adc #20
        pha
        lda hy+1
        adc #0
        tax
        pla
        jsr shr4
        sta dp_hy
        rts

; slabs crack under her and fall behind her; molten floor burns
dp_slabs
        lda hst
        cmp #HS_DEAD
        bne dp_slabs_alive
        rts
dp_slabs_alive  ldy dp_hy
        jsr dp_row
        ldy dp_hx
        lda (mp),y
        cmp lv_xt+XT_SLAB
        bne dp_slabs_nc
        lda lv_xt+XT_SLABC              ; it cracks
        sta (mp),y
        jsr dp_pushhere
        lda #SFX_CLICK
        ldx #1
        jsr sfx_play
        jmp dp_slabs_mv
dp_slabs_nc     cmp lv_xt+XT_MAGMA
        bne dp_slabs_mv
        lda hinv
        bne dp_slabs_mv
        lda #DP_BURN
        sta edmg
        lda dir                         ; (thrown on, away from the tide)
        jsr hurt_hero
dp_slabs_mv     lda dp_hx                       ; stepped off a cracked slab?
        cmp dp_px
        bne dp_slabs_ch
        lda dp_hy
        cmp dp_py
        beq dp_slabs_x
dp_slabs_ch     lda dp_px
        cmp #$FF
        beq dp_slabs_rem
        ldy dp_py
        jsr dp_row
        ldy dp_px
        lda (mp),y
        cmp lv_xt+XT_SLABC
        bne dp_slabs_rem
        ldx dp_fn
        cpx #DP_MAXF
        bcs dp_slabs_rem
        lda dp_px
        sta dp_fx,x
        lda dp_py
        sta dp_fy,x
        lda #DP_FALLT
        sta dp_ft,x
        inc dp_fn
dp_slabs_rem    lda dp_hx
        sta dp_px
        lda dp_hy
        sta dp_py
dp_slabs_x      rts

; redraw the tile under her
dp_pushhere
        lda dp_hx
        sta tx_
        lda dp_hy
        sta ty_
        lda #0
        jmp fog_push

; slabs falling into the lava (not while any part of her stands on one)
dp_falls
        ldx #0
dp_falls_l      cpx dp_fn
        bcs dp_falls_x
        dec dp_ft,x
        bne dp_falls_n
        stx dp_i
        jsr dp_onit
        bcs dp_falls_hold
        jsr dp_strand
dp_falls_hold   ldx dp_i
        bcc dp_falls_fall
        lda #4                          ; she's on it: a little longer
        sta dp_ft,x
        bne dp_falls_n
dp_falls_fall   ldy dp_fy,x
        sty ty_
        jsr dp_row
        ldy dp_fx,x
        sty tx_
        lda lv_xt+XT_LAVA
        sta (mp),y
        lda #0
        jsr fog_push
        lda #SFX_SKDIE
        ldx #1
        jsr sfx_play
        ldx dp_i                        ; off the list (the last takes its place)
        dec dp_fn
        ldy dp_fn
        lda dp_fx,y
        sta dp_fx,x
        lda dp_fy,y
        sta dp_fy,x
        lda dp_ft,y
        sta dp_ft,x
        jmp dp_falls_l
dp_falls_n      inx
        bne dp_falls_l
dp_falls_x      rts

; C=1 if slab X is her only way off the tile she stands on (it must not fall
; and leave her stranded on an island in the lava)
dp_strand
        lda #0
        sta dp_c
        ldy #3
dp_strand_d      sty dp_y
        lda dp_hx
        clc
        adc dxt,y
        sta dp_nx
        lda dp_hy
        clc
        adc dyt,y
        sta dp_ny
        ldx dp_i                        ; (not the slab that wants to fall)
        cmp dp_fy,x
        bne dp_strand_t
        lda dp_nx
        cmp dp_fx,x
        beq dp_strand_n
dp_strand_t      ldy dp_ny
        jsr dp_row
        ldy dp_nx
        lda (mp),y
        tax
        lda solid_tab,x
        bne dp_strand_n
        inc dp_c
dp_strand_n      ldy dp_y
        dey
        bpl dp_strand_d
        lda dp_c                        ; another way off: it may fall
        bne dp_strand_no
        ldx dp_i                        ; only if it's beside her
        lda dp_fx,x
        sec
        sbc dp_hx
        clc
        adc #1
        cmp #3
        bcs dp_strand_no
        lda dp_fy,x
        sec
        sbc dp_hy
        clc
        adc #1
        cmp #3
        bcs dp_strand_no
        sec
        rts
dp_strand_no     clc
        rts

; C=1 if a corner of her feet box is on slab X
dp_onit ldy #3
dp_onit_c      sty dp_c
        lda hx
        clc
        adc ice_bx,y
        pha
        lda hx+1
        adc #0
        tax
        pla
        jsr shr4
        ldx dp_i
        cmp dp_fx,x
        bne dp_onit_n
        ldy dp_c
        lda hy
        clc
        adc ice_by,y
        pha
        lda hy+1
        adc #0
        tax
        pla
        jsr shr4
        ldx dp_i
        cmp dp_fy,x
        bne dp_onit_n
        sec
        rts
dp_onit_n      ldy dp_c
        dey
        bpl dp_onit_c
        clc
        rts

; the lava tide: after a pause it rises and creeps a column at a time,
; one row a frame
dp_tide lda dp_src
        beq dp_tide_x
        lda dp_ton
        bne dp_tide_on
        dec dp_td
        bne dp_tide_x
        inc dp_ton
        lda #0
        sta dp_trow
        lda #DP_TSPD
        sta dp_tt
        lda #MSG_TIDE
        jsr msg_show
        lda #SFX_WARN
        ldx #1
        jmp sfx_play
dp_tide_on     lda dp_trow                     ; this column, a row at a time
        cmp rh
        bcs dp_tide_wait
        tay
        sty ty_
        inc dp_trow
        jsr dp_row
        ldy dp_tf
        sty tx_
        lda (mp),y
        tax
        lda solid_tab,x
        bne dp_tide_x
        lda mapclass,x
        cmp #1
        bne dp_tide_x
        lda lv_xt+XT_MAGMA
        sta (mp),y
        lda #0
        jmp fog_push
dp_tide_wait   dec dp_tt
        bne dp_tide_x
        lda #DP_TSPD
        sta dp_tt
        lda #0
        sta dp_trow
        lda dp_tf                       ; the next column
        clc
        adc dp_tdir
        cmp rw
        bcs dp_tide_end
        sta dp_tf
dp_tide_x      rts
dp_tide_end    lda #0                          ; across the room: done
        sta dp_src
        rts

; ---------------------------------------------------------------------------
;  walking into lava: a hint, once a room
dp_bump ldy ty_
        jsr dp_row
        ldy tx_
        lda (mp),y
        tax
        lda solid_tab,x
        cmp #3
        beq dp_bump_still
        cmp #4
        bne dp_bump_x
        lda #MSG_FLAVA
        bne dp_bump_say
dp_bump_still  lda #MSG_LAVA
dp_bump_say    ldx dp_hint
        bne dp_bump_x
        inc dp_hint
        jmp msg_show
dp_bump_x      rts

; ===========================================================================
;  THE FLAME SERPENT (the Caldera).  It lives in the lava pools: it surfaces
;  in one (bubbles first), rears up and spits fire at Kira, then dives and
;  comes up somewhere else.  Only its head out of the lava can be hurt (it is
;  fire: Fireball does nothing, Frost hurts double).  A pool crusted over by
;  Frost won't let it surface there.  Below half health it spits three at a
;  time, stays up for less, and each dive splashes the shore with molten rock.
; ===========================================================================
SVS_SLEEP = 1
SVS_UNDER = 2
SVS_BUBL  = 3
SVS_RISE  = 4
SVS_UP    = 5
SVS_DIVE  = 6
SVS_DIE   = 7
SV_MAXP   = 4                           ; pools
SV_TDMG   = 10                          ; touching it
SV_IVT    = 18
SV_HOTN   = 14                          ; shore tiles a splash can melt
SV_HOTT   = 150                         ; ... for this long

sv_enter
        lda #0
        sta bs_st
        sta sv_hn
        lda room
        cmp lv_boss_room
        bne sv_enter_x
        lda boss_dead
        bne sv_enter_x
        lda #SVS_SLEEP
        sta bs_st
        lda lv_boss_hp
        sta bs_hp
        lda #0
        sta bs_fl
        sta bs_iv
        sta bs_hit
        sta sv_pn
        ; the pools: lava with no lava left of it or above it
        ldy #1
sv_enter_ry     sty dp_y
        jsr dp_row
        ldy #1
sv_enter_rx     jsr sv_lava
        bcc sv_enter_nx
        dey                             ; left of it
        jsr sv_lava
        iny
        bcs sv_enter_nx
        sty dp_c                        ; above it
        ldy dp_y
        dey
        jsr dp_row
        ldy dp_c
        jsr sv_lava
        php
        ldy dp_y
        jsr dp_row
        ldy dp_c
        plp
        bcs sv_enter_nx
        ldx sv_pn
        cpx #SV_MAXP
        bcs sv_enter_nx
        tya
        sta sv_px,x
        lda dp_y
        sta sv_py,x
        inc sv_pn
sv_enter_nx     iny
        cpy rw
        bne sv_enter_rx
        ldy dp_y
        iny
        cpy rh
        bne sv_enter_ry
        lda #0
        sta sv_cur
        jsr sv_place
        jmp sv_sync
sv_enter_x      rts

; C=1 if tile Y on row mp is still lava (or Frost's crust on it)
sv_lava lda (mp),y
        tax
        lda solid_tab,x
        cmp #3
        beq sv_lava_y
        txa
        cmp lv_tile_ice
        beq sv_lava_y
        cmp lv_tile_icecr
        beq sv_lava_y
        clc
        rts
sv_lava_y      sec
        rts

; sv_x, sv_y: the sprite over pool sv_cur
sv_place
        ldx sv_cur
        lda sv_px,x
        jsr mn16
        clc
        adc #12
        sta sv_x
        txa
        adc #0
        sta sv_x+1
        ldx sv_cur
        lda sv_py,x
        jsr mn16
        sec
        sbc #8
        sta sv_y
        txa
        sbc #0
        sta sv_y+1
        rts

; tile A -> pixels: A low, X high
mn16    ldx #0
        stx dp_c
        asl @
        rol dp_c
        asl @
        rol dp_c
        asl @
        rol dp_c
        asl @
        rol dp_c
        ldx dp_c
        rts

; the pseudo enemy MAXE (sight) follows its head
sv_sync lda sv_x
        clc
        adc #4
        sta e_xl+MAXE
        lda sv_x+1
        adc #0
        sta e_xh+MAXE
        lda sv_y
        clc
        adc #8
        sta e_yl+MAXE
        lda sv_y+1
        adc #0
        sta e_yh+MAXE
        rts

sv_p2   pha
        lda lv_boss_hp
        lsr @
        cmp bs_hp
        pla
        rts

; mn_ox-style: dx, dy from its mouth to her middle; adx, ady
sv_delta
        lda hx
        clc
        adc #8
        sta tmp
        lda hx+1
        adc #0
        sta tmp2
        lda tmp
        sec
        sbc sv_x
        sta tmp
        lda tmp2
        sbc sv_x+1
        sta tmp2
        lda tmp
        sec
        sbc #12
        sta tmp
        sta sv_dx
        lda tmp2
        sbc #0
        sta sv_dx+1
        jsr abs_small
        sta adx
        lda hy
        clc
        adc #14
        sta tmp
        lda hy+1
        adc #0
        sta tmp2
        lda tmp
        sec
        sbc sv_y
        sta tmp
        lda tmp2
        sbc sv_y+1
        sta tmp2
        lda tmp
        sec
        sbc #12
        sta tmp
        sta sv_dy
        lda tmp2
        sbc #0
        sta sv_dy+1
        jsr abs_small
        sta ady
        rts

sv_rand lda sv_rng                      ; (a little shift-register)
        asl @
        bcc sv_rand_n
        eor #$1D
sv_rand_n      sta sv_rng
        eor frame
        rts

sv_update
        lda bs_st
        bne sv_update_on
        rts
sv_update_on     lda bs_fl
        beq sv_update_nf
        dec bs_fl
sv_update_nf     lda bs_iv
        beq sv_update_ni
        dec bs_iv
sv_update_ni     jsr sv_cool
        lda bs_st
        cmp #SVS_DIE
        bne sv_update_nd
        jmp sv_dying
sv_update_nd     lda hst
        cmp #HS_DEAD
        bne sv_update_alive
        rts
sv_update_alive  jsr sv_delta
        lda bs_st
        cmp #SVS_SLEEP
        bne sv_update_aw
        lda adx                         ; it waits until she's well in
        cmp #120
        bcs sv_update_r
        lda ady
        cmp #88
        bcs sv_update_r
        lda #MSG_SERP
        jsr msg_show
        lda #SFX_WARN
        ldx #0
        jsr sfx_play
        lda #SVS_UNDER
        sta bs_st
        lda #30
        sta bs_tm
sv_update_r      rts
sv_update_aw     cmp #SVS_UP
        bne sv_update_nu
        jmp sv_up
sv_update_nu     dec bs_tm
        bne sv_update_r
        lda bs_st
        cmp #SVS_UNDER
        beq sv_choose
        cmp #SVS_BUBL
        bne sv_update_nb
        lda #SVS_RISE                   ; bubbles done: it rises
        sta bs_st
        lda #12
        sta bs_tm
        lda #SFX_FIRE
        ldx #1
        jmp sfx_play
sv_update_nb     cmp #SVS_RISE
        bne sv_update_dv
        lda #SVS_UP                     ; up: and it stays a while
        sta bs_st
        lda #130
        jsr sv_p2
        bcc sv_update_u
        lda #96
sv_update_u      sta bs_tm
        lda #30
        sta sv_ft
        rts
sv_update_dv     lda #SVS_UNDER                  ; (dive done) under the lava
        sta bs_st
        lda #50
        sta bs_tm
        rts

; pick a pool to come up in: not the one it left, not one under a crust
sv_choose
        lda #4                          ; a few tries
        sta dp_c
sv_choose_t      jsr sv_rand
        and #3
        cmp sv_pn
        bcs sv_choose_nt
        cmp sv_cur
        beq sv_choose_nt
        sta dp_i
        jsr sv_crust
        bcc sv_choose_ok
sv_choose_nt     dec dp_c
        bne sv_choose_t
        ldx sv_pn                       ; any free one at all?
sv_choose_a      dex
        bmi sv_choose_wait
        stx dp_i
        jsr sv_crust
        ldx dp_i
        bcs sv_choose_a
sv_choose_ok     lda dp_i
        sta sv_cur
        jsr sv_place
        jsr sv_sync
        lda #SVS_BUBL
        sta bs_st
        lda #40
        sta bs_tm
        rts
sv_choose_wait   lda #20                         ; every pool crusted over: it waits
        sta bs_tm
        rts

; C=1 if pool dp_i has any of Frost's crust on it
sv_crust
        ldx dp_i
        lda sv_py,x
        sta dp_y
        lda #2
        sta dp_nx
sv_crust_r      ldy dp_y
        jsr dp_row
        ldx dp_i
        lda sv_px,x
        tay
        ldx #3
sv_crust_c      lda (mp),y
        cmp lv_tile_ice
        beq sv_crust_y
        cmp lv_tile_icecr
        beq sv_crust_y
        iny
        dex
        bne sv_crust_c
        inc dp_y
        dec dp_nx
        bne sv_crust_r
        clc
        rts
sv_crust_y      sec
        rts

; reared up: bites at touch, spits fire, then dives
sv_up   jsr sv_touch
        dec sv_ft
        bne sv_up_t
        jsr sv_spit
        lda #45
        jsr sv_p2
        bcc sv_up_s
        lda #32
sv_up_s      sta sv_ft
sv_up_t      dec bs_tm
        bne sv_up_x
        lda #SVS_DIVE
        sta bs_st
        lda #12
        sta bs_tm
        lda #SFX_FIRE
        ldx #1
        jsr sfx_play
        jsr sv_p2
        bcc sv_up_x
        jmp sv_splash
sv_up_x      rts

sv_touch
        lda hinv
        bne sv_touch_x
        lda adx
        cmp #14
        bcs sv_touch_x
        lda ady
        cmp #18
        bcs sv_touch_x
        lda #SV_TDMG
        sta edmg
        jsr sv_away
        jmp hurt_hero
sv_touch_x      rts

; A = the way to throw her: away from it
sv_away lda ady
        cmp adx
        bcc sv_away_h
        lda sv_dy+1
        bmi sv_away_u
        lda #0
        rts
sv_away_u      lda #1
        rts
sv_away_h      lda sv_dx+1
        bmi sv_away_l
        lda #3
        rts
sv_away_l      lda #2
        rts

; fire at her (enraged: three, fanned)
sv_spit lda #SFX_FIRE
        ldx #1
        jsr sfx_play
        jsr sv_aim
        sta sv_d
        jsr sv_bolt
        jsr sv_p2
        bcc sv_spit_x
        ldx sv_d                        ; one either side
        lda sv_ring,x
        tax
        lda sv_ringr+1,x
        jsr sv_bolt
        ldx sv_d
        lda sv_ring,x
        tax
        lda sv_ringr+7,x
        jsr sv_bolt
sv_spit_x      rts
; the eight directions round the circle, and where each sits in it
sv_ringr dta 0, 5, 3, 7, 1, 6, 2, 4, 0, 5, 3, 7, 1, 6, 2, 4
sv_ring  dta 0, 4, 6, 2, 7, 1, 5, 3

; A = the 8-way direction from its mouth to her
sv_aim  lda adx
        lsr @
        cmp ady                         ; mostly across?
        bcc sv_aim_n1
        lda sv_dx+1
        bmi sv_aim_l
        lda #3
        rts
sv_aim_l      lda #2
        rts
sv_aim_n1     lda ady
        lsr @
        cmp adx                         ; mostly up or down?
        bcc sv_aim_dg
        lda sv_dy+1
        bmi sv_aim_u
        lda #0
        rts
sv_aim_u      lda #1
        rts
sv_aim_dg     lda sv_dy+1                     ; a diagonal
        bmi sv_aim_up
        lda sv_dx+1
        bmi sv_aim_sw
        lda #5
        rts
sv_aim_sw     lda #4
        rts
sv_aim_up     lda sv_dx+1
        bmi sv_aim_nw
        lda #7
        rts
sv_aim_nw     lda #6
        rts

; a fire bolt in direction A from its mouth
sv_bolt sta sv_bd
        ldx #0
sv_bolt_f      lda p_t,x
        beq sv_bolt_s
        inx
        cpx #MAXP
        bne sv_bolt_f
        rts
sv_bolt_s      lda #PT_EBOLT
        sta p_t,x
        lda sv_bd
        sta p_dir,x
        lda #90
        sta p_life,x
        lda sv_x
        clc
        adc #12
        sta p_xl,x
        lda sv_x+1
        adc #0
        sta p_xh,x
        lda sv_y
        clc
        adc #14
        sta p_yl,x
        lda sv_y+1
        adc #0
        sta p_yh,x
        rts

; enraged dives splash the pool's shore with molten rock for a while
sv_splash
        lda sv_hn                       ; (one splash at a time)
        bne sv_splash_x
        ldx sv_cur
        lda sv_py,x
        sec
        sbc #1
        sta dp_y
        lda #4
        sta dp_nx                       ; rows: above, the pool (2), below
sv_splash_r      ldy dp_y
        sty ty_
        jsr dp_row
        ldx sv_cur
        lda sv_px,x
        sec
        sbc #1
        tay
        ldx #5
sv_splash_c      stx dp_c
        sty tx_
        lda (mp),y
        tax
        lda solid_tab,x
        bne sv_splash_n
        lda mapclass,x
        cmp #1
        bne sv_splash_n
        ldx sv_hn
        cpx #SV_HOTN
        bcs sv_splash_n
        lda (mp),y
        sta sv_ho,x
        tya
        sta sv_hx,x
        lda dp_y
        sta sv_hy,x
        inc sv_hn
        lda lv_xt+XT_MAGMA
        sta (mp),y
        sty dp_i
        lda #0
        jsr fog_push
        ldy dp_y
        jsr dp_row
        ldy dp_i
sv_splash_n      iny
        ldx dp_c
        dex
        bne sv_splash_c
        inc dp_y
        dec dp_nx
        bne sv_splash_r
        lda #SV_HOTT
        sta sv_ht
sv_splash_x      rts

; the splashed shore cools again
sv_cool lda sv_hn
        beq sv_cool_x
        dec sv_ht
        bne sv_cool_x
sv_cool_l      dec sv_hn
        ldx sv_hn
        ldy sv_hy,x
        sty ty_
        jsr dp_row
        ldx sv_hn
        ldy sv_hx,x
        sty tx_
        lda sv_ho,x
        sta (mp),y
        lda #0
        jsr fog_push
        lda sv_hn
        bne sv_cool_l
sv_cool_x      rts

; it takes A damage at px,py - only its head out of the lava
sv_damage
        ldx bs_st
        cpx #SVS_UP
        beq sv_damage_ok
        cpx #SVS_RISE
        beq sv_damage_ok
        rts
sv_damage_ok     ldx bs_iv
        beq sv_damage_dmg
        rts
sv_damage_dmg    sta tmp
        lda #SV_IVT
        sta bs_iv
        lda bs_hp
        sec
        sbc tmp
        bcs sv_damage_s
        lda #0
sv_damage_s      sta bs_hp
        lda #6
        sta bs_fl
        jsr spawn_spark
        lda bs_hp
        bne sv_damage_snd
        lda #SVS_DIE
        sta bs_st
        lda #96
        sta bs_tm
        ldx #MAXE-1                     ; its imps fall with it
sv_damage_k      lda e_sum,x
        beq sv_damage_kn
        lda e_st,x
        jsr e_hittable
        bcc sv_damage_kn
        lda #ES_DYING
        sta e_st,x
        lda #T_DYING
        sta e_tm,x
sv_damage_kn     dex
        bpl sv_damage_k
        lda #SFX_SKDIE
        ldx #1
        jmp sfx_play
sv_damage_snd    lda #SFX_HIT
        ldx #1
        jmp sfx_play

sv_dying
        dec bs_tm
        beq sv_dying_gone
        lda bs_tm
        and #7
        bne sv_dying_x
        lda sv_x
        clc
        adc #8
        sta px
        lda sv_x+1
        adc #0
        sta px+1
        lda bs_tm
        and #$18
        clc
        adc sv_y
        sta py
        lda sv_y+1
        adc #0
        sta py+1
        jsr spawn_spark
        lda #SFX_FIRE
        ldx #1
        jmp sfx_play
sv_dying_gone   lda #0
        sta bs_st
        lda #1
        sta boss_dead
        jsr sv_cool0
        ldx lv_boss_door
        jsr open_door
        lda #MSG_SVDEAD
        jsr msg_show
        lda #SFX_SHRINE
        ldx #0
        jmp sfx_play
sv_dying_x      rts

sv_cool0
        lda sv_hn
        beq sv_cool0_x
        lda #1
        sta sv_ht
        jmp sv_cool
sv_cool0_x      rts

; its head and neck, for blades and bolts
sv_box  lda sv_x
        clc
        adc #4
        sta rb_x0
        lda sv_x+1
        adc #0
        sta rb_x0+1
        lda sv_x
        clc
        adc #19
        sta rb_x1
        lda sv_x+1
        adc #0
        sta rb_x1+1
        lda sv_y
        sta rb_y0
        lda sv_y+1
        sta rb_y0+1
        lda sv_y
        clc
        adc #26
        sta rb_y1
        lda sv_y+1
        adc #0
        sta rb_y1+1
        rts

sv_sword
        lda bs_st
        cmp #SVS_UP
        beq sv_sword_go
        cmp #SVS_RISE
        bne sv_sword_no
sv_sword_go     lda bs_hit
        bne sv_sword_no
        jsr sv_box
        jsr rect_overlap
        bcc sv_sword_no
        lda #1
        sta bs_hit
        lda ra_x0
        sta px
        lda ra_x0+1
        sta px+1
        lda ra_y0
        sta py
        lda ra_y0+1
        sta py+1
        lda swdmg
        jmp sv_damage
sv_sword_no     rts

; projectile pi at cx,cy: C=1 if it struck
sv_proj lda bs_st
        cmp #SVS_UP
        beq sv_proj_go
        cmp #SVS_RISE
        bne sv_proj_no
sv_proj_go     lda cx
        sec
        sbc sv_x
        sta tmp
        lda cx+1
        sbc sv_x+1
        bne sv_proj_no
        lda tmp
        cmp #4
        bcc sv_proj_no
        cmp #20
        bcs sv_proj_no
        lda cy
        sec
        sbc sv_y
        sta tmp
        lda cy+1
        sbc sv_y+1
        bne sv_proj_no
        lda tmp
        cmp #27
        bcs sv_proj_no
        lda cx
        sta px
        lda cx+1
        sta px+1
        lda cy
        sta py
        lda cy+1
        sta py+1
        ldx pi
        lda p_t,x
        cmp #PT_FIRE                    ; a creature of fire
        bne sv_proj_nf
        jsr spawn_spark
        lda #SFX_CLICK
        ldx #1
        jsr sfx_play
        jmp sv_proj_gone
sv_proj_nf     tay
        lda pt_dmg,y
        cpy #PT_FROST
        bne sv_proj_d
        asl @
sv_proj_d      jsr sv_damage
sv_proj_gone   ldx pi
        lda #0
        sta p_t,x
        sec
        rts
sv_proj_no     clc
        rts

; Lightning strikes its head if it is up
sv_zap  lda bs_st
        cmp #SVS_UP
        beq sv_zap_h
        cmp #SVS_RISE
        bne sv_zap_x
sv_zap_h      lda sv_x
        clc
        adc #8
        sta px
        lda sv_x+1
        adc #0
        sta px+1
        lda sv_y
        sta py
        lda sv_y+1
        sta py+1
        lda #SPR_ZAP
        sta fxid
        lda #14
        sta fxt
        lda #0
        sta fxo
        jsr spawn_fx
        lda #LIGHT_DMG
        jmp sv_damage
sv_zap_x      rts

sv_sprites
        lda bs_st
        beq sv_sprites_x
        cmp #SVS_SLEEP
        beq sv_sprites_x
        cmp #SVS_UNDER
        beq sv_sprites_x
        lda sv_x                        ; (it glows: seen even in the dark)
        sta px
        lda sv_x+1
        sta px+1
        lda sv_y
        sta py
        clc
        adc #30
        sta fy
        lda sv_y+1
        sta py+1
        adc #0
        sta fy+1
        lda #0
        sta smode
        lda bs_st
        cmp #SVS_BUBL
        bne sv_sprites_nb
        lda #5                          ; bubbles
        bne sv_sprites_put
sv_sprites_nb     cmp #SVS_DIE
        bne sv_sprites_nd
        lda bs_tm
        and #4
        beq sv_sprites_put
        lda #3
        bne sv_sprites_put
sv_sprites_nd     cmp #SVS_UP
        beq sv_sprites_up
        lda #4                          ; rising or diving
        bne sv_sprites_put
sv_sprites_up     lda bs_fl
        beq sv_sprites_nw
        lda #3
        bne sv_sprites_put
sv_sprites_nw     lda sv_ft                       ; jaws open before it spits
        cmp #12
        bcs sv_sprites_sw
        lda #2
        bne sv_sprites_put
sv_sprites_sw     lda frame
        lsr @
        lsr @
        lsr @
        lsr @
        and #1
sv_sprites_put    clc
        adc lv_boss_spr
        sta sid
        jmp add_sprite
sv_sprites_x      rts

sv_x    dta a(0)
sv_y    dta a(0)
sv_dx   dta a(0)
sv_dy   dta a(0)
sv_pn   dta 0
sv_px   :SV_MAXP dta 0
sv_py   :SV_MAXP dta 0
sv_cur  dta 0
sv_ft   dta 0
sv_d    dta 0
sv_bd   dta 0
sv_rng  dta $5A
sv_hn   dta 0
sv_ht   dta 0
sv_hx   :SV_HOTN dta 0
sv_hy   :SV_HOTN dta 0
sv_ho   :SV_HOTN dta 0

; ---------------------------------------------------------------------------
dp_hint dta 0
dp_src  dta 0
dp_ton  dta 0
dp_td   dta 0
dp_tt   dta 0
dp_tf   dta 0
dp_tdir dta 0
dp_trow dta 0
dp_y    dta 0
dp_i    dta 0
dp_c    dta 0
dp_nx   dta 0
dp_ny   dta 0
dp_hx   dta 0
dp_hy   dta 0
dp_px   dta 0
dp_py   dta 0
dp_fn   dta 0
dp_fx   :DP_MAXF dta 0
dp_fy   :DP_MAXF dta 0
dp_ft   :DP_MAXF dta 0

        .if * > BOSS_OVL_END
        .error "depths overlay too big"
        .endif
