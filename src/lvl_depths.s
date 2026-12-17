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
@ry     sty dp_y
        jsr dp_row
        ldy #0
@rx     lda (mp),y
        cmp lv_xt+XT_SRC
        bne @nx
        sty dp_tf
        inc dp_src
@nx     iny
        cpy rw
        bne @rx
        ldy dp_y
        iny
        cpy rh
        bne @ry
        lda dp_src
        beq @x
        lda #DP_TDLY
        sta dp_td
        lda rw                          ; it creeps away from its side
        lsr @
        cmp dp_tf
        bcc @w
        lda #1
        bne @d
@w      lda #$FF
@d      sta dp_tdir
@x      rts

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
        bne @alive
        rts
@alive  ldy dp_hy
        jsr dp_row
        ldy dp_hx
        lda (mp),y
        cmp lv_xt+XT_SLAB
        bne @nc
        lda lv_xt+XT_SLABC              ; it cracks
        sta (mp),y
        jsr dp_pushhere
        lda #SFX_CLICK
        ldx #1
        jsr sfx_play
        jmp @mv
@nc     cmp lv_xt+XT_MAGMA
        bne @mv
        lda hinv
        bne @mv
        lda #DP_BURN
        sta edmg
        lda dir                         ; (thrown on, away from the tide)
        jsr hurt_hero
@mv     lda dp_hx                       ; stepped off a cracked slab?
        cmp dp_px
        bne @ch
        lda dp_hy
        cmp dp_py
        beq @x
@ch     lda dp_px
        cmp #$FF
        beq @rem
        ldy dp_py
        jsr dp_row
        ldy dp_px
        lda (mp),y
        cmp lv_xt+XT_SLABC
        bne @rem
        ldx dp_fn
        cpx #DP_MAXF
        bcs @rem
        lda dp_px
        sta dp_fx,x
        lda dp_py
        sta dp_fy,x
        lda #DP_FALLT
        sta dp_ft,x
        inc dp_fn
@rem    lda dp_hx
        sta dp_px
        lda dp_hy
        sta dp_py
@x      rts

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
@l      cpx dp_fn
        bcs @x
        dec dp_ft,x
        bne @n
        stx dp_i
        jsr dp_onit
        bcs @hold
        jsr dp_strand
@hold   ldx dp_i
        bcc @fall
        lda #4                          ; she's on it: a little longer
        sta dp_ft,x
        bne @n
@fall   ldy dp_fy,x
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
        jmp @l
@n      inx
        bne @l
@x      rts

; C=1 if slab X is her only way off the tile she stands on (it must not fall
; and leave her stranded on an island in the lava)
dp_strand
        lda #0
        sta dp_c
        ldy #3
@d      sty dp_y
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
        bne @t
        lda dp_nx
        cmp dp_fx,x
        beq @n
@t      ldy dp_ny
        jsr dp_row
        ldy dp_nx
        lda (mp),y
        tax
        lda solid_tab,x
        bne @n
        inc dp_c
@n      ldy dp_y
        dey
        bpl @d
        lda dp_c                        ; another way off: it may fall
        bne @no
        ldx dp_i                        ; only if it's beside her
        lda dp_fx,x
        sec
        sbc dp_hx
        clc
        adc #1
        cmp #3
        bcs @no
        lda dp_fy,x
        sec
        sbc dp_hy
        clc
        adc #1
        cmp #3
        bcs @no
        sec
        rts
@no     clc
        rts

; C=1 if a corner of her feet box is on slab X
dp_onit ldy #3
@c      sty dp_c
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
        bne @n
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
        bne @n
        sec
        rts
@n      ldy dp_c
        dey
        bpl @c
        clc
        rts

; the lava tide: after a pause it rises and creeps a column at a time,
; one row a frame
dp_tide lda dp_src
        beq @x
        lda dp_ton
        bne @on
        dec dp_td
        bne @x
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
@on     lda dp_trow                     ; this column, a row at a time
        cmp rh
        bcs @wait
        tay
        sty ty_
        inc dp_trow
        jsr dp_row
        ldy dp_tf
        sty tx_
        lda (mp),y
        tax
        lda solid_tab,x
        bne @x
        lda mapclass,x
        cmp #1
        bne @x
        lda lv_xt+XT_MAGMA
        sta (mp),y
        lda #0
        jmp fog_push
@wait   dec dp_tt
        bne @x
        lda #DP_TSPD
        sta dp_tt
        lda #0
        sta dp_trow
        lda dp_tf                       ; the next column
        clc
        adc dp_tdir
        cmp rw
        bcs @end
        sta dp_tf
@x      rts
@end    lda #0                          ; across the room: done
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
        beq @still
        cmp #4
        bne @x
        lda #MSG_FLAVA
        bne @say
@still  lda #MSG_LAVA
@say    ldx dp_hint
        bne @x
        inc dp_hint
        jmp msg_show
@x      rts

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
        bne @x
        lda boss_dead
        bne @x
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
@ry     sty dp_y
        jsr dp_row
        ldy #1
@rx     jsr sv_lava
        bcc @nx
        dey                             ; left of it
        jsr sv_lava
        iny
        bcs @nx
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
        bcs @nx
        ldx sv_pn
        cpx #SV_MAXP
        bcs @nx
        tya
        sta sv_px,x
        lda dp_y
        sta sv_py,x
        inc sv_pn
@nx     iny
        cpy rw
        bne @rx
        ldy dp_y
        iny
        cpy rh
        bne @ry
        lda #0
        sta sv_cur
        jsr sv_place
        jmp sv_sync
@x      rts

; C=1 if tile Y on row mp is still lava (or Frost's crust on it)
sv_lava lda (mp),y
        tax
        lda solid_tab,x
        cmp #3
        beq @y
        txa
        cmp lv_tile_ice
        beq @y
        cmp lv_tile_icecr
        beq @y
        clc
        rts
@y      sec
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
        bcc @n
        eor #$1D
@n      sta sv_rng
        eor frame
        rts

sv_update
        lda bs_st
        bne @on
        rts
@on     lda bs_fl
        beq @nf
        dec bs_fl
@nf     lda bs_iv
        beq @ni
        dec bs_iv
@ni     jsr sv_cool
        lda bs_st
        cmp #SVS_DIE
        bne @nd
        jmp sv_dying
@nd     lda hst
        cmp #HS_DEAD
        bne @alive
        rts
@alive  jsr sv_delta
        lda bs_st
        cmp #SVS_SLEEP
        bne @aw
        lda adx                         ; it waits until she's well in
        cmp #120
        bcs @r
        lda ady
        cmp #88
        bcs @r
        lda #MSG_SERP
        jsr msg_show
        lda #SFX_WARN
        ldx #0
        jsr sfx_play
        lda #SVS_UNDER
        sta bs_st
        lda #30
        sta bs_tm
@r      rts
@aw     cmp #SVS_UP
        bne @nu
        jmp sv_up
@nu     dec bs_tm
        bne @r
        lda bs_st
        cmp #SVS_UNDER
        beq sv_choose
        cmp #SVS_BUBL
        bne @nb
        lda #SVS_RISE                   ; bubbles done: it rises
        sta bs_st
        lda #12
        sta bs_tm
        lda #SFX_FIRE
        ldx #1
        jmp sfx_play
@nb     cmp #SVS_RISE
        bne @dv
        lda #SVS_UP                     ; up: and it stays a while
        sta bs_st
        lda #130
        jsr sv_p2
        bcc @u
        lda #96
@u      sta bs_tm
        lda #30
        sta sv_ft
        rts
@dv     lda #SVS_UNDER                  ; (dive done) under the lava
        sta bs_st
        lda #50
        sta bs_tm
        rts

; pick a pool to come up in: not the one it left, not one under a crust
sv_choose
        lda #4                          ; a few tries
        sta dp_c
@t      jsr sv_rand
        and #3
        cmp sv_pn
        bcs @nt
        cmp sv_cur
        beq @nt
        sta dp_i
        jsr sv_crust
        bcc @ok
@nt     dec dp_c
        bne @t
        ldx sv_pn                       ; any free one at all?
@a      dex
        bmi @wait
        stx dp_i
        jsr sv_crust
        ldx dp_i
        bcs @a
@ok     lda dp_i
        sta sv_cur
        jsr sv_place
        jsr sv_sync
        lda #SVS_BUBL
        sta bs_st
        lda #40
        sta bs_tm
        rts
@wait   lda #20                         ; every pool crusted over: it waits
        sta bs_tm
        rts

; C=1 if pool dp_i has any of Frost's crust on it
sv_crust
        ldx dp_i
        lda sv_py,x
        sta dp_y
        lda #2
        sta dp_nx
@r      ldy dp_y
        jsr dp_row
        ldx dp_i
        lda sv_px,x
        tay
        ldx #3
@c      lda (mp),y
        cmp lv_tile_ice
        beq @y
        cmp lv_tile_icecr
        beq @y
        iny
        dex
        bne @c
        inc dp_y
        dec dp_nx
        bne @r
        clc
        rts
@y      sec
        rts

; reared up: bites at touch, spits fire, then dives
sv_up   jsr sv_touch
        dec sv_ft
        bne @t
        jsr sv_spit
        lda #45
        jsr sv_p2
        bcc @s
        lda #32
@s      sta sv_ft
@t      dec bs_tm
        bne @x
        lda #SVS_DIVE
        sta bs_st
        lda #12
        sta bs_tm
        lda #SFX_FIRE
        ldx #1
        jsr sfx_play
        jsr sv_p2
        bcc @x
        jmp sv_splash
@x      rts

sv_touch
        lda hinv
        bne @x
        lda adx
        cmp #14
        bcs @x
        lda ady
        cmp #18
        bcs @x
        lda #SV_TDMG
        sta edmg
        jsr sv_away
        jmp hurt_hero
@x      rts

; A = the way to throw her: away from it
sv_away lda ady
        cmp adx
        bcc @h
        lda sv_dy+1
        bmi @u
        lda #0
        rts
@u      lda #1
        rts
@h      lda sv_dx+1
        bmi @l
        lda #3
        rts
@l      lda #2
        rts

; fire at her (enraged: three, fanned)
sv_spit lda #SFX_FIRE
        ldx #1
        jsr sfx_play
        jsr sv_aim
        sta sv_d
        jsr sv_bolt
        jsr sv_p2
        bcc @x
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
@x      rts
; the eight directions round the circle, and where each sits in it
sv_ringr dta 0, 5, 3, 7, 1, 6, 2, 4, 0, 5, 3, 7, 1, 6, 2, 4
sv_ring  dta 0, 4, 6, 2, 7, 1, 5, 3

; A = the 8-way direction from its mouth to her
sv_aim  lda adx
        lsr @
        cmp ady                         ; mostly across?
        bcc @n1
        lda sv_dx+1
        bmi @l
        lda #3
        rts
@l      lda #2
        rts
@n1     lda ady
        lsr @
        cmp adx                         ; mostly up or down?
        bcc @dg
        lda sv_dy+1
        bmi @u
        lda #0
        rts
@u      lda #1
        rts
@dg     lda sv_dy+1                     ; a diagonal
        bmi @up
        lda sv_dx+1
        bmi @sw
        lda #5
        rts
@sw     lda #4
        rts
@up     lda sv_dx+1
        bmi @nw
        lda #7
        rts
@nw     lda #6
        rts

; a fire bolt in direction A from its mouth
sv_bolt sta sv_bd
        ldx #0
@f      lda p_t,x
        beq @s
        inx
        cpx #MAXP
        bne @f
        rts
@s      lda #PT_EBOLT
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
        bne @x
        ldx sv_cur
        lda sv_py,x
        sec
        sbc #1
        sta dp_y
        lda #4
        sta dp_nx                       ; rows: above, the pool (2), below
@r      ldy dp_y
        sty ty_
        jsr dp_row
        ldx sv_cur
        lda sv_px,x
        sec
        sbc #1
        tay
        ldx #5
@c      stx dp_c
        sty tx_
        lda (mp),y
        tax
        lda solid_tab,x
        bne @n
        lda mapclass,x
        cmp #1
        bne @n
        ldx sv_hn
        cpx #SV_HOTN
        bcs @n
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
@n      iny
        ldx dp_c
        dex
        bne @c
        inc dp_y
        dec dp_nx
        bne @r
        lda #SV_HOTT
        sta sv_ht
@x      rts

; the splashed shore cools again
sv_cool lda sv_hn
        beq @x
        dec sv_ht
        bne @x
@l      dec sv_hn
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
        bne @l
@x      rts

; it takes A damage at px,py - only its head out of the lava
sv_damage
        ldx bs_st
        cpx #SVS_UP
        beq @ok
        cpx #SVS_RISE
        beq @ok
        rts
@ok     ldx bs_iv
        beq @dmg
        rts
@dmg    sta tmp
        lda #SV_IVT
        sta bs_iv
        lda bs_hp
        sec
        sbc tmp
        bcs @s
        lda #0
@s      sta bs_hp
        lda #6
        sta bs_fl
        jsr spawn_spark
        lda bs_hp
        bne @snd
        lda #SVS_DIE
        sta bs_st
        lda #96
        sta bs_tm
        ldx #MAXE-1                     ; its imps fall with it
@k      lda e_sum,x
        beq @kn
        lda e_st,x
        jsr e_hittable
        bcc @kn
        lda #ES_DYING
        sta e_st,x
        lda #T_DYING
        sta e_tm,x
@kn     dex
        bpl @k
        lda #SFX_SKDIE
        ldx #1
        jmp sfx_play
@snd    lda #SFX_HIT
        ldx #1
        jmp sfx_play

sv_dying
        dec bs_tm
        beq @gone
        lda bs_tm
        and #7
        bne @x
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
@gone   lda #0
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
@x      rts

sv_cool0
        lda sv_hn
        beq @x
        lda #1
        sta sv_ht
        jmp sv_cool
@x      rts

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
        beq @go
        cmp #SVS_RISE
        bne @no
@go     lda bs_hit
        bne @no
        jsr sv_box
        jsr rect_overlap
        bcc @no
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
@no     rts

; projectile pi at cx,cy: C=1 if it struck
sv_proj lda bs_st
        cmp #SVS_UP
        beq @go
        cmp #SVS_RISE
        bne @no
@go     lda cx
        sec
        sbc sv_x
        sta tmp
        lda cx+1
        sbc sv_x+1
        bne @no
        lda tmp
        cmp #4
        bcc @no
        cmp #20
        bcs @no
        lda cy
        sec
        sbc sv_y
        sta tmp
        lda cy+1
        sbc sv_y+1
        bne @no
        lda tmp
        cmp #27
        bcs @no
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
        bne @nf
        jsr spawn_spark
        lda #SFX_CLICK
        ldx #1
        jsr sfx_play
        jmp @gone
@nf     tay
        lda pt_dmg,y
        cpy #PT_FROST
        bne @d
        asl @
@d      jsr sv_damage
@gone   ldx pi
        lda #0
        sta p_t,x
        sec
        rts
@no     clc
        rts

; Lightning strikes its head if it is up
sv_zap  lda bs_st
        cmp #SVS_UP
        beq @h
        cmp #SVS_RISE
        bne @x
@h      lda sv_x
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
@x      rts

sv_sprites
        lda bs_st
        beq @x
        cmp #SVS_SLEEP
        beq @x
        cmp #SVS_UNDER
        beq @x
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
        bne @nb
        lda #5                          ; bubbles
        bne @put
@nb     cmp #SVS_DIE
        bne @nd
        lda bs_tm
        and #4
        beq @put
        lda #3
        bne @put
@nd     cmp #SVS_UP
        beq @up
        lda #4                          ; rising or diving
        bne @put
@up     lda bs_fl
        beq @nw
        lda #3
        bne @put
@nw     lda sv_ft                       ; jaws open before it spits
        cmp #12
        bcs @sw
        lda #2
        bne @put
@sw     lda frame
        lsr @
        lsr @
        lsr @
        lsr @
        and #1
@put    clc
        adc lv_boss_spr
        sta sid
        jmp add_sprite
@x      rts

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
