; ===========================================================================
;  SHADOWS OF THE DEEP - boss overlay: the Spore Queen (Fungal Caverns)
;  Assembled on its own after the main program (build.sh): it sees every main
;  label through ../build/main_syms.inc and is loaded with its level from the
;  cartridge to BOSS_OVL, under the OS ROM.  The main program calls it only
;  through the jump table below, and only while bs_st says a boss is about.
; ===========================================================================
        opt h-
        icl '../build/main_syms.inc'
        org BOSS_OVL
        jmp boss_enter                  ; +0  the heroine walks into a room
        jmp boss_update                 ; +3  once per frame
        jmp boss_sword                  ; +6  the blade box is in ra
        jmp boss_proj                   ; +9  projectile pi at cx,cy: C=1 hit
        jmp boss_sprites                ; +12

; ===========================================================================
;  THE BOSS (Spore Queen): rooted in the middle of her lair, 40x36 sprite.
;  Wakes when the heroine comes near, then winds up (glows red) and attacks
;  in turn: spore rain where she stood, a burst around herself, rain again,
;  then summons crawlers. Below half health she is quicker and does more.
;  Her death opens the sealed way on.
; ===========================================================================
BS_OFF   = 0
BS_SLEEP = 1
BS_REST  = 2
BS_WIND  = 3
BS_DIE   = 4
BS_SDMG  = 8                            ; the burst's blast
BS_TDMG  = 6                            ; damage for touching her
BS_IVT   = 22                           ; frames she shrugs off blows after a wound
BS_DIET  = 96
BS_CLT   = 130                          ; her spore clouds hang this long                           ; frames of dying

; on entering a room: is the boss here (and still alive)?
boss_enter
        lda #BS_OFF
        sta bs_st
        lda room
        cmp lv_boss_room
        bne @x
        lda boss_dead
        bne @x
        lda #BS_SLEEP
        sta bs_st
        lda lv_boss_hp
        sta bs_hp
        lda #0
        sta bs_fl
        sta bs_seq
        sta bs_hit
        sta bs_iv
        lda lv_boss_x                   ; pseudo enemy MAXE: what sight tests use
        clc
        adc #12
        sta e_xl+MAXE
        lda lv_boss_x+1
        adc #0
        sta e_xh+MAXE
        lda lv_boss_y
        clc
        adc #14
        sta e_yl+MAXE
        lda lv_boss_y+1
        adc #0
        sta e_yh+MAXE
@x      rts

; C=1 in her second phase (below half health)
boss_p2 lda lv_boss_hp
        lsr @
        cmp bs_hp
        rts

boss_update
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
        cmp #BS_DIE
        bne @nd
        jmp bs_dying
@nd     lda hst
        cmp #HS_DEAD
        bne @alive
        rts
@alive  lda bs_st
        cmp #BS_SLEEP
        bne @aw
        ; asleep until she comes near
        lda hx
        sec
        sbc e_xl+MAXE
        sta tmp
        lda hx+1
        sbc e_xh+MAXE
        jsr abs_small
        cmp #120
        bcs @x
        lda hy
        sec
        sbc e_yl+MAXE
        sta tmp
        lda hy+1
        sbc e_yh+MAXE
        jsr abs_small
        cmp #88
        bcs @x
        jmp bs_wake
@x      rts
@aw     jsr bs_touch
        dec bs_tm
        bne @x
        lda bs_st
        cmp #BS_WIND
        beq @atk
        ; rest over: wind up, marking where she stands now
        lda #BS_WIND
        sta bs_st
        lda #40
        jsr boss_p2
        bcc @w1
        lda #26
@w1     sta bs_tm
        lda hx
        clc
        adc #8
        sta bs_txl
        lda hx+1
        adc #0
        sta bs_txh
        lda hy
        clc
        adc #18
        sta bs_tyl
        lda hy+1
        adc #0
        sta bs_tyh
        lda #SFX_WARN
        ldx #1
        jmp sfx_play
@atk    lda #BS_REST
        sta bs_st
        lda #80
        jsr boss_p2
        bcc @r1
        lda #48
@r1     sta bs_tm
        lda bs_seq
        inc bs_seq
        and #3
        beq bs_rain
        cmp #2
        beq bs_rain
        cmp #1
        beq bs_burst
        jmp bs_summon

bs_wake lda #BS_REST
        sta bs_st
        lda #50
        sta bs_tm
        lda #MSG_QUEEN
        jsr msg_show
        lda #SFX_WARN
        ldx #0
        jmp sfx_play

; spore rain on the marked spot (and either side of it when enraged)
bs_rain lda bs_txl
        sta px
        lda bs_txh
        sta px+1
        lda bs_tyl
        sta py
        lda bs_tyh
        sta py+1
        jsr cl_add
        jsr boss_p2
        bcc bs_rx
        lda bs_seq                      ; enraged: a second cloud beside it,
        and #4                          ; left and right in turn
        beq @r
        lda #256-30
        bne @o
@r      lda #30
@o      jsr cl_addo
bs_rx   lda #SFX_FIZZLE
        ldx #1
        jmp sfx_play

; a burst of spores either side of her;
; the blast also throws back anyone standing close
bs_burst
        jsr bs_shock
        lda lv_boss_x
        clc
        adc #20
        sta px
        lda lv_boss_x+1
        adc #0
        sta px+1
        lda lv_boss_y
        clc
        adc #30
        sta py
        lda lv_boss_y+1
        adc #0
        sta py+1
        lda #256-28
        jsr cl_addo
        lda #28
        jsr cl_addo
        jmp bs_rx

; cloud at px+signed A, py
cl_addo ldx px
        stx bs_ox
        ldx px+1
        stx bs_ox+1
        ldx #0
        cmp #$80
        bcc @p
        dex
@p      clc
        adc px
        sta px
        txa
        adc px+1
        sta px+1
        jsr cl_add
        lda bs_ox
        sta px
        lda bs_ox+1
        sta px+1
        rts

; new spore cloud centred on px,py (if one is free)
cl_add  ldx #0
@f      lda cl_t,x
        beq @s
        inx
        cpx #MAXCL
        bne @f
        rts
@s      lda #BS_CLT
        sta cl_t,x
        lda px
        sta cl_xl,x
        lda px+1
        sta cl_xh,x
        lda py
        sta cl_yl,x
        lda py+1
        sta cl_yh,x
        rts

; crawlers burst from the ground at her feet (two when enraged)
bs_summon
        lda #0
        sta bs_n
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
        ldy bs_n
        lda lv_boss_x
        clc
        adc bs_sumx,y
        sta e_sxl,x
        lda lv_boss_x+1
        adc bs_sumxh,y
        sta e_sxh,x
        lda lv_boss_y
        clc
        adc #24
        sta e_syl,x
        lda lv_boss_y+1
        adc #0
        sta e_syh,x
        jsr enemy_spawn
        ldx ei
        lda #ES_CHASE
        sta e_st,x
        lda #0
        sta e_hit,x
        lda e_xl,x                      ; puff of earth where it comes up
        clc
        adc #4
        sta px
        lda e_xh,x
        adc #0
        sta px+1
        lda e_yl,x
        clc
        adc #14
        sta py
        lda e_yh,x
        adc #0
        sta py+1
        jsr spawn_spark
        inc bs_n
        lda bs_n
        cmp #2
        beq @snd
        jsr boss_p2
        bcc @snd
@n      ldx ei
        inx
        cpx #MAXE
        beq @snd
        jmp @l
@snd    lda #SFX_REVEAL
        ldx #1
        jmp sfx_play
bs_sumx  dta 12, 256-10, 34
bs_sumxh dta 0, $FF, 0

; the burst's blast: hurts and throws the heroine back if she is close
bs_shock
        lda hst
        cmp #HS_DEAD
        beq @x
        lda hx                          ; her middle - (boss x - 24)
        clc
        adc #8+24
        sta tmp
        lda hx+1
        adc #0
        sta tmp2
        lda tmp
        sec
        sbc lv_boss_x
        sta bs_ox
        lda tmp2
        sbc lv_boss_x+1
        bne @x
        lda bs_ox
        cmp #88
        bcs @x
        lda hy
        clc
        adc #18
        sta tmp
        lda hy+1
        adc #0
        sta tmp2
        lda tmp
        sec
        sbc lv_boss_y
        sta bs_ox+1
        lda tmp2
        sbc lv_boss_y+1
        bne @x
        lda bs_ox+1
        cmp #64
        bcs @x
        lda #BS_SDMG
        sta edmg
        lda #0                          ; thrown away from her
        sta hinv                        ; (lands even right after a touch)
        lda bs_ox+1
        cmp #44
        lda #0
        bcs @hit
        lda bs_ox
        cmp #44
        lda #2
        bcc @hit
        lda #3
@hit    jmp hurt_hero
@x      rts

; touching her hurts (and pushes the heroine away)
bs_touch
        lda hinv
        bne @x
        lda hx                          ; her middle, relative to the boss box
        clc
        adc #8
        sta tmp
        lda hx+1
        adc #0
        sta tmp2
        lda tmp
        sec
        sbc lv_boss_x
        sta bs_ox
        lda tmp2
        sbc lv_boss_x+1
        bne @x
        lda bs_ox
        cmp #6
        bcc @x
        cmp #35
        bcs @x
        lda hy
        clc
        adc #18
        sta tmp
        lda hy+1
        adc #0
        sta tmp2
        lda tmp
        sec
        sbc lv_boss_y
        sta bs_ox+1
        lda tmp2
        sbc lv_boss_y+1
        bne @x
        lda bs_ox+1
        cmp #12
        bcc @x
        cmp #42
        bcs @x
        lda #BS_TDMG
        sta edmg
        lda bs_ox+1                     ; push away: down if below her middle,
        cmp #32                         ; otherwise left or right
        lda #0
        bcs @hit
        lda bs_ox
        cmp #20
        lda #2
        bcc @hit
        lda #3
@hit    jmp hurt_hero
@x      rts

; she takes A damage (px,py = where: a spark goes there); briefly
; untouchable after each wound, so hacking at her point-blank does not pay
boss_damage
        ldx bs_iv
        beq @dmg
        jsr spawn_spark                 ; glances off
        lda #SFX_CLICK
        ldx #1
        jmp sfx_play
@dmg    sta tmp
        lda #BS_IVT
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
        bne @hurt
        lda #BS_DIE
        sta bs_st
        lda #BS_DIET
        sta bs_tm
        ldx #MAXE-1                     ; her brood dies with her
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
        lda #0                          ; and her spores fade
        ldx #MAXCL-1
@c      sta cl_t,x
        dex
        bpl @c
        lda #SFX_SKDIE
        ldx #1
        jmp sfx_play
@hurt   lda bs_st
        cmp #BS_SLEEP
        bne @snd
        jsr bs_wake
@snd    lda #SFX_HIT
        ldx #1
        jmp sfx_play

bs_dying
        dec bs_tm
        beq @gone
        lda bs_tm
        and #7
        bne @x
        lda bs_tm                       ; sparks bursting all over her
        and #$18
        clc
        adc lv_boss_x
        adc #6
        sta px
        lda lv_boss_x+1
        adc #0
        sta px+1
        lda bs_tm
        asl @
        and #$1C
        clc
        adc lv_boss_y
        adc #6
        sta py
        lda lv_boss_y+1
        adc #0
        sta py+1
        jsr spawn_spark
        lda #SFX_HIT
        ldx #1
        jmp sfx_play
@gone   lda #BS_OFF
        sta bs_st
        lda #1
        sta boss_dead
        ldx lv_boss_door
        jsr open_door
        lda #MSG_QDEAD
        jsr msg_show
        lda #SFX_SHRINE
        ldx #0
        jmp sfx_play
@x      rts

; sword: the blade box (ra) against her body, once per thrust
boss_sword
        lda bs_st
        beq @no
        cmp #BS_DIE
        beq @no
        lda bs_hit
        beq @go
@no     rts
@go
        lda lv_boss_x
        clc
        adc #3
        sta rb_x0
        lda lv_boss_x+1
        adc #0
        sta rb_x0+1
        lda lv_boss_x
        clc
        adc #36
        sta rb_x1
        lda lv_boss_x+1
        adc #0
        sta rb_x1+1
        lda lv_boss_y
        clc
        adc #4
        sta rb_y0
        lda lv_boss_y+1
        adc #0
        sta rb_y0+1
        lda lv_boss_y
        clc
        adc #34
        sta rb_y1
        lda lv_boss_y+1
        adc #0
        sta rb_y1+1
        jsr rect_overlap
        bcc @x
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
        jmp boss_damage
@x      rts

; projectile pi at cx,cy: C=1 if it struck her (and is gone)
boss_proj
        lda bs_st
        beq @no
        cmp #BS_DIE
        beq @no
        lda cx
        sec
        sbc lv_boss_x
        sta tmp
        lda cx+1
        sbc lv_boss_x+1
        bne @no
        lda tmp
        cmp #3
        bcc @no
        cmp #37
        bcs @no
        lda cy
        sec
        sbc lv_boss_y
        sta tmp
        lda cy+1
        sbc lv_boss_y+1
        bne @no
        lda tmp
        cmp #4
        bcc @no
        cmp #35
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
        jsr boss_damage
        ldx pi
        lda #0
        sta p_t,x
        sec
        rts
@no     clc
        rts

boss_sprites
        lda bs_st
        beq @x
        ldx #MAXE
        jsr e_visible
        bcc @x
        lda lv_boss_x
        sta px
        lda lv_boss_x+1
        sta px+1
        lda lv_boss_y
        sta py
        lda lv_boss_y+1
        sta py+1
        lda py
        clc
        adc #34
        sta fy
        lda py+1
        adc #0
        sta fy+1
        lda #0
        sta smode
        lda bs_st
        cmp #BS_DIE
        bne @alive
        lda bs_tm                       ; dying: flickers white and red
        and #4
        lsr @
        lsr @
        clc
        adc #2
        bne @put
@alive  lda bs_fl
        beq @nw
        lda #2                          ; just hit: white
        bne @put
@nw     lda bs_st
        cmp #BS_WIND
        bne @idle
        lda bs_tm
        and #4
        beq @idle
        lda #3                          ; winding up: glows red
        bne @put
@idle   lda frame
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


ovl_end
        .if ovl_end > BOSS_OVL_END
        .error "boss overlay too big"
        .endif
