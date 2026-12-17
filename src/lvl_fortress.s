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

        icl 'traps.inc'

; ---------------------------------------------------------------------------
fs_room lda #0
        sta fr_fcd
        jmp fr_room

fr_frame
        lda fr_fcd                      ; (a switch takes one strike at a time)
        beq @f
        dec fr_fcd
        lda fr_fcd
        cmp #10
        bne @f
        lda fr_swx                      ; its tile drawn again once she steps back
        sta tx_
        lda fr_swy
        sta ty_
        lda #0
        jsr fog_push
@f      jmp tr_frame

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
        beq @go                         ;  doesn't swap it back and forth)
        lda #20
        sta fr_fcd
        rts
@go     lda #20
        sta fr_fcd
        lda tx_
        sta fr_swx
        lda ty_
        sta fr_swy
        ; would a rising barrier come up where she stands?
        jsr fr_corners
        ldy #0
@ry     sty fr_y
        jsr fr_row
        ldy #0
@rx     lda (mp),y
        cmp lv_xt+XT_CDN
        beq @rise
        cmp lv_xt+XT_MDN
        bne @nx
@rise   ldx #3
@c      tya
        cmp fr_cx,x
        bne @cn
        lda fr_y
        cmp fr_cy,x
        beq @no
@cn     dex
        bpl @c
@nx     iny
        cpy rw
        bne @rx
        ldy fr_y
        iny
        cpy rh
        bne @ry
        ; swap them all
        ldy #0
@sy     sty fr_y
        jsr fr_row
        ldy #0
@sx     lda (mp),y
        ldx #5
@m      cmp fr_fromt,x
        beq @sw
        dex
        bpl @m
        bmi @sn
@sw     lda fr_to_i,x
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
@sn     iny
        cpy rw
        bne @sx
        ldy fr_y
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
fr_to_i dta XT_CDN, XT_CUP, XT_MDN, XT_MUP, XT_SW1, XT_SW0
fr_fromt dta 0, 0, 0, 0, 0, 0

; her four foot-box corner tiles -> fr_cx, fr_cy; and the swap table
fr_corners
        ldy #3
@c      sty fr_i2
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
        bpl @c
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
        bne @x
        lda boss_dead
        bne @x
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
@x      rts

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
        bne @on
        rts
@on     lda bs_fl
        beq @nf
        dec bs_fl
@nf     lda bs_iv
        beq @ni
        dec bs_iv
@ni     lda cp_ft
        beq @nt
        dec cp_ft
@nt     lda bs_st
        cmp #CPS_DIE
        bne @nd
        jmp cp_dying
@nd     lda hst
        cmp #HS_DEAD
        bne @alive
@x      rts
@alive  jsr cp_delta
        lda bs_st
        cmp #CPS_SLEEP
        bne @aw
        lda adx                         ; he waits until she comes near
        cmp #120
        bcs @x
        lda ady
        cmp #88
        bcs @x
        jmp cp_wake
@aw     lda bs_seq                      ; half health: he calls a knight
        bne @ns
        jsr cp_p2
        bcc @ns
        inc bs_seq
        jsr cp_summon
@ns     jsr cp_touch
        lda bs_st
        cmp #CPS_WALK
        bne @nw
        jmp cp_walk
@nw     dec bs_tm
        bne @x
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
        bcc @r
        lda #CP_OPT*3/4
@r      sta bs_tm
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
        bcc @p
        inc px+1
@p      jsr spawn_spark
        lda #SFX_SKDIE
        ldx #1
        jsr sfx_play
        lda hst
        cmp #HS_DEAD
        beq @x
        lda adx
        cmp #46
        bcs @x
        lda ady
        cmp #40
        bcs @x
        lda #CP_SDMG
        sta edmg
        lda #0
        sta hinv
        jsr cp_away
        jmp hurt_hero
@x      rts

; A = the way to throw her: away from his middle
cp_away lda ady
        cmp adx
        bcc @h
        lda cp_oy+1
        bmi @u
        lda #0
        rts
@u      lda #1
        rts
@h      lda cp_ox+1
        bmi @l
        lda #3
        rts
@l      lda #2
        rts

; walking into him hurts
cp_touch
        lda hinv
        bne @x
        lda adx
        cmp #18
        bcs @x
        lda ady
        cmp #20
        bcs @x
        lda #CP_TDMG
        sta edmg
        jsr cp_away
        jmp hurt_hero
@x      rts

; plod after her; close enough, raise the blade
cp_walk lda adx
        cmp #40
        bcs @far
        lda ady
        cmp #38
        bcc cp_wind
@far    dec bs_tm                       ; (and now and then from afar, too)
        beq cp_wind
        jsr cp_p2
        bcs @go
        lda frame
        and #3
        beq @x
@go     lda adx
        cmp ady
        bcc @v
        jsr cp_mx
        bcc @ok
        jsr cp_my
        jmp @ok
@v      jsr cp_my
        bcc @ok
        jsr cp_mx
@ok     jmp cp_sync
@x      rts

cp_wind lda #CPS_WIND
        sta bs_st
        lda #36
        jsr cp_p2
        bcc @w
        lda #26
@w      sta bs_tm
        lda #SFX_WARN
        ldx #1
        jmp sfx_play

; a pixel across toward her: C=1 if the way is blocked
cp_mx   lda adx
        beq @blk
        ldy #26                         ; the leading edge of his feet
        lda cp_ox+1
        bpl @r
        ldy #5
@r      sty cp_e
        lda #32
        sta cp_i
        jsr cp_free
        bcs @blk
        lda #39
        sta cp_i
        jsr cp_free
        bcs @blk
        lda cp_ox+1
        bmi @l
        inc cp_x
        bne @d
        inc cp_x+1
        bne @d
@l      lda cp_x
        bne @l2
        dec cp_x+1
@l2     dec cp_x
@d      clc
        rts
@blk    sec
        rts

cp_my   lda ady
        beq @blk
        ldy #40                         ; feet: y+32..y+39
        lda cp_oy+1
        bpl @d0
        ldy #31
@d0     sty cp_i
        lda #6
        sta cp_e
        jsr cp_free
        bcs @blk
        lda #25
        sta cp_e
        jsr cp_free
        bcs @blk
        lda cp_oy+1
        bmi @u
        inc cp_y
        bne @d
        inc cp_y+1
        bne @d
@u      lda cp_y
        bne @u2
        dec cp_y+1
@u2     dec cp_y
@d      clc
        rts
@blk    sec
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
        beq @x
        cmp #CPS_DIE
        beq @x
        cmp #CPS_SLEEP
        bne @aw
        jsr cp_wake
@aw     lda cp_x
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
        beq @x
        lda #CPS_OPEN
        sta bs_st
        lda #CP_STAG
        sta bs_tm
        lda #0
        sta cp_ft
        lda #MSG_STAG
        jmp msg_show
@x      rts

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
        bne @m
        jsr cp_wake
@m      inc cp_msg                      ; a hint, after a few wasted blows
        lda cp_msg
        cmp #3
        bne @x
        lda #MSG_BLOCK
        jmp msg_show
@x      rts

cp_hurt ldx bs_iv
        beq @dmg
        rts
@dmg    sta tmp
        lda #CP_IVT
        sta bs_iv
        lda bs_hp
        sec
        sbc tmp
        bcs @ok
        lda #0
@ok     sta bs_hp
        lda #6
        sta bs_fl
        jsr spawn_spark
        lda bs_hp
        bne @snd
        lda #CPS_DIE
        sta bs_st
        lda #CP_DIET
        sta bs_tm
        ldx #MAXE-1                     ; his knights fall with him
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

cp_dying
        dec bs_tm
        beq @gone
        lda bs_tm
        and #7
        bne @x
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
@gone   lda #0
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
@x      rts

; a knight steps out beside him
cp_summon
        ldx #0
@l      stx ei
        lda e_st,x
        cmp #ES_NONE
        beq @use
        cmp #ES_DEAD
        bne @n
@use    lda lv_boss_minion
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
@n      ldx ei
        inx
        cpx #MAXE
        bne @l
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
        beq @no
        cmp #CPS_DIE
        beq @no
        lda bs_hit
        beq @go
@no     rts
@go     jsr cp_box
        jsr rect_overlap
        bcc @no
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
        beq @no
        cmp #CPS_DIE
        beq @no
        lda cx
        sec
        sbc cp_x
        sta tmp
        lda cx+1
        sbc cp_x+1
        bne @no
        lda tmp
        cmp #2
        bcc @no
        cmp #30
        bcs @no
        lda cy
        sec
        sbc cp_y
        sta tmp
        lda cy+1
        sbc cp_y+1
        bne @no
        lda tmp
        cmp #4
        bcc @no
        cmp #38
        bcs @no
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
@no     clc
        rts

cp_sprites
        lda bs_st
        beq @x
        ldx #MAXE
        jsr e_visible
        bcc @x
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
        bne @alive
        lda bs_tm                       ; dying: flickers white and spent
        and #4
        beq @w
        lda #5
        bne @put
@w      lda #2
        bne @put
@alive  lda bs_fl
        beq @nw
        lda #2                          ; just hit: white
        bne @put
@nw     lda bs_st
        cmp #CPS_WIND
        bne @nwd
        lda #3                          ; blade raised, glowing
        bne @put
@nwd    cmp #CPS_OPEN
        bne @nop
        lda cp_ft                       ; the follow-through, then spent
        beq @sp
        lda #4
        bne @put
@sp     lda #5
        bne @put
@nop    cmp #CPS_WALK
        bne @idle
        lda frame
        lsr @
        lsr @
        lsr @
        lsr @
        and #1
        bne @put
@idle   lda #0
@put    clc
        adc lv_boss_spr
        sta sid
        jmp add_sprite
@x      rts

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
