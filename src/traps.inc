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
@ry     sty fr_y
        jsr fr_row
        ldy #0
@rx     lda (mp),y
        cmp lv_xt+XT_SPK0
        bne @ns
        inc fr_spk
        bne @nx
@ns     ldx #0
        cmp lv_xt+XT_SLD
        beq @sl
        ldx #2
        cmp lv_xt+XT_SLL
        beq @sl
        inx
        cmp lv_xt+XT_SLR
        bne @nx
@sl     txa
        ldx fr_sn
        cpx #SL_MAX
        bcs @nx
        sta fr_sd,x
        tya
        sta fr_sx,x
        lda fr_y
        sta fr_sy,x
        inc fr_sn
@nx     iny
        cpy rw
        bne @rx
        ldy fr_y
        iny
        cpy rh
        bne @ry
        rts

; ---------------------------------------------------------------------------
;  every frame: the slits, the spikes (and a swap in progress)
tr_frame
        lda hst
        cmp #HS_DEAD
        beq @x
        jsr fr_swrow
        jsr fr_feet
        jsr fr_slits
        jmp fr_spikes
@x      jmp fr_swrow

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
        beq @x
        lda fr_bt
        beq @go
        dec fr_bt
@x      rts
@go     inc fr_beat
        ldx #0
        lda #0
        sta fr_off
@l      lda fr_beat
        clc
        adc fr_off
        and #$7F
        bne @n
        stx fr_i
        jsr fr_shoot
        ldx fr_i
@n      lda fr_off
        clc
        adc #SL_STAG
        sta fr_off
        inx
        cpx fr_sn
        bne @l
        rts

; slit X looses an arrow
fr_shoot
        stx fr_i
        ldy #0
@f      lda p_t,y
        beq @s
        iny
        cpy #MAXP
        bne @f
        rts
@s      sty fr_p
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
        bne @snd
        inc fr_hint
        lda #MSG_SLITS
        jsr msg_show
@snd    lda #SFX_BOW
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
        beq @x
        lda fr_ss
        bne @s1
        lda fr_ht                       ; resting: she treads on one
        cmp lv_xt+XT_SPK0
        bne @x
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
@x      rts
@s1     cmp #2
        beq @up
        dec fr_tm
        bne @x
        lda fr_ss
        cmp #1
        bne @rest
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
@rest   lda #0                          ; rested: ready again
        sta fr_ss
        rts
@up     lda fr_ht                       ; standing on them hurts
        cmp lv_xt+XT_SPK2
        bne @nh
        lda hinv
        bne @nh
        lda #SPK_DMG
        sta edmg
        lda dir                         ; (thrown back the way she came)
        and #3
        eor #1
        jsr hurt_hero
@nh     dec fr_tm
        bne @x2
        lda #3                          ; they sink, and rest a while
        sta fr_ss
        lda #SPK_CD
        sta fr_tm
        ldx #XT_SPK2
        ldy #XT_SPK0
        jmp fr_swap
@x2     rts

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
        beq @x
        ldy fr_wy
        cpy rh
        bcc @go
        lda #0
        sta fr_won
@x      rts
@go     sty fr_y
        inc fr_wy
        jsr fr_row
        ldy #0
@rx     lda (mp),y
        cmp fr_from
        bne @nx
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
@nx     iny
        cpy rw
        bne @rx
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
