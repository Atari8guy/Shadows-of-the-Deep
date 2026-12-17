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
        bne sr_enter_x
        lda boss_dead
        bne sr_enter_x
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
sr_enter_x      rts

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
        bne sr_update_on
        rts
sr_update_on     lda bs_fl
        beq sr_update_nf
        dec bs_fl
sr_update_nf     lda bs_iv
        beq sr_update_ni
        dec bs_iv
sr_update_ni     lda bs_st
        cmp #SRS_DIE
        bne sr_update_nd
        jmp sr_dying
sr_update_nd     lda hst
        cmp #HS_DEAD
        bne sr_update_alive
sr_update_x      rts
sr_update_alive  jsr sr_delta
        lda bs_st
        cmp #SRS_SLEEP
        bne sr_update_aw
        lda adx                         ; he waits until she comes near
        cmp #110
        bcs sr_update_x
        lda ady
        cmp #90
        bcs sr_update_x
        jmp sr_wake
sr_update_aw     jsr sr_mana
        jsr sr_touch
        lda bs_st
        cmp #SRS_TRANS
        beq sr_update_trans
        lda sr_ward                     ; open: for a while, then a new ward
        cmp #NOWARD
        bne sr_update_w
        dec sr_open
        bne sr_update_w
        jsr sr_raise
sr_update_w      lda sr_ph                       ; half health: the second form
        bne sr_update_st
        lda lv_boss_hp
        lsr @
        cmp bs_hp
        bcc sr_update_st
        jmp sr_rise
sr_update_st     dec bs_tm
        bne sr_update_x2
        lda bs_st
        cmp #SRS_IDLE
        beq sr_next
        cmp #SRS_CAST
        bne sr_update_nc
        jmp sr_spell
sr_update_nc     cmp #SRS_VAN
        bne sr_update_na
        jmp sr_blink
sr_update_na     lda #SRS_IDLE                   ; appeared: a breath, then on
        sta bs_st
        lda #30
        sta bs_tm
sr_update_x2     rts
sr_update_trans  dec bs_tm
        bne sr_update_x2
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
        bcs sr_next_p2
        lda sr_list1,x
        inx
        cpx #6
        bcc sr_next_s
        ldx #0
        beq sr_next_s
sr_next_p2     lda sr_list2,x
        inx
        cpx #7
        bcc sr_next_s
        ldx #0
sr_next_s      stx sr_act
        sta sr_sp
        cmp #SRA_TELE                   ; a blink: not while he is open
        bne sr_next_cast
        lda sr_ward
        cmp #NOWARD
        bne sr_next_tele
        lda #SRA_BOLT
        sta sr_sp
sr_next_cast   lda #SRS_CAST
        sta bs_st
        lda #34
        jsr sr_p2
        bcc sr_next_c1
        lda #24
sr_next_c1     sta bs_tm
        lda #SFX_WARN
        ldx #1
        jmp sfx_play
sr_next_tele   lda #SRS_VAN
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
        beq sr_spell_nova
        cmp #SRA_SUMM
        beq sr_spell_summ
        jsr sr_fan
        jmp sr_spell_gap
sr_spell_nova   jsr sr_nova
        jmp sr_spell_gap
sr_spell_summ   jsr sr_summon
sr_spell_gap    lda #SRS_IDLE
        sta bs_st
        lda #66
        jsr sr_p2
        bcc sr_spell_g
        lda #44
sr_spell_g      sta bs_tm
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
        bcs sr_blink_ok
        lda ady
        cmp #48
        bcs sr_blink_ok
        lda sr_spot
        clc
        adc #1
        and #3
        sta sr_spot
        jsr sr_place
sr_blink_ok     lda #SRS_APP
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
        bcc sr_raise_c
        sbc #3
sr_raise_c      sta sr_ward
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
        bcc sr_mana_x
        lda #0
        sta sr_mt
        lda mana
        cmp #12
        bcs sr_mana_x
        inc mana
        lda #2                          ; (the panel shows it)
        jsr set_dirty
sr_mana_x      rts

; touching him hurts
sr_touch
        lda bs_st
        cmp #SRS_VAN
        bcs sr_touch_x
        lda hinv
        bne sr_touch_x
        lda adx
        cmp #16
        bcs sr_touch_x
        lda ady
        cmp #20
        bcs sr_touch_x
        lda #SR_TDMG
        sta edmg
        jsr sr_away
        jmp hurt_hero
sr_touch_x      rts

sr_away lda ady
        cmp adx
        bcc sr_away_h
        lda sr_dy+1
        bmi sr_away_u
        lda #0
        rts
sr_away_u      lda #1
        rts
sr_away_h      lda sr_dx+1
        bmi sr_away_l
        lda #3
        rts
sr_away_l      lda #2
        rts

; ---------------------------------------------------------------------------
;  his bolts
; A = the 8-way direction from him to her
sr_aim  lda adx
        lsr @
        cmp ady
        bcc sr_aim_n1
        lda sr_dx+1
        bmi sr_aim_l
        lda #3
        rts
sr_aim_l      lda #2
        rts
sr_aim_n1     lda ady
        lsr @
        cmp adx
        bcc sr_aim_dg
        lda sr_dy+1
        bmi sr_aim_u
        lda #0
        rts
sr_aim_u      lda #1
        rts
sr_aim_dg     lda sr_dy+1
        bmi sr_aim_up
        lda sr_dx+1
        bmi sr_aim_sw
        lda #5
        rts
sr_aim_sw     lda #4
        rts
sr_aim_up     lda sr_dx+1
        bmi sr_aim_nw
        lda #7
        rts
sr_aim_nw     lda #6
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
        bcc sr_fan_x
        lda #2
        jsr sr_side
        lda #6
        jmp sr_side
sr_fan_x      rts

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
sr_nova_l      lda sr_k
        jsr sr_bolt
        dec sr_k
        bpl sr_nova_l
        rts

; the eight directions round the circle, and where each sits in it
sr_ringr dta 0, 5, 3, 7, 1, 6, 2, 4
sr_ring  dta 0, 4, 6, 2, 7, 1, 5, 3

; a bolt in direction A from his hands
sr_bolt tay
        ldx #0
sr_bolt_f      lda p_t,x
        beq sr_bolt_s
        inx
        cpx #MAXP
        bne sr_bolt_f
        rts
sr_bolt_s      lda #PT_EBOLT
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
sr_summon_c      lda e_sum,x
        beq sr_summon_cn
        lda e_st,x
        cmp #ES_NONE
        beq sr_summon_cn
        cmp #ES_DEAD
        beq sr_summon_cn
        inc sr_k
sr_summon_cn     dex
        bpl sr_summon_c
        lda #0
        sta sr_i
sr_summon_l      lda sr_k
        cmp #2
        bcs sr_summon_x
        ldx #0
sr_summon_f      stx ei
        lda e_st,x
        cmp #ES_NONE
        beq sr_summon_use
        cmp #ES_DEAD
        beq sr_summon_use
        inx
        cpx #MAXE
        bne sr_summon_f
sr_summon_x      rts
sr_summon_use    lda sr_i                        ; archers; every third call, the
        bne sr_summon_arch                       ;  first to rise is a knight
        inc sr_nc
        lda sr_nc
        cmp #3
        bcc sr_summon_arch
        lda #0
        sta sr_nc
        lda lv_boss_minion
        clc
        adc #1
        bne sr_summon_kind
sr_summon_arch   lda lv_boss_minion
sr_summon_kind   sta e_type,x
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
        bcs sr_summon_done
        jmp sr_summon_l
sr_summon_done   rts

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
        bcs sr_damage_x                          ; fading, rising, dying: nothing there
        cmp #SRS_SLEEP
        bne sr_damage_aw
        jsr sr_wake
sr_damage_aw     lda sr_ward
        cmp #NOWARD
        bne sr_damage_wd
        jmp sr_hurt
sr_damage_wd     clc
        adc #1
        cmp sr_kd
        beq sr_break
        jsr spawn_spark                 ; turned
        lda #SFX_CLICK
        ldx sr_kd
        beq sr_damage_s
        lda #SFX_FIZZLE
sr_damage_s      ldx #1
        jsr sfx_play
        inc sr_gl                       ; a reminder now and then
        lda sr_gl
        and #3
        bne sr_damage_x
        lda sr_ward
        clc
        adc #MSG_WRED
        jmp msg_show
sr_damage_x      rts

sr_break
        lda #NOWARD
        sta sr_ward
        lda #150
        jsr sr_p2
        bcc sr_break_o
        lda #110
sr_break_o      sta sr_open
        ldx #0
        stx sr_ox
sr_break_sp     lda sr_x                        ; sparks all round him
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
        bne sr_break_sp
        lda #MSG_WBREAK
        jsr msg_show
        lda #SFX_REVEAL
        ldx #0
        jmp sfx_play

sr_brx  dta 2, 28, 2, 28
sr_bry  dta 4, 4, 34, 34

sr_hurt ldx bs_iv
        beq sr_hurt_dmg
        rts
sr_hurt_dmg    lda #SR_IVT
        sta bs_iv
        lda bs_hp
        sec
        sbc sr_dm
        bcs sr_hurt_ok
        lda #0
sr_hurt_ok     sta bs_hp
        lda #6
        sta bs_fl
        jsr spawn_spark
        lda bs_hp
        bne sr_hurt_snd
        lda #SRS_DIE
        sta bs_st
        lda #SR_DIET
        sta bs_tm
        lda #NOWARD
        sta sr_ward
        ldx #MAXE-1                     ; his summoned guard fall with him
sr_hurt_k      lda e_sum,x
        beq sr_hurt_kn
        lda e_st,x
        jsr e_hittable
        bcc sr_hurt_kn
        lda #ES_DYING
        sta e_st,x
        lda #T_DYING
        sta e_tm,x
sr_hurt_kn     dex
        bpl sr_hurt_k
        lda #SFX_DIE
        ldx #0
        jmp sfx_play
sr_hurt_snd    lda #SFX_HIT
        ldx #1
        jmp sfx_play

; Lightning: breaks a gold ward; hurts him when open
sr_zap  lda bs_st
        beq sr_zap_x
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
sr_zap_x      rts

sr_dying
        dec bs_tm
        beq sr_dying_gone
        lda bs_tm
        and #7
        bne sr_dying_x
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
sr_dying_gone   lda #0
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
sr_dying_x      rts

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
        beq sr_sword_no
        cmp #SRS_DIE
        beq sr_sword_no
        lda bs_hit
        beq sr_sword_go
sr_sword_no     rts
sr_sword_go     jsr sr_box
        jsr rect_overlap
        bcc sr_sword_no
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
        beq sr_proj_no
        cmp #SRS_VAN                    ; (fading, rising, dying: it passes)
        bcs sr_proj_no
        lda cx
        sec
        sbc sr_x
        sta tmp
        lda cx+1
        sbc sr_x+1
        bne sr_proj_no
        lda tmp
        cmp #4
        bcc sr_proj_no
        cmp #28
        bcs sr_proj_no
        lda cy
        sec
        sbc sr_y
        sta tmp
        lda cy+1
        sbc sr_y+1
        bne sr_proj_no
        lda tmp
        cmp #4
        bcc sr_proj_no
        cmp #38
        bcs sr_proj_no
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
        bne sr_proj_nf
        ldx #1
sr_proj_nf     cpy #PT_FROST
        bne sr_proj_nr
        ldx #2
sr_proj_nr     lda pt_dmg,y
        jsr sr_damage
        ldx pi
        lda #0
        sta p_t,x
        sec
        rts
sr_proj_no     clc
        rts

; ---------------------------------------------------------------------------
sr_sprites
        lda bs_st
        bne sr_sprites_on
sr_sprites_x      rts
sr_sprites_on     cmp #SRS_VAN                    ; fading in or out: a flicker
        beq sr_sprites_fl
        cmp #SRS_APP
        bne sr_sprites_nf
sr_sprites_fl     lda frame
        and #2
        beq sr_sprites_x
sr_sprites_nf     lda sr_x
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
        bne sr_sprites_nt
        lda frame
        and #4
        sta sr_k
        lda #3
        bne sr_sprites_put
sr_sprites_nt     cmp #SRS_DIE
        bne sr_sprites_nd
        lda bs_tm
        and #4
        beq sr_sprites_wh
        lda #0
        beq sr_sprites_put
sr_sprites_wh     lda #2
        bne sr_sprites_put
sr_sprites_nd     lda bs_fl
        beq sr_sprites_nw
        lda #2                          ; just hit: white
        bne sr_sprites_put
sr_sprites_nw     lda bs_st
        cmp #SRS_CAST
        bne sr_sprites_bob
        lda #3                          ; casting: arms up, ablaze
        bne sr_sprites_put
sr_sprites_bob    lda frame
        lsr @
        lsr @
        lsr @
        lsr @
        and #1
sr_sprites_put    clc
        adc sr_k
        adc lv_boss_spr
        sta sid
        jsr add_sprite
        lda frame                       ; his ward, round him: a shimmer
        and #1                          ;  (every other frame)
        bne sr_sprites_x2
        lda sr_ward
        cmp #NOWARD
        beq sr_sprites_x2
        lda bs_st
        cmp #SRS_VAN
        bcs sr_sprites_x2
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
sr_sprites_x2     rts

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
