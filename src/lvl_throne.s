; ===========================================================================
;  SHADOWS OF THE DEEP - level overlay: the Obsidian Throne (Milestone 13)
;  Loaded with the level to BOSS_OVL.
;  - The fortress's arrow slits and spike floors (traps.inc).
;  - THE SHADOW SORCERER.  He hovers in the Throne Room behind a ward of one
;    colour: red (a Fireball breaks it), blue (Frost) or gold (Lightning).
;    Every other blow, shot or spell is turned.  Broken, the ward leaves him
;    open for a while - then he raises another, of another colour.
;    He casts in turn: fans of bolts, a blink across the hall, and a call for
;    his guard (archers, now and then a knight).  At half health he rises as a shadow (the second form): bolts
;    in wider fans, rings of them all round, shorter openings.
;    His fall opens the way up behind the throne.
; ===========================================================================
        opt h-
        icl '../build/main_syms.inc'
        org BOSS_OVL
        jmp sr_enter                    ; +0  boss: on entering a room
        jmp sr_update                   ; +3  boss: every frame
        jmp sr_sword                    ; +6  boss: the blade box
        jmp sr_proj                     ; +9  boss: projectile check
        jmp sr_sprites                  ; +12 boss: sprites
        jmp fr_room                     ; +15 entering a room
        jmp tr_frame                    ; +18 every frame
        jmp sr_rts                      ; +21 she walked into (tx_, ty_)
        jmp sr_rts                      ; +24 the level's own sprites
        jmp sr_rts                      ; +27 creatures with ai 4 and up
        jmp sr_zap                      ; +30 Lightning (boss)
        jmp sr_rts                      ; +33 Reveal
        jmp sr_rts                      ; +36 a shot struck a wall

sr_rts  rts

        icl 'traps.inc'

SRS_SLEEP = 1
SRS_IDLE  = 2                           ; hovering, between spells
SRS_CAST  = 3                           ; hands raised: a spell comes
SRS_VAN   = 4                           ; fading out (a blink)
SRS_APP   = 5                           ; fading in
SRS_TRANS = 6                           ; rising as a shadow
SRS_DIE   = 7

SRA_BOLT = 0                            ; his spells
SRA_NOVA = 1
SRA_TELE = 2
SRA_SUMM = 3

SR_TDMG  = 8                            ; touching him
SR_IVT   = 18                           ; frames between wounds
SR_DIET  = 150
NOWARD   = $FF

; ---------------------------------------------------------------------------
sr_enter
        lda #0
        sta bs_st
        lda room
        cmp lv_boss_room
        bne @x
        lda boss_dead
        bne @x
        lda #SRS_SLEEP
        sta bs_st
        lda lv_boss_hp
        sta bs_hp
        lda #0
        sta bs_fl
        sta bs_iv
        sta sr_ph
        sta sr_act
        sta sr_spot
        sta sr_gl
        lda #1                          ; (his second call brings a knight)
        sta sr_nc
        lda #NOWARD
        sta sr_ward
        lda #2
        sta sr_last
        jsr sr_place
@x      rts

; to spot sr_spot (sprite top-left), and the sight pseudo enemy with him
sr_place
        ldx sr_spot
        lda sr_spx,x
        sta sr_x
        lda #0
        sta sr_x+1
        lda sr_spy,x
        sta sr_y
        lda #0
        sta sr_y+1
        lda lv_boss_x                   ; (spots are offsets from his place
        clc                             ;  in the header: x-20.., y-34..)
        adc sr_x
        sta sr_x
        lda lv_boss_x+1
        adc #0
        sta sr_x+1
        lda lv_boss_y
        clc
        adc sr_y
        sta sr_y
        lda lv_boss_y+1
        adc #0
        sta sr_y+1
        lda sr_x
        sec
        sbc #96
        sta sr_x
        lda sr_x+1
        sbc #0
        sta sr_x+1
        lda sr_y
        sec
        sbc #48
        sta sr_y
        lda sr_y+1
        sbc #0
        sta sr_y+1
        lda sr_x                        ; the pseudo enemy MAXE
        clc
        adc #8
        sta e_xl+MAXE
        lda sr_x+1
        adc #0
        sta e_xh+MAXE
        lda sr_y
        clc
        adc #18
        sta e_yl+MAXE
        lda sr_y+1
        adc #0
        sta e_yh+MAXE
        rts

; his four places (offsets +96, +48 from the header's spot: by the throne,
; the hall's west and east sides, and before the door)
sr_spx  dta 100, 4, 196, 100
sr_spy  dta 48, 96, 96, 160

; C=1 in the second form (A is kept)
sr_p2   pha
        lda sr_ph
        cmp #1
        pla
        rts

; sr_dx/sr_dy = Kira's middle - his middle; adx/ady their sizes
sr_delta
        lda hx
        clc
        adc #8
        sta tmp
        lda hx+1
        adc #0
        sta tmp2
        lda tmp
        sec
        sbc sr_x
        sta tmp
        lda tmp2
        sbc sr_x+1
        sta tmp2
        lda tmp
        sec
        sbc #16
        sta tmp
        sta sr_dx
        lda tmp2
        sbc #0
        sta tmp2
        sta sr_dx+1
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
        sbc sr_y
        sta tmp
        lda tmp2
        sbc sr_y+1
        sta tmp2
        lda tmp
        sec
        sbc #20
        sta tmp
        sta sr_dy
        lda tmp2
        sbc #0
        sta tmp2
        sta sr_dy+1
        jsr abs_small
        sta ady
        rts

; ---------------------------------------------------------------------------
sr_update
        lda bs_st
        bne @on
        rts
@on     lda bs_fl
        beq @nf
        dec bs_fl
@nf     lda bs_iv
        beq @ni
        dec bs_iv
@ni     lda bs_st
        cmp #SRS_DIE
        bne @nd
        jmp sr_dying
@nd     lda hst
        cmp #HS_DEAD
        bne @alive
@x      rts
@alive  jsr sr_delta
        lda bs_st
        cmp #SRS_SLEEP
        bne @aw
        lda adx                         ; he waits until she comes near
        cmp #110
        bcs @x
        lda ady
        cmp #90
        bcs @x
        jmp sr_wake
@aw     jsr sr_mana
        jsr sr_touch
        lda bs_st
        cmp #SRS_TRANS
        beq @trans
        lda sr_ward                     ; open: for a while, then a new ward
        cmp #NOWARD
        bne @w
        dec sr_open
        bne @w
        jsr sr_raise
@w      lda sr_ph                       ; half health: the second form
        bne @st
        lda lv_boss_hp
        lsr @
        cmp bs_hp
        bcc @st
        jmp sr_rise
@st     dec bs_tm
        bne @x2
        lda bs_st
        cmp #SRS_IDLE
        beq sr_next
        cmp #SRS_CAST
        bne @nc
        jmp sr_spell
@nc     cmp #SRS_VAN
        bne @na
        jmp sr_blink
@na     lda #SRS_IDLE                   ; appeared: a breath, then on
        sta bs_st
        lda #30
        sta bs_tm
@x2     rts
@trans  dec bs_tm
        bne @x2
        lda #1                          ; risen
        sta sr_ph
        lda #0
        sta sr_act
        jsr sr_raise
        lda #SRS_IDLE
        sta bs_st
        lda #40
        sta bs_tm
        rts

; the next spell in his round
sr_next ldx sr_act
        lda sr_p2
        bcs @p2
        lda sr_list1,x
        inx
        cpx #6
        bcc @s
        ldx #0
        beq @s
@p2     lda sr_list2,x
        inx
        cpx #7
        bcc @s
        ldx #0
@s      stx sr_act
        sta sr_sp
        cmp #SRA_TELE                   ; a blink: not while he is open
        bne @cast
        lda sr_ward
        cmp #NOWARD
        bne @tele
        lda #SRA_BOLT
        sta sr_sp
@cast   lda #SRS_CAST
        sta bs_st
        lda #34
        jsr sr_p2
        bcc @c1
        lda #24
@c1     sta bs_tm
        lda #SFX_WARN
        ldx #1
        jmp sfx_play
@tele   lda #SRS_VAN
        sta bs_st
        lda #20
        sta bs_tm
        lda #SFX_REVEAL
        ldx #1
        jmp sfx_play

sr_list1 dta SRA_BOLT, SRA_BOLT, SRA_TELE, SRA_SUMM, SRA_BOLT, SRA_TELE
sr_list2 dta SRA_NOVA, SRA_BOLT, SRA_TELE, SRA_NOVA, SRA_SUMM, SRA_BOLT, SRA_TELE

; the spell is cast; then he hovers a while
sr_spell
        lda sr_sp
        cmp #SRA_NOVA
        beq @nova
        cmp #SRA_SUMM
        beq @summ
        jsr sr_fan
        jmp @gap
@nova   jsr sr_nova
        jmp @gap
@summ   jsr sr_summon
@gap    lda #SRS_IDLE
        sta bs_st
        lda #66
        jsr sr_p2
        bcc @g
        lda #44
@g      sta bs_tm
        rts

; a blink: to another of his places (never where she stands nearest)
sr_blink
        lda sr_spot
        clc
        adc #1
        and #3
        sta sr_spot
        jsr sr_place
        jsr sr_delta
        lda adx                         ; right on top of her: one further
        cmp #40
        bcs @ok
        lda ady
        cmp #48
        bcs @ok
        lda sr_spot
        clc
        adc #1
        and #3
        sta sr_spot
        jsr sr_place
@ok     lda #SRS_APP
        sta bs_st
        lda #20
        sta bs_tm
        rts

sr_wake lda #SRS_IDLE
        sta bs_st
        lda #50
        sta bs_tm
        lda #MSG_SORC
        jsr msg_show
        lda #SFX_WARN
        ldx #0
        jsr sfx_play
        jmp sr_raise

; a new ward, of another colour than the last
sr_raise
        lda $D20A                       ; (POKEY's random number)
        and #1
        clc
        adc #1
        adc sr_last
        cmp #3
        bcc @c
        sbc #3
@c      sta sr_ward
        sta sr_last
        lda #0
        sta sr_gl
        lda #SFX_SHLD
        ldx #1
        jsr sfx_play
        lda sr_ward
        clc
        adc #MSG_WRED
        jmp msg_show

; the second form
sr_rise lda #SRS_TRANS
        sta bs_st
        lda #96
        sta bs_tm
        lda #NOWARD
        sta sr_ward
        lda #1
        sta sr_open
        lda #MSG_SHADOW
        jsr msg_show
        lda #SFX_DIE
        ldx #0
        jmp sfx_play

; a little mana comes back to her while she fights him with little left
sr_mana inc sr_mt
        lda sr_mt
        cmp #24
        bcc @x
        lda #0
        sta sr_mt
        lda mana
        cmp #12
        bcs @x
        inc mana
        lda #2                          ; (the panel shows it)
        jsr set_dirty
@x      rts

; touching him hurts
sr_touch
        lda bs_st
        cmp #SRS_VAN
        bcs @x
        lda hinv
        bne @x
        lda adx
        cmp #16
        bcs @x
        lda ady
        cmp #20
        bcs @x
        lda #SR_TDMG
        sta edmg
        jsr sr_away
        jmp hurt_hero
@x      rts

sr_away lda ady
        cmp adx
        bcc @h
        lda sr_dy+1
        bmi @u
        lda #0
        rts
@u      lda #1
        rts
@h      lda sr_dx+1
        bmi @l
        lda #3
        rts
@l      lda #2
        rts

; ---------------------------------------------------------------------------
;  his bolts
; A = the 8-way direction from him to her
sr_aim  lda adx
        lsr @
        cmp ady
        bcc @n1
        lda sr_dx+1
        bmi @l
        lda #3
        rts
@l      lda #2
        rts
@n1     lda ady
        lsr @
        cmp adx
        bcc @dg
        lda sr_dy+1
        bmi @u
        lda #0
        rts
@u      lda #1
        rts
@dg     lda sr_dy+1
        bmi @up
        lda sr_dx+1
        bmi @sw
        lda #5
        rts
@sw     lda #4
        rts
@up     lda sr_dx+1
        bmi @nw
        lda #7
        rts
@nw     lda #6
        rts

; a fan at her: three (the second form: five)
sr_fan  lda #SFX_ZAP
        ldx #1
        jsr sfx_play
        jsr sr_aim
        sta sr_d
        jsr sr_bolt
        lda #1
        jsr sr_side
        lda #7
        jsr sr_side
        jsr sr_p2
        bcc @x
        lda #2
        jsr sr_side
        lda #6
        jmp sr_side
@x      rts

; a bolt A steps round the circle from sr_d
sr_side sta sr_k
        ldx sr_d
        lda sr_ring,x
        clc
        adc sr_k
        and #7
        tax
        lda sr_ringr,x
        jmp sr_bolt

; all round him
sr_nova lda #SFX_FIRE
        ldx #1
        jsr sfx_play
        lda #7
        sta sr_k
@l      lda sr_k
        jsr sr_bolt
        dec sr_k
        bpl @l
        rts

; the eight directions round the circle, and where each sits in it
sr_ringr dta 0, 5, 3, 7, 1, 6, 2, 4
sr_ring  dta 0, 4, 6, 2, 7, 1, 5, 3

; a bolt in direction A from his hands
sr_bolt tay
        ldx #0
@f      lda p_t,x
        beq @s
        inx
        cpx #MAXP
        bne @f
        rts
@s      lda #PT_EBOLT
        sta p_t,x
        tya
        sta p_dir,x
        lda #100
        sta p_life,x
        lda sr_x
        clc
        adc #14
        sta p_xl,x
        lda sr_x+1
        adc #0
        sta p_xh,x
        lda sr_y
        clc
        adc #18
        sta p_yl,x
        lda sr_y+1
        adc #0
        sta p_yh,x
        rts

; two of his guard step out beside him (no more than two at a time)
sr_summon
        lda #0
        sta sr_k
        ldx #MAXE-1
@c      lda e_sum,x
        beq @cn
        lda e_st,x
        cmp #ES_NONE
        beq @cn
        cmp #ES_DEAD
        beq @cn
        inc sr_k
@cn     dex
        bpl @c
        lda #0
        sta sr_i
@l      lda sr_k
        cmp #2
        bcs @x
        ldx #0
@f      stx ei
        lda e_st,x
        cmp #ES_NONE
        beq @use
        cmp #ES_DEAD
        beq @use
        inx
        cpx #MAXE
        bne @f
@x      rts
@use    lda sr_i                        ; archers; every third call, the
        bne @arch                       ;  first to rise is a knight
        inc sr_nc
        lda sr_nc
        cmp #3
        bcc @arch
        lda #0
        sta sr_nc
        lda lv_boss_minion
        clc
        adc #1
        bne @kind
@arch   lda lv_boss_minion
@kind   sta e_type,x
        lda #1
        sta e_sum,x
        ldy sr_i                        ; left of him, then right
        lda sr_x
        clc
        adc sr_sox,y
        sta e_sxl,x
        lda sr_x+1
        adc sr_soxh,y
        sta e_sxh,x
        lda sr_y
        clc
        adc #18
        sta e_syl,x
        lda sr_y+1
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
        jsr sfx_play
        inc sr_k
        inc sr_i
        lda sr_i
        cmp #2
        bcs @done
        jmp @l
@done   rts

sr_sox  dta 236, 34                     ; (-20, +34)
sr_soxh dta $FF, 0

; ---------------------------------------------------------------------------
;  struck: A damage of kind X (0 blade or arrow, 1 fire, 2 frost, 3 lightning),
;  at px,py.  The ward turns everything but its own breaker.
sr_damage
        sta sr_dm
        stx sr_kd
        lda bs_st
        cmp #SRS_VAN
        bcs @x                          ; fading, rising, dying: nothing there
        cmp #SRS_SLEEP
        bne @aw
        jsr sr_wake
@aw     lda sr_ward
        cmp #NOWARD
        bne @wd
        jmp sr_hurt
@wd     clc
        adc #1
        cmp sr_kd
        beq sr_break
        jsr spawn_spark                 ; turned
        lda #SFX_CLICK
        ldx sr_kd
        beq @s
        lda #SFX_FIZZLE
@s      ldx #1
        jsr sfx_play
        inc sr_gl                       ; a reminder now and then
        lda sr_gl
        and #3
        bne @x
        lda sr_ward
        clc
        adc #MSG_WRED
        jmp msg_show
@x      rts

sr_break
        lda #NOWARD
        sta sr_ward
        lda #150
        jsr sr_p2
        bcc @o
        lda #110
@o      sta sr_open
        ldx #0
        stx sr_ox
@sp     lda sr_x                        ; sparks all round him
        clc
        adc sr_brx,x
        sta px
        lda sr_x+1
        adc #0
        sta px+1
        lda sr_y
        clc
        adc sr_bry,x
        sta py
        lda sr_y+1
        adc #0
        sta py+1
        jsr spawn_spark
        inc sr_ox
        ldx sr_ox
        cpx #4
        bne @sp
        lda #MSG_WBREAK
        jsr msg_show
        lda #SFX_REVEAL
        ldx #0
        jmp sfx_play

sr_brx  dta 2, 28, 2, 28
sr_bry  dta 4, 4, 34, 34

sr_hurt ldx bs_iv
        beq @dmg
        rts
@dmg    lda #SR_IVT
        sta bs_iv
        lda bs_hp
        sec
        sbc sr_dm
        bcs @ok
        lda #0
@ok     sta bs_hp
        lda #6
        sta bs_fl
        jsr spawn_spark
        lda bs_hp
        bne @snd
        lda #SRS_DIE
        sta bs_st
        lda #SR_DIET
        sta bs_tm
        lda #NOWARD
        sta sr_ward
        ldx #MAXE-1                     ; his summoned guard fall with him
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
        lda #SFX_DIE
        ldx #0
        jmp sfx_play
@snd    lda #SFX_HIT
        ldx #1
        jmp sfx_play

; Lightning: breaks a gold ward; hurts him when open
sr_zap  lda bs_st
        beq @x
        lda sr_x
        clc
        adc #8
        sta px
        lda sr_x+1
        adc #0
        sta px+1
        lda sr_y
        sta py
        lda sr_y+1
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
        ldx #3
        jmp sr_damage
@x      rts

sr_dying
        dec bs_tm
        beq @gone
        lda bs_tm
        and #7
        bne @x
        lda $D20A                       ; (POKEY's random number)
        and #$1F
        clc
        adc sr_x
        sta px
        lda sr_x+1
        adc #0
        sta px+1
        lda $D20A                       ; (POKEY's random number)
        and #$1F
        clc
        adc sr_y
        adc #4
        sta py
        lda sr_y+1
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
        lda #MSG_SRDEAD
        jsr msg_show
        lda #SFX_SHRINE
        ldx #0
        jmp sfx_play
@x      rts

; his body box in rb (for blades and bolts)
sr_box  lda sr_x
        clc
        adc #4
        sta rb_x0
        lda sr_x+1
        adc #0
        sta rb_x0+1
        lda sr_x
        clc
        adc #27
        sta rb_x1
        lda sr_x+1
        adc #0
        sta rb_x1+1
        lda sr_y
        clc
        adc #4
        sta rb_y0
        lda sr_y+1
        adc #0
        sta rb_y0+1
        lda sr_y
        clc
        adc #38
        sta rb_y1
        lda sr_y+1
        adc #0
        sta rb_y1+1
        rts

sr_sword
        lda bs_st
        beq @no
        cmp #SRS_DIE
        beq @no
        lda bs_hit
        beq @go
@no     rts
@go     jsr sr_box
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
        ldx #0
        jmp sr_damage

; projectile pi at cx,cy: C=1 if it struck (and is gone)
sr_proj lda bs_st
        beq @no
        cmp #SRS_VAN                    ; (fading, rising, dying: it passes)
        bcs @no
        lda cx
        sec
        sbc sr_x
        sta tmp
        lda cx+1
        sbc sr_x+1
        bne @no
        lda tmp
        cmp #4
        bcc @no
        cmp #28
        bcs @no
        lda cy
        sec
        sbc sr_y
        sta tmp
        lda cy+1
        sbc sr_y+1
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
        ldx #0                          ; fire 1, frost 2, the rest 0
        cpy #PT_FIRE
        bne @nf
        ldx #1
@nf     cpy #PT_FROST
        bne @nr
        ldx #2
@nr     lda pt_dmg,y
        jsr sr_damage
        ldx pi
        lda #0
        sta p_t,x
        sec
        rts
@no     clc
        rts

; ---------------------------------------------------------------------------
sr_sprites
        lda bs_st
        bne @on
@x      rts
@on     cmp #SRS_VAN                    ; fading in or out: a flicker
        beq @fl
        cmp #SRS_APP
        bne @nf
@fl     lda frame
        and #2
        beq @x
@nf     lda sr_x
        sta px
        lda sr_x+1
        sta px+1
        lda sr_y
        sta py
        clc
        adc #40
        sta fy
        lda sr_y+1
        sta py+1
        adc #0
        sta fy+1
        lda #0
        sta smode
        lda sr_ph                       ; his form: 0 robed, 4 the shadow
        asl @
        asl @
        sta sr_k
        lda bs_st
        cmp #SRS_TRANS                  ; rising: flickers between the two
        bne @nt
        lda frame
        and #4
        sta sr_k
        lda #3
        bne @put
@nt     cmp #SRS_DIE
        bne @nd
        lda bs_tm
        and #4
        beq @wh
        lda #0
        beq @put
@wh     lda #2
        bne @put
@nd     lda bs_fl
        beq @nw
        lda #2                          ; just hit: white
        bne @put
@nw     lda bs_st
        cmp #SRS_CAST
        bne @bob
        lda #3                          ; casting: arms up, ablaze
        bne @put
@bob    lda frame
        lsr @
        lsr @
        lsr @
        lsr @
        and #1
@put    clc
        adc sr_k
        adc lv_boss_spr
        sta sid
        jsr add_sprite
        lda frame                       ; his ward, round him: a shimmer
        and #1                          ;  (every other frame)
        bne @x2
        lda sr_ward
        cmp #NOWARD
        beq @x2
        lda bs_st
        cmp #SRS_VAN
        bcs @x2
        lda sr_x
        sec
        sbc #2
        sta px
        lda sr_x+1
        sbc #0
        sta px+1
        lda sr_y
        sec
        sbc #2
        sta py
        lda sr_y+1
        sbc #0
        sta py+1
        lda sr_y
        clc
        adc #42
        sta fy
        lda sr_y+1
        adc #0
        sta fy+1
        lda sr_ward
        clc
        adc #8
        adc lv_boss_spr
        sta sid
        jmp add_sprite
@x2     rts

; ---------------------------------------------------------------------------
sr_x    dta a(0)
sr_y    dta a(0)
sr_dx   dta a(0)
sr_dy   dta a(0)
sr_ph   dta 0                           ; 0 robed, 1 the shadow
sr_act  dta 0                           ; where he is in his round of spells
sr_sp   dta 0                           ; the spell being cast
sr_spot dta 0                           ; which of his places
sr_ward dta 0                           ; 0 red, 1 blue, 2 gold, $FF none (open)
sr_last dta 0
sr_open dta 0                           ; frames left open
sr_gl   dta 0                           ; blows turned since the last reminder
sr_mt   dta 0
sr_d    dta 0
sr_k    dta 0
sr_i    dta 0
sr_dm   dta 0
sr_kd   dta 0
sr_ox   dta 0
sr_nc   dta 0                           ; calls since his last knight

        .if * > BOSS_OVL_END
        .error "throne overlay too big"
        .endif
