; ===========================================================================
;  SHADOWS OF THE DEEP  -  Milestone 8a: the Abandoned Mines
;  Atari 8-bit + VBXE (FX core), NTSC.  Assemble with MADS after tools/pp.py
;  ('@name' labels are local to the preceding global label).
; ===========================================================================

        opt h+ l+
        icl 'hw.inc'
        icl '../build/assets.inc'
        .ifndef XFULL
XFULL = 0                               ; 1: the whole-game XEX (levels in banked RAM)
        .endif

; ---------------------------------------------------------------------------
; memory layout
; ---------------------------------------------------------------------------
WIN            = $9000          ; MEMAC-A 4K window (VRAM bank 0 during play)
MEMAC_CTRL_VAL = $98            ; window at $9000, 4K, CPU access enabled
DIR_BANK       = 32             ; cartridge bank with the level directory
CARTFLAG       = $06FF          ; $C7 when the cartridge loader started us
LOADBUF        = $7800          ; XEX data chunks land here before VRAM copy
STAGE          = $9000          ; under-ROM tables wait here while the XEX loads
HI_A           = $C600          ; sight tables + messages (after map_tmp/exp_tmp)
HI_B           = $EF00          ; sprite tables (after the work RAM)
BOSS_OVL       = $F400          ; the level's boss code, loaded with the level
BOSS_OVL_END   = $FFF0
ovl_enter      = BOSS_OVL
ovl_update     = BOSS_OVL+3
ovl_sword      = BOSS_OVL+6
ovl_proj       = BOSS_OVL+9
ovl_sprites    = BOSS_OVL+12
ovl_room       = BOSS_OVL+15        ; level hooks (only when lv_hooks is set):
ovl_frame      = BOSS_OVL+18        ;   entering a room, every frame,
ovl_bump       = BOSS_OVL+21        ;   she walked into tile (tx_, ty_),
ovl_xspr       = BOSS_OVL+24        ;   the level's own sprites,
ovl_ai         = BOSS_OVL+27        ;   creatures with ai 4 and up (idle..cool)
ovl_zap        = BOSS_OVL+30        ;   Lightning was cast while a boss is about
ovl_reveal     = BOSS_OVL+33        ;   Reveal was cast
ovl_pwall      = BOSS_OVL+36        ;   a projectile struck a wall at (cx, cy)

VR_XDL   = $000000
VR_BCB   = $000100              ; scratch list (room render)
VR_HLIST = $000400              ; per-frame sprite list
VR_PLIST = $000C00              ; status panel update list
VR_PANEL = $001000              ; 320 x PANEL_H panel bitmap
VR_FONT  = $003000              ; 6x8 glyphs, 48 bytes each
VR_PANEL_CLEAN = $068000        ; untouched copy of the panel bitmap
VR_SPR   = $005000              ; sprite sheet (see sprites.inc)
VR_CLEAN = $010000              ; room bitmap without sprites (512 x 320)
VR_DISP  = $040000              ; displayed room bitmap (512 x 320)
VR_TILES = $070000              ; 16x16 tiles, 256 bytes each

STEP     = 512
VIEW_W   = 320
VIEW_H   = 168
SAFE_LINE = 112


BOX_X0 = 3
BOX_X1 = 12
BOX_Y0 = 16
BOX_Y1 = 23
HERO_W = 16
HERO_H = 24

HP_START = 50
HP_CAP   = 200
WALK_SPEED = $80                ; 1.5 px/frame

MAXSPR = 20
MAXP   = 4                      ; projectiles in flight
MAXFX  = 4                      ; sparks / lightning strikes
FOG_BUDGET = 14                 ; fog tiles + sprites per frame
VIS_PARTS = 4                   ; sight is worked out over this many frames
VIS_PSZ = (NVIS+VIS_PARTS-1)/VIS_PARTS
MAXE   = 3

; heroine states and timings (frames)
HS_WALK    = 0
HS_DRAW    = 1
HS_THRUST  = 2
HS_READY   = 3
HS_SHEATHE = 4
HS_DEAD    = 5
HS_CAST    = 6
HS_SHOOT   = 7
T_CAST     = 12
T_SHOOT    = 10
T_DRAW     = 5
T_THRUST   = 8
T_READY    = 14
T_SHEATHE  = 5
T_DEAD     = 100
INV_TIME   = 60
KB_TIME    = 6

; skeleton warrior
ES_DEAD   = 0
ES_IDLE   = 1
ES_CHASE  = 2
ES_WINDUP = 3
ES_STRIKE = 4
ES_COOL   = 5
ES_HURT   = 6
ES_DYING  = 7
ES_NONE   = 8                   ; empty slot in this room
ES_FROZEN = 9
T_FROZEN  = 180
SK_HP     = 12
SWORD_DMG = 4
STEEL_DMG = 6
SILVER_DMG = 8
RUNIC_DMG = 10
POT_MAX = 5                             ; she carries no more of each potion
GOLD_MAX = 150                          ; nor more gold
SK_DMG    = 8
ARC_DMG   = 6                   ; skeleton archer's arrow
PT_EARROW = 4                   ; enemy arrow
PT_EBOLT  = 5                   ; crystal bolt (imps, mages; spells a crystal shield sends back)
PT_WBOLT  = 6                   ; a wisp's bolt: it blinds (sight shrinks to 2 tiles)
BLIND_FR  = 600                 ; how long (frames: 10 seconds)
BOLT_DMG  = 8
SK_SPEED  = $C0                 ; 0.75 px/frame
T_WINDUP  = 22
T_STRIKE  = 8
T_COOL    = 36
T_HURT    = 12
T_DYING   = 50
T_RESPAWN = 600

; sound effects
SFX_SWING = 0
SFX_HIT   = 1
SFX_HURT  = 2
SFX_SKDIE = 3
SFX_WARN  = 4
SFX_DIE   = 5
SFX_DOOR  = 6
SFX_UNLOCK= 7
SFX_LOCKED= 8
SFX_PICK  = 9
SFX_BOW   = 10
SFX_FIRE  = 11
SFX_FROST = 12
SFX_HEAL  = 13
SFX_SHLD  = 14
SFX_ZAP   = 15
SFX_REVEAL= 16
SFX_FIZZLE= 17
SFX_SHRINE= 18
SFX_CLICK = 19
SFX_STEAM = 20
SFX_FANF  = 21
SFX_FANF2 = 22
SFX_BEAT  = 23
SFX_VIC   = 24
SFX_VIC2  = 25

; spells (book order)
SP_FIRE   = 0
SP_HEAL   = 1
SP_FROSTS = 2
SP_SHIELD = 3
SP_LIGHT  = 4
SP_REVEAL = 5
ARROW_DMG = 4
FIRE_DMG  = 8
FROST_DMG = 2
LIGHT_DMG = 6
HEAL_AMT  = 25
POT_HP    = 30
POT_MP    = 15
SHIELD_TIME = 240                 ; x2 frames = 8 seconds
PT_ARROW  = 1
PT_FIRE   = 2
PT_FROST  = 3

; ---------------------------------------------------------------------------
; zero page
; ---------------------------------------------------------------------------
vbx     = $80
src     = $82
dst24   = $84
len     = $87
wp      = $89
bank    = $8B
px      = $8C
py      = $8E
a0      = $90
a1      = $91
a2      = $92
hx      = $93
hy      = $95
hfr     = $97
dir     = $98
moving  = $99
animc   = $9A
hframe  = $9B
nx      = $9C
ny      = $9E
cx      = $A0
cy      = $A2
mp      = $A4
tmp     = $A6
tmp2    = $A7
camx    = $A8
camy    = $A9
joy     = $AA
ex      = $AB   ; entity being moved
ey      = $AD
dxs     = $AF
dys     = $B0
keyprev = $B1
fl_t    = $B2
rng     = $B3
cmask   = $B4
steps   = $B5
bp      = $B6
lastbp  = $B8
po      = $BA
q       = $BC
r       = $BE
dv      = $C0
nlen    = $C1
lead    = $C2
pdirty  = $C3
pready  = $C4
quit    = $C5
fw      = $C6
cnt     = $C7
ty_     = $C8
tx_     = $C9
fy      = $CA
tx0     = $CC
tx1     = $CD
ty0     = $CE
ty1     = $CF
hp      = $D0
hpmax   = $D1
mana    = $D2
manamax = $D3
pot_h   = $D4
pot_m   = $D5
keys    = $D6
arrows  = $D7
gold    = $D8
trigprev= $D9
fire    = $DA
hst     = $DB
htim    = $DC
hinv    = $DD
hkb     = $DE
hkbdir  = $DF
nbuf    = $E0   ; 8 bytes
lim     = $E8
tcur    = $EA
sw      = $EB
sh      = $EC
sid     = $ED
smode   = $EE
scol    = $EF
hlready = $F0
ei      = $F1
t16     = $F2
k       = $F4
ti      = $F6
kk      = $F7
nb      = $F8
mover   = $F9
spi     = $FA
st_p    = $FB   ; 2 bytes: story text being drawn
lw      = dst24 ; free after loading: visibility list being written
lr      = q     ; visibility list being read (bar_len never runs at the same time)
bm      = src   ; free after loading: room pointers for visibility
bv      = len
be      = wp

        .if XFULL
; ===========================================================================
;  XEX (whole game): the levels load crunched into extended RAM, 16K a bank
;  (bits 2, 3, 5, 6 of PORTB; Rambo / 320K and up).  This page-6 code finds
;  the banks and selects each in turn while the XEX loads into $4000-$7FFF.
; ===========================================================================
XBTAB   = $06E0                         ; the banks' PORTB values (16 at most)
        org $0600
xdet    lda PORTB
        sta xpb0
        lda #$5A                        ; main RAM's own $4000, to check later
        sta $4000
        ldx #15                         ; each candidate bank gets its number
@w      jsr xval
        sta PORTB
        stx $4000
        dex
        bpl @w
        lda #0
        sta xbn
        ldx #0                          ; ...and keeps it only if no other
@r      jsr xval                        ; candidate is the same bank
        sta PORTB
        cpx $4000
        bne @n
        ldy xbn
        sta XBTAB,y
        inc xbn
@n      inx
        cpx #16
        bne @r
        lda xpb0
        sta PORTB
        lda $4000
        cmp #$5A
        bne @no                         ; (no extended RAM: main RAM changed)
        lda xbn
        cmp #NBANKS
        bcc @no
        lda #0
        sta xbi
        rts
@no     ldx #0                          ; too little memory: say so and stop
        lda #$0B
        sta ICCOM
        lda #<xmsg
        sta ICBAL
        lda #>xmsg
        sta ICBAH
        lda #<(xmsg_e-xmsg)
        sta ICBLL
        lda #0
        sta ICBLH
        jsr CIOV
@hang   jmp @hang
; X = candidate 0-15: PORTB with bits 2, 3 = X & 3 and 5, 6 = X >> 2, CPU on
; extended RAM (bit 4 clear), BASIC and self-test off (bits 1, 7 set)
xval    txa
        and #3
        asl @
        asl @
        sta xtmp
        txa
        and #12
        asl @
        asl @
        asl @
        ora xtmp
        sta xtmp
        lda xpb0
        and #$83
        ora #$82
        ora xtmp
        rts
xbsel   ldx xbi                         ; before each bank's data: select it
        lda XBTAB,x
        sta PORTB
        inc xbi
        rts
xbend   lda xpb0                        ; all loaded: main RAM back
        sta PORTB
        lda #$C7                        ; the levels are there (as on the cart)
        sta CARTFLAG
        rts
xmsg    dta c'NEEDS 320K OR MORE (256K EXTENDED)',$9B
xmsg_e
xpb0    dta 0
xbn     dta 0
xbi     dta 0
xtmp    dta 0
        .if * > XBTAB
        .error "page 6 loader too big"
        .endif
        ini xdet
        icl '../build/xbanks.inc'
        ini xbend
        .endif

; ---------------------------------------------------------------------------
        org $2000
; ---------------------------------------------------------------------------

; ---- VBXE detection (INIT segment, before any data chunk) -----------------
detect  lda #$40
        sta vbx
        lda #$D6
        sta vbx+1
        ldy #VB_CORE_VERSION
        lda (vbx),y
        cmp #$10
        beq @found
        inc vbx+1
        lda (vbx),y
        cmp #$10
        beq @found
        lda #0
        sta vbx+1
@found  rts

        .if XFULL==0
; ---- INIT handler for each data chunk: header at LOADBUF -----------------
vram_chunk
        lda vbx+1
        beq @x
        lda LOADBUF
        sta len
        lda LOADBUF+1
        sta len+1
        lda LOADBUF+2
        sta dst24
        lda LOADBUF+3
        sta dst24+1
        lda LOADBUF+4
        sta dst24+2
        lda #<(LOADBUF+5)
        sta src
        lda #>(LOADBUF+5)
        sta src+1
        jsr vram_put
        lda #0
        ldy #VB_MEMAC_BANK
        sta (vbx),y
@x      rts

vram_put
        ldy #VB_MEMAC_CTRL
        lda #MEMAC_CTRL_VAL
        sta (vbx),y
        lda dst24+1
        lsr @
        lsr @
        lsr @
        lsr @
        sta tmp
        lda dst24+2
        asl @
        asl @
        asl @
        asl @
        ora tmp
        sta bank
        lda dst24
        sta wp
        lda dst24+1
        and #$0F
        ora #>WIN
        sta wp+1
        jsr setbank
@loop   lda len
        ora len+1
        beq @done
        ldy #0
        lda (src),y
        sta (wp),y
        inc src
        bne @s1
        inc src+1
@s1     inc wp
        bne @s2
        inc wp+1
        lda wp+1
        cmp #>(WIN+$1000)
        bne @s2
        lda #>WIN
        sta wp+1
        inc bank
        jsr setbank
@s2     lda len
        bne @s3
        dec len+1
@s3     dec len
        jmp @loop
@done   rts

        .else
; ===========================================================================
;  XEX: crunched data.  LZSS, 512-byte history: a flag byte (bit 0 first; 1 =
;  a literal byte follows, 0 = a match: distance-1 low byte, then bit 7 its
;  bit 8 and bits 0-6 length-3).  Input from RAM (the XEX's boot chunks) or a
;  page at a time from the banks; output to RAM or VRAM.  Below $4000, so it
;  can run while a bank is switched in.
; ===========================================================================
ZRING   = $C400                         ; the history (RAM under the OS)
ZPAGE   = $C300                         ; a page of input from a bank

; the next input byte
z_get
z_in    lda $FFFF
        inc z_in+1
        bne @x
        inc z_in+2
        bit z_mode
        bpl @x
        pha
        jsr z_fill
        pla
@x      rts

; the next page from the banks into ZPAGE (bank z_bk, page z_pg)
z_fill  lda PORTB
        sta z_pb
        ldx z_bk
        lda XBTAB,x
        and #$FE                        ; (the OS stays off)
        sta PORTB
        lda z_pg
        sta @s+2
        ldy #0
@s      lda $4000,y
        sta ZPAGE,y
        iny
        bne @s
        lda z_pb
        sta PORTB
        inc z_pg
        lda z_pg
        cmp #$80
        bne @p
        lda #$40
        sta z_pg
        inc z_bk
@p      lda #0
        sta z_in+1
        lda #>ZPAGE
        sta z_in+2
        rts

; read the banks from stream offset z_p0..z_p2
z_seek  lda z_p2                        ; bank = offset >> 14
        sta z_bk
        lda z_p1
        asl @
        rol z_bk
        asl @
        rol z_bk
        lda z_p1
        and #$3F
        ora #$40
        sta z_pg
        lda #$80
        sta z_mode
        jsr z_fill
        lda z_p0
        sta z_in+1
        rts

; where the output goes: ll_d in RAM (ll_kind 0) or VRAM
z_oinit lda ll_kind
        bne @v
        lda ll_d
        sta z_out+1
        lda ll_d+1
        sta z_out+2
        rts
@v      lda ll_d+1
        lsr @
        lsr @
        lsr @
        lsr @
        sta bank
        lda ll_d+2
        asl @
        asl @
        asl @
        asl @
        ora bank
        sta bank
        jsr setbank
        lda ll_d
        sta z_out+1
        lda ll_d+1
        and #$0F
        ora #>WIN
        sta z_out+2
        rts

; one output byte: to its place and the history; ll_len counts down
z_put
z_out   sta $FFFF
        ldy z_rp
z_rg    sta ZRING,y
        iny
        sty z_rp
        bne @a
        ldy z_rg+2
        tya
        eor #1
        sta z_rg+2
@a      inc z_out+1
        bne @b
        inc z_out+2
        lda ll_kind
        beq @b
        lda z_out+2
        cmp #>(WIN+$1000)
        bne @b
        lda #>WIN                       ; the next 4K of VRAM
        sta z_out+2
        inc bank
        jsr setbank
@b      lda ll_len
        bne @c
        dec ll_len+1
@c      dec ll_len
        rts

; unpack until ll_len bytes are out
z_unpack
        lda #0
        sta z_nb
@l      lda ll_len
        ora ll_len+1
        beq @x
        dec z_nb
        bpl @h
        lda #7
        sta z_nb
        jsr z_get
        sta z_fl
@h      lsr z_fl
        bcc @m
        jsr z_get
        jsr z_put
        jmp @l
@m      jsr z_get
        sta z_t
        jsr z_get
        pha
        and #$7F
        clc
        adc #3
        sta z_n
        pla
        asl @                           ; distance bit 8
        lda #0
        rol @
        sta z_t2
        lda z_rp                        ; from: write place - distance
        clc
        sbc z_t
        tay
        lda z_rg+2
        sbc z_t2
        and #1
        ora #>ZRING
        sta @rs+2
@rs     lda ZRING,y
        iny
        bne @nw
        pha
        lda @rs+2
        eor #1
        sta @rs+2
        pla
@nw     sty z_ry
        jsr z_put
        ldy z_ry
        dec z_n
        bne @rs
        jmp @l
@x      rts

        .if * > $4000
        .error "the XEX loader must stay below $4000 (the bank window)"
        .endif
        .endif

setbank lda bank
        ora #$80
        ldy #VB_MEMAC_BANK
        sta (vbx),y
        rts

; ===========================================================================
;  MAIN
; ===========================================================================
main    lda vbx+1
        bne @go
        ldx #0
        lda #$0B
        sta ICCOM
        lda #<msg_novbxe
        sta ICBAL
        lda #>msg_novbxe
        sta ICBAH
        lda #<(msg_end-msg_novbxe)
        sta ICBLL
        lda #0
        sta ICBLH
        jsr CIOV
        rts

@go     sei
        lda #0
        sta NMIEN
        lda PORTB                       ; OS ROM off: its RAM holds our work area
        and #$FE
        sta PORTB
        ldx #5
@vec    lda vectors,x                   ; RESET / NMI / IRQ land in restart
        sta $FFFA,x
        dex
        bpl @vec
        jsr stage_up                    ; tables up under the ROM
        lda #<OSRAM                     ; work RAM starts out as zeros, whatever
        sta mp                          ; was in memory at power-on
        lda #>OSRAM
        sta mp+1
        ldy #0
        tya
@clr    sta (mp),y
        iny
        bne @clr
        inc mp+1
        ldx mp+1
        cpx #>(ram_end+255)
        bne @clr
        lda #0
        sta IRQEN
        sta DMACTL
        sta COLBK
        sta quit
        sta pdirty
        sta pready
        sta hlready
        sta fl_t
        sta trigprev
        sta $D208                       ; AUDCTL
        lda #3
        sta $D20F                       ; SKCTL
        lda #1
        sta mus_on
        jsr mus_start
        lda #$FF
        sta keyprev
        lda #$5A
        sta rng

        ldy #VB_VIDEO_CONTROL
        lda #0
        sta (vbx),y
        ldy #VB_MEMAC_CTRL
        lda #MEMAC_CTRL_VAL
        sta (vbx),y
        ldy #VB_MEMAC_BANK
        lda #$80
        sta (vbx),y

        jsr pal_init
        jsr xdl_init
        ldy #VB_XDL_ADR0
        lda #<VR_XDL
        sta (vbx),y
        iny
        lda #>VR_XDL
        sta (vbx),y
        iny
        lda #^VR_XDL
        sta (vbx),y
        lda #0
        sta pv_n
        sta mapreq
        sta msg_t
        sta msgreq
        sta mready
        sta door_cd
        sta fogskip
        jsr panel_keep
        jsr stats_init
        jsr sfx_init
        lda #0
        sta cur_level
        lda CARTFLAG                    ; from the cartridge: level 0 comes from
        cmp #$C7                        ; it too (its boss code and all)
        bne @nc
        lda #0
        jsr level_load
@nc     jsr lspr_copy
        jsr game_init
        jsr title_screen
        jsr story_show                  ; the opening page
        jsr hero_init
        lda lv_start_room
        jsr room_enter

; ---- main loop: one pass per frame ----------------------------------------
loop    jsr wait_safe
        lda #0
        sta busy
        jsr safe_work
        jsr stop_tick                   ; a hit: the action holds a moment
        bcs loop
        lda msg_t                       ; message banner running out?
        beq @nomsg
        dec msg_t
        bne @nomsg
        jsr msg_clear
@nomsg
        jsr read_input
        lda quit
        beq @noq
        jmp do_quit
@noq    lda mapreq
        beq @nomap
        jsr map_screen
        jmp loop
@nomap  lda invreq
        beq @noinv
        jsr inv_screen
        jmp loop
@noinv  jsr hero_update
        jsr tile_check
        jsr pickups_update
        lda busy                        ; sight was recomputed: creatures wait a frame
        ora msgreq                      ; (also while a message banner is built)
        bne @busy
        jsr enemies_update
        jsr won_check                   ; the room's first foes all down?
        lda bs_st                       ; a boss about: its overlay thinks
        beq @busy
        jsr ovl_update
@busy   jsr proj_update
        jsr clouds_update
        jsr ice_update
        lda lv_hooks                    ; the level's own machinery
        beq @nhk
        jsr ovl_frame
@nhk    jsr poison_tick
        jsr sparks_update
        jsr cam_update
        jsr sfx_update
        jsr mus_update
        jsr fl_watch
        lda busy                        ; panel waits for a quieter frame
        bne @np
        lda msgreq
        beq @nmr
        lda #1                          ; a new message this frame: sprites
        sta fogskip                     ; keep last frame's places for one frame
        jsr msg_draw
        jmp loop
@nmr    lda pdirty
        ldx msg_t                       ; banner up: only HP / MP change
        beq @pd
        and #3
@pd     ora #0
        beq @np
        lda #1                          ; panel this frame instead of fog tiles
        sta fogskip
        jsr build_sprites
        jsr panel_build                 ; one part per frame (HP, MP, items)
        jmp loop
@np     jsr build_sprites
        jmp loop

; Esc: our work area has replaced the OS RAM, so restart the computer
do_quit jsr blit_wait
        jsr sfx_init
; copy the staged blocks to their homes under the OS ROM (OS off, MEMAC off)
stage_up
        ldx #0
@b      lda stg_src,x
        sta mp
        lda stg_src+1,x
        sta mp+1
        lda stg_dst,x
        sta k
        lda stg_dst+1,x
        sta k+1
        lda stg_len,x
        sta len
        lda stg_len+1,x
        sta len+1
        ldy #0
@c      lda len
        ora len+1
        beq @n
        lda (mp),y
        sta (k),y
        inc mp
        bne @q1
        inc mp+1
@q1      inc k
        bne @q2
        inc k+1
@q2      lda len
        bne @q3
        dec len+1
@q3      dec len
        jmp @c
@n      inx
        inx
        cpx #6
        bne @b
        rts
stg_src dta a(STAGE), a(STAGE+(hia_end-hia_beg)), a(STAGE+(hia_end-hia_beg)+(hib_end-hib_beg))
stg_dst dta a(HI_A), a(HI_B), a(STORY_BUF)
stg_len dta a(hia_end-hia_beg), a(hib_end-hib_beg), a(stb_end-stb_beg)

restart sei
        lda #0
        sta NMIEN
        ldy #VB_VIDEO_CONTROL
        sta (vbx),y
        ldy #VB_MEMAC_BANK
        sta (vbx),y
        ldy #VB_MEMAC_CTRL
        sta (vbx),y
        lda PORTB
        ora #1
        sta PORTB
        .if XFULL==0
        lda CARTFLAG                    ; started from the cartridge?
        cmp #$C7
        bne @nc
        sta $D500                       ; back to bank 0 (its header) first
        .endif
@nc     jmp ($FFFC)
vectors dta a(restart), a(restart), a(restart)

wait_safe
@w1     lda VCOUNT
        cmp #SAFE_LINE
        bcs @w1
@w2     lda VCOUNT
        cmp #SAFE_LINE
        bcc @w2
        rts

; ---------------------------------------------------------------------------
;  work done while the beam is below the panel: scroll, sprites, panel
; ---------------------------------------------------------------------------
safe_work
        jsr blit_wait
        jsr cam_shx                     ; (camx, nudged while the screen shakes)
        sta WIN+xdl_ov1
        lda camy
        asl @
        sta WIN+xdl_ov1+1
        lda #0
        rol @
        clc
        adc #^VR_DISP
        sta WIN+xdl_ov1+2
        lda hlready
        beq @nh
        lda #>VR_HLIST
        jsr blit_go
        lda #0
        sta hlready
        lda vpend                       ; first frame of a new room is drawn
        beq @nh
        lda #0
        sta vpend
        ldy #VB_VIDEO_CONTROL
        lda #VC_XDL_ENABLED|VC_NO_TRANS
        sta (vbx),y
@nh     lda mready                      ; message banner / its removal first
        beq @nm
        jsr blit_wait
        lda #>VR_BCB
        jsr blit_go
        lda #0
        sta mready
@nm     lda pready
        beq @np
        jsr blit_wait
        lda plpage
        jsr blit_go
        lda #0
        sta pready
@np     jmp flame_anim

; ===========================================================================
;  SPRITES: list of this frame's sprites -> one blit list
;  (restore last frame's rectangles, draw back to front, columns on top)
; ===========================================================================

; px,py position, sid sprite, smode 0/1 (1 = solid colour scol), fy feet line
add_sprite
        ldx sp_n
        cpx #MAXSPR
        bcs @x
        lda px
        sta sp_xl,x
        lda px+1
        sta sp_xh,x
        ldy sid                         ; (its empty top rows were cut: down)
        lda py
        clc
        adc spr_dy,y
        sta sp_yl,x
        lda py+1
        adc #0
        sta sp_yh,x
        tya
        sta sp_id,x
        lda smode
        sta sp_md,x
        lda scol
        sta sp_cl,x
        lda fy
        sta sp_fl,x
        lda fy+1
        sta sp_fh,x
        inc sp_n
@x      rts

build_sprites
        lda #0
        sta sp_n
        jsr hero_sprites
        jsr enemy_sprites
        lda bs_st
        beq @nob
        jsr ovl_sprites
@nob    lda lv_hooks
        beq @nox
        jsr ovl_xspr
@nox    jsr pickup_sprites
        jsr drop_sprites
        jsr proj_sprites
        jsr cloud_sprites
        jsr spark_sprites
        jmp build_list

hero_sprites
        lda #0
        sta smode
        lda hy
        clc
        adc #BOX_Y1
        sta fy
        lda hy+1
        adc #0
        sta fy+1
        lda hst
        cmp #HS_DEAD
        bne @alive
        lda dir                         ; dead: red silhouette, flickering
        asl @
        adc dir
        sta sid
        lda htim
        and #4
        beq @put
        lda dir                         ; flickers to a red silhouette
        clc
        adc #SPR_HERORED
        sta sid
        jmp @put
@alive  lda hinv
        and #4
        bne @blade                      ; invulnerable: blink
        lda hframe
        sta sid
@put    lda hx
        sta px
        lda hx+1
        sta px+1
        lda hy
        sta py
        lda hy+1
        sta py+1
        jsr add_sprite
@blade  lda shield_t
        beq @nsh
        cmp #30                         ; flickers as it runs out
        bcs @shw
        lda frame
        and #4
        bne @nsh
@shw    lda hx
        sec
        sbc #3
        sta px
        lda hx+1
        sbc #0
        sta px+1
        lda hy
        sec
        sbc #1
        sta py
        lda hy+1
        sbc #0
        sta py+1
        lda #SPR_SHIELD
        sta sid
        lda #0
        sta smode
        inc fy                          ; just in front of her
        jsr add_sprite
        dec fy
@nsh    lda hst
        cmp #HS_SHOOT
        bne @nbow
        lda #0
        sta smode
        ldx adir
        lda bow_ox,x
        jsr sx_add
        ldx adir
        lda bow_oy,x
        jsr sy_add
        ldx adir
        lda bow_tab,x
        sta sid
        jmp add_sprite
@nbow   cmp #HS_THRUST
        beq @b
        cmp #HS_READY
        bne @x
@b      lda #0
        sta smode
        ldx adir
        lda blade_ox,x
        jsr sx_add
        ldx adir
        lda blade_oy,x
        jsr sy_add
        ldx adir
        lda bld_tab,x
        sta sid
        jsr add_sprite
@x      rts

enemy_sprites
        ldx #0
@l      stx ei
        lda e_st,x
        beq @skip
        cmp #ES_NONE
        beq @skip
        jsr e_visible
        bcs @show
@skip   jmp @n
@show
        lda e_xl,x
        sta px
        lda e_xh,x
        sta px+1
        lda e_yl,x
        sta py
        lda e_yh,x
        sta py+1
        clc
        lda py
        adc #BOX_Y1
        sta fy
        lda py+1
        adc #0
        sta fy+1
        lda #0
        sta smode
        ldy e_type,x
        lda e_st,x
        cmp #ES_DYING
        bne @alive
        lda ty_sdead,y
        sta sid
        jmp @add
@alive  lda ty_ai,y
        cmp #3
        bne @wk
        lda e_st,x
        cmp #ES_STRIKE
        bne @lf
        jsr lk_lunge                    ; the bite: its own sprite, thrown forward
        jmp @add
@lf     jsr lk_frame
        jmp @wf
@wk     lda e_dir,x
        asl @
        sta tmp
        lda e_an,x
        lsr @
        lsr @
        lsr @
        and #1
        ora tmp
@wf     clc
        adc ty_swalk,y
        sta sid
        jsr champ_spr                   ; a champion glows red
        lda e_st,x
        cmp #ES_HURT
        bne @nh
        lda e_tm,x
        cmp #T_HURT-6
        bcc @add
        lda e_dir,x                     ; just hit: white flash
        clc
        adc ty_swhite,y
        sta sid
        jmp @add
@nh     cmp #ES_FROZEN
        bne @nf
        lda e_dir,x
        clc
        adc ty_sblue,y
        sta sid
        jmp @add
@nf     cmp #ES_WINDUP
        bne @add
        lda e_tm,x
        and #4
        beq @add
        lda e_dir,x                     ; winding up: bones glow red (telegraph)
        clc
        adc ty_sred,y
        sta sid
@add    jsr add_sprite
        ldx ei
@n      inx
        cpx #MAXE
        beq @x
        jmp @l
@x      rts

spark_sprites
        ldx #0
@l      lda sk_t,x
        beq @n
        stx ei
        lda sk_xl,x
        sta px
        lda sk_xh,x
        sta px+1
        lda sk_yl,x
        sta py
        lda sk_yh,x
        sta py+1
        lda #$FF                        ; always on top
        sta fy
        sta fy+1
        lda #0
        sta smode
        lda sk_id,x
        bne @fix
        lda sk_t,x
        cmp #5
        lda #SPR_SPARK
        adc #0                          ; second frame for the first half
@fix    sta sid
        jsr add_sprite
        ldx ei
@n      inx
        cpx #MAXFX
        bne @l
        rts

; px = hx + signed A
sx_add  ldx #0
        cmp #$80
        bcc @p
        dex
@p      clc
        adc hx
        sta px
        txa
        adc hx+1
        sta px+1
        rts
; py = hy + signed A
sy_add  ldx #0
        cmp #$80
        bcc @p
        dex
@p      clc
        adc hy
        sta py
        txa
        adc hy+1
        sta py+1
        rts

; ---------------------------------------------------------------------------
build_list
        jsr blit_wait                   ; (last frame's list may still be running)
        lda #<(WIN+$400)
        sta bp
        lda #>(WIN+$400)
        sta bp+1
        lda #0
        sta nb
        jsr fog_emit                    ; 0. fog-of-war tile changes
        ; 1. restore last frame's rectangles from the clean copy
        ldy #BCB_SIZE-1                 ; the template once: each restore
@rt     lda bcb_restore,y               ; only changes size and addresses
        sta bcbt,y
        dey
        bpl @rt
        lda #0
        sta spi
        sta bt_kind
@r      ldx spi
        cpx pv_n
        bcs @sort
        lda pv_xl,x
        sta px
        lda pv_xh,x
        sta px+1
        lda pv_yl,x
        sta py
        lda pv_yh,x
        sta py+1
        lda pv_w,x
        sec
        sbc #1
        sta bcbt+BCB_W
        lda pv_h,x
        sec
        sbc #1
        sta bcbt+BCB_H
        lda #^VR_CLEAN
        jsr calc_addr
        lda a0
        sta bcbt+BCB_SRC
        lda a1
        sta bcbt+BCB_SRC+1
        lda a2
        sta bcbt+BCB_SRC+2
        lda #^VR_DISP
        jsr calc_addr
        lda a0
        sta bcbt+BCB_DST
        lda a1
        sta bcbt+BCB_DST+1
        lda a2
        sta bcbt+BCB_DST+2
        jsr emit
        inc nb
        inc spi
        jmp @r

        ; 2. order sprites by feet line (insertion sort)
@sort   ldx #0
@ini    cpx sp_n
        bcs @isd
        txa
        sta order,x
        inx
        bne @ini
@isd    ldx #1
@o      cpx sp_n
        bcs @draw
        stx ti
        lda order,x
        sta tcur
        ldy ti
@in     cpy #0
        beq @place
        lda order-1,y
        sta tmp2
        ldx tcur
        lda sp_fl,x
        sta k
        lda sp_fh,x
        sta k+1
        ldx tmp2
        lda k
        cmp sp_fl,x
        lda k+1
        sbc sp_fh,x
        bcs @place
        lda tmp2
        sta order,y
        dey
        jmp @in
@place  lda tcur
        sta order,y
        ldx ti
        inx
        jmp @o

        ; 3. draw back to front, each followed by any column in front of it
@draw   lda #0
        sta kk
@d      lda kk
        cmp sp_n
        bcc @d1
        jmp @save
@d1     tax
        lda order,x
        tax
        lda bt_kind                     ; draw template still in place?
        bne @tok
        ldy #BCB_SIZE-1
@dt     lda bcb_draw,y
        sta bcbt,y
        dey
        bpl @dt
        inc bt_kind
@tok    lda sp_xl,x
        sta px
        lda sp_xh,x
        sta px+1
        lda sp_yl,x
        sta py
        lda sp_yh,x
        sta py+1
        lda sp_fl,x
        sta fy
        lda sp_fh,x
        sta fy+1
        ldy sp_id,x
        lda spr_w,y
        sta sw
        sta bcbt+BCB_SSTEPY
        sec
        sbc #1
        sta bcbt+BCB_W
        lda spr_h,y
        sta sh
        sec
        sbc #1
        sta bcbt+BCB_H
        lda spr_lo,y
        sta bcbt+BCB_SRC
        lda spr_mid,y
        sta bcbt+BCB_SRC+1
        lda spr_hi,y
        sta bcbt+BCB_SRC+2
        lda sp_md,x
        beq @nm
        lda #0
        sta bcbt+BCB_AND
        sta bt_kind                     ; (template changed: copy it again next time)
        lda sp_cl,x
        sta bcbt+BCB_XOR
@nm     lda #^VR_DISP
        jsr calc_addr
        lda a0
        sta bcbt+BCB_DST
        lda a1
        sta bcbt+BCB_DST+1
        lda a2
        sta bcbt+BCB_DST+2
        jsr emit
        inc nb
        jsr fg_overlay
        inc kk
        jmp @d

        ; 4. remember what was drawn, so it is restored next frame
@save   ldx #0
@sv     cpx sp_n
        bcs @svd
        lda sp_xl,x
        sta pv_xl,x
        lda sp_xh,x
        sta pv_xh,x
        lda sp_yl,x
        sta pv_yl,x
        lda sp_yh,x
        sta pv_yh,x
        ldy sp_id,x
        lda spr_w,y
        sta pv_w,x
        lda spr_h,y
        sta pv_h,x
        inx
        bne @sv
@svd    stx pv_n
        lda nb
        beq @none
        jsr end_list
        lda #1
        sta hlready
@none   rts

; ---------------------------------------------------------------------------
;  columns in front of a sprite: px,py,sw,sh = sprite rectangle, fy = feet.
;  For each column tile under it whose base is below the feet, redraw it.
; ---------------------------------------------------------------------------
fg_overlay
        lda fy+1                        ; drawn over everything (sparks, spores):
        bpl @go                         ; nothing can stand in front
        rts
@go     lda px
        ldx px+1
        jsr shr4
        sta tx0
        lda px
        clc
        adc sw
        sta t16
        lda px+1
        adc #0
        sta t16+1
        jsr dec_t16
        lda t16
        ldx t16+1
        jsr shr4
        sta tx1
        lda py
        ldx py+1
        jsr shr4
        sta ty0
        lda py
        clc
        adc sh
        sta t16
        lda py+1
        adc #0
        sta t16+1
        jsr dec_t16
        lda t16
        ldx t16+1
        jsr shr4
        sta ty1
        lda ty0
        sta ty_
@row    lda ty_
        cmp rh
        bcc @rok
        rts
@rok    tax
        lda maprow_lo,x
        sta mp
        lda maprow_hi,x
        sta mp+1
        lda tx0
        sta tx_
@col    lda tx_
        cmp rw
        bcc @cok
        jmp @nextrow
@cok    tay
        lda (mp),y
        tax
        lda fg_tab,x
        bne @hasfg
        jmp @next
@hasfg  sta tcur
        lda fg_base,x                   ; limit = (ty+base)*16 + 8
        clc
        adc ty_
        sta lim
        lda #0
        sta lim+1
        ldx #4
@sh     asl lim
        rol lim+1
        dex
        bne @sh
        lda lim
        ora #8
        sta lim
        lda fy
        cmp lim
        lda fy+1
        sbc lim+1
        bcs @next                       ; feet at/below the base: in front
        ldy #BCB_SIZE-1
@t      lda bcb_tile,y
        sta bcbt,y
        dey
        bpl @t
        lda #0                          ; no longer the draw template
        sta bt_kind
        lda #BM_TRANS|BM_NEXT
        sta bcbt+BCB_CTRL
        lda tcur
        sta bcbt+BCB_SRC+1
        lda #0
        sta bcbt+BCB_SRC
        lda #^VR_TILES
        sta bcbt+BCB_SRC+2
        lda px
        pha
        lda px+1
        pha
        lda py
        pha
        lda py+1
        pha
        jsr tile_xy
        lda #^VR_DISP
        jsr calc_addr
        lda a0
        sta bcbt+BCB_DST
        lda a1
        sta bcbt+BCB_DST+1
        lda a2
        sta bcbt+BCB_DST+2
        pla
        sta py+1
        pla
        sta py
        pla
        sta px+1
        pla
        sta px
        jsr emit
        inc nb
@next   inc tx_
        lda tx_
        cmp tx1
        beq @jc
        bcs @nextrow
@jc     jmp @col
@nextrow
        inc ty_
        lda ty_
        cmp ty1
        beq @jr
        bcs @done
@jr     jmp @row
@done   rts

; px,py = pixel position of tile (tx_, ty_)
tile_xy lda tx_
        asl @
        asl @
        asl @
        asl @
        sta px
        lda tx_
        lsr @
        lsr @
        lsr @
        lsr @
        sta px+1
        lda ty_
        asl @
        asl @
        asl @
        asl @
        sta py
        lda ty_
        lsr @
        lsr @
        lsr @
        lsr @
        sta py+1
        rts

dec_t16 lda t16
        bne @n
        dec t16+1
@n      dec t16
        rts

; A/X = 16-bit value (< 4096) -> A = value >> 4
shr4    stx tmp
        lsr tmp
        ror @
        lsr tmp
        ror @
        lsr tmp
        ror @
        lsr tmp
        ror @
        rts

; ---------------------------------------------------------------------------
;  blitter helpers
; ---------------------------------------------------------------------------
blit_go pha
        jsr blit_wait
        ldy #VB_BL_ADR0
        lda #0
        sta (vbx),y
        iny
        pla
        sta (vbx),y
        iny
        lda #0
        sta (vbx),y
        iny
        lda #1
        sta (vbx),y
        rts

blit_wait
        ldy #VB_BLITTER
@w      lda (vbx),y
        bne @w
        rts

emit    lda bp
        sta lastbp
        lda bp+1
        sta lastbp+1
        ldy #0
        .rept BCB_SIZE
        lda bcbt+#
        sta (bp),y
        iny
        .endr
        lda bp
        clc
        adc #BCB_SIZE
        sta bp
        bcc @x
        inc bp+1
@x      rts

end_list
        ldy #BCB_CTRL
        lda (lastbp),y
        and #$FF-BM_NEXT
        sta (lastbp),y
        rts

; a0..a2 = (A<<16) + py*512 + px
calc_addr
        sta tmp2
        lda px
        sta a0
        lda py
        asl @
        ora px+1
        sta a1
        lda py+1
        rol @
        clc
        adc tmp2
        sta a2
        rts

; ---------------------------------------------------------------------------
;  initialisation
; ---------------------------------------------------------------------------
pal_init
        lda #<pal_data
        sta src
        lda #>pal_data
        sta src+1
; all 256 colours from (src)
pal_src ldy #VB_PSEL
        lda #1
        sta (vbx),y
        ldy #VB_CSEL
        lda #0
        sta (vbx),y
        ldx #0
@l      ldy #0
        lda (src),y
        ldy #VB_CR
        sta (vbx),y
        ldy #1
        lda (src),y
        ldy #VB_CG
        sta (vbx),y
        ldy #2
        lda (src),y
        ldy #VB_CB
        sta (vbx),y
        lda src
        clc
        adc #3
        sta src
        bcc @n
        inc src+1
@n      inx
        bne @l
        rts

xdl_init
        ldx #xdl_len-1
@l      lda xdl_tpl,x
        sta WIN,x
        dex
        bpl @l
        rts

hero_init
        lda #0
        sta pois_n
        lda lv_start_x
        sta hx
        lda lv_start_x+1
        sta hx+1
        lda lv_start_y
        sta hy
        lda lv_start_y+1
        sta hy+1
        lda #1                          ; facing up into the crypt
        sta dir
        lda #0
        sta hfr
        sta animc
        sta moving
        sta hst
        sta hinv
        sta hkb
        lda #3
        sta hframe
        rts

stats_init
        lda #HP_START
        sta hp
        sta hpmax
        lda #20
        sta mana
        sta manamax
        lda #2
        sta pot_h
        lda #1
        sta pot_m
        lda #0
        sta keys
        sta gold
        sta tm_f
        sta tm_s
        sta tm_m
        sta tm_h
        lda #15
        sta arrows
        lda #<(WIN+$E00)                ; item counters: a list built once
        sta bp
        lda #>(WIN+$E00)
        sta bp+1
        jsr panel_items
        jsr end_list
        lda #31
        sta pdirty
@all    jsr panel_build
        lda plpage
        jsr blit_go
        jsr blit_wait
        lda pdirty
        bne @all
        sta pready
        rts

set_dirty
        ora pdirty
        sta pdirty
        rts

; load this room's skeletons into the creature slots
enemies_load
        ldx room
        lda sp_first,x
        sta tmp
        lda sp_first+1,x
        sec
        sbc tmp
        sta tmp2
        ldx #0
@l      cpx #MAXE
        beq @x
        cpx tmp2
        bcs @none
        ldy tmp
        lda spn_xl,y
        sta e_sxl,x
        lda spn_xh,y
        sta e_sxh,x
        lda spn_yl,y
        sta e_syl,x
        lda spn_yh,y
        sta e_syh,x
        lda spn_type,y
        sta e_type,x
        lda #0
        sta e_sum,x
        jsr enemy_spawn
        inc tmp
        inx
        jmp @l
@none   lda #ES_NONE
        sta e_st,x
        lda #0
        sta e_sum,x
        inx
        jmp @l
@x      rts

; (re)place enemy X at its spawn point
enemy_spawn
        lda e_sxl,x
        sta e_xl,x
        lda e_sxh,x
        sta e_xh,x
        lda e_syl,x
        sta e_yl,x
        lda e_syh,x
        sta e_yh,x
        lda #ES_IDLE
        sta e_st,x
        ldy e_type,x
        lda ty_hp,y
        sta e_hp,x
        lda #0
        sta e_dir,x
        sta e_an,x
        sta e_fr,x
        sta e_hit,x
        sta e_tm,x
        sta e_th,x
        sta e_grd,x
        jmp champ_roll                  ; now and then a champion

; ---------------------------------------------------------------------------
;  input
; ---------------------------------------------------------------------------
read_input
        lda CONSOL                      ; SELECT: next spell
        and #2
        bne @nsel
        lda selprev
        bne @sel2
        lda #1
        sta selprev
        jsr next_spell
        jmp @sel2
@nsel   lda #0
        sta selprev
@sel2   lda CONSOL                      ; OPTION: sword <-> bow
        and #4
        bne @nopt
        lda optprev
        bne @opt2
        lda #1
        sta optprev
        jsr switch_weapon
        jmp @opt2
@nopt   lda #0
        sta optprev
@opt2   lda PORTA
        eor #$FF
        and #$0F
        sta joy
        lda #0                          ; fire = new press of the trigger
        sta fire
        lda TRIG0
        and #1
        eor #1
        tax
        beq @tp
        lda trigprev
        bne @tp
        lda #1
        sta fire
@tp     stx trigprev
        lda SKSTAT
        and #$04
        beq @key
        jmp @nokey
@key
        lda KBCODE
        and #$3F
        cmp keyprev
        bne @new
        rts
@new
        sta keyprev
        cmp #$1C                        ; Esc: back to DOS
        bne @k1
        inc quit
        rts
@k1
@k6     cmp #$23                        ; N: music on / off
        bne @k6n
        lda mus_on
        eor #1
        sta mus_on
        jmp mus_silence
@k6n    cmp #$0D                        ; I: inventory
        bne @k6m
        inc invreq
        rts
@k6m    cmp #$25                        ; M: automap
        bne @k7
        inc mapreq
        rts
@k7     cmp #$21                        ; Space: cast the selected spell
        bne @k8
        inc castreq
        rts
@k8
@k9     cmp #$39                        ; H: health potion
        bne @k10
        jmp drink_health
@k10    cmp #$01                        ; J: mana potion
        bne @k11
        jmp drink_mana
@k11    cmp #$0A                        ; P: pause
        bne @k12
        inc pausereq
        rts
@k12    cmp #$28                        ; R: read this level's journal pages
        bne @x
        inc readreq
@x      rts
@nokey  lda #$FF
        sta keyprev
        rts

; ===========================================================================
;  HEROINE
; ===========================================================================
hero_update
        lda hinv
        beq @ni
        dec hinv
@ni     lda door_cd
        beq @nc
        dec door_cd
@nc     lda shield_t
        beq @ns
        lda frame
        and #1
        bne @ns
        dec shield_t
@ns     inc frame
        jsr tick_time
        lda #0
        sta moving
        lda hst
        cmp #HS_DEAD
        bne @nd
        jmp hero_dead
@nd     lda hkb                         ; knocked back: no control
        beq @nokb
        dec hkb
        jsr hero_to_ent
        lda #$FF
        sta mover
        ldx hkbdir
        lda dxt,x
        sta dxs
        lda dyt,x
        sta dys
        jsr try_move
        jsr try_move
        jsr ent_to_hero
        jmp @frame
@nokb   ldx joy                         ; the last way the stick pointed (8-way)
        lda joy8,x
        bmi @nj
        sta last8
@nj     lda hst
        beq @walkst
        jmp @atk
@walkst jsr set_adir
        lda castreq
        beq @nc1
        lda #0
        sta castreq
        jsr do_cast
        jmp @frame
@nc1    lda bowreq
        beq @nb1
        lda #0
        sta bowreq
        jsr do_bow
        jmp @frame
@nb1    lda fire
        beq @walk
        lda weapon
        beq @sword
        jsr do_bow                      ; bow armed: fire shoots
        jmp @frame
@sword
        lda #HS_DRAW
        sta hst
        lda #T_DRAW
        sta htim
        jmp @frame
@walk   lda joy
        bne @w0
        jmp @frame
@w0     ldx dir
        and dirmask,x                   ; keep the current heading if held
        bne @have
        lda joy
        ldx #1
        lsr @
        bcs @set
        ldx #0
        lsr @
        bcs @set
        ldx #2
        lsr @
        bcs @set
        ldx #3
@set    stx dir
@have   lda hfr
        clc
        adc #WALK_SPEED
        sta hfr
        lda #0
        adc #1
        sta steps
        jsr hero_to_ent
        lda #$FF
        sta mover
@step   jsr hstep
        bcs @blk
        inc moving
        lda #0                          ; (she stepped: a shrine may trade again)
        sta tr_lock
@blk    dec steps
        bne @step
        jsr ent_to_hero
        lda moving
        bne @mv
        jsr try_door                    ; walked into something: a door?
@mv     jmp @frame

@atk    cmp #HS_DRAW
        bne @a2
        dec htim
        bne @frame
        jsr start_thrust
        jmp @frame
@a2     cmp #HS_THRUST
        bne @a3
        jsr thrust_hits
        dec htim
        bne @frame
        lda #HS_READY
        sta hst
        lda #T_READY
        sta htim
        jmp @frame
@a3     cmp #HS_READY
        bne @a5
        lda castreq
        ora bowreq
        beq @a3c
        lda #HS_WALK                    ; sword away, act next frame
        sta hst
        jmp @frame
@a3c    lda fire
        beq @a3b
        jsr set_adir
        jsr start_thrust                ; another thrust, no draw needed
        jmp @frame
@a3b    lda joy
        bne @sheathe                    ; moving off puts the sword away
        dec htim
        bne @frame
@sheathe
        lda #HS_SHEATHE
        sta hst
        lda #T_SHEATHE
        sta htim
        jmp @frame
@a5     cmp #HS_SHEATHE
        beq @a4
        dec htim                        ; casting / shooting pose
        bne @frame
        lda #HS_WALK
        sta hst
        jmp @frame
@a4     dec htim
        bne @frame
        lda #HS_WALK
        sta hst

@frame  lda hst
        beq @iv_wl
        cmp #HS_DRAW
        beq @fr
        cmp #HS_SHEATHE
        beq @fr
        cmp #HS_CAST
        beq @fr
        ldx adir
        lda thr_tab,x
        sta hframe
        rts
@fr     ldx adir
        lda rch_tab,x
        sta hframe
        rts
@iv_wl     lda moving
        beq @stand
        inc animc
        lda animc
        lsr @
        lsr @
        lsr @
        and #3
        tax
        lda walkseq,x
        jmp @fs
@stand  lda #0
        sta animc
@fs     sta tmp
        lda dir
        asl @
        adc dir
        adc tmp
        sta hframe
        rts

; the way she attacks: the stick's way now, else the way it last pointed
; (if that was a diagonal), else the way she faces
set_adir
        ldx joy
        lda joy8,x
        bpl @s
        lda last8
        cmp #4
        bcs @s
        lda dir
@s      sta adir
        rts

start_thrust
        lda #HS_THRUST
        sta hst
        lda #T_THRUST
        sta htim
        lda #0
        sta e_hit
        sta e_hit+1
        sta e_hit+2
        sta bs_hit
        lda #SFX_SWING
        ldx #0
        jmp sfx_play

hero_dead
        dec htim
        beq @respawn
        rts
@respawn
        lda gold                        ; no offering for the shrine: the end
        cmp #10
        bcs @rs
        jmp game_over
@rs     jsr hero_init
        lda cp_xl
        sta hx
        lda cp_xh
        sta hx+1
        lda cp_yl
        sta hy
        lda cp_yh
        sta hy+1
        lda hpmax
        lsr @
        sta hp
        lda manamax
        lsr @
        sta mana
        lda #0
        sta shield_t
        sta castreq
        sta bowreq
        lda #3
        jsr set_dirty
        lda #INV_TIME
        sta hinv
        lda gold                        ; the shrine's offering: a quarter of
        lsr @                           ;  her gold, 10 at the least
        lsr @
        cmp #10
        bcs @q
        lda #10
@q      sta tmp
        lda gold
        sec
        sbc tmp
        sta gold
        lda #4
        jsr set_dirty
        lda #MSG_GLOST
        jsr fell_msg
        lda cp_room
        jmp room_enter

hero_to_ent
        lda hx
        sta ex
        lda hx+1
        sta ex+1
        lda hy
        sta ey
        lda hy+1
        sta ey+1
        rts
ent_to_hero
        lda ex
        sta hx
        lda ex+1
        sta hx+1
        lda ey
        sta hy
        lda ey+1
        sta hy+1
        rts

; sword hits: the blade's box against every living skeleton, once per thrust
thrust_hits
        ldx adir
        lda hb_x0,x
        jsr sx_add
        lda px
        sta ra_x0
        lda px+1
        sta ra_x0+1
        ldx adir
        lda hb_x1,x
        jsr sx_add
        lda px
        sta ra_x1
        lda px+1
        sta ra_x1+1
        ldx adir
        lda hb_y0,x
        jsr sy_add
        lda py
        sta ra_y0
        lda py+1
        sta ra_y0+1
        ldx adir
        lda hb_y1,x
        jsr sy_add
        lda py
        sta ra_y1
        lda py+1
        sta ra_y1+1
        ldx #0
@l      stx ei
        lda e_hit,x
        bne @n
        jsr e_hittable
        bcc @n
        ; skeleton box (x+2..x+13, y+2..y+23)
        lda e_xl,x
        clc
        adc #2
        sta rb_x0
        lda e_xh,x
        adc #0
        sta rb_x0+1
        lda e_xl,x
        clc
        adc #13
        sta rb_x1
        lda e_xh,x
        adc #0
        sta rb_x1+1
        ldy e_type,x
        lda e_yl,x
        clc
        adc ty_ytop,y
        sta rb_y0
        lda e_yh,x
        adc #0
        sta rb_y0+1
        lda e_yl,x
        clc
        adc #23
        sta rb_y1
        lda e_yh,x
        adc #0
        sta rb_y1+1
        jsr rect_overlap
        bcc @n
        jsr hit_enemy
@n      ldx ei
        inx
        cpx #MAXE
        bne @l
        lda bs_st
        beq @nob
        jmp ovl_sword
@nob    rts

; C=1 if box A overlaps box B (unsigned 16-bit coordinates, inclusive)
rect_overlap
        lda rb_x1                       ; A.x0 <= B.x1
        cmp ra_x0
        lda rb_x1+1
        sbc ra_x0+1
        bcc @no
        lda ra_x1                       ; B.x0 <= A.x1
        cmp rb_x0
        lda ra_x1+1
        sbc rb_x0+1
        bcc @no
        lda rb_y1
        cmp ra_y0
        lda rb_y1+1
        sbc ra_y0+1
        bcc @no
        lda ra_y1
        cmp rb_y0
        lda ra_y1+1
        sbc rb_y0+1
        bcc @no
        sec
        rts
@no     clc
        rts

; enemy ei takes a sword hit
hit_enemy
        lda adir
        sta hitdir
        lda swdmg
        sta hitdmg
; any hit: damage hitdmg, knock back towards hitdir, spark at the ra box centre
hit_enemy2
        ldx ei
        lda #1
        sta e_hit,x
        lda #0
        sta glanced
        lda h_magic                     ; (no shield turns a spell)
        bne @hit
        jsr e_guarding                  ; a shield turns blows from the front
        bcc @hit
        lda hitdir
        jsr is_front
        bcc @hit
        inc glanced
        jsr ra_spark
        ldx ei                          ; a knight's shield: tell her how
        ldy e_type,x
        lda ty_refl,y
        cmp #2
        bne @clk
        lda kn_hint
        bne @clk
        inc kn_hint
        lda #MSG_BLOCK
        jsr msg_show
@clk    lda #SFX_CLICK
        ldx #1
        jmp sfx_play
@hit    ldx ei
        ldy e_type,x                    ; a knight raises its shield once struck
        lda ty_refl,y
        cmp #2
        bne @hit1
        lda #1
        sta e_grd,x
@hit1   ldx ei
        lda e_hp,x
        sec
        sbc hitdmg
        bcs @ok
        lda #0
@ok     sta e_hp,x
        jsr ra_spark
        jmp he_after

; C=1 if creature ei holds a shield up: crystal guards (refl 1) always but
; frozen; knights (refl 2) once struck, except while swinging and after
e_guarding
        ldx ei
        ldy e_type,x
        lda ty_refl,y
        beq @no
        lda e_st,x
        cmp #ES_FROZEN
        beq @no
        lda ty_refl,y
        cmp #2
        bcc @yes
        lda e_grd,x
        beq @no
        lda e_st,x
        cmp #ES_STRIKE
        bcc @yes
@no     clc
        rts
@yes    sec
        rts

; spark at the overlap: centre of the blade box
ra_spark
        lda ra_x0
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
        jmp spawn_spark

he_after
        jsr hit_stop
        ldx ei
        lda e_hp,x
        bne @hurt
@die    lda #ES_DYING
        sta e_st,x
        lda #T_DYING
        sta e_tm,x
        lda #SFX_SKDIE
        ldx #1
        jmp sfx_play
@hurt   lda e_st,x
        cmp #ES_FROZEN                  ; frozen: takes the damage, stays frozen
        beq @snd
        lda #ES_HURT
        sta e_st,x
        lda #T_HURT
        sta e_tm,x
        lda hitdir
        sta e_kb,x
@snd
        lda #SFX_HIT
        ldx #1
        jmp sfx_play

; skeleton strike landed (A = attacker's facing)
hurt_hero
        ldx hinv
        bne @x
        ldx hst
        cpx #HS_DEAD
        beq @x
        sta hkbdir
        lda #KB_TIME
        sta hkb
        lda #INV_TIME
        sta hinv
        lda #HS_WALK                    ; any attack is interrupted
        sta hst
        lda edmg
        ldx armor                       ; armour takes its share off,
        sec                             ; but every blow does at least 1
        sbc arm_def,x
        beq @one
        bcs @noarm
@one    lda #1
@noarm  ldx shield_t
        beq @full
        lsr @                           ; shielded: half damage
@full   jsr hit_amt                     ; (tmp; a big blow shakes the screen)
        lda hp
        sec
        sbc tmp
        bcs @s
        lda #0
@s      sta hp
        lda #1
        jsr set_dirty
        lda hp
        bne @alive
        lda #HS_DEAD
        sta hst
        lda #T_DEAD
        sta htim
        lda #0
        sta hkb
        lda #SFX_DIE
        ldx #0
        jmp sfx_play
@alive  lda #SFX_HURT
        ldx #0
        jmp sfx_play
@x      rts

; one pixel in the current direction, with corner-sliding assistance
hstep   ldx dir
        lda dxt,x
        sta dxs
        lda dyt,x
        sta dys
        jsr move1
        bcs @slide
        rts
@slide  lda cmask
        bne @s0
        sec                             ; blocked by a creature, not a wall
        rts
@s0     lda dir
        cmp #2
        bcs @sh
        lda cmask
        and #$0A
        bne @sv1
        lda #1
        sta dxs
        lda #0
        sta dys
        jmp move1
@sv1    lda cmask
        and #$05
        bne @blk
        lda #$FF
        sta dxs
        lda #0
        sta dys
        jmp move1
@sh     lda cmask
        and #$0C
        bne @sh1
        lda #0
        sta dxs
        lda #1
        sta dys
        jmp move1
@sh1    lda cmask
        and #$03
        bne @blk
        lda #0
        sta dxs
        lda #$FF
        sta dys
        jmp move1
@blk    sec
        rts

; try_move, then refuse if it would overlap a creature (mover: $FF hero)
move1   lda ex
        sta oex
        lda ex+1
        sta oex+1
        lda ey
        sta oey
        lda ey+1
        sta oey+1
        jsr try_move
        bcs @x
        jsr blocked_by
        bcc @x
        lda oex
        sta ex
        lda oex+1
        sta ex+1
        lda oey
        sta ey
        lda oey+1
        sta ey+1
        lda #0
        sta cmask
        sec
@x      rts

blocked_by
        lda mover
        bmi @hero
        lda hst                         ; a skeleton is blocked by the heroine
        cmp #HS_DEAD
        beq @no
        lda hx
        sta k
        lda hx+1
        sta k+1
        lda hy
        sta t16
        lda hy+1
        sta t16+1
        jmp near
@hero   ldx #0
@l      lda e_st,x
        beq @n
        cmp #ES_DYING
        beq @n
        cmp #ES_NONE
        beq @n
        lda e_xl,x
        sta k
        lda e_xh,x
        sta k+1
        lda e_yl,x
        sta t16
        lda e_yh,x
        sta t16+1
        jsr near
        bcs @yes
@n      inx
        cpx #MAXE
        bne @l
@no     clc
        rts
@yes    sec
        rts

; C=1 if the feet box at (ex,ey) overlaps the one at (k,t16)
near    lda ex
        sec
        sbc k
        sta tmp
        lda ex+1
        sbc k+1
        jsr abs_small
        cmp #10
        bcs @no
        lda ey
        sec
        sbc t16
        sta tmp
        lda ey+1
        sbc t16+1
        jsr abs_small
        cmp #8
        bcs @no
        sec
        rts
@no     clc
        rts

; A = high byte, tmp = low byte of a signed difference -> A = min(255, |v|)
abs_small
        bmi @neg
        bne @big
        lda tmp
        rts
@neg    cmp #$FF
        bne @big
        lda tmp
        eor #$FF
        clc
        adc #1
        beq @big
        rts
@big    lda #255
        rts

; test position (ex+dxs, ey+dys); commit if free.  C=1 blocked by a wall.
; cmask bits: 0 TL, 1 TR, 2 BL, 3 BR
try_move
        ldx #0
        lda dxs
        bpl @p1
        dex
@p1     clc
        adc ex
        sta nx
        txa
        adc ex+1
        sta nx+1
        ldx #0
        lda dys
        bpl @p2
        dex
@p2     clc
        adc ey
        sta ny
        txa
        adc ey+1
        sta ny+1
        lda #0
        sta cmask
        ldx #BOX_X1
        ldy #BOX_Y1
        jsr corner
        rol cmask
        ldx #BOX_X0
        ldy #BOX_Y1
        jsr corner
        rol cmask
        ldx #BOX_X1
        ldy #BOX_Y0
        jsr corner
        rol cmask
        ldx #BOX_X0
        ldy #BOX_Y0
        jsr corner
        rol cmask
        lda cmask
        bne @no
        lda nx
        sta ex
        lda nx+1
        sta ex+1
        lda ny
        sta ey
        lda ny+1
        sta ey+1
        clc
        rts
@no     sec
        rts

corner  txa
        clc
        adc nx
        sta cx
        lda nx+1
        adc #0
        sta cx+1
        tya
        clc
        adc ny
        sta cy
        lda ny+1
        adc #0
        sta cy+1

is_solid
        lda cy+1
        cmp #2
        bcs @sol
        lda cy
        lsr @
        lsr @
        lsr @
        lsr @
        sta tmp
        lda cy+1
        asl @
        asl @
        asl @
        asl @
        ora tmp
        cmp rh
        bcs @sol
        tax
        stx ty_s
        lda cx+1
        cmp #2
        bcs @sol
        lda cx
        lsr @
        lsr @
        lsr @
        lsr @
        sta tmp
        lda cx+1
        asl @
        asl @
        asl @
        asl @
        ora tmp
        cmp rw
        bcs @sol
        tay
        lda maprow_lo,x
        sta mp
        lda maprow_hi,x
        sta mp+1
        lda (mp),y
        tax
        lda #0
        sta sol_w
        lda solid_tab,x
        beq @free
        cmp #2
        bne @wat
        lda cy                          ; column base: only the lower half
        and #$0F
        cmp #8
        rts
@wat    cmp #3                          ; 3 still water, 4 rushing water:
        bcc @sol                        ; walls to walkers, open to projectiles
        ldx sol_p
        beq @sol
        cmp #3
        bne @free
        sty sol_x                       ; still: Frost may freeze it
        lda ty_s
        sta sol_y
        inc sol_w
@free   clc
        rts
@sol    sec
        rts

; ===========================================================================
;  SKELETON WARRIORS
; ===========================================================================
enemies_update
        ldx #0
@l      stx ei
        jsr enemy_one
        ldx ei
        inx
        cpx #MAXE
        bne @l
        rts

enemy_one
        lda e_st,x
        cmp #ES_NONE
        bne @live
        rts
@live   cmp #0
        bne @a
        jmp e_dead
@a      cmp #ES_HURT                    ; the level's own creatures think
        bcs @a2                         ; in its overlay (hurt, frozen and
        ldy e_type,x                    ; dying are the same for all)
        lda ty_ai,y
        cmp #4
        bcc @a1
        jmp ovl_ai
@a1     lda e_st,x
@a2     cmp #ES_IDLE
        bne @b
        jmp e_idle
@b      cmp #ES_CHASE
        bne @c
        jmp e_chase
@c      cmp #ES_WINDUP
        bne @d
        jmp e_windup
@d      cmp #ES_STRIKE
        bne @e
        jmp e_strike
@e      cmp #ES_COOL
        bne @f
        jmp e_cool
@f      cmp #ES_HURT
        bne @fz
        jmp e_hurt
@fz     cmp #ES_FROZEN
        bne @g
        jmp e_frozen
@g      jmp e_dying

; ddx/ddy = heroine - skeleton ; adx/ady = clamped absolute values
e_delta ldx ei
        lda hx
        sec
        sbc e_xl,x
        sta ddx
        sta tmp
        lda hx+1
        sbc e_xh,x
        sta ddx+1
        jsr abs_small
        sta adx
        lda hy
        sec
        sbc e_yl,x
        sta ddy
        sta tmp
        lda hy+1
        sbc e_yh,x
        sta ddy+1
        jsr abs_small
        sta ady
        rts

e_idle  ldy e_type,x                    ; a lurker waits under the water
        lda ty_ai,y
        cmp #3
        bne @nl
        jmp lk_idle
@nl     lda #0
        sta e_an,x
        lda hst
        cmp #HS_DEAD
        beq @x
        jsr e_visible
        bcc @x
        jsr e_delta
        lda adx
        cmp #112
        bcs @x
        lda ady
        cmp #80
        bcs @x
        ldx ei
        lda #ES_CHASE
        sta e_st,x
@x      rts

e_chase ldy e_type,x                    ; behaviour comes with the type
        lda ty_ai,y
        beq @melee
        cmp #1
        bne @bst
        jmp a_chase
@bst    cmp #3
        bne @bs2
        jmp lk_dive                     ; a lurker that was hit (or thawed) dives
@bs2    jmp b_chase
@melee  lda hst
        cmp #HS_DEAD
        bne @alive
        lda #ES_IDLE
        sta e_st,x
        rts
@alive  jsr e_delta
        lda adx
        cmp #176
        bcs @lose
        lda ady
        cmp #128
        bcc @range
@lose   ldx ei
        lda #ES_IDLE
        sta e_st,x
        rts
@range  lda adx                         ; close enough to swing?
        cmp #20
        bcs @v
        lda ady
        cmp #12
        bcs @v
        lda ddx+1
        bmi @fl
        lda #3
        bne @wind
@fl     lda #2
        bne @wind
@v      lda adx
        cmp #12
        bcs @move
        lda ady
        cmp #22
        bcs @move
        lda ddy+1
        bmi @fu
        lda #0
        beq @wind
@fu     lda #1
@wind   jmp e_windgo

@move   jmp e_walk

; walk toward the heroine at this type's speed
e_walk  ldx ei
        ldy e_type,x
        lda e_fr,x
        clc
        adc ty_spdf,y
        sta e_fr,x
        lda ty_spdw,y
        adc #0
        beq @x
        sta e_ns
@ms     jsr e_move1
        dec e_ns
        bne @ms
@x      rts

; one step toward the heroine (main axis first, the other if blocked)
e_move1 ldx ei
        inc e_an,x
        ; main axis = larger distance
        lda adx
        cmp ady
        bcc @vert
        jsr e_dir_h
        jsr e_step
        bcc @x
        lda ady                         ; blocked: try the other axis
        cmp #2
        bcc @x
        jsr e_dir_v
        jmp e_step
@vert   jsr e_dir_v
        jsr e_step
        bcc @x
        lda adx
        cmp #2
        bcc @x
        jsr e_dir_h
        jmp e_step
@x      rts

e_dir_h ldx ei
        lda ddx+1
        bmi @l
        lda #3
        sta e_dir,x
        rts
@l      lda #2
        sta e_dir,x
        rts
e_dir_v ldx ei
        lda ddy+1
        bmi @u
        lda #0
        sta e_dir,x
        rts
@u      lda #1
        sta e_dir,x
        rts

; move skeleton ei one pixel in direction A (or e_dir with e_step)
e_step  ldx ei
        lda e_dir,x
e_stepd tay
        lda dxt,y
        sta dxs
        lda dyt,y
        sta dys
        ldx ei
        stx mover
        lda e_xl,x
        sta ex
        lda e_xh,x
        sta ex+1
        lda e_yl,x
        sta ey
        lda e_yh,x
        sta ey+1
        jsr move1
        php
        ldx ei
        lda ex
        sta e_xl,x
        lda ex+1
        sta e_xh,x
        lda ey
        sta e_yl,x
        lda ey+1
        sta e_yh,x
        plp
        rts

; start the wind-up facing direction A
e_windgo
        ldx ei
        sta e_dir,x
        lda #ES_WINDUP
        sta e_st,x
        ldy e_type,x
        lda ty_wind,y
        sta e_tm,x
        lda #SFX_WARN
        ldx #1
        jmp sfx_play

e_windup
        dec e_tm,x
        bne @x
        ldy e_type,x
        lda ty_ai,y
        beq @melee
        cmp #1
        bne @bst
        jmp a_shoot
@bst    cmp #3
        bne @bs2
        jmp lk_bite
@bs2    jmp b_puff
@melee  lda #ES_STRIKE
        sta e_st,x
        ldy e_type,x
        lda ty_strk,y
        sta e_tm,x
        lda #SFX_SWING
        ldx #1
        jsr sfx_play
@x      rts

e_strike
        ldy e_type,x                    ; a lurker strikes from where it is
        lda ty_ai,y
        cmp #3
        bne @w
        jmp lk_strike
@w      jsr e_step                      ; lunge 2 px per frame
        jsr e_step
        ldx ei
        ldy e_type,x
        lda ty_lunge,y
        beq @two
        jsr e_step                      ; rats: 3
@two    jsr e_delta
        lda adx
        cmp #15
        bcs @nohit
        lda ady
        cmp #17
        bcs @nohit
        ldx ei
        ldy e_type,x
        lda ty_dmg,y
        jsr set_edmg                    ; (a champion hits harder)
        lda e_dir,x
        jsr hurt_hero
        ldx ei                          ; a crawler's bite poisons
        ldy e_type,x
        lda ty_poison,y
        beq @nohit
        jsr poison_hero
@nohit  ldx ei
        dec e_tm,x
        bne @x
        lda #ES_COOL
        sta e_st,x
        ldy e_type,x
        lda ty_cool,y
        sta e_tm,x
@x      rts

e_cool  lda #0
        sta e_an,x
        dec e_tm,x
        bne @x
        lda #ES_CHASE                   ; (a lurker's chase is a dive)
        sta e_st,x
@x      rts

; ---- the lurker (ai 3): waits under the water, rears up beside the bank
; and bites, stays up a while (when it can be hit), then dives again
LK_REACH_X = 40                         ; how near she must come to wake it
LK_REACH_Y = 44
LK_SUBT    = 70                         ; frames under water before it can rise

lk_idle lda e_tm,x
        beq @r
        dec e_tm,x
        rts
@r      lda hst
        cmp #HS_DEAD
        beq @x
        jsr e_visible
        bcc @x
        jsr e_delta
        lda adx
        cmp #LK_REACH_X
        bcs @x
        lda ady
        cmp #LK_REACH_Y
        bcs @x
        lda adx                         ; face her
        cmp ady
        bcc @v
        jsr e_dir_h
        jmp @go
@v      jsr e_dir_v
@go     ldx ei
        lda #6
        sta e_an,x
        lda e_dir,x
        jmp e_windgo
@x      rts

; the wind-up is over: it throws its head at her (the lunge shows for
; LK_STRK frames; the jaws close half way through)
LK_STRK = 12
lk_bite lda #ES_STRIKE
        sta e_st,x
        lda #LK_STRK
        sta e_tm,x
        lda #SFX_SWING
        ldx #1
        jmp sfx_play

lk_strike
        lda e_tm,x
        cmp #LK_STRK/2
        bne @nb
        jsr e_delta                     ; the jaws close: is she in reach?
        lda adx                         ; (the head, thrown 6 px her way)
        cmp #28
        bcs @nb
        lda ady
        cmp #30
        bcs @nb
        ldx ei
        ldy e_type,x
        lda ty_dmg,y
        jsr set_edmg                    ; (a champion hits harder)
        lda e_dir,x
        jsr hurt_hero
@nb     ldx ei
        dec e_tm,x
        bne @x
        lda #ES_COOL
        sta e_st,x
        ldy e_type,x
        lda ty_cool,y
        sta e_tm,x
@x      rts

lk_dive lda #ES_IDLE
        sta e_st,x
        lda #LK_SUBT
        sta e_tm,x
        lda #SFX_FIZZLE
        ldx #1
        jmp sfx_play

; A = the lurker's frame offset: under water 0/1, otherwise reared by facing
lk_frame
        lda e_st,x
        cmp #ES_IDLE
        bne @up
        lda frame
        lsr @
        lsr @
        lsr @
        lsr @
        and #1
        rts
@up     lda e_dir,x
        tay
        lda lk_fdir,y
        sta tmp
        lda frame
        lsr @
        lsr @
        lsr @
        and #1
        ora tmp
        ldy e_type,x
        rts
lk_fdir dta 2, 2, 4, 6

; the lurker's bite sprite (after its 'dead' one), moved 6 px toward her
lk_lunge
        lda e_dir,x
        tay
        lda lk_bdir,y
        ldy e_type,x
        clc
        adc ty_sdead,y
        sta sid
        ldx ei
        ldy e_dir,x
        lda lk_lx,y
        ldx #0
        cmp #$80
        bcc @px
        dex
@px     clc
        adc px
        sta px
        txa
        adc px+1
        sta px+1
        lda lk_ly,y
        ldx #0
        cmp #$80
        bcc @py
        dex
@py     clc
        adc py
        sta py
        txa
        adc py+1
        sta py+1
        ldx ei
        rts
lk_bdir dta 1, 1, 2, 3                  ; bite frames: down/up, left, right
lk_lx   dta 0, 0, $FA, 6
lk_ly   dta 6, $FA, 0, 0

e_hurt  ldy e_type,x                    ; a lurker is not knocked about
        lda ty_ai,y
        cmp #3
        beq @nokb
        lda e_tm,x
        cmp #T_HURT-6
        bcc @nokb
        lda e_kb,x                      ; knocked back 2 px per frame
        jsr e_stepd
        ldx ei
        lda e_kb,x
        jsr e_stepd
        ldx ei
@nokb   dec e_tm,x
        bne @x
        lda #ES_CHASE
        sta e_st,x
@x      rts

e_dying dec e_tm,x
        bne @x
        lda e_sum,x                     ; summoned: gone for good
        beq @r
        lda #0
        sta e_sum,x
        lda #ES_NONE
        sta e_st,x
        rts
@r      jsr drop_roll                   ; it may leave something
        lda #ES_DEAD
        sta e_st,x
        lda lv_respawn
        sta e_tm,x
        lda lv_respawn+1
        sta e_th,x
@x      rts

; wait, then come back at the spawn point while the heroine is out of sight
e_dead  lda e_tm,x
        bne @dl
        lda e_th,x
        beq @try
        dec e_th,x
@dl     dec e_tm,x
        rts
@try    lda hx
        sec
        sbc e_sxl,x
        sta tmp
        lda hx+1
        sbc e_sxh,x
        jsr abs_small
        cmp #176
        bcs @go
        ldx ei
        lda hy
        sec
        sbc e_syl,x
        sta tmp
        lda hy+1
        sbc e_syh,x
        jsr abs_small
        cmp #112
        bcs @go
        ldx ei
        lda #60                         ; still in view: check again later
        sta e_tm,x
        rts
@go     ldx ei
        jmp enemy_spawn

; ---------------------------------------------------------------------------
;  hit sparks
; ---------------------------------------------------------------------------
spawn_spark
        lda #0
        sta fxid
        lda #8
        sta fxt
        lda #4
        sta fxo
; effect fxid for fxt frames, centred (fxo pixels) on px,py
spawn_fx
        ldx #0
@f      lda sk_t,x
        beq @s
        inx
        cpx #MAXFX
        bne @f
        ldx #0                          ; all busy: reuse the first
@s      lda fxt
        sta sk_t,x
        lda fxid
        sta sk_id,x
        lda px
        sec
        sbc fxo
        sta sk_xl,x
        lda px+1
        sbc #0
        sta sk_xh,x
        lda py
        sec
        sbc fxo
        sta sk_yl,x
        lda py+1
        sbc #0
        sta sk_yh,x
        rts

sparks_update
        ldx #MAXFX-1
@l      lda sk_t,x
        beq @n
        dec sk_t,x
@n      dex
        bpl @l
        rts

; ===========================================================================
;  ROOMS, FOG OF WAR, DOORS, PICKUPS
; ===========================================================================

; forget everything: explored map, opened doors, collected items
game_init
        lda #SWORD_DMG
        sta swdmg
        lda #0
        sta armor
        sta amulet
        sta weapon
        sta h_magic
        sta optprev
        lda #1
        sta spells
        lda #SP_FIRE
        sta cur_spell
        lda #0
        sta shield_t
        sta castreq
        sta bowreq
        sta selprev
        jsr lvs_clear                   ; no level visited yet
        jsr m17_clear
; the parts that belong to the level: checkpoint, explored map, doors, items
level_reset
        lda #0
        sta boss_dead
        sta kn_hint
        sta bs_st
        lda lv_start_room
        sta cp_room
        lda lv_start_x
        sta cp_xl
        lda lv_start_x+1
        sta cp_xh
        lda lv_start_y
        sta cp_yl
        lda lv_start_y+1
        sta cp_yh
        lda #0
        ldx #MAXOBJS-1
@ob     sta obj_flag,x
        dex
        bpl @ob
        ldx #MAXSHRINES-1
@shu    sta sh_used,x
        dex
        bpl @shu
        lda #<VR_EXPA                   ; nothing explored yet (archive in VRAM)
        sta a0
        lda #>VR_EXPA
        sta a1
        lda #^VR_EXPA
        sta a2
        lda lv_expbytes
        sta vxl
        lda lv_expbytes+1
        sta vxl+1
        lda #2
        jsr vr_xfer
        lda #$FF
        sta room
        lda #0
        ldx #MAXDOORS-1
@d      sta door_flag,x
        dex
        bpl @d
        ldx #MAXPICKUPS-1
@p      sta taken,x
        dex
        bpl @p
        rts

; enter room A with the heroine already placed (hx, hy, dir)
room_enter
        pha
        jsr exp_save                    ; keep what she saw in the room she left
        pla
        sta room
        lda #1                          ; (arriving on a stair: step off first)
        sta stairs_done
        lda #0
        sta pk_full
        sta amb_on                      ; (an ambush seals again if not won)
        sta drp_t                       ; drops are left behind
        sta drp_t+1
        sta mus_mv                      ; hush while the room is built (no
        sta mus_bv                      ; note left hanging through the load)
        jsr mus_silence
        jsr sfx_init
        jsr blit_wait
        ldy #VB_VIDEO_CONTROL           ; black while the room is built
        lda #0
        sta (vbx),y
        ldx room
        lda room_w,x
        sta rw
        lda room_h,x
        sta rh
        lda rw                          ; camera limits
        sec
        sbc #VIEW_W/16
        asl @
        asl @
        asl @
        asl @
        sta maxcx
        lda rh
        sec
        sbc #VIEW_H/16
        asl @
        asl @
        asl @
        asl @
        sec
        sbc #VIEW_H-(VIEW_H/16)*16
        sta maxcy
        ; row pointers into the working map, explored and visibility arrays
        lda #<cur_map
        sta bm
        lda #>cur_map
        sta bm+1
        lda #<explored
        sta be
        lda #>explored
        sta be+1
        lda #<visa
        sta bv
        lda #>visa
        sta bv+1
        ldx #0
@rt     lda bm
        sta maprow_lo,x
        lda bm+1
        sta maprow_hi,x
        lda be
        sta exprow_lo,x
        lda be+1
        sta exprow_hi,x
        lda bv
        sta visrow_lo,x
        lda bv+1
        sta visrow_hi,x
        lda bm
        clc
        adc rw
        sta bm
        bcc @r1
        inc bm+1
@r1     lda be
        clc
        adc rw
        sta be
        bcc @r2
        inc be+1
@r2     lda bv
        clc
        adc rw
        sta bv
        bcc @r3
        inc bv+1
@r3     inx
        cpx rh
        bne @rt
        ; working copy of the map and what she has explored here
        jsr room_bytes
        ldx room
        lda room_mv0,x
        sta a0
        lda room_mv1,x
        sta a1
        lda room_mv2,x
        sta a2
        lda #<cur_map
        sta t16
        lda #>cur_map
        sta t16+1
        lda #0
        jsr vr_xfer
        jsr exp_load
        ; nothing visible yet
        lda #0
        tax
@cv     sta visa,x
        sta visa+256,x
        sta visa+384,x
        inx
        bne @cv
        lda #1
        sta stamp
        lda #0
        sta sk_t+2
        sta sk_t+3
        sta p_t
        sta p_t+1
        sta p_t+2
        sta p_t+3
        sta nold
        sta lhalf
        sta oldpend
        sta vstage
        sta fq_h
        sta fq_t
        sta pv_n
        sta sk_t
        sta sk_t+1
        sta hlready
        sta fogskip
        ; doors opened on an earlier visit stay open
        ldx room
        lda dr_first,x
        sta tmp
        lda dr_first+1,x
        sta tmp2
@dl     ldx tmp
        cpx tmp2
        bcs @dd
        lda door_flag,x
        beq @dn
        ldy dr_ty,x
        lda maprow_lo,y
        sta mp
        lda maprow_hi,y
        sta mp+1
        ldy dr_tx,x
        lda door_flag,x
        cmp #2
        beq @drev
        lda dr_open,x
        jmp @dset
@drev   lda dr_rev,x
@dset   sta (mp),y
@dn     inc tmp
        jmp @dl
@dd     ldx room                        ; braziers / crystals already lit
        lda ob_first,x
        sta tmp
        lda ob_first+1,x
        sta tmp2
@ol     ldx tmp
        cpx tmp2
        bcs @od
        lda obj_flag,x
        beq @on
        ldy ob_ty,x
        lda maprow_lo,y
        sta mp
        lda maprow_hi,y
        sta mp+1
        ldy ob_tx,x
        lda ob_lit,x
        sta (mp),y
@on     inc tmp
        jmp @ol
@od     lda #0                          ; spore clouds stay behind
        sta ice_n                       ; (and any ice melted away)
        sta wmsg
        ldx #MAXCL-1
@cl     sta cl_t,x
        dex
        bpl @cl
        jsr enemies_load
        lda #0                          ; this level's boss lives here?
        sta bs_st
        lda room
        cmp lv_boss_room
        bne @nob
        jsr ovl_enter
@nob    lda lv_hooks
        beq @noh
        jsr ovl_room
@noh    jsr vis_prep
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
        jsr cam_update
        lda #1
        sta vpend
        rts

; ftx, fty = tile under the middle of the heroine's feet
hero_tile
        lda hx
        clc
        adc #8
        sta t16
        lda hx+1
        adc #0
        tax
        lda t16
        jsr shr4
        sta ftx
        lda hy
        clc
        adc #20
        sta t16
        lda hy+1
        adc #0
        tax
        lda t16
        jsr shr4
        sta fty
        rts

; ---- batched blit lists in VRAM bank 0 at $100..$3FF ------------------------
bat_init
        jsr blit_wait                   ; (never write a list the blitter is reading)
        lda #<(WIN+$100)
        sta bp
        lda #>(WIN+$100)
        sta bp+1
        lda #0
        sta nb
        rts
bat_check
        lda nb
        cmp #32
        bcc @x
        jsr bat_end
        jmp bat_init
@x      rts
bat_end lda nb
        beq @x
        jsr end_list
        lda #>VR_BCB
        jsr blit_go
        jmp blit_wait
@x      rts

clear_buffers
        jsr bat_init
        ldx #BCB_SIZE-1
@t      lda bcb_clear,x
        sta bcbt,x
        dex
        bpl @t
        ldx #0
@l      lda clr_mid,x
        sta bcbt+BCB_DST+1
        lda clr_hi,x
        sta bcbt+BCB_DST+2
        lda #0
        sta bcbt+BCB_DST
        stx tmp2
        jsr emit
        inc nb
        ldx tmp2
        inx
        cpx #4
        bne @l
        jmp bat_end
clr_mid dta >VR_CLEAN, >(VR_CLEAN+160*STEP), >VR_DISP, >(VR_DISP+160*STEP)
clr_hi  dta ^VR_CLEAN, ^(VR_CLEAN+160*STEP), ^VR_DISP, ^(VR_DISP+160*STEP)

; tiles seen on an earlier visit appear dimmed
draw_explored
        jsr bat_init
        lda #0
        sta ty_
@row    ldx ty_
        lda exprow_lo,x
        sta be
        lda exprow_hi,x
        sta be+1
        lda maprow_lo,x
        sta bm
        lda maprow_hi,x
        sta bm+1
        lda #0
        sta tx_
@col    ldy tx_
        lda (be),y
        beq @n
        lda (bm),y
        sta tcur
        lda #$80
        sta fogx
        jsr fog_tile_pair
        jsr bat_check
@n      inc tx_
        lda tx_
        cmp rw
        bne @col
        inc ty_
        lda ty_
        cmp rh
        bne @row
        jmp bat_end

; a0..a2 = bitmap address (base bank A) of tile (tx_, ty_)
tile_dst
        sta tmp2
        ldx tx_
        ldy ty_
        lda col_lo,x
        sta a0
        lda col_mid,x
        ora row_mid,y
        sta a1
        lda row_hi,y
        clc
        adc tmp2
        sta a2
        rts

; tile tcur (xor fogx: $00 normal, $80 dimmed) into both room bitmaps
fog_tile_pair
        lda #^VR_CLEAN
        jsr tile_dst
        jsr emit_tile
        lda #^VR_DISP
        jsr tile_dst

; write one tile BCB at bp
emit_tile
        ldy #0
        tya
        sta (bp),y                      ; src lo
        iny
        lda tcur
        sta (bp),y
        iny
        lda #^VR_TILES
        sta (bp),y
        iny
        lda #16
        sta (bp),y
        iny
        lda #0
        sta (bp),y
        iny
        lda #1
        sta (bp),y
        iny
        lda a0
        sta (bp),y
        iny
        lda a1
        sta (bp),y
        iny
        lda a2
        sta (bp),y
        iny
        lda #<STEP
        sta (bp),y
        iny
        lda #>STEP
        sta (bp),y
        iny
        lda #1
        sta (bp),y
        iny
        lda #15
        sta (bp),y
        iny
        lda #0
        sta (bp),y
        iny
        lda #15
        sta (bp),y
        iny
        lda #$FF
        sta (bp),y
        iny
        lda fogx
        sta (bp),y
        iny
        lda #0
        sta (bp),y
        iny
        sta (bp),y
        iny
        sta (bp),y
        iny
        lda #BM_COPY|BM_NEXT
        sta (bp),y
        lda bp
        sta lastbp
        clc
        adc #BCB_SIZE
        sta bp
        lda bp+1
        sta lastbp+1
        adc #0
        sta bp+1
        inc nb
        rts

; ---- visibility ---------------------------------------------------------------
; map offset of every visibility step for this room's width
vis_prep
        ldx #0
@l      lda vis_dy,x
        sta tmp
        bpl @pos
        eor #$FF
        clc
        adc #1
@pos    tay                             ; |dy| * width, 16 bits (8 * 32 = 256)
        lda #0
        sta t16
        sta t16+1
        cpy #0
        beq @md
@ml     lda t16
        clc
        adc rw
        sta t16
        bcc @mn
        inc t16+1
@mn     dey
        bne @ml
@md     lda tmp
        bpl @sp
        lda #0
        sec
        sbc t16
        sta t16
        lda #0
        sbc t16+1
        sta t16+1
@sp     ldy #0
        lda vis_dx,x
        bpl @dp
        dey
@dp     clc
        adc t16
        sta voff_lo,x
        tya
        adc t16+1
        sta voff_hi,x
        inx
        cpx #NVIS
        bne @l
        rts

; what can she see from (ftx, fty)?  Worked out over two frames (each tile only
; depends on tiles nearer to her), then vis_oldpass dims what dropped out of
; sight on a third.  Newly seen tiles are drawn in full colour and explored.
vis_recompute
        inc stamp
        bne @ok
        lda #0                          ; stamp wrapped: start the counter again
        tax
@cv     sta visa,x
        sta visa+256,x
        sta visa+384,x
        inx
        bne @cv
        lda #2
        sta stamp
@ok     lda stamp
        sec
        sbc #1
        sta pstamp
        ldx fty
        lda maprow_lo,x
        clc
        adc ftx
        sta vbm
        lda maprow_hi,x
        adc #0
        sta vbm+1
        lda exprow_lo,x
        clc
        adc ftx
        sta vbe
        lda exprow_hi,x
        adc #0
        sta vbe+1
        lda lhalf                       ; the new list goes into the other buffer
        eor #1
        tax
        lda lk_lo,x
        sta lw
        lda lk_hi,x
        sta lw+1
        lda ftx
        sta list_ftx,x
        lda fty
        sta list_fty,x
        lda #0
        sta wi
        lda #0
        ldx #VIS_PSZ
        jsr vis_part
        lda #1
        sta vstage
        rts

; the next part of the work, one per frame
vis_finish
        lda vstage
        tax
        lda vp_start,x
        pha
        lda vp_end,x
        tax
        pla
        jsr vis_part
        inc vstage
        lda vstage
        cmp #VIS_PARTS
        bne @x
        lda #0
        sta vstage
        lda #1
        sta oldpend
@x      rts
vp_start dta 0, VIS_PSZ, VIS_PSZ*2, VIS_PSZ*3
vp_end   dta VIS_PSZ, VIS_PSZ*2, VIS_PSZ*3, NVIS
lk_lo   dta <lk0, <lk1
lk_hi   dta >lk0, >lk1

; visibility steps A..X-1
vis_part
        stx vend
        tax
        lda vbm
        sta bm
        lda vbm+1
        sta bm+1
        lda lhalf
        eor #1
        tay
        lda lk_lo,y
        sta lw
        lda lk_hi,y
        sta lw+1
@k      lda blind_t+1                   ; blinded: nothing past 2 tiles
        ora blind_t
        beq @kk
        cpx #NVIS_B
        bcs @nz
@kk     lda ftx
        clc
        adc vis_dx,x
        cmp rw
        bcs @nz
        lda fty
        clc
        adc vis_dy,x
        cmp rh
        bcs @nz
        ldy vis_par,x
        cpy #$FF                        ; the heroine's own tile (not bmi:
        beq @yes                        ; parents above 127 are real tiles)
        lda vt,y                        ; parent seen and see-through?
        beq @nz
        lda vis_fl,x                    ; stricter: second parent, corners
        beq @yes
        lsr @
        bcc @nd2
        ldy vis_p2,x
        lda vt,y
        beq @nz
@nd2    lda vis_fl,x
        and #2
        beq @yes
        ldy vis_da,x
        lda vt,y
        bne @yes
        ldy vis_db,x
        lda vt,y
        bne @yes
@nz     lda #0
        sta vt,x
        jmp @next
@yes    lda bm
        clc
        adc voff_lo,x
        sta mp
        lda bm+1
        adc voff_hi,x
        sta mp+1
        ldy #0
        lda (mp),y
        tay
        lda opaque_tab,y
        cpx #NVIS_IN                    ; outer ring: walls in sight,
        bcc @in                         ; floor only remembered (dim)
        cmp #0
        bne @in
        jmp @ring
@in     eor #1
        sta vt,x
        lda mp+1                        ; same offset in the visibility array
        clc
        adc #>(visa-cur_map)
        sta mp+1
        ldy #0
        lda (mp),y
        cmp pstamp
        bne @new
        lda stamp
        sta (mp),y
        ldy wi
        txa
        sta (lw),y
        inc wi
        jmp @next
@no     lda #0
        sta vt,x
        jmp @next
@new    lda stamp                       ; newly seen: explored + full colour
        sta (mp),y
        ldy wi
        txa
        sta (lw),y
        inc wi
        lda vbe
        clc
        adc voff_lo,x
        sta mp
        lda vbe+1
        adc voff_hi,x
        sta mp+1
        lda #1
        ldy #0
        sta (mp),y
        lda ftx
        clc
        adc vis_dx,x
        sta tx_
        lda fty
        clc
        adc vis_dy,x
        sta ty_
        lda #0
        jsr fog_push
@next   inx
        cpx vend
        beq @x
        jmp @k
@x      rts
@ring   lda #0                          ; edge of the light: not in sight,
        sta vt,x                        ; but now known and drawn dimmed
        lda vbe
        clc
        adc voff_lo,x
        sta mp
        lda vbe+1
        adc voff_hi,x
        sta mp+1
        ldy #0
        lda (mp),y
        bne @next
        lda #1
        sta (mp),y
        lda ftx
        clc
        adc vis_dx,x
        sta tx_
        lda fty
        clc
        adc vis_dy,x
        sta ty_
        lda #$80
        jsr fog_push
        jmp @next

; tiles in the previous list that are no longer seen get dimmed (two frames:
; oldpend 1 = first half of the list, 2 = second half and swap the lists)
vis_oldpass
        lda nold
        lsr @
        sta ohalf
        ldx #0
        lda oldpend
        cmp #1
        beq @first
        ldx ohalf                       ; second half
        lda nold
        sta ohalf
        lda #0
        sta oldpend
        jmp @go
@first  lda #2
        sta oldpend
@go     stx kk
        ldx lhalf
        lda list_ftx,x
        sta oftx
        lda list_fty,x
        sta ofty
        lda lk_lo,x
        sta lr
        lda lk_hi,x
        sta lr+1
        ldx kk
@o      cpx ohalf
        bcs @od
        stx kk
        txa
        tay
        lda (lr),y
        tay
        lda ofty
        clc
        adc vis_dy,y
        sta ty_
        lda oftx
        clc
        adc vis_dx,y
        sta tx_
        ldy ty_
        lda visrow_lo,y
        sta mp
        lda visrow_hi,y
        sta mp+1
        ldy tx_
        lda (mp),y
        cmp stamp
        beq @on
        lda #$80
        jsr fog_push
@on     ldx kk
        inx
        jmp @o
@od     lda oldpend
        beq @swap
        rts
@swap   lda lhalf                       ; the new list becomes the old one
        eor #1
        sta lhalf
        lda wi
        sta nold
        rts

; queue tile (tx_, ty_) to be redrawn; A = $00 full colour, $80 dimmed
fog_push
        ldy fq_t
        sta fq_m,y
        lda tx_
        sta fq_x,y
        lda ty_
        sta fq_y,y
        inc fq_t
        rts

; take one queued tile -> tcur, fogx, tx_, ty_ ; Z=1 if the queue is empty
fog_pop ldy fq_h
        cpy fq_t
        beq @x
        lda fq_x,y
        sta tx_
        lda fq_y,y
        sta ty_
        lda fq_m,y
        sta fogx
        inc fq_h
        ldx ty_
        lda maprow_lo,x
        sta mp
        lda maprow_hi,x
        sta mp+1
        ldy tx_
        lda (mp),y
        sta tcur
        lda #1                          ; Z=0
@x      rts

; a few queued tiles per frame, into the frame's blit list
fog_emit
        lda fogskip
        beq @go
        lda #0
        sta fogskip
        rts
@go     lda #FOG_BUDGET             ; fewer fog tiles when many sprites are out
        sec
        sbc sp_n
        bcc @two
        cmp #2
        bcs @set
@two    lda #2
@set    sta cnt
@l      jsr fog_pop
        beq @x
        jsr fog_tile_pair
        dec cnt
        bne @l
@x      rts

; everything queued, right now (room entry, screen off)
fog_flush
        jsr bat_init
@l      jsr fog_pop
        beq @x
        jsr fog_tile_pair
        jsr bat_check
        jmp @l
@x      jmp bat_end

; ---- walking around -----------------------------------------------------------
tile_check
        lda vstage                      ; second half of a sight update
        beq @nv2
        jsr vis_finish
        lda #1
        sta fogskip
        sta busy
        rts
@nv2    lda oldpend
        beq @np
        jsr vis_oldpass
        lda #1
        sta fogskip
        sta busy
        rts                             ; never with a new sight update
@np     jsr hero_tile
        lda ftx
        cmp lftx
        bne @ch
        lda fty
        cmp lfty
        beq @x
@ch     lda ftx
        sta lftx
        lda fty
        sta lfty
        lda #0
        sta lvchg
        jsr stairs_check
        lda lvchg                       ; went down to a new level: done here
        beq @nlv
        rts
@nlv    ldx room                        ; stepped onto an exit?
        lda ex_first,x
        sta tmp
        lda ex_first+1,x
        sta tmp2
@e      ldx tmp
        cpx tmp2
        bcs @nv
        lda ex_tx,x
        cmp ftx
        bne @en
        lda ex_ty,x
        cmp fty
        bne @en
        lda ex_hxl,x
        sta hx
        lda ex_hxh,x
        sta hx+1
        lda ex_hyl,x
        sta hy
        lda ex_hyh,x
        sta hy+1
        lda ex_dir,x
        sta dir
        lda #HS_WALK
        sta hst
        lda #0
        sta hkb
        lda ex_room,x
        jmp room_enter
@en     inc tmp
        jmp @e
@nv     jsr vis_recompute
        lda #1                          ; that was a busy frame: no fog blits
        sta fogskip
        sta busy
@x      rts

; she walked into something: open it if it is a door
try_door
        ldx dir
        lda probe_x,x
        jsr sx_add
        ldx dir
        lda probe_y,x
        jsr sy_add
        lda px
        ldx px+1
        jsr shr4
        sta tx_
        lda py
        ldx py+1
        jsr shr4
        sta ty_
        ldx room
        lda dr_first,x
        sta tmp
        lda dr_first+1,x
        sta tmp2
@l      ldx tmp
        cpx tmp2
        bcc @in
        jmp @x
@in     lda dr_tx,x
        cmp tx_
        bne @n
        lda dr_ty,x
        cmp ty_
        bne @n
        lda door_flag,x
        cmp #1
        beq @x                          ; already open
        lda dr_kind,x
        beq @open
        cmp #2
        bne @nsec
        lda door_flag,x                 ; secret wall: only once revealed
        beq @x
        jmp @open
@nsec   cmp #4                          ; raised drawbridge: nothing to say
        beq @x
        cmp #3
        bne @gate
        lda door_cd                     ; sealed gate: a hint
        bne @x
        lda #40
        sta door_cd
        lda #MSG_SEALED
        jsr msg_show
        lda #SFX_LOCKED
        ldx #0
        jmp sfx_play
@gate   lda keys                        ; locked gate
        beq @locked
        dec keys
        lda #4
        jsr set_dirty
        ldx tmp
        jsr open_door
        lda #MSG_UNLOCK
        jsr msg_show
        lda #SFX_UNLOCK
        ldx #0
        jmp sfx_play
@locked lda door_cd
        bne @x
        lda #40
        sta door_cd
        lda #MSG_LOCKED
        jsr msg_show
        lda #SFX_LOCKED
        ldx #0
        jmp sfx_play
@open   ldx tmp
        jsr open_door
        lda #SFX_DOOR
        ldx #0
        jmp sfx_play
@n      inc tmp
        jmp @l
@x      jsr try_water
        lda lv_hooks                    ; the level's own things (mine carts)
        beq @nh
        jsr ovl_bump
@nh     jsr try_block
        jsr try_lever
        jmp try_shrine

; door X opens for good
open_door
        lda #1
open_door_as                            ; A = new state (1 open, 2 revealed)
        sta door_flag,x
        ldy dr_ty,x
        sty ty_
        lda maprow_lo,y
        sta mp
        lda maprow_hi,y
        sta mp+1
        ldy dr_tx,x
        sty tx_
        lda door_flag,x
        cmp #2
        beq @rev
        lda dr_open,x
        jmp @set
@rev    lda dr_rev,x
@set    sta (mp),y
        lda #0
        jsr fog_push
        lda #$FF                        ; recheck what she can see next frame
        sta lftx
        rts

pickup_sprites
        ldx room
        lda pk_first,x
        sta pk_i
        lda pk_first+1,x
        sta pk_e
@l      ldx pk_i
        cpx pk_e
        bcs @x
        lda taken,x
        bne @n
        lda pk_type,x                   ; a reward not yet won: not there
        cmp #6
        bne @vis
        jsr room_won
        beq @n
@vis    lda pk_tx,x
        sta tx_
        lda pk_ty,x
        sta ty_
        tay
        lda visrow_lo,y
        sta mp
        lda visrow_hi,y
        sta mp+1
        ldy tx_
        lda (mp),y
        cmp stamp
        bne @n
        lda pk_type,x
        clc
        adc #SPR_PICK
        cmp #SPR_PICK+6                 ; equipment: one picture each
        bcc @ps
        adc pk_arg,x
        sbc #0
@ps     sta sid
        jsr tile_xy
        lda py
        clc
        adc #15
        sta fy
        lda py+1
        adc #0
        sta fy+1
        lda #0
        sta smode
        jsr add_sprite
@n      inc pk_i
        jmp @l
@x      rts

; C=1 if the tile under creature X's feet is in sight (X preserved)
e_visible
        lda e_xl,x
        clc
        adc #8
        sta tmp
        lda e_xh,x
        adc #0
        sta tmp2
        lsr tmp2
        ror tmp
        lsr tmp2
        ror tmp
        lsr tmp2
        ror tmp
        lsr tmp2
        ror tmp
        lda tmp
        pha
        lda e_yl,x
        clc
        adc #20
        sta tmp
        lda e_yh,x
        adc #0
        sta tmp2
        lsr tmp2
        ror tmp
        lsr tmp2
        ror tmp
        lsr tmp2
        ror tmp
        lsr tmp2
        ror tmp
        ldy tmp
        cpy rh
        bcs @nop
        lda visrow_lo,y
        sta mp
        lda visrow_hi,y
        sta mp+1
        pla
        tay
        cpy rw
        bcs @no
        lda (mp),y
        cmp stamp
        bne @no
        sec
        rts
@nop    pla
@no     clc
        rts

; ===========================================================================
;  AUTOMAP (M): every explored tile of every room at 4x4 pixels
; ===========================================================================
map_screen
        lda #0
        sta mapreq
        jsr scr_flush
        jsr exp_save
        jsr sfx_init
        jsr blit_wait
        lda #0                          ; show the top-left of the display bitmap
        sta WIN+xdl_ov1
        sta WIN+xdl_ov1+1
        lda #^VR_DISP
        sta WIN+xdl_ov1+2
        jsr bat_init
        ldx #BCB_SIZE-1
@t      lda bcb_mfill,x
        sta bcbt,x
        dex
        bpl @t
        lda #<(VIEW_W-1)                ; background
        sta bcbt+BCB_W
        lda #>(VIEW_W-1)
        sta bcbt+BCB_W+1
        lda #VIEW_H-1
        sta bcbt+BCB_H
        lda #MAPC_BG
        sta bcbt+BCB_XOR
        lda #<VR_DISP
        sta bcbt+BCB_DST
        lda #>VR_DISP
        sta bcbt+BCB_DST+1
        lda #^VR_DISP
        sta bcbt+BCB_DST+2
        jsr emit
        inc nb
        lda #1                          ; 2 x 2 pixels per tile
        sta bcbt+BCB_H
        lda #0
        sta mr
@room   ldx mr
        lda room_w,x
        sta mw
        lda room_h,x
        sta mh
        jsr map_stage                   ; this room's map + explored into RAM
        ldx mr
        lda #<map_tmp
        sta bm
        lda #>map_tmp
        sta bm+1
        lda #<exp_tmp
        sta be
        lda #>exp_tmp
        sta be+1
        lda room_mx_lo,x
        sta mxl
        lda room_mx_hi,x
        sta mxh
        lda room_my,x
        sta myy
        lda #0
        sta ty_
@row    lda #0
        sta tx_
        sta runc
@col    ldy tx_
        lda (be),y
        beq @c0
        lda (bm),y
        tax
        lda mapclass,x
        cmp #7
        beq @door
        cmp #3
        bcc @cl
        cmp #5
        bcs @cl
@door
        pha                             ; door or gate: opened ones show as floor
        jsr door_at
        pla
        bcc @cl
        lda door_flag,x
        beq @closed
        cmp #2
        beq @srev
        lda #1
        bne @cl
@srev   lda #8                          ; revealed secret
        bne @cl
@closed lda dr_kind,x
        tay
        lda kind_class,y
@cl     tax
        lda mcol,x
        jmp @cc
@c0     lda #0
@cc     cmp runc
        beq @same
        pha
        jsr run_flush
        pla
        sta runc
        lda tx_
        sta runx
@same   inc tx_
        lda tx_
        cmp mw
        bne @col
        jsr run_flush
        lda bm
        clc
        adc mw
        sta bm
        bcc @b1
        inc bm+1
@b1     lda be
        clc
        adc mw
        sta be
        bcc @b2
        inc be+1
@b2     inc ty_
        lda ty_
        cmp mh
        beq @rd
        jmp @row
@rd     inc mr
        lda mr
        cmp lv_nrooms
        beq @drawn
        jmp @room
@drawn  jsr bat_end
        jsr map_title                   ; the level's name, its pages found
        lda #0
        sta blink
@wait   jsr wait_safe
        jsr flame_anim
        jsr mus_update
        lda blink
        and #15
        bne @nb
        jsr map_marker
@nb     inc blink
        jsr map_tick                    ; (the message bar: name / pages)
        jsr read_input
        lda quit
        bne @close
        lda fire
        bne @close
        lda mapreq
        beq @wait
@close  jmp scr_close

; a banner list still waiting at $100 must run before the list is reused
scr_flush
        lda mready
        beq @x
        jsr blit_wait
        lda #>VR_BCB
        jsr blit_go
        jsr blit_wait
        lda #0
        sta mready
@x      rts

; leave a full-view screen (map, inventory): put the room back
scr_close
        lda #0
        sta mapreq
        sta invreq
        sta castreq
        sta fire
        jsr bat_init
        ldx #BCB_SIZE-1
@ct     lda bcb_copy_room,x
        sta bcbt,x
        dex
        bpl @ct
        jsr emit
        inc nb
        lda #<(VR_CLEAN+160*STEP)
        sta bcbt+BCB_SRC
        lda #>(VR_CLEAN+160*STEP)
        sta bcbt+BCB_SRC+1
        lda #^(VR_CLEAN+160*STEP)
        sta bcbt+BCB_SRC+2
        lda #<(VR_DISP+160*STEP)
        sta bcbt+BCB_DST
        lda #>(VR_DISP+160*STEP)
        sta bcbt+BCB_DST+1
        lda #^(VR_DISP+160*STEP)
        sta bcbt+BCB_DST+2
        jsr emit
        inc nb
        jsr bat_end
        lda #0
        sta pv_n
        rts

; ===========================================================================
;  THE TITLE SCREEN: Kira at the crypt mouth (parked in VR_CLEAN at boot, its
;  palette after it), the whole 320 x 200 view; fire starts
; ===========================================================================
title_screen
        jsr blit_wait
        ldy #VB_VIDEO_CONTROL
        lda #0
        sta (vbx),y
        lda #<(VR_CLEAN+64000)          ; its colours
        sta a0
        lda #>(VR_CLEAN+64000)
        sta a1
        lda #^(VR_CLEAN+64000)
        sta a2
        lda #<exp_tmp
        sta t16
        lda #>exp_tmp
        sta t16+1
        lda #0
        sta vxl
        lda #3
        sta vxl+1
        lda #0
        jsr vr_xfer                     ; (map_tmp holds the opening page)
        lda #<exp_tmp
        sta src
        lda #>exp_tmp
        sta src+1
        jsr pal_src
        jsr bat_init                    ; the picture into the display bitmap
        ldx #BCB_SIZE-1
@t      lda bcb_title,x
        sta bcbt,x
        dex
        bpl @t
        jsr emit
        inc nb
        jsr bat_end
        jsr blit_wait
        lda #0                          ; the view: its top-left, 200 lines
        sta WIN+xdl_ov1
        sta WIN+xdl_ov1+1
        lda #^VR_DISP
        sta WIN+xdl_ov1+2
        lda #<(VR_DISP+VIEW_H*STEP)     ; (the panel's lines go on down it)
        sta WIN+xdl_pan
        lda #>(VR_DISP+VIEW_H*STEP)
        sta WIN+xdl_pan+1
        lda #^(VR_DISP+VIEW_H*STEP)
        sta WIN+xdl_pan+2
        lda #<STEP
        sta WIN+xdl_pan+3
        lda #>STEP
        sta WIN+xdl_pan+4
        ldy #VB_VIDEO_CONTROL
        lda #VC_XDL_ENABLED|VC_NO_TRANS
        sta (vbx),y
        lda #0
        sta fire
        sta tt_n
@w      jsr wait_safe
        jsr mus_update
        inc tt_n                        ; the prompt blinks
        lda tt_n
        and #31
        bne @nb
        jsr tt_blink
@nb     jsr read_input
        jsr tt_diff                     ; left / right: Normal or Hard
        lda fire
        beq @w
        jsr blit_wait                   ; back to the game's view and colours
        ldy #VB_VIDEO_CONTROL
        lda #0
        sta (vbx),y
        lda #<VR_PANEL
        sta WIN+xdl_pan
        lda #>VR_PANEL
        sta WIN+xdl_pan+1
        lda #^VR_PANEL
        sta WIN+xdl_pan+2
        lda #<320
        sta WIN+xdl_pan+3
        lda #>320
        sta WIN+xdl_pan+4
        jsr pal_init
        lda #SFX_SHRINE
        ldx #0
        jmp sfx_play

; the prompt's four colours: gold, or gone
tt_blink
        ldy #VB_PSEL
        lda #1
        sta (vbx),y
        ldy #VB_CSEL
        lda #TP_P
        sta (vbx),y
        ldx #0
@l      lda tt_n
        and #32
        beq @on
        lda #0
        beq @c
@on     lda tp_gold,x
@c      ldy #VB_CR
        sta (vbx),y
        lda tt_n
        and #32
        beq @on2
        lda #0
        beq @c2
@on2    lda tp_gold+1,x
@c2     ldy #VB_CG
        sta (vbx),y
        lda tt_n
        and #32
        beq @on3
        lda #0
        beq @c3
@on3    lda tp_gold+2,x
@c3     ldy #VB_CB
        sta (vbx),y
        inx
        inx
        inx
        cpx #12
        bne @l
        rts

bcb_title                               ; 320 x 200, packed -> the display bitmap
        dta b(<VR_CLEAN), b(>VR_CLEAN), b(^VR_CLEAN), a(320), 1
        dta b(<VR_DISP), b(>VR_DISP), b(^VR_DISP), a(STEP), 1
        dta a(319), 199, $FF, 0, 0, 0, 0, BM_COPY|BM_NEXT

; ===========================================================================
;  INVENTORY (I): equipment, items and spells over the dungeon view
; ===========================================================================
IV_L = 10                               ; left column icon x
IV_R = 172                              ; right column icon x

inv_screen
        lda #0
        sta invreq
        jsr scr_flush
        jsr sfx_init
        jsr blit_wait
        lda #0
        sta WIN+xdl_ov1
        sta WIN+xdl_ov1+1
        lda #^VR_DISP
        sta WIN+xdl_ov1+2
        jsr bat_init
        ldx #0                          ; frame, panel, rules
@r      stx ob_i
        lda iv_rx,x
        sta px
        lda iv_rxh,x
        sta px+1
        lda iv_ry,x
        sta py
        lda iv_rw,x
        sta iv_wl
        lda iv_rwh,x
        sta iv_wh
        lda iv_rh,x
        sta mh
        lda iv_rc,x
        jsr iv_rect
        ldx ob_i
        inx
        cpx #IV_NRECT
        bne @r
        ldx cur_spell                   ; highlight behind the chosen spell
        lda spells
        and bitv,x
        beq @nosel
        lda #<(IV_R-2)
        sta px
        lda #0
        sta px+1
        lda iv_spy,x
        sec
        sbc #2
        sta py
        lda #19
        sta iv_wl
        lda #0
        sta iv_wh
        lda #19
        sta mh
        lda #COL_UI4
        jsr iv_rect
@nosel  ldx #0                          ; fixed labels
@l      stx ob_i
        lda iv_tx,x
        sta px
        lda iv_txh,x
        sta px+1
        lda iv_ty,x
        sta py
        lda iv_tid,x
        jsr iv_text
        ldx ob_i
        inx
        cpx #IV_NTEXT
        bne @l
; --- weapons
        ldy #SPR_WICON
        lda #24
        jsr iv_icon_l
        lda #ITX_IRON
        ldx swdmg
        cpx #STEEL_DMG
        bcc @iron
        lda #ITX_STEEL
        cpx #SILVER_DMG
        bcc @iron
        lda #ITX_SILVER
        cpx #RUNIC_DMG
        bcc @iron
        lda #ITX_RUNIC
@iron   ldy #28
        jsr iv_text_l
        lda swdmg
        ldy #28
        jsr iv_num_l
        ldy #SPR_WICON+1
        lda #44
        jsr iv_icon_l
        lda #ITX_BOW
        ldy #48
        jsr iv_text_l
        lda #ARROW_DMG
        ldy #48
        jsr iv_num_l
; --- armour
        ldx armor
        beq @cloth
        ldy iv_arms-1,x
        lda #64
        jsr iv_icon_l
        ldx armor
        lda iv_armt-1,x
        ldy #68
        jsr iv_text_l
        jmp @def
@cloth  lda #ITX_CLOTH
        ldy #68
        jsr iv_text_l
@def    ldx armor
        lda arm_def,x
        ldy #68
        jsr iv_num_l
; --- amulet
        ldx amulet
        beq @noamu
        ldy iv_amus-1,x
        lda #84
        jsr iv_icon_l
        ldx amulet
        lda iv_amut-1,x
        ldy #88
        jsr iv_text_l
        ldx amulet
        lda iv_ampt-1,x
        ldy #98
        jsr iv_text_l
        jmp @items
@noamu  lda #ITX_NOAMU
        ldy #88
        jsr iv_text_l
; --- items: icon + count
@items  ldx #0
@il     stx ob_i
        lda iv_ix,x
        sta px
        lda #0
        sta px+1
        lda iv_iy,x
        sta py
        lda iv_ispr,x
        tay
        jsr iv_icon
        ldx ob_i
        lda iv_ix,x
        clc
        adc #19
        sta px
        lda iv_iy,x
        clc
        adc #4
        sta py
        ldy iv_izp,x
        lda $0000,y
        jsr iv_num
        ldx ob_i
        inx
        cpx #5
        bne @il
; --- spells
        ldx #0
@sl     stx ob_i
        lda spells
        and bitv,x
        bne @known
        lda #<(IV_R+22)
        sta px
        lda #0
        sta px+1
        lda iv_spy,x
        clc
        adc #4
        sta py
        lda #ITX_UNK
        jsr iv_text
        jmp @sn
@known  lda #<IV_R
        sta px
        lda #0
        sta px+1
        lda iv_spy,x
        sta py
        txa
        clc
        adc #SPR_ICON
        tay
        jsr iv_icon
        ldx ob_i
        lda #<(IV_R+22)
        sta px
        lda iv_spy,x
        clc
        adc #4
        sta py
        txa
        clc
        adc #ITX_SP0
        jsr iv_text
        ldx ob_i
        lda #<(IV_R+106)
        sta px
        lda #>(IV_R+106)
        sta px+1
        lda spell_cost,x
        jsr iv_num
        ldx ob_i
        lda #<(IV_R+124)
        sta px
        lda #>(IV_R+124)
        sta px+1
        lda #ITX_MP
        jsr iv_text
@sn     ldx ob_i
        inx
        cpx #6
        bne @sl
        jsr bat_end
@wait   jsr wait_safe
        jsr flame_anim
        jsr mus_update
        jsr read_input
        lda quit
        bne @close
        lda fire
        bne @close
        lda invreq
        beq @wait
@close  jmp scr_close

; ---------------------------------------------------------------------------
;  story page: the level's text (loaded to STORY_BUF with the level) on a
;  full-view screen in the story font, one line at a time, the first letter an
;  illuminated initial.  Fire hurries it along / closes it.
;  STORY_BUF: $5A, title x (2), lines, initial slot ($FF none), y0,
;             title $FF, then per line: x, glyphs, $FF
; ---------------------------------------------------------------------------
ST_LINE  = 14                           ; frames between lines
ST_DY    = 13                           ; pixels between lines
story_show
        lda STORY_BUF
        cmp #$5A
        beq @go
        rts
@go     lda #0                          ; shown once
        sta STORY_BUF
        sta st_fast
        jsr blit_wait
        ldy #VB_VIDEO_CONTROL
        sta (vbx),y
        sta WIN+xdl_ov1                 ; view the top-left of the display bitmap
        sta WIN+xdl_ov1+1
        lda #^VR_DISP
        sta WIN+xdl_ov1+2
        jsr bat_init
        ldx #0                          ; frame and rule
@r      stx ob_i
        lda st_rx,x
        sta px
        lda st_rxh,x
        sta px+1
        lda st_ry,x
        sta py
        lda st_rw,x
        sta iv_wl
        lda st_rwh,x
        sta iv_wh
        lda st_rh,x
        sta mh
        lda st_rc,x
        jsr iv_rect
        ldx ob_i
        inx
        cpx #3
        bne @r
        lda STORY_BUF+1                 ; the title
        sta px
        lda STORY_BUF+2
        sta px+1
        lda #6
        sta py
        lda #<(STORY_BUF+6)
        sta st_p
        lda #>(STORY_BUF+6)
        sta st_p+1
        jsr st_text
        lda STORY_BUF+5
        sta st_y
        ldx STORY_BUF+4                 ; the illuminated initial
        bmi @noi
        jsr st_init
@noi    jsr bat_end
        ldy #VB_VIDEO_CONTROL
        lda #VC_XDL_ENABLED|VC_NO_TRANS
        sta (vbx),y
        lda STORY_BUF+3
        sta st_n
@line   lda st_fast                     ; a pause, then the next line
        bne @now
        lda #ST_LINE
        jsr st_wait
@now    jsr bat_init
        ldy #0
        lda (st_p),y                    ; this line's x
        sta px
        sty px+1
        inc st_p
        bne @p1
        inc st_p+1
@p1     lda st_y
        sta py
        jsr st_text
        jsr bat_end
        lda st_y
        clc
        adc #ST_DY
        sta st_y
        dec st_n
        bne @line
        lda #30
        jsr st_wait
        jsr bat_init                    ; then the prompt
        lda #<SF_PROMPT_X
        sta px
        lda #>SF_PROMPT_X
        sta px+1
        lda #151
        sta py
        lda #<sf_prompt
        sta st_p
        lda #>sf_prompt
        sta st_p+1
        jsr st_text
        jsr bat_end
        lda #0
        sta st_fast
@wait   lda #1
        jsr st_wait
        lda st_fast
        beq @wait
        jsr blit_wait
        ldy #VB_VIDEO_CONTROL           ; black again: the room is built next
        lda #0
        sta (vbx),y
        sta fire
        sta castreq
        sta invreq
        sta mapreq
        rts

; wait A frames (music plays on); a fire press sets st_fast
st_wait sta st_t
@w      jsr wait_safe
        jsr mus_update
        jsr read_input
        lda fire
        beq @nf
        lda #1
        sta st_fast
        lda #0
        sta fire
@nf     dec st_t
        bne @w
        rts

; story-font text at st_p to (px, py); st_p ends past its $FF
st_text ldy #0
        lda (st_p),y
        inc st_p
        bne @q1
        inc st_p+1
@q1     cmp #$FF
        beq @x
        jsr st_glyph
        jmp st_text
@x      rts

; story-font glyph A at (px, py), then px moves on by its width + 1
st_glyph
        tax
        bne @g
        lda sfa                         ; a space: just move on
        bne @adv
@g      ldy #BCB_SIZE-1
@t      lda bcb_sglyph,y
        sta bcbt,y
        dey
        bpl @t
        lda sfw,x                       ; letter + its shadow column (width - 1)
        sta bcbt+BCB_W
        txa                             ; cell = VR_SFONT + A * 96 (A*3 << 5)
        sta tmp
        asl @
        adc tmp
        sta tmp
        lda #0
        sta tmp2
        ldy #5
@m      asl tmp
        rol tmp2
        dey
        bne @m
        lda tmp
        clc
        adc #<VR_SFONT
        sta bcbt+BCB_SRC
        lda tmp2
        adc #>VR_SFONT
        sta bcbt+BCB_SRC+1
        lda #^VR_SFONT
        adc #0
        sta bcbt+BCB_SRC+2
        stx st_g
        lda #0
        sta py+1
        lda #^VR_DISP
        jsr calc_addr
        jsr iv_dst
        jsr iv_emit
        ldx st_g
        lda sfa,x
@adv    clc
        adc px
        sta px
        bcc @x
        inc px+1
@x      rts

; illuminated initial X at (12, st_y)
st_init ldy #BCB_SIZE-1
@t      lda bcb_sinit,y
        sta bcbt,y
        dey
        bpl @t
        lda sfi_lo,x
        sta bcbt+BCB_SRC
        lda sfi_mid,x
        sta bcbt+BCB_SRC+1
        lda sfi_hi,x
        sta bcbt+BCB_SRC+2
        lda #12
        sta px
        lda #0
        sta px+1
        sta py+1
        lda st_y
        sta py
        lda #^VR_DISP
        jsr calc_addr
        jsr iv_dst
        jmp iv_emit

bcb_sglyph
        dta 0,0,0, a(8), 1
        dta 0,0,0, a(STEP), 1
        dta a(7), 11, $FF, 0, 0, 0, 0, BM_TRANS|BM_NEXT
bcb_sinit
        dta 0,0,0, a(SF_INIT_W), 1
        dta 0,0,0, a(STEP), 1
        dta a(SF_INIT_W-1), SF_INIT_H-1, $FF, 0, 0, 0, 0, BM_COPY|BM_NEXT

st_rx   dta <0, <2, <8
st_rxh  dta >0, >2, >8
st_ry   dta 0, 2, 22
st_rw   dta <320, <316, <304
st_rwh  dta >320, >316, >304
st_rh   dta 168, 164, 1
st_rc   dta COL_UI4, COL_UI1, COL_UI4

; left column helpers: Y = sprite (icon) / text id in A, Y = y (text)
iv_icon_l
        sta py
        lda #IV_L
        sta px
        lda #0
        sta px+1
        jmp iv_icon
iv_text_l
        sty py
        ldx #IV_L+20
        stx px
        ldx #0
        stx px+1
        jmp iv_text
iv_num_l
        sty py
        pha
        lda #<(IV_L+142)
        sta px
        lda #0
        sta px+1
        pla
        jmp iv_num

; filled rectangle: (px, py) size iv_wl x mh, colour A
iv_rect sta tmp
        ldx #BCB_SIZE-1
@t      lda bcb_mfill,x
        sta bcbt,x
        dex
        bpl @t
        lda tmp
        sta bcbt+BCB_XOR
        lda iv_wl
        sec
        sbc #1
        sta bcbt+BCB_W
        lda iv_wh
        sbc #0
        sta bcbt+BCB_W+1
        ldx mh
        dex
        stx bcbt+BCB_H
        lda #0
        sta py+1
        lda #^VR_DISP
        jsr calc_addr
        jsr iv_dst
        jmp iv_emit

; 16 x 16 sprite Y at (px, py)
iv_icon ldx #BCB_SIZE-1
@t      lda bcb_iicon,x
        sta bcbt,x
        dex
        bpl @t
        lda spr_lo,y
        sta bcbt+BCB_SRC
        lda spr_mid,y
        sta bcbt+BCB_SRC+1
        lda spr_hi,y
        sta bcbt+BCB_SRC+2
        lda #0
        sta py+1
        lda #^VR_DISP
        jsr calc_addr
        jsr iv_dst
        jmp iv_emit

; text A at (px, py)
iv_text tax
        lda itx_lo,x
        sta k
        lda itx_hi,x
        sta k+1
        ldy #0
@c      lda (k),y
        cmp #$FF
        beq @x
        sty cnt
        jsr iv_glyph
        ldy cnt
        iny
        bne @c
@x      rts

; number A at (px, py)
iv_num  ldx #0
        stx nlen
        jsr fmt_num
        ldy #0
@c      cpy nlen
        beq @x
        sty cnt
        lda nbuf,y
        jsr iv_glyph
        ldy cnt
        iny
        bne @c
@x      rts

; glyph A at (px, py), then px += 6
iv_glyph
        pha
        ldx #BCB_SIZE-1
@t      lda bcb_iglyph,x
        sta bcbt,x
        dex
        bpl @t
        pla
        tax
        lda glyph_lo,x
        sta bcbt+BCB_SRC
        lda glyph_mid,x
        sta bcbt+BCB_SRC+1
        lda #^VR_FONT
        sta bcbt+BCB_SRC+2
        lda #0
        sta py+1
        lda #^VR_DISP
        jsr calc_addr
        jsr iv_dst
        jsr iv_emit
        lda px
        clc
        adc #6
        sta px
        bcc @x
        inc px+1
@x      rts

iv_dst  lda a0
        sta bcbt+BCB_DST
        lda a1
        sta bcbt+BCB_DST+1
        lda a2
        sta bcbt+BCB_DST+2
        rts
iv_emit jsr emit
        inc nb
        jmp bat_check

bcb_iicon
        dta 0,0,0, a(16), 1
        dta 0,0,0, a(STEP), 1
        dta a(15), 15, $FF, 0, 0, 0, 0, BM_TRANS|BM_NEXT
bcb_iglyph
        dta 0,0,0, a(6), 1
        dta 0,0,0, a(STEP), 1
        dta a(5), 7, $FF, 0, 0, 0, 0, BM_COPY|BM_NEXT

; frame and rules: x, y, w, h, colour
IV_NRECT = 4
iv_rx   dta <0, <2, <4, <164
iv_rxh  dta >0, >2, >4, >164
iv_ry   dta 0, 2, 18, 22
iv_rw   dta <320, <316, <312, <2
iv_rwh  dta >320, >316, >312, >2
iv_rh   dta 168, 164, 1, 140
iv_rc   dta COL_UI4, COL_UI1, COL_UI4, COL_UI4
; fixed labels: x, y, text
IV_NTEXT = 5
iv_tx   dta <133, <(IV_L+120), <(IV_L+120), <(IV_L+120), <(IV_R+22)
iv_txh  dta >133, >(IV_L+120), >(IV_L+120), >(IV_L+120), >(IV_R+22)
iv_ty   dta 7, 28, 48, 68, 24
iv_armt dta ITX_REINF, ITX_SCALE, ITX_CHAIN
iv_arms dta SPR_PICK+7, SPR_PICK+14, SPR_PICK+10 ; their pictures
iv_amus dta SPR_PICK+8, SPR_PICK+11
iv_amut dta ITX_AMULET, ITX_LAMULET
iv_ampt dta ITX_PLUSMP, ITX_PLUSMP2
iv_tid  dta ITX_TITLE, ITX_DMG, ITX_DMG, ITX_DEF, ITX_SPELLS
; items: health potions, mana potions, arrows, keys, gold
iv_ix   dta IV_L, IV_L+52, IV_L+104, IV_L, IV_L+52
iv_iy   dta 116, 116, 116, 138, 138
iv_ispr dta SPR_PICK+2, SPR_PICK+3, SPR_PICK+4, SPR_PICK+0, SPR_PICK+1
iv_izp  dta pot_h, pot_m, arrows, keys, gold
iv_spy  dta 38, 59, 80, 101, 122, 143

; blinking marker where the heroine stands
map_marker
        jsr bat_init
        ldx #BCB_SIZE-1
@t      lda bcb_mfill,x
        sta bcbt,x
        dex
        bpl @t
        lda blink
        and #16
        beq @red
        lda #MAPC_FLOOR
        bne @c
@red    lda #MAPC_HERO
@c      sta bcbt+BCB_XOR
        ldx room                        ; 4 x 4 marker centred on her tile
        lda ftx
        asl @
        sec
        sbc #1
        clc
        adc room_mx_lo,x
        sta px
        lda room_mx_hi,x
        adc #0
        sta px+1
        lda fty
        asl @
        sec
        sbc #1
        clc
        adc room_my,x
        sta py
        lda #0
        sta py+1
        lda #^VR_DISP
        jsr calc_addr
        lda a0
        sta bcbt+BCB_DST
        lda a1
        sta bcbt+BCB_DST+1
        lda a2
        sta bcbt+BCB_DST+2
        jsr emit
        inc nb
        jmp bat_end

; draw the current run of map tiles (runc colour, from runx to tx_-1)
run_flush
        lda runc
        bne @go
        rts
@go     sta bcbt+BCB_XOR
        lda tx_
        sec
        sbc runx
        asl @
        sec
        sbc #1
        sta bcbt+BCB_W
        lda #0
        sta bcbt+BCB_W+1
        lda runx
        asl @
        clc
        adc mxl
        sta px
        lda mxh
        adc #0
        sta px+1
        lda ty_
        asl @
        clc
        adc myy
        sta py
        lda #0
        sta py+1
        lda #^VR_DISP
        jsr calc_addr
        lda a0
        sta bcbt+BCB_DST
        lda a1
        sta bcbt+BCB_DST+1
        lda a2
        sta bcbt+BCB_DST+2
        jsr emit
        inc nb
        jmp bat_check

; C=1, X=door index if room mr has a door at (tx_, ty_)
door_at ldx mr
        lda dr_first,x
        sta tmp
        lda dr_first+1,x
        sta tmp2
        ldx tmp
@l      cpx tmp2
        bcs @no
        lda dr_tx,x
        cmp tx_
        bne @n
        lda dr_ty,x
        cmp ty_
        bne @n
        sec
        rts
@n      inx
        bne @l
@no     clc
        rts

; ===========================================================================
;  BOW, SPELLS, POTIONS, SHRINES
; ===========================================================================

; C=1 if creature X can be hit (alive and not already reeling or dying)
e_hittable
        lda e_st,x
        beq @no
        cmp #ES_IDLE                    ; a lurker under the water can't be hit
        bne @nl
        ldy e_type,x
        lda ty_ai,y
        cmp #3
        beq @no
        lda e_st,x
@nl     cmp #ES_HURT
        bcc @yes
        cmp #ES_FROZEN
        beq @yes
@no     clc
        rts
@yes    sec
        rts

e_frozen
        dec e_tm,x
        bne @x
        lda #ES_CHASE
        sta e_st,x
@x      rts

; SELECT: the next spell she knows
next_spell
        ldx cur_spell
        ldy #6
@l      inx
        cpx #6
        bcc @c
        ldx #0
@c      lda bitv,x
        and spells
        bne @got
        dey
        bne @l
        rts
@got    stx cur_spell
        lda #8
        jsr set_dirty
        lda #SFX_PICK
        ldx #0
        jmp sfx_play

drink_health
        lda pot_h
        beq @none
        lda pois_n                      ; a potion also cures poison
        bne @ok
        lda hp
        cmp hpmax
        bcs @no
@ok     jsr poison_cure
        lda hp
        dec pot_h
        adc #POT_HP
        bcs @cap
        cmp hpmax
        bcc @s
@cap    lda hpmax
@s      sta hp
        lda #5
        jsr set_dirty
        lda #MSG_DRANKHP
        jsr msg_show
        lda #SFX_HEAL
        ldx #0
        jmp sfx_play
@none   lda #MSG_NOPOTION
        jsr msg_show
@no     lda #SFX_FIZZLE
        ldx #0
        jmp sfx_play

drink_mana
        lda pot_m
        beq @none
        lda mana
        cmp manamax
        bcs @no
        dec pot_m
        adc #POT_MP
        bcs @cap
        cmp manamax
        bcc @s
@cap    lda manamax
@s      sta mana
        lda #6
        jsr set_dirty
        lda #MSG_DRANKMP
        jsr msg_show
        lda #SFX_HEAL
        ldx #0
        jmp sfx_play
@none   lda #MSG_NOPOTION
        jsr msg_show
@no     lda #SFX_FIZZLE
        ldx #0
        jmp sfx_play

do_bow  lda arrows
        bne @ok
        lda #MSG_NOARROWS
        jsr msg_show
        lda #SFX_FIZZLE
        ldx #0
        jmp sfx_play
@ok     dec arrows
        lda #4
        jsr set_dirty
        lda #PT_ARROW
        jsr spawn_proj
        lda #HS_SHOOT
        sta hst
        lda #T_SHOOT
        sta htim
        lda #SFX_BOW
        ldx #0
        jmp sfx_play

do_cast ldx cur_spell
        lda mana
        cmp spell_cost,x
        bcs @ok
        lda #MSG_NOMANA
        jsr msg_show
        lda #SFX_FIZZLE
        ldx #0
        jmp sfx_play
@ok     sbc spell_cost,x
        sta mana
        lda #2
        jsr set_dirty
        lda #HS_CAST
        sta hst
        lda #T_CAST
        sta htim
        lda cur_spell
        cmp #SP_FIRE
        bne @d1
        lda #PT_FIRE
        jsr spawn_proj
        lda #SFX_FIRE
        jmp @snd
@d1      cmp #SP_FROSTS
        bne @d2
        lda #PT_FROST
        jsr spawn_proj
        lda #SFX_FROST
        jmp @snd
@d2      cmp #SP_HEAL
        bne @d3
        jsr cast_heal
        lda #SFX_HEAL
        jmp @snd
@d3      cmp #SP_SHIELD
        bne @d4
        lda #SHIELD_TIME
        sta shield_t
        lda #SFX_SHLD
        jmp @snd
@d4      cmp #SP_LIGHT
        bne @d5
        jsr cast_lightning
        lda #SFX_ZAP
        jmp @snd
@d5      jsr cast_reveal
        lda #SFX_REVEAL
@snd    ldx #0
        jmp sfx_play

cast_heal
        jsr poison_cure
        lda hp
        clc
        adc #HEAL_AMT
        bcs @cap
        cmp hpmax
        bcc @s
@cap    lda hpmax
@s      sta hp
        lda #1
        jsr set_dirty
        lda hx
        clc
        adc #8
        sta px
        lda hx+1
        adc #0
        sta px+1
        lda hy
        clc
        adc #6
        sta py
        lda hy+1
        adc #0
        sta py+1
        jsr spawn_spark
        lda py
        clc
        adc #12
        sta py
        bcc @n
        inc py+1
@n      jmp spawn_spark

; every skeleton in sight is struck
cast_lightning
        jsr charge_crystals
        ldx #0
@l      stx ei
        jsr e_hittable
        bcc @n
        jsr e_visible
        bcc @n
        lda e_xl,x
        clc
        adc #3
        sta px
        lda e_xh,x
        adc #0
        sta px+1
        lda e_yl,x
        sec
        sbc #4
        sta py
        lda e_yh,x
        sbc #0
        sta py+1
        lda #SPR_ZAP
        sta fxid
        lda #14
        sta fxt
        lda #0
        sta fxo
        jsr spawn_fx
        ldx ei
        lda e_xl,x
        clc
        adc #8
        sta ra_x0
        sta ra_x1
        lda e_xh,x
        adc #0
        sta ra_x0+1
        sta ra_x1+1
        lda e_yl,x
        clc
        adc #12
        sta ra_y0
        sta ra_y1
        lda e_yh,x
        adc #0
        sta ra_y0+1
        sta ra_y1+1
        lda dir
        sta hitdir
        lda #LIGHT_DMG
        sta hitdmg
        inc h_magic                     ; (no shield turns it)
        jsr hit_enemy2
        lda #0
        sta h_magic
@n      ldx ei
        inx
        cpx #MAXE
        beq @ld
        jmp @l
@ld     lda bs_st                       ; a boss that answers to Lightning
        beq @x
        lda lv_hooks
        beq @x
        jmp ovl_zap
@x      rts

; the area around her (8 tiles) becomes explored and appears dimmed
cast_reveal
        lda fty
        sec
        sbc #8
        bcs @y0
        lda #0
@y0     sta ty0
        lda fty
        clc
        adc #8
        cmp rh
        bcc @y1
        lda rh
        sbc #1
@y1     sta ty1
        lda ftx
        sec
        sbc #8
        bcs @x0
        lda #0
@x0     sta tx0
        lda ftx
        clc
        adc #8
        cmp rw
        bcc @x1
        lda rw
        sbc #1
@x1     sta tx1
        lda ty0
        sta ty_
@row    ldx ty_
        lda exprow_lo,x
        sta be
        lda exprow_hi,x
        sta be+1
        lda tx0
        sta tx_
@col    ldy tx_
        lda (be),y
        bne @n
        lda #1
        sta (be),y
        lda #$80
        jsr fog_push
@n      inc tx_
        lda tx_
        cmp tx1
        bcc @col
        beq @col
        inc ty_
        lda ty_
        cmp ty1
        bcc @row
        beq @row
        jsr reveal_secrets
        lda lv_hooks                    ; (the level's own hidden things)
        beq @nrv
        jsr ovl_reveal
@nrv
        lda #1
        sta busy
        sta fogskip
        lda hx
        clc
        adc #8
        sta px
        lda hx+1
        adc #0
        sta px+1
        lda hy
        sta py
        lda hy+1
        sta py+1
        jmp spawn_spark

; launch projectile type A from the heroine, in her facing direction
spawn_proj
        sta tmp2
        ldx #0
@f      lda p_t,x
        beq @s
        inx
        cpx #MAXP
        bne @f
        rts
@s      lda tmp2
        sta p_t,x
        lda adir
        sta p_dir,x
        lda #70
        sta p_life,x
        ldy adir
        lda hx
        clc
        adc pl_x,y
        sta p_xl,x
        lda hx+1
        adc #0
        sta p_xh,x
        lda hy
        clc
        adc pl_y,y
        sta p_yl,x
        lda hy+1
        adc #0
        sta p_yh,x
        rts

proj_update
        ldx #0
@l      stx pi
        lda p_t,x
        bne @live
        jmp @n
@live   dec p_life,x
        bne @go
        jmp @kill
@go     cmp #PT_ARROW
        beq @s4
        cmp #PT_EARROW
        bcc @s3
        lda #2
        bne @ss
@s3     lda #3
        bne @ss
@s4     lda #4
@ss     sta steps
@mv     ldx pi
        ldy p_dir,x
        lda pdx,y
        beq @y
        bpl @xp
        lda p_xl,x
        bne @x1
        dec p_xh,x
@x1     dec p_xl,x
        jmp @y
@xp     inc p_xl,x
        bne @y
        inc p_xh,x
@y      lda pdy,y
        beq @chk
        bpl @yp
        lda p_yl,x
        bne @y1
        dec p_yh,x
@y1     dec p_yl,x
        jmp @chk
@yp     inc p_yl,x
        bne @chk
        inc p_yh,x
@chk    lda p_xl,x
        sta cx
        lda p_xh,x
        sta cx+1
        lda p_yl,x
        sta cy
        lda p_yh,x
        sta cy+1
        lda #1                          ; projectiles fly over water
        sta sol_p
        jsr is_solid
        lda #0
        sta sol_p
        bcs @wall
        lda sol_w                       ; frost over still water: ice
        beq @dry
        ldx pi
        lda p_t,x
        cmp #PT_FROST
        bne @dry
        jsr ice_add
@dry
        ldx pi
        lda p_t,x
        cmp #PT_EARROW                  ; arrows and bolts aimed at her
        bcc @mine
        jsr earrow_hit
        bcs @n
        bcc @nx
@mine   jsr proj_hit
        bcs @n
        ldx pi
        lda p_t,x
        cmp #PT_FIRE
        bne @nx
        jsr fire_glow                   ; the fireball lights its way
@nx
        dec steps
        beq @nn
        jmp @mv
@nn     jmp @n
@wall   lda lv_hooks                    ; the level's own things a shot can strike
        beq @wl
        jsr ovl_pwall
@wl     ldx pi
        lda p_t,x
        cmp #PT_FIRE
        bne @puff
        lda #0                          ; fireball: a brazier here?
        jsr obj_at_c
        bcc @nobr
        jsr obj_light
        jmp @puff
@nobr   jsr fire_secret                 ; or a cracked secret wall
@puff   lda cx                          ; a puff where it struck
        sta px
        lda cx+1
        sta px+1
        lda cy
        sta py
        lda cy+1
        sta py+1
        jsr spawn_spark
@kill   ldx pi
        lda #0
        sta p_t,x
@n      ldx pi
        inx
        cpx #MAXP
        beq @x
        jmp @l
@x      rts

; projectile pi at (cx, cy): did it hit a skeleton?  C=1 if so (and it is gone)
proj_hit
        lda bs_st
        beq @e
        jsr ovl_proj
        bcc @e
        rts
@e      ldx #0
@l      stx ei
        jsr e_hittable
        bcc @nj
        lda cx
        sec
        sbc e_xl,x
        sta tmp
        lda cx+1
        sbc e_xh,x
        bne @nj
        lda tmp
        cmp #2
        bcc @nj
        cmp #14
        bcs @nj
        lda cy
        sec
        sbc e_yl,x
        sta tmp
        lda cy+1
        sbc e_yh,x
        bne @nj
        ldy e_type,x
        lda tmp
        cmp ty_ytop,y
        bcc @nj
        cmp #24
        bcc @hit
@nj     jmp @n
@hit    ldx ei                          ; a crystal shield facing it?
        ldy e_type,x
        lda ty_refl,y
        cmp #1
        bne @hit2
        lda e_st,x
        cmp #ES_FROZEN
        beq @hit2
        ldy pi
        lda p_dir,y
        jsr is_front
        bcc @hit2
        jmp p_reflect
@hit2
        ldy pi
        lda p_dir,y
        sta hitdir
        lda cx
        sta ra_x0
        sta ra_x1
        lda cx+1
        sta ra_x0+1
        sta ra_x1+1
        lda cy
        sta ra_y0
        sta ra_y1
        lda cy+1
        sta ra_y0+1
        sta ra_y1+1
        lda p_t,y
        tay
        lda pt_dmg,y
        sta hitdmg
        ldx ei                          ; creatures of fire: Fireball can't
        ldy e_type,x                    ; hurt them, Frost does double
        lda ty_fres,y
        beq @hit3
        ldy pi
        lda p_t,y
        cmp #PT_FIRE
        bne @fr
        jsr ra_spark
        lda #SFX_CLICK
        ldx #1
        jsr sfx_play
        jmp @gone
@fr     cmp #PT_FROST
        bne @hit3
        asl hitdmg
@hit3   jsr hit_enemy2
        lda glanced                     ; (turned by a shield: no frost)
        bne @gone
        ldy pi
        lda p_t,y
        cmp #PT_FROST
        bne @gone
        ldx ei                          ; frost: frozen solid (unless destroyed)
        lda e_st,x
        cmp #ES_DYING
        beq @gone
        lda #ES_FROZEN
        sta e_st,x
        lda #T_FROZEN
        sta e_tm,x
@gone   ldx pi
        lda #0
        sta p_t,x
        sec
        rts
@n      ldx ei
        inx
        cpx #MAXE
        beq @no
        jmp @l
@no     clc
        rts
pt_dmg  dta 0, ARROW_DMG, FIRE_DMG, FROST_DMG, 0, 0, 0

proj_sprites
        ldx #0
@l      lda p_t,x
        beq @n
        stx pi
        cmp #PT_EBOLT                   ; (a wisp's bolt looks the same)
        bcc @d0
        lda frame                       ; a crystal bolt (the level's sprite)
        lsr @
        lsr @
        and #1
        clc
        adc lv_xs
        jmp @s
@d0     cmp #PT_ARROW
        beq @ar
        cmp #PT_EARROW
        bne @d1
@ar     ldy p_dir,x
        lda arw_tab,y
        jmp @s
@d1      cmp #PT_FIRE
        bne @d2
        lda frame
        lsr @
        lsr @
        and #1
        clc
        adc #SPR_FIRE
        jmp @s
@d2      lda #SPR_FROST
@s      sta sid
        tay
        lda spr_w,y
        lsr @
        sta tmp
        lda p_xl,x
        sec
        sbc tmp
        sta px
        lda p_xh,x
        sbc #0
        sta px+1
        lda spr_h,y
        lsr @
        sta tmp
        lda p_yl,x
        sec
        sbc tmp
        sta py
        lda p_yh,x
        sbc #0
        sta py+1
        lda p_yl,x
        clc
        adc #4
        sta fy
        lda p_yh,x
        adc #0
        sta fy+1
        lda #0
        sta smode
        jsr add_sprite
        ldx pi
@n      inx
        cpx #MAXP
        beq @px
        jmp @l
@px
        rts

; bumping a shrine makes it her checkpoint and restores her
try_shrine
        ldx room
        lda sh_first,x
        sta tmp
        lda sh_first+1,x
        sta tmp2
@l      ldx tmp
        cpx tmp2
        bcc @in
        rts
@in     lda sh_tx,x
        cmp tx_
        bne @nj
        lda sh_ty,x
        cmp ty_
        beq @hit
@nj     jmp @n
@hit    stx tr_shr
        lda tr_lock                     ; (traded here: step away first)
        bne @x
        lda door_cd
        bne @x
        lda #60
        sta door_cd
        lda room
        sta cp_room
        lda hx
        sta cp_xl
        lda hx+1
        sta cp_xh
        lda hy
        sta cp_yl
        lda hy+1
        sta cp_yh
        ldx tmp
        lda sh_used,x
        beq @first
        lda #MSG_SHRINE2                ; already used: checkpoint only
        jsr msg_show
        jmp @spark
@first  jsr poison_cure
        ldx tmp
        lda #1
        sta sh_used,x
        lda hpmax
        sta hp
        lda manamax
        sta mana
        lda #3
        jsr set_dirty
        lda #MSG_SHRINE
        jsr msg_show
@spark
        jsr tile_xy
        lda px
        clc
        adc #8
        sta px
        lda py
        clc
        adc #5
        sta py
        jsr spawn_spark
        lda #SFX_SHRINE
        ldx #0
        jsr sfx_play
        jmp shrine_tut                  ; (first time: a help page; offerings)
@n      inc tmp
        jmp @l
@x      rts

; OPTION: arm the other weapon
switch_weapon
        lda hst
        cmp #HS_DEAD
        beq @x
        lda #HS_WALK                    ; put away whatever is out
        sta hst
        lda weapon
        eor #1
        sta weapon
        lda #16
        jsr set_dirty
        lda #SFX_CLICK
        ldx #0
        jmp sfx_play
@x      rts

; the armed weapon's icon in the panel
panel_weapon
        ldx #BCB_SIZE-1
@t      lda bcb_icon,x
        sta bcbt,x
        dex
        bpl @t
        lda #<(VR_PANEL+5*320+128)
        sta bcbt+BCB_DST
        lda #>(VR_PANEL+5*320+128)
        sta bcbt+BCB_DST+1
        lda weapon
        clc
        adc #SPR_WICON
        tay
        lda spr_lo,y
        sta bcbt+BCB_SRC
        lda spr_mid,y
        sta bcbt+BCB_SRC+1
        lda spr_hi,y
        sta bcbt+BCB_SRC+2
        jmp emit

; the selected spell's icon in the panel
panel_spell
        ldx #BCB_SIZE-1
@t      lda bcb_icon,x
        sta bcbt,x
        dex
        bpl @t
        lda cur_spell
        clc
        adc #SPR_ICON
        tay
        lda spr_lo,y
        sta bcbt+BCB_SRC
        lda spr_mid,y
        sta bcbt+BCB_SRC+1
        lda spr_hi,y
        sta bcbt+BCB_SRC+2
        jmp emit

; ===========================================================================
;  MESSAGE BANNER across the equipment and item sections of the panel
; ===========================================================================
MSG_TIME = 120                          ; two seconds

; A = message number
msg_show
        sta msgid
        lda #1
        sta msgreq
        lda #MSG_TIME
        sta msg_t
        rts

; build the banner (frame, background, text) as a blit list at VR_BCB
msg_draw
        lda #0
        sta msgreq
        jsr bat_init
        ldx #BCB_SIZE-1
@t      lda bcb_fill,x
        sta bcbt,x
        dex
        bpl @t
        lda #<(MSG_W-1)                 ; border
        sta bcbt+BCB_W
        lda #>(MSG_W-1)
        sta bcbt+BCB_W+1
        lda #21
        sta bcbt+BCB_H
        lda #COL_UI4
        sta bcbt+BCB_XOR
        lda #<(VR_PANEL+2*320+124)
        sta bcbt+BCB_DST
        lda #>(VR_PANEL+2*320+124)
        sta bcbt+BCB_DST+1
        lda #^(VR_PANEL+2*320+124)
        sta bcbt+BCB_DST+2
        jsr emit
        inc nb
        lda #<(MSG_W-3)                 ; inside
        sta bcbt+BCB_W
        lda #19
        sta bcbt+BCB_H
        lda #COL_UI1
        sta bcbt+BCB_XOR
        lda #<(VR_PANEL+3*320+125)
        sta bcbt+BCB_DST
        lda #>(VR_PANEL+3*320+125)
        sta bcbt+BCB_DST+1
        jsr emit
        inc nb
        ldx #BCB_SIZE-1
@g      lda bcb_glyph,x
        sta bcbt,x
        dex
        bpl @g
        ldx msgid
        lda msg_lo,x
        sta k
        lda msg_hi,x
        sta k+1
        lda msg_x,x                     ; po = text position in the panel
        clc
        adc #<(8*320)
        sta po
        lda #>(8*320)
        adc #0
        sta po+1
        ldy #0
        sty cnt
@ch     ldy cnt
        lda (k),y
        cmp #$FF
        beq @end
        tax
        lda glyph_lo,x
        sta bcbt+BCB_SRC
        lda glyph_mid,x
        sta bcbt+BCB_SRC+1
        lda #^VR_FONT
        sta bcbt+BCB_SRC+2
        jsr set_pdst
        jsr emit
        inc nb
        lda po
        clc
        adc #6
        sta po
        bcc @n
        inc po+1
@n      inc cnt
        jmp @ch
@end    jsr end_list
        lda #1
        sta mready
        rts
MSG_W = 194

; banner gone: put the panel back and redraw what was underneath
msg_clear
        jsr blit_wait
        jsr bat_init
        ldx #BCB_SIZE-1
@t      lda bcb_pclean,x
        sta bcbt,x
        dex
        bpl @t
        jsr emit
        inc nb
        jsr end_list
        lda #1
        sta mready
        lda #4|8|16
        jmp set_dirty

; keep an untouched copy of the panel bitmap (before numbers and icons)
panel_keep
        jsr bat_init
        ldx #BCB_SIZE-1
@t      lda bcb_pkeep,x
        sta bcbt,x
        dex
        bpl @t
        jsr emit
        inc nb
        jmp bat_end

pk_msg  dta MSG_KEY, MSG_GOLD, MSG_POTION, MSG_MANA, MSG_ARROWS, MSG_SP0, MSG_EQ0

; ===========================================================================
;  PUZZLES: braziers, crystals, floor plates, blocks, secret walls; equipment
; ===========================================================================

; C=1 and X = object if room object of kind A sits on the tile at (cx, cy)
obj_at_c
        sta tmp2
        lda cx
        ldx cx+1
        jsr shr4
        sta tx_
        lda cy
        ldx cy+1
        jsr shr4
        sta ty_
; same, for the tile (tx_, ty_)
obj_at  ldx room
        lda ob_first+1,x
        sta ob_i
        lda ob_first,x
        tax
@l      cpx ob_i
        bcs @no
        lda ob_tx,x
        cmp tx_
        bne @n
        lda ob_ty,x
        cmp ty_
        bne @n
        lda ob_kind,x
        cmp tmp2
        bne @n
        sec
        rts
@n      inx
        bne @l
@no     clc
        rts

; brazier / crystal X lights up for good, then perhaps a seal breaks
obj_light
        lda obj_flag,x
        bne @x
        lda #1
        sta obj_flag,x
        ldy ob_ty,x
        sty ty_
        lda maprow_lo,y
        sta mp
        lda maprow_hi,y
        sta mp+1
        ldy ob_tx,x
        sty tx_
        lda ob_lit,x
        sta (mp),y
        stx ob_i
        lda #0
        jsr fog_push
        ldx ob_i
        lda #SFX_FIRE
        ldy ob_kind,x
        cpy #3
        bne @snd
        lda #SFX_UNLOCK                 ; a lever: clunk
@snd    ldx #1
        jsr sfx_play
        ldx ob_i
        lda ob_target,x
        jmp check_seal
@x      rts

; do all mechanisms tied to sealed gate A agree?  Then it opens.
check_seal
        sta tcur
        tax
        lda door_flag,x
        beq @go
        rts
@go
        ldx room
        lda ob_first+1,x
        sta ob_i
        lda ob_first,x
        tax
@l      cpx ob_i
        bcs @open
        lda ob_target,x
        cmp tcur
        bne @n
        lda ob_kind,x
        cmp #2
        beq @plate
        lda obj_flag,x                  ; brazier / crystal must be lit
        beq @x
        jmp @n
@plate  ldy ob_ty,x                     ; floor plate needs the block on it
        lda maprow_lo,y
        sta mp
        lda maprow_hi,y
        sta mp+1
        ldy ob_tx,x
        lda (mp),y
        cmp lv_tile_blockplate
        bne @x
@n      inx
        bne @l
@open   ldx tcur
        lda dr_kind,x
        cmp #4
        beq @bridge
        jsr open_door
        lda #MSG_UNSEAL
        jsr msg_show
        lda #SFX_SHRINE
        ldx #0
        jmp sfx_play
@bridge ldx room                        ; every drawbridge tile in the room
        lda dr_first+1,x
        sta ob_i
        lda dr_first,x
        tax
@b      cpx ob_i
        bcs @bd
        lda dr_kind,x
        cmp #4
        bne @bn
        stx tcur
        jsr open_door
        ldx tcur
@bn     inx
        bne @b
@bd     lda #MSG_BRIDGE
        jsr msg_show
        lda #SFX_DOOR
        ldx #0
        jmp sfx_play
@x      rts

; Lightning: every crystal in sight is charged
charge_crystals
        ldx room
        lda ob_first,x
        sta pk_i
        lda ob_first+1,x
        sta pk_e
@l      ldx pk_i
        cpx pk_e
        bcs @x
        lda ob_kind,x
        cmp #1
        bne @n
        lda obj_flag,x
        bne @n
        ldy ob_ty,x
        lda visrow_lo,y
        sta mp
        lda visrow_hi,y
        sta mp+1
        ldy ob_tx,x
        lda (mp),y
        cmp stamp
        bne @n
        jsr obj_light
@n      inc pk_i
        jmp @l
@x      rts

; Reveal: hidden passages within 8 tiles show themselves
reveal_secrets
        ldx room
        lda dr_first,x
        sta pk_i
        lda dr_first+1,x
        sta pk_e
@l      ldx pk_i
        cpx pk_e
        bcs @x
        lda dr_kind,x
        cmp #2
        bne @n
        lda door_flag,x
        bne @n
        lda dr_tx,x
        sec
        sbc ftx
        bcs @px
        eor #$FF
        adc #1
@px     cmp #9
        bcs @n
        lda dr_ty,x
        sec
        sbc fty
        bcs @py
        eor #$FF
        adc #1
@py     cmp #9
        bcs @n
        lda #2
        jsr open_door_as
        lda #MSG_SECRET
        jsr secret_found
@n      inc pk_i
        jmp @l
@x      rts

; she walked up to water: a hint, once each time she enters a room
try_water
        lda wmsg
        bne @x
        ldy ty_
        lda maprow_lo,y
        sta mp
        lda maprow_hi,y
        sta mp+1
        ldy tx_
        lda (mp),y
        tax
        lda solid_tab,x
        cmp #3
        bcc @x
        ldx #1
        stx wmsg
        cmp #3
        bne @r
        lda #MSG_STILLW
        jmp msg_show
@r      cmp #5
        bne @r2
        lda #MSG_CHASM
        jmp msg_show
@r2     lda #MSG_RUSHW
        jmp msg_show
@x      rts

; she walked into a lever (object kind 3): pull it, for good
try_lever
        lda #3
        sta tmp2
        jsr obj_at
        bcc @x
        lda obj_flag,x
        bne @x
        jmp obj_light
@x      rts

; the block at (tx_, ty_) slides into still water at (ex, ey) (row k) and sinks:
; its top is a stepping stone from now on (the room's map is saved to VRAM)
blk_sink
        lda lv_tile_sunk
        ldy ex
        sta (k),y
        jsr blk_left
        ldy tx_
        sta (mp),y
        lda #0
        jsr fog_push                    ; old tile
        lda ex
        sta tx_
        lda ey
        sta ty_
        lda #0
        jsr fog_push                    ; new tile
        lda #16
        sta door_cd
        lda #SFX_FROST
        ldx #1
        jsr sfx_play
        jsr ice_swap                    ; (ice is not for keeping)
        jsr map_save
        jmp ice_swap

; A = what the block (tile tcur) leaves behind: floor, plate or a sunk block
blk_left
        lda tcur
        cmp lv_tile_blockplate
        beq @p
        cmp lv_tile_blksunk
        beq @s
        cmp lv_xt+6
        beq @rh
        cmp lv_xt+7
        beq @rv
        lda lv_tile_floor
        rts
@rh     lda lv_xt
        rts
@rv     lda lv_xt+1
        rts
@p      lda lv_tile_plate
        rts
@s      lda lv_tile_sunk
        rts

; the working map back to the room's VRAM copy (blocks sunk stay sunk)
map_save
        jsr room_bytes
        ldx room
        lda room_mv0,x
        sta a0
        lda room_mv1,x
        sta a1
        lda room_mv2,x
        sta a2
        lda #<cur_map
        sta t16
        lda #>cur_map
        sta t16+1
        lda #1
        jmp vr_xfer

; ---- ice: Frost freezes still water; it holds while she is on it, and melts
; ICE_TIME frames after she steps off (cracking ICE_WARN frames before)
ICE_MAX  = 32
ICE_TIME = 240
ICE_WARN = 60

; freeze the still-water tile (sol_x, sol_y)
ice_add ldx ice_n
        cpx #ICE_MAX
        bcs @x
        ldy sol_y
        lda maprow_lo,y
        sta mp
        lda maprow_hi,y
        sta mp+1
        ldy sol_x
        lda (mp),y
        sta ice_or,x
        lda lv_tile_ice
        sta (mp),y
        tya
        sta ice_tx,x
        sta tx_
        lda sol_y
        sta ice_ty,x
        sta ty_
        inc ice_n
        lda #0
        jsr fog_push
        lda #<ICE_TIME
        sta ice_t
        lda #0
        sta ice_cr
@x      rts

; swap every ice tile with the water it froze (and back again)
ice_swap
        ldx ice_n
        beq @x
@l      dex
        ldy ice_ty,x
        lda maprow_lo,y
        sta mp
        lda maprow_hi,y
        sta mp+1
        ldy ice_tx,x
        lda (mp),y
        pha
        lda ice_or,x
        sta (mp),y
        pla
        sta ice_or,x
        txa
        bne @l
@x      rts

ice_update
        lda ice_n
        bne @go
        rts
@go     jsr ice_under                   ; on the ice: it holds
        bcc @off
        lda #ICE_TIME
        sta ice_t
        lda ice_cr
        beq @x
        lda lv_tile_ice                 ; (and its cracks close up)
        jsr ice_all
        lda #0
        sta ice_cr
@x      rts
@off    dec ice_t
        beq @melt
        lda ice_t
        cmp #ICE_WARN
        bne @x
        lda #1
        sta ice_cr
        lda #SFX_CLICK
        ldx #1
        jsr sfx_play
        lda lv_tile_icecr
        jmp ice_all
@melt   jsr ice_swap                    ; back to water
        ldx ice_n
@m      dex
        stx ob_i
        lda ice_tx,x
        sta tx_
        lda ice_ty,x
        sta ty_
        lda #0
        jsr fog_push
        ldx ob_i
        bne @m
        lda #0
        sta ice_n
        lda #SFX_FIZZLE
        ldx #1
        jmp sfx_play

; every ice tile becomes tile A (redrawn)
ice_all sta tcur
        ldx ice_n
@l      dex
        stx ob_i
        ldy ice_ty,x
        sty ty_
        lda maprow_lo,y
        sta mp
        lda maprow_hi,y
        sta mp+1
        ldy ice_tx,x
        sty tx_
        lda tcur
        sta (mp),y
        lda #0
        jsr fog_push
        ldx ob_i
        bne @l
        rts

; C=1 if any corner of her feet box is on ice
ice_under
        ldx #3
@c      stx ob_i
        lda hx
        clc
        adc ice_bx,x
        sta t16
        lda hx+1
        adc #0
        tax
        lda t16
        jsr shr4
        tay
        ldx ob_i
        lda hy
        clc
        adc ice_by,x
        sta t16
        lda hy+1
        adc #0
        tax
        lda t16
        jsr shr4
        tax
        lda maprow_lo,x
        sta mp
        lda maprow_hi,x
        sta mp+1
        lda (mp),y
        cmp lv_tile_ice
        beq @yes
        cmp lv_tile_icecr
        beq @yes
        ldx ob_i
        dex
        bpl @c
        clc
        rts
@yes    sec
        rts
ice_bx  dta BOX_X0, BOX_X1, BOX_X0, BOX_X1
ice_by  dta BOX_Y0, BOX_Y0, BOX_Y1, BOX_Y1

; she walked into a stone block: push it one tile if the way is clear
try_block
        ldx ty_
        lda maprow_lo,x
        sta mp
        lda maprow_hi,x
        sta mp+1
        ldy tx_
        lda (mp),y
        cmp lv_tile_block
        beq @blk
        cmp lv_tile_blockplate
        beq @blk
        cmp lv_tile_blksunk
        beq @blk
        cmp lv_xt+6                     ; (mines: a block on the rails)
        beq @blk
        cmp lv_xt+7
        beq @blk
        rts
@blk    sta tcur
        lda door_cd                     ; heavy: one tile per push
        beq @go
        rts
@go     ldx dir                         ; where would it go?
        lda tx_
        clc
        adc dxt,x
        sta ex                          ; (ex, ey) = destination tile
        cmp rw
        bcc @inw
        jmp @no
@inw
        lda ty_
        clc
        adc dyt,x
        sta ey
        cmp rh
        bcc @inh
        jmp @no
@inh    tax
        lda maprow_lo,x
        sta k
        lda maprow_hi,x
        sta k+1
        ldy ex
        lda (k),y
        sta tmp2
        cmp lv_tile_plate
        beq @ok
        cmp lv_tile_sunk                ; onto a sunk block (it rides over it)
        beq @ok
        tax
        lda solid_tab,x
        cmp #3                          ; still water: it sinks
        beq @sk
        cmp #5                          ; a shaft: it fills it
        bne @nw
@sk     jmp blk_sink
@nw     cmp #0
        bne @no2
        lda mapclass,x
        cmp #1
        bne @no2
        jsr dest_free                   ; no exit or item there
        bcc @ok
@no2    jmp @no
@ok     lda tmp2                        ; move it
        sta pz_t
        cmp lv_tile_plate
        beq @onp
        cmp lv_tile_sunk
        beq @ons
        cmp lv_xt                       ; onto rails: they stay under it
        beq @orh
        cmp lv_xt+1
        beq @orv
        lda lv_tile_block
        bne @put
@orh    lda lv_xt+6
        bne @put
@orv    lda lv_xt+7
        bne @put
@ons    lda lv_tile_blksunk
        bne @put
@onp    lda lv_tile_blockplate
@put    ldy ex
        sta (k),y
        jsr blk_left
@back   ldy tx_
        sta (mp),y
        lda #0
        jsr fog_push                    ; old tile
        lda ex
        sta tx_
        lda ey
        sta ty_
        lda #0
        jsr fog_push                    ; new tile
        lda #16
        sta door_cd
        lda #SFX_LOCKED
        ldx #1
        jsr sfx_play
        lda pz_t
        cmp lv_tile_plate
        bne @x
        lda #2                          ; onto a plate: maybe a seal breaks
        sta tmp2
        jsr obj_at
        bcc @x
        lda ob_target,x
        jmp check_seal
@no     lda #16
        sta door_cd
@x      rts

; C=1 if tile (ex, ey) holds an exit or an item that is still there
dest_free
        ldx room
        lda ex_first+1,x
        sta ob_i
        lda ex_first,x
        tax
@e      cpx ob_i
        bcs @p
        lda ex_tx,x
        cmp ex
        bne @en
        lda ex_ty,x
        cmp ey
        beq @yes
@en     inx
        bne @e
@p      ldx room
        lda pk_first+1,x
        sta ob_i
        lda pk_first,x
        tax
@pl     cpx ob_i
        bcs @free
        lda taken,x
        bne @pn
        lda pk_tx,x
        cmp ex
        bne @pn
        lda pk_ty,x
        cmp ey
        beq @yes
@pn     inx
        bne @pl
@free   clc
        rts
@yes    sec
        rts


; ===========================================================================
;  ENEMY TYPES: 0 Skeleton Warrior, 1 Giant Rat, 2 Skeleton Archer
; ===========================================================================
; hp, damage, speed, wind-up, strike and cool-down come with the level (level block)

; Skeleton Archer: keeps its distance, lines up with her, then shoots
a_chase lda hst
        cmp #HS_DEAD
        bne @alive
@idle   lda #ES_IDLE
        sta e_st,x
        rts
@alive  jsr e_delta
        lda adx
        cmp #176
        bcs @lose
        lda ady
        cmp #128
        bcc @range
@lose   ldx ei
        jmp @idle
@range  jsr e_visible                   ; only shoots what it can see
        bcc @move
        lda adx                         ; in line vertically?
        cmp #6
        bcs @h
        lda ady
        cmp #112
        bcs @move
        lda ddy+1
        bmi @fu
        lda #0
        jmp e_windgo
@fu     lda #1
        jmp e_windgo
@h      lda ady                         ; in line horizontally?
        cmp #6
        bcs @move
        lda adx
        cmp #144
        bcs @move
        lda ddx+1
        bmi @fl
        lda #3
        jmp e_windgo
@fl     lda #2
        jmp e_windgo
@move   ldx ei
        lda e_fr,x
        clc
        adc #$90
        sta e_fr,x
        bcc @x
        inc e_an,x
        lda adx                         ; too close: back away
        clc
        adc ady
        bcs @align
        cmp #44
        bcs @align
        lda adx
        cmp ady
        bcc @bv
        jsr e_dir_h
        jmp @back
@bv     jsr e_dir_v
@back   ldx ei
        lda e_dir,x
        eor #1                          ; opposite direction
        sta e_dir,x
        jsr e_step
        bcc @x
        jmp @align2
@align  lda adx                         ; step along the shorter axis to line up
        cmp ady
        bcs @av
@ah     jsr e_dir_h
        jmp e_step
@av     jsr e_dir_v
        jmp e_step
@align2 lda adx
        cmp ady
        bcc @av
        bcs @ah
@x      rts

; end of the archer's wind-up: loose an arrow, then wait
a_shoot ldx #0
@f      lda p_t,x
        beq @s
        inx
        cpx #MAXP
        bne @f
        jmp @cool
@s      ldy ei                          ; arrows, or what this kind looses
        lda e_type,y
        tay
        lda ty_shot,y
        bne @st
        lda #PT_EARROW
@st     sta p_t,x
        ldy ei
        lda e_dir,y
        sta p_dir,x
        lda #90
        sta p_life,x
        lda e_xl,y
        clc
        adc #8
        sta p_xl,x
        lda e_xh,y
        adc #0
        sta p_xh,x
        lda e_yl,y
        clc
        adc #13
        sta p_yl,x
        lda e_yh,y
        adc #0
        sta p_yh,x
        lda #SFX_BOW
        ldx #1
        jsr sfx_play
@cool   ldx ei
        lda #ES_COOL
        sta e_st,x
        ldy e_type,x
        lda ty_cool,y
        sta e_tm,x
        rts

; enemy arrow at (cx, cy): does it strike the heroine?  C=1 if it is spent
earrow_hit
        lda hst
        cmp #HS_DEAD
        beq @no
        lda cx
        sec
        sbc hx
        sta tmp
        lda cx+1
        sbc hx+1
        bne @no
        lda tmp
        cmp #3
        bcc @no
        cmp #13
        bcs @no
        lda cy
        sec
        sbc hy
        sta tmp
        lda cy+1
        sbc hy+1
        bne @no
        lda tmp
        cmp #4
        bcc @no
        cmp #24
        bcs @no
        ldx pi                          ; a Shield turns arrows aside
        lda p_t,x
        cmp #PT_EARROW
        bne @na
        lda shield_t
        beq @na
        lda #0
        sta p_t,x
        lda cx
        sta px
        lda cx+1
        sta px+1
        lda cy
        sta py
        lda cy+1
        sta py+1
        jsr spawn_spark
        lda #SFX_CLICK
        ldx #1
        jsr sfx_play
        sec
        rts
@na     lda ty_dmg+2                    ; this level's archer damage
        ldx pi
        ldy p_t,x
        jsr bolt_hit                    ; (bolts: their own damage; a wisp's blinds)
        sta edmg
        lda #0
        sta p_t,x
        lda p_dir,x
        jsr hurt_hero
        sec
        rts
@no     clc
        rts

; C=1 if a blow or shot travelling in direction A (0-7) meets creature ei's front
is_front
        tay
        ldx ei
        lda e_dir,x
        beq @dn
        cmp #1
        beq @up
        cmp #2
        beq @lf
        lda pdx,y                       ; it faces right: struck moving left
        cmp #$FF
        beq @y
@n      clc
        rts
@dn     lda pdy,y                       ; faces down: struck moving up
        cmp #$FF
        bne @n
@y      sec
        rts
@up     lda pdy,y
        cmp #1
        bne @n
        sec
        rts
@lf     lda pdx,y
        cmp #1
        bne @n
        sec
        rts

; projectile pi bounces off a crystal shield: back the way it came, now aimed
; at her (an arrow stays an arrow; spells come back as crystal bolts)
p_reflect
        ldx pi
        lda p_dir,x
        eor #1
        cmp #4
        bcc @d
        eor #2                          ; (diagonals: SW<->NE, SE<->NW)
@d      sta p_dir,x
        lda p_t,x
        cmp #PT_ARROW
        bne @b
        lda #PT_EARROW
        bne @t
@b      lda #PT_EBOLT
@t      sta p_t,x
        lda #90
        sta p_life,x
        lda cx
        sta px
        lda cx+1
        sta px+1
        lda cy
        sta py
        lda cy+1
        sta py+1
        jsr spawn_spark
        lda #SFX_CLICK
        ldx #1
        jsr sfx_play
        sec
        rts

; ===========================================================================
;  VRAM <-> RAM through the MEMAC-A window (room maps, explored archive)
; ===========================================================================
map_tmp = $C000                         ; RAM under the OS ROM, free
STORY_BUF = map_tmp                     ; a level's story page (shown before the map is used)
exp_tmp = $C300

; vxl = bytes in the current room
room_bytes
        ldx room
        lda room_w,x
        sta tmp
        lda #0
        sta vxl
        sta vxl+1
        ldy room_h,x
@m      lda vxl
        clc
        adc tmp
        sta vxl
        bcc @n
        inc vxl+1
@n      dey
        bne @m
        rts

; explored flags of the current room -> archive / <- archive
exp_save
        ldx room
        cpx #$FF
        beq @x
        jsr exp_addr
        lda #1
        jmp vr_xfer
@x      rts
exp_load
        jsr exp_addr
        lda #0
        jmp vr_xfer
exp_addr
        jsr room_bytes
        ldx room
        lda room_ev0,x
        sta a0
        lda room_ev1,x
        sta a1
        lda room_ev2,x
        sta a2
        lda #<explored
        sta t16
        lda #>explored
        sta t16+1
        rts

; automap: room mr's map and explored flags into map_tmp / exp_tmp
map_stage
        lda room
        pha
        lda mr
        sta room
        jsr room_bytes
        ldx room
        lda room_mv0,x
        sta a0
        lda room_mv1,x
        sta a1
        lda room_mv2,x
        sta a2
        lda #<map_tmp
        sta t16
        lda #>map_tmp
        sta t16+1
        lda #0
        jsr vr_xfer
        jsr room_bytes
        ldx room
        lda room_ev0,x
        sta a0
        lda room_ev1,x
        sta a1
        lda room_ev2,x
        sta a2
        lda #<exp_tmp
        sta t16
        lda #>exp_tmp
        sta t16+1
        lda #0
        jsr vr_xfer
        pla
        sta room
        rts

; move vxl bytes: A = 0 VRAM (a2:a1:a0) -> RAM (t16), 1 RAM -> VRAM, 2 zeros -> VRAM
vr_xfer sta vxp
        lda vxl
        ora vxl+1
        beq @done
        lda a1                          ; 4K bank = address >> 12
        lsr @
        lsr @
        lsr @
        lsr @
        sta bank
        lda a2
        asl @
        asl @
        asl @
        asl @
        ora bank
        sta bank
        jsr setbank
        lda a1                          ; offset inside the window
        and #$0F
        ora #>WIN
        sta k+1
        lda a0
        sta k
        ldy #0
@l      lda vxp
        beq @rd
        cmp #1
        beq @wr
        lda #0
        sta (k),y
        jmp @nx
@wr     lda (t16),y
        sta (k),y
        jmp @nx
@rd     lda (k),y
        sta (t16),y
@nx     inc t16
        bne @t
        inc t16+1
@t      inc k
        bne @c
        inc k+1
        lda k+1
        cmp #>(WIN+$1000)
        bne @c
        lda #>WIN                       ; next 4K bank
        sta k+1
        inc bank
        jsr setbank
        ldy #0                          ; (setbank leaves Y = the register)
@c      lda vxl
        bne @d
        dec vxl+1
@d      dec vxl
        lda vxl
        ora vxl+1
        bne @l
        lda #0                          ; back to bank 0 (XDL, blit lists)
        sta bank
        jsr setbank
@done   rts

; fireball struck the wall tile (tx_, ty_): a hidden passage there crumbles
fire_secret
        ldx room
        lda dr_first+1,x
        sta ob_i
        lda dr_first,x
        tax
@l      cpx ob_i
        bcs @x
        lda dr_kind,x
        cmp #2
        bne @n
        lda door_flag,x
        bne @n
        lda dr_tx,x
        cmp tx_
        bne @n
        lda dr_ty,x
        cmp ty_
        bne @n
        lda #2
        jsr open_door_as
        lda #MSG_SECRET
        jsr secret_found
        lda #SFX_LOCKED
        ldx #1
        jmp sfx_play
@n      inx
        bne @l
@x      rts

; the time played: frames, seconds, minutes, hours (up to 9)
tick_time
        inc tm_f
        lda tm_f
        cmp #60
        bcc @x
        lda #0
        sta tm_f
        inc tm_s
        lda tm_s
        cmp #60
        bcc @x
        lda #0
        sta tm_s
        inc tm_m
        lda tm_m
        cmp #60
        bcc @x
        lda #0
        sta tm_m
        lda tm_h
        cmp #9
        bcs @x
        inc tm_h
@x      rts

; standing on the stairs down: the end of the crypt (for now)
stairs_check
        ldx fty
        lda maprow_lo,x
        sta mp
        lda maprow_hi,x
        sta mp+1
        ldy ftx
        lda (mp),y
        tax
        lda mapclass,x
        cmp #5
        beq @on
        lda #0                          ; off the stairs: they work again
        sta stairs_done
        rts
@on     lda stairs_done
        bne @x
        inc stairs_done
        cpx lv_upst                     ; the stair up
        bne @dn
        jmp go_up
@dn     lda lv_final                    ; the last level's stair: the ending
        beq @nf
        jmp game_end
@nf     lda CARTFLAG                    ; cartridge: on to the next level
        cmp #$C7
        bne @msg
        .if XFULL
        lda #NLEVELS
        .else
        ldx #DIR_BANK
        sta $D500,x
        lda $A000                       ; number of levels
        sta $D500
        .endif
        sec
        sbc #1
        cmp cur_level
        beq @msg
        bcc @msg
        lda cur_level
        clc
        adc #1
        ldx #0
        jmp go_level
@msg    lda #MSG_STAIRS
        jsr msg_show
        lda #SFX_SHRINE
        ldx #0
        jmp sfx_play
@x      rts

; ===========================================================================
;  MUSIC: the crypt theme on POKEY channels 3 (melody) and 4 (bass)
; ===========================================================================
mus_start
        lda #0
        sta mus_pos
        sta mus_t
        sta mus_mv
        sta mus_bv
mus_silence
        lda #0
        sta $D205
        sta $D207
        rts

mus_update
        lda mus_on
        beq @x
        dec mus_t
        bpl @env
        lda lv_mus_step                 ; next step of the tune
        sta mus_t
        ldy mus_pos
        ldx mus_mel,y
        beq @nm
        lda mus_notes,x
        sta $D204
        lda #28                         ; pluck: volume 7, fading
        sta mus_mv
@nm     ldx mus_bass,y
        beq @nb
        lda mus_notes,x
        sta $D206
        lda #20                         ; bass: volume 5, fading to 2
        sta mus_bv
@nb     iny
        cpy lv_mus_len
        bne @p
        ldy #0
@p      sty mus_pos
@env    lda mus_mv
        cmp #5
        bcc @m
        dec mus_mv
@m      lsr @
        lsr @
        ora #$A0
        sta $D205
        lda mus_t
        and #1
        beq @b
        lda mus_bv
        cmp #9
        bcc @b
        dec mus_bv
@b      lda mus_bv
        lsr @
        lsr @
        ora #$A0
        sta $D207
@x      rts

; ===========================================================================
;  LEVELS: copied from the cartridge (directory in bank DIR_BANK)
; ===========================================================================
; go down the stairs to level A
next_level
        sta cur_level
        lda #0                          ; no note left ringing through the load
        sta mus_mv
        sta mus_bv
        jsr mus_silence
        lda #1
        sta lvchg
        lda cur_level
        jsr blit_wait
        ldy #VB_VIDEO_CONTROL           ; black while loading
        lda #0
        sta (vbx),y
        jsr sfx_init
        lda #$FF                        ; nothing of the old level to keep
        sta room
        lda cur_level
        jsr level_load
        jsr lspr_copy
        jsr mus_start                   ; this level's theme from the top
        jsr pal_init
        jsr level_reset
        jsr lvs_load                    ; been here before: as she left it
        bcs @seen
        jsr story_show
@seen   jsr hero_init
        jsr up_place                    ; (up from below: on the stair down)
        jsr room_enter
        lda cur_level
        clc
        adc #MSG_LV1-1
        jmp msg_show

        .if XFULL==0
; copy level A's chunks (RAM block, tiles, room maps) from the cartridge
level_load
        sta ll_dir                      ; entry = $A040 + 64 * level
        lda #0
        sta ll_dir+1
        ldx #6
@sh     asl ll_dir
        rol ll_dir+1
        dex
        bne @sh
        lda ll_dir
        clc
        adc #$40
        sta ll_dir
        lda ll_dir+1
        adc #$A0
        sta ll_dir+1
        ldx #DIR_BANK
        sta $D500,x
        jsr ll_byte
        sta ll_n
@chunk  lda ll_n
        beq @done
        ldx #DIR_BANK
        sta $D500,x
        jsr ll_byte
        sta ll_kind
        jsr ll_byte
        sta ll_d
        jsr ll_byte
        sta ll_d+1
        jsr ll_byte
        sta ll_d+2
        jsr ll_byte
        sta ll_len
        jsr ll_byte
        sta ll_len+1
        jsr ll_byte
        sta ll_bank
        jsr ll_byte
        sta ll_src
        jsr ll_byte
        sta ll_src+1
        jsr ll_copy
        dec ll_n
        jmp @chunk
@done   sta $D500                       ; bank 0 back (its header)
        lda #0
        sta bank
        jmp setbank

ll_byte lda ll_dir
        sta @rd+1
        lda ll_dir+1
        sta @rd+2
@rd     lda $FFFF
        inc ll_dir
        bne @x
        inc ll_dir+1
@x      rts

; one chunk: ll_len bytes from cart ll_bank:ll_src to RAM / VRAM ll_d
ll_copy ldx ll_bank
        sta $D500,x
        lda ll_src
        sta @src+1
        lda ll_src+1
        sta @src+2
        lda ll_kind
        bne @vram
        lda ll_d
        sta @dst+1
        lda ll_d+1
        sta @dst+2
        jmp @l
@vram   lda ll_d+1                      ; MEMAC window bank and offset
        lsr @
        lsr @
        lsr @
        lsr @
        sta bank
        lda ll_d+2
        asl @
        asl @
        asl @
        asl @
        ora bank
        sta bank
        jsr setbank
        lda ll_d
        sta @dst+1
        lda ll_d+1
        and #$0F
        ora #>WIN
        sta @dst+2
@l      lda ll_len
        ora ll_len+1
        beq @x
@src    lda $A000
@dst    sta $9000
        inc @src+1
        bne @s
        inc @src+2
        lda @src+2
        cmp #$C0
        bne @s
        lda #$A0                        ; next cartridge bank
        sta @src+2
        inc ll_bank
        ldx ll_bank
        sta $D500,x
@s      inc @dst+1
        bne @d
        inc @dst+2
        lda ll_kind
        beq @d
        lda @dst+2
        cmp #>(WIN+$1000)
        bne @d
        lda #>WIN                       ; next 4K of VRAM
        sta @dst+2
        inc bank
        jsr setbank
@d      lda ll_len
        bne @n
        dec ll_len+1
@n      dec ll_len
        jmp @l
@x      rts
        .else
; copy level A's chunks out of the banks (directory at stream offset 64 + 64 * A)
level_load
        clc
        adc #1
        sta z_p1                        ; (A + 1) * 64
        lda #0
        sta z_p2
        lsr z_p1
        ror @
        lsr z_p1
        ror @
        sta z_p0
        jsr z_seek
        ldx #0
@d      stx ll_n
        jsr z_get
        ldx ll_n
        sta lldir,x
        inx
        cpx #64
        bne @d
        lda #1
        sta ll_n
@chunk  ldx ll_n
        lda ll_n
        cmp lldir                       ; (count, then 9 bytes a chunk)
        beq @c1
        bcs @done
@c1     txa
        dex                             ; entry = 1 + 9 * (n - 1) (X = 9 * (n - 1))
        stx ll_bank
        asl @
        asl @
        asl @
        sec
        sbc #8
        clc
        adc ll_bank
        tax
        lda lldir+1,x
        sta ll_kind
        lda lldir+2,x
        sta ll_d
        lda lldir+3,x
        sta ll_d+1
        lda lldir+4,x
        sta ll_d+2
        lda lldir+5,x
        sta ll_len
        lda lldir+6,x
        sta ll_len+1
        lda lldir+7,x
        sta z_p0
        lda lldir+8,x
        sta z_p1
        lda lldir+9,x
        sta z_p2
        jsr z_seek
        jsr z_oinit
        jsr z_unpack
        inc ll_n
        jmp @chunk
@done   lda #0
        sta bank
        jmp setbank
        .endif

; ===========================================================================
;  FIREBALL LIGHT: a flying fireball shows the tiles around it, even beyond
;  her own sight; once it is out, they go back to remembered (dim)
; ===========================================================================
FL_MAX = 96

fire_glow
        lda cx
        ldx cx+1
        jsr shr4
        sta fl_cx
        lda cy
        ldx cy+1
        jsr shr4
        sta fl_cy
        ldx pi
        lda fl_cx
        cmp p_ltx,x
        bne @new
        lda fl_cy
        cmp p_lty,x
        bne @new
        rts
@new    lda fl_cx
        sta p_ltx,x
        lda fl_cy
        sta p_lty,x
        ldy #0                          ; 3 x 3 around it
@t      sty ob_i
        lda fl_cx
        clc
        adc fg_dx,y
        cmp rw
        bcs @nt
        sta tx_
        lda fl_cy
        clc
        adc fg_dy,y
        cmp rh
        bcs @nt
        sta ty_
        tax
        lda maprow_lo,x
        clc
        adc tx_
        sta mp
        lda maprow_hi,x
        adc #>(visa-cur_map)
        sta mp+1
        ldy #0
        lda (mp),y
        cmp stamp
        beq @nt                         ; already in sight
        lda stamp
        sta (mp),y
        lda mp+1                        ; explored too
        clc
        adc #>(explored-visa)
        sta mp+1
        lda #1
        sta (mp),y
        ldx fl_n
        cpx #FL_MAX
        bcs @full
        lda tx_
        sta fl_x,x
        lda ty_
        sta fl_y,x
        inc fl_n
@full   lda #0
        jsr fog_push
@nt     ldy ob_i
        iny
        cpy #9
        bne @t
        rts
fg_dx   dta 0, 255, 1, 0, 0, 255, 1, 255, 1
fg_dy   dta 0, 0, 0, 255, 1, 255, 255, 1, 1

; once no fireball is left, let her sight update, then dim what only it lit
fl_watch
        lda fl_n
        beq @x
        lda fl_pend
        bne @pass
        ldx #MAXP-1
@f      lda p_t,x
        cmp #PT_FIRE
        beq @x
        dex
        bpl @f
        lda #1
        sta fl_pend
        lda #$FF                        ; recheck her own sight
        sta lftx
@x      rts
@pass   lda vstage
        ora oldpend
        bne @x
        lda lftx
        cmp #$FF
        beq @x
        ldx #0
@d      stx ob_i
        lda fl_x,x
        sta tx_
        lda fl_y,x
        sta ty_
        tay
        lda maprow_lo,y
        clc
        adc tx_
        sta mp
        lda maprow_hi,y
        adc #>(visa-cur_map)
        sta mp+1
        ldy #0
        lda (mp),y
        cmp stamp
        beq @keep                       ; she can see it herself
        lda #$80
        jsr fog_push
@keep   ldx ob_i
        inx
        cpx fl_n
        bne @d
        lda #0
        sta fl_n
        sta fl_pend
        lda #1
        sta busy
        rts

; ===========================================================================
;  SPORE BEAST, SPORE CLOUDS AND POISON
; ===========================================================================
MAXCL   = 4                             ; spore clouds at once
CL_TIME = 180                           ; frames a cloud hangs in the air
CL_POISON = 6                           ; poison ticks for breathing it
POIS_TICK = 30                          ; frames per point of poison damage

; Spore Beast: lumbers closer, then puffs a cloud of spores when near
b_chase lda hst
        cmp #HS_DEAD
        bne @alive
@idle   lda #ES_IDLE
        sta e_st,x
        rts
@alive  jsr e_delta
        lda adx
        cmp #176
        bcs @lose
        lda ady
        cmp #128
        bcc @range
@lose   ldx ei
        jmp @idle
@range  lda adx
        clc
        adc ady
        bcs @walk
        cmp #72
        bcs @walk
        jsr e_visible
        bcc @walk
        lda adx                         ; face her along the longer axis
        cmp ady
        bcc @v
        lda ddx+1
        bmi @fl
        lda #3
        jmp e_windgo
@fl     lda #2
        jmp e_windgo
@v      lda ddy+1
        bmi @fu
        lda #0
        jmp e_windgo
@fu     lda #1
        jmp e_windgo
@walk   jmp e_walk

; end of the beast's wind-up: a cloud of spores where it stands
b_puff  ldx #0
@f      lda cl_t,x
        beq @s
        inx
        cpx #MAXCL
        bne @f
        jmp @cool
@s      lda #CL_TIME
        sta cl_t,x
        ldy ei
        lda e_xl,y
        clc
        adc #8
        sta cl_xl,x
        lda e_xh,y
        adc #0
        sta cl_xh,x
        lda e_yl,y
        clc
        adc #18
        sta cl_yl,x
        lda e_yh,y
        adc #0
        sta cl_yh,x
        lda #SFX_FIZZLE
        ldx #1
        jsr sfx_play
@cool   ldx ei
        lda #ES_COOL
        sta e_st,x
        ldy e_type,x
        lda ty_cool,y
        sta e_tm,x
        rts

; clouds drift away; standing in one poisons her
clouds_update
        ldx #MAXCL-1
@l      lda cl_t,x
        beq @n
        dec cl_t,x
        lda hst
        cmp #HS_DEAD
        beq @n
        lda hx                          ; her middle vs the cloud's
        clc
        adc #8
        sta tmp
        lda hx+1
        adc #0
        sta tmp2
        lda tmp
        sec
        sbc cl_xl,x
        sta tmp
        lda tmp2
        sbc cl_xh,x
        bne @neg
        lda tmp
        cmp #18
        bcs @n
        bcc @yc
@neg    cmp #$FF
        bne @n
        lda tmp
        cmp #256-18
        bcc @n
@yc     lda hy
        clc
        adc #16
        sta tmp
        lda hy+1
        adc #0
        sta tmp2
        lda tmp
        sec
        sbc cl_yl,x
        sta tmp
        lda tmp2
        sbc cl_yh,x
        bne @neg2
        lda tmp
        cmp #12
        bcs @n
        bcc @in
@neg2   cmp #$FF
        bne @n
        lda tmp
        cmp #256-12
        bcc @n
@in     stx ob_i
        lda #CL_POISON
        jsr poison_hero
        ldx ob_i
@n      dex
        bpl @l
        rts

cloud_sprites
        lda lv_cloud
        beq @x
        ldx #MAXCL-1
@l      stx ob_i
        lda cl_t,x
        beq @n
        lsr @
        lsr @
        lsr @
        and #1
        clc
        adc lv_cloud
        sta sid
        lda #0
        sta smode
        lda cl_xl,x
        sec
        sbc #16
        sta px
        lda cl_xh,x
        sbc #0
        sta px+1
        lda cl_yl,x
        sec
        sbc #12
        sta py
        lda cl_yh,x
        sbc #0
        sta py+1
        lda #$FF                        ; spores hang over everything
        sta fy+1                        ; (below the sparks)
        lda #0
        sta fy
        jsr add_sprite
        ldx ob_i
@n      dex
        bpl @l
@x      rts

; poison her for A ticks (keeps the longer of old and new)
poison_hero
        cmp pois_n
        bcc @x
        beq @x
        ldx pois_n
        sta pois_n
        lda #POIS_TICK
        sta pois_t
        cpx #0
        bne @x
        lda #1                          ; newly poisoned: green bar, a warning
        jsr set_dirty
        lda #MSG_POISON
        jmp msg_show
@x      rts

poison_cure
        lda pois_n
        beq @x
        lda #0
        sta pois_n
        lda #1
        jmp set_dirty
@x      rts

; a point of health every half second while poisoned (never the last one)
poison_tick
        lda pois_n
        beq @x
        lda hst
        cmp #HS_DEAD
        beq @x
        dec pois_t
        bne @x
        lda #POIS_TICK
        sta pois_t
        dec pois_n
        lda hp
        cmp #2
        bcc @c
        dec hp
@c      lda #1
        jsr set_dirty
        lda #SFX_CLICK
        ldx #1
        jmp sfx_play
@x      rts

; the level's own sprites go in the top part of the sprite tables
lspr_copy
        ldx #LSPR_N-1
@l      lda lspr_lo,x
        sta spr_lo+LSPR_BASE,x
        lda lspr_mid,x
        sta spr_mid+LSPR_BASE,x
        lda lspr_hi,x
        sta spr_hi+LSPR_BASE,x
        lda lspr_w,x
        sta spr_w+LSPR_BASE,x
        lda lspr_h,x
        sta spr_h+LSPR_BASE,x
        lda lspr_dy,x
        sta spr_dy+LSPR_BASE,x
        dex
        bpl @l
        rts

; ---------------------------------------------------------------------------
;  camera
; ---------------------------------------------------------------------------
cam_update
        lda hx
        sec
        sbc #<(VIEW_W/2-HERO_W/2)
        sta tmp
        lda hx+1
        sbc #>(VIEW_W/2-HERO_W/2)
        bmi @x0
        bne @xm
        lda maxcx
        cmp tmp
        bcc @xm
        lda tmp
        sta camx
        jmp @y
@x0     lda #0
        sta camx
        jmp @y
@xm     lda maxcx
        sta camx
@y      lda hy
        sec
        sbc #<(VIEW_H/2-HERO_H/2)
        sta tmp
        lda hy+1
        sbc #>(VIEW_H/2-HERO_H/2)
        bmi @y0
        bne @ym
        lda maxcy
        cmp tmp
        bcc @ym
        lda tmp
        sta camy
        rts
@y0     lda #0
        sta camy
        rts
@ym     lda maxcy
        sta camy
        rts

; ---------------------------------------------------------------------------
;  sound: two POKEY channels, each plays a list of (AUDF, AUDC) per frame
; ---------------------------------------------------------------------------
sfx_init
        lda #0
        sta ch_ph
        sta ch_ph+1
        sta $D201
        sta $D203
        rts

; A = effect, X = channel (0 heroine, 1 creatures)
sfx_play
        tay
        lda sfx_lo,y
        sta ch_pl,x
        lda sfx_hi,y
        sta ch_ph,x
        rts

sfx_update
        ldx #0
@l      lda ch_ph,x
        beq @n
        sta k+1
        lda ch_pl,x
        sta k
        ldy #1
        lda (k),y
        bne @play
        dey
        lda (k),y
        bne @play
        lda #0                          ; end of effect
        sta ch_ph,x
        ldy chofs,x
        sta $D201,y
        jmp @n
@play   ldy #0
        lda (k),y
        pha
        ldy #1
        lda (k),y
        ldy chofs,x
        sta $D201,y
        pla
        sta $D200,y
        lda ch_pl,x
        clc
        adc #2
        sta ch_pl,x
        bcc @n
        inc ch_ph,x
@n      inx
        cpx #2
        bne @l
        rts

; ---------------------------------------------------------------------------
;  torch flicker: cycle the flame and glow palette entries
; ---------------------------------------------------------------------------
flame_anim
        dec fl_t
        bmi @go
        rts
@go
        lda #4
        sta fl_t
        lda rng
        asl @
        bcc @r
        eor #$1D
@r      sta rng
        and #3
        tax
        lda mul15,x
        tax
        ldy #VB_PSEL
        lda #1
        sta (vbx),y
        ldy #VB_CSEL
        lda #PAL_FA1
        sta (vbx),y
        lda #3
        sta cnt
@f      ldy #VB_CR
        lda flame_data,x
        sta (vbx),y
        iny
        lda flame_data+1,x
        sta (vbx),y
        iny
        lda flame_data+2,x
        sta (vbx),y
        inx
        inx
        inx
        dec cnt
        bne @f
        ldy #VB_CSEL
        lda #PAL_AM3
        sta (vbx),y
        lda #2
        sta cnt
@g      ldy #VB_CR
        lda flame_data,x
        sta (vbx),y
        iny
        lda flame_data+1,x
        sta (vbx),y
        iny
        lda flame_data+2,x
        sta (vbx),y
        inx
        inx
        inx
        dec cnt
        bne @g
        lda frame                       ; shrine crystals pulse
        lsr @
        lsr @
        lsr @
        and #3
        tax
        lda mul9,x
        tax
        ldy #VB_CSEL
        lda #PAL_SG1
        sta (vbx),y
        lda #3
        sta cnt
@s      ldy #VB_CR
        lda shrine_data,x
        sta (vbx),y
        iny
        lda shrine_data+1,x
        sta (vbx),y
        iny
        lda shrine_data+2,x
        sta (vbx),y
        inx
        inx
        inx
        dec cnt
        bne @s
@x      rts

; ---------------------------------------------------------------------------
;  status panel
; ---------------------------------------------------------------------------
panel_build
        lda msg_t
        beq @ok
        lda pdirty
        and #3
        bne @ok
        rts
@ok     lda #<(WIN+$C00)
        sta bp
        lda #>(WIN+$C00)
        sta bp+1
        lda pdirty
        lsr @
        bcc @nhp
        lda pdirty
        and #$FE
        sta pdirty
        jsr panel_hp
        jmp @done
@nhp    lsr @
        bcc @nmp
        lda pdirty
        and #$FD
        sta pdirty
        jsr panel_mp
        jmp @done
@nmp    lsr @
        bcs @its
        lsr @
        bcc @wpn
        lda pdirty                      ; spell icon
        and #$F7
        sta pdirty
        jsr panel_spell
        jmp @done
@wpn    lda #0                          ; weapon icon
        sta pdirty
        jsr panel_weapon
        jmp @done
@its    lda pdirty
        and #$FB
        sta pdirty
        jsr items_fast
        lda #>(VR_PLIST+$200)
        sta plpage
        lda #1
        sta pready
        rts
@done   jsr end_list
        lda #>VR_PLIST
        sta plpage
        lda #1
        sta pready
        rts

panel_hp
        lda hp
        ldx hpmax
        jsr bar_len
        sta fw
        lda #<(BAR_HP_Y*320+BAR_HP_X)
        sta po
        lda #>(BAR_HP_Y*320+BAR_HP_X)
        sta po+1
        lda pois_n                      ; poisoned: a green bar
        bne @po
        lda #COL_HP_FULL
        ldy #COL_HP_HI
        bne @bar
@po     lda #COL_PO_FULL
        ldy #COL_PO_HI
@bar    ldx #COL_HP_EMPTY
        jsr draw_bar
        lda #0
        sta nlen
        lda hp
        jsr fmt_num
        lda #10
        jsr put_ch
        lda hpmax
        jsr fmt_num
        lda #<(NUM_HP_Y*320+NUM_HP_X)
        ldx #>(NUM_HP_Y*320+NUM_HP_X)
        ldy #7
        jmp draw_field

panel_mp
        lda mana
        ldx manamax
        jsr bar_len
        sta fw
        lda #<(BAR_MP_Y*320+BAR_MP_X)
        sta po
        lda #>(BAR_MP_Y*320+BAR_MP_X)
        sta po+1
        lda #COL_MP_FULL
        ldx #COL_MP_EMPTY
        ldy #COL_MP_HI
        jsr draw_bar
        lda #0
        sta nlen
        lda mana
        jsr fmt_num
        lda #10
        jsr put_ch
        lda manamax
        jsr fmt_num
        lda #<(NUM_MP_Y*320+NUM_MP_X)
        ldx #>(NUM_MP_Y*320+NUM_MP_X)
        ldy #7
        jmp draw_field

panel_items
        lda pot_h
        ldx #<(NUM_POTH_Y*320+NUM_POTH_X)
        ldy #>(NUM_POTH_Y*320+NUM_POTH_X)
        jsr item_num
        lda pot_m
        ldx #<(NUM_POTM_Y*320+NUM_POTM_X)
        ldy #>(NUM_POTM_Y*320+NUM_POTM_X)
        jsr item_num
        lda keys
        ldx #<(NUM_KEYS_Y*320+NUM_KEYS_X)
        ldy #>(NUM_KEYS_Y*320+NUM_KEYS_X)
        jsr item_num
        lda arrows
        ldx #<(NUM_ARROWS_Y*320+NUM_ARROWS_X)
        ldy #>(NUM_ARROWS_Y*320+NUM_ARROWS_X)
        jsr item_num
        lda gold
        ldx #<(NUM_GOLD_Y*320+NUM_GOLD_X)
        ldy #>(NUM_GOLD_Y*320+NUM_GOLD_X)
        jmp item_num

; item counters: only the glyph sources of the prebuilt list change
items_fast
        lda #0
        sta fidx
@f      ldx fidx
        ldy item_zp,x
        lda $0000,y
        pha
        lda #0
        sta nlen
        pla
        jsr fmt_num
        lda #0
        sta cnt
@c      lda fidx
        asl @
        adc fidx
        adc cnt
        tax
        lda boff_lo,x
        sta mp
        lda boff_hi,x
        sta mp+1
        ldx cnt
        lda #11
        cpx nlen
        bcs @sp
        lda nbuf,x
@sp     tax
        lda glyph_lo,x
        ldy #0
        sta (mp),y
        lda glyph_mid,x
        iny
        sta (mp),y
        inc cnt
        lda cnt
        cmp #3
        bne @c
        inc fidx
        lda fidx
        cmp #5
        bne @f
        rts
item_zp dta pot_h, pot_m, keys, arrows, gold
boff_lo
        .rept 15
        dta b(<(WIN+$E00+#*BCB_SIZE))
        .endr
boff_hi
        .rept 15
        dta b(>(WIN+$E00+#*BCB_SIZE))
        .endr

item_num
        stx po
        sty po+1
        pha
        lda #0
        sta nlen
        pla
        jsr fmt_num
        lda po
        ldx po+1
        ldy #3

draw_field
        sta po
        stx po+1
        sty fw
        ldx #BCB_SIZE-1
@t      lda bcb_glyph,x
        sta bcbt,x
        dex
        bpl @t
        lda #0
        sta cnt
@ch     ldx cnt
        lda #11
        cpx nlen
        bcs @sp
        lda nbuf,x
@sp     tax
        lda glyph_lo,x
        sta bcbt+BCB_SRC
        lda glyph_mid,x
        sta bcbt+BCB_SRC+1
        lda #^VR_FONT
        sta bcbt+BCB_SRC+2
        jsr set_pdst
        jsr emit
        lda po
        clc
        adc #6
        sta po
        bcc @n
        inc po+1
@n      inc cnt
        lda cnt
        cmp fw
        bne @ch
        rts

set_pdst
        lda po
        clc
        adc #<VR_PANEL
        sta bcbt+BCB_DST
        lda po+1
        adc #>VR_PANEL
        sta bcbt+BCB_DST+1
        lda #^VR_PANEL
        adc #0
        sta bcbt+BCB_DST+2
        rts

draw_bar
        sta tmp
        stx tmp2
        sty cnt
        ldx #BCB_SIZE-1
@t      lda bcb_fill,x
        sta bcbt,x
        dex
        bpl @t
        lda fw
        beq @empty
        sec
        sbc #1
        sta bcbt+BCB_W
        lda #BAR_H-1
        sta bcbt+BCB_H
        lda tmp
        sta bcbt+BCB_XOR
        jsr set_pdst
        jsr emit
        lda #0
        sta bcbt+BCB_H
        lda cnt
        sta bcbt+BCB_XOR
        jsr emit
@empty  lda fw
        cmp #BAR_W
        beq @x
        lda #BAR_W
        sec
        sbc fw
        sec
        sbc #1
        sta bcbt+BCB_W
        lda #BAR_H-1
        sta bcbt+BCB_H
        lda tmp2
        sta bcbt+BCB_XOR
        lda po
        clc
        adc fw
        sta po
        bcc @p
        inc po+1
@p      jsr set_pdst
        jsr emit
@x      rts

; A = val, X = max  ->  A = val*BAR_W/max
bar_len stx dv
        sta tmp
        lda #0
        sta q
        sta q+1
        lda #BAR_W
        sta r
        ldx #8
@m      asl q
        rol q+1
        asl r
        bcc @mn
        lda q
        clc
        adc tmp
        sta q
        bcc @mn
        inc q+1
@mn     dex
        bne @m
        lda #0
        ldx #16
@d      asl q
        rol q+1
        rol @
        bcs @sub
        cmp dv
        bcc @ns
@sub    sbc dv
        inc q
@ns     dex
        bne @d
        lda q
        cmp #BAR_W+1
        bcc @ok
        lda #BAR_W
@ok     rts

fmt_num sta tmp
        lda #0
        sta lead
        ldx #0
@h      lda tmp
        cmp #100
        bcc @hd
        sbc #100
        sta tmp
        inx
        bne @h
@hd     txa
        beq @t0
        jsr put_ch
        inc lead
@t0     ldx #0
@t      lda tmp
        cmp #10
        bcc @td
        sbc #10
        sta tmp
        inx
        bne @t
@td     txa
        bne @tp
        lda lead
        beq @o
        txa
@tp     jsr put_ch
@o      lda tmp
put_ch  ldx nlen
        sta nbuf,x
        inc nlen
        rts

; ---------------------------------------------------------------------------
;  data
; ---------------------------------------------------------------------------
dirmask dta 2,1,4,8
dxt     dta 0,0,$FF,1, $FF,1,$FF,1          ; (diagonals: knock-back from a diagonal blow)
dyt     dta 1,$FF,0,0, 1,1,$FF,$FF
walkseq dta 0,1,0,2
mul15   dta 0,15,30,45
chofs   dta 0,2

; blade sprite offsets and sword hit boxes, per direction (down up left right)
; (then the diagonals: down-left, down-right, up-left, up-right)
blade_ox dta 5, 5, $F2, 14,   $F3, 13, $F3, 13
blade_oy dta 14, $F4, 10, 10,  12, 12, $FB, $FB
hb_x0   dta 3, 3, $F2, 15,    $F2, 13, $F2, 13
hb_x1   dta 12, 12, 0, 29,    3, 30, 3, 30
hb_y0   dta 22, $F4, 8, 8,    13, 13, $F9, $F9
hb_y1   dta 31, 10, 17, 17,   29, 29, 10, 10   ; up: reaches low enemies (rats) close by
; the stick (joy bits: up down left right) as an 8-way direction ($FF: none)
joy8    dta $FF, 1, 0, $FF, 2, 6, 4, $FF, 3, 7, 5, $FF, $FF, $FF, $FF, $FF
thr_tab dta SPR_THRUST, SPR_THRUST+1, SPR_THRUST+2, SPR_THRUST+3
        dta SPR_THRUSTD, SPR_THRUSTD+1, SPR_THRUSTD+2, SPR_THRUSTD+3
rch_tab dta SPR_REACH, SPR_REACH+1, SPR_REACH+2, SPR_REACH+3
        dta SPR_REACH+2, SPR_REACH+3, SPR_REACH+2, SPR_REACH+3
bld_tab dta SPR_BLADE, SPR_BLADE+1, SPR_BLADE+2, SPR_BLADE+3
        dta SPR_BLADED, SPR_BLADED+1, SPR_BLADED+2, SPR_BLADED+3
bow_tab dta SPR_BOW, SPR_BOW+1, SPR_BOW+2, SPR_BOW+3
        dta SPR_BOW+2, SPR_BOW+3, SPR_BOW+2, SPR_BOW+3
arw_tab dta SPR_ARROW, SPR_ARROW+1, SPR_ARROW+2, SPR_ARROW+3
        dta SPR_ARROWD, SPR_ARROWD+1, SPR_ARROWD+2, SPR_ARROWD+3

sfx_lo  dta <sfd_swing, <sfd_hit, <sfd_hurt, <sfd_skdie, <sfd_warn, <sfd_die
        dta <sfd_door, <sfd_unlock, <sfd_locked, <sfd_pick
        dta <sfd_bow, <sfd_fire, <sfd_frost, <sfd_heal, <sfd_shld, <sfd_zap
        dta <sfd_reveal, <sfd_fizzle, <sfd_shrine, <sfd_click, <sfd_steam, <sfd_fanf, <sfd_fanf2, <sfd_beat, <sfd_vic, <sfd_vic2
sfx_hi  dta >sfd_swing, >sfd_hit, >sfd_hurt, >sfd_skdie, >sfd_warn, >sfd_die
        dta >sfd_door, >sfd_unlock, >sfd_locked, >sfd_pick
        dta >sfd_bow, >sfd_fire, >sfd_frost, >sfd_heal, >sfd_shld, >sfd_zap
        dta >sfd_reveal, >sfd_fizzle, >sfd_shrine, >sfd_click, >sfd_steam, >sfd_fanf, >sfd_fanf2, >sfd_beat, >sfd_vic, >sfd_vic2
sfd_steam dta 3,$04, 2,$05, 2,$05, 3,$05, 3,$04, 4,$04, 4,$03, 5,$03, 6,$02, 7,$02, 8,$01, 0,0
; the reward fanfare: C E G, then a held high C that fades (and a third under it)
sfd_fanf  dta 60,$A8, 60,$A8, 60,$A8, 60,$A4, 47,$A8, 47,$A8, 47,$A8, 47,$A4
          dta 40,$A8, 40,$A8, 40,$A8, 40,$A4
          dta 30,$AA, 30,$AA, 30,$A9, 30,$A9, 30,$A8, 30,$A8, 30,$A7, 30,$A6
          dta 30,$A5, 30,$A4, 30,$A3, 30,$A2, 30,$A1, 0,0
sfd_fanf2 dta 0,$A0, 0,$A0, 0,$A0, 0,$A0, 0,$A0, 0,$A0, 0,$A0, 0,$A0
          dta 0,$A0, 0,$A0, 0,$A0, 0,$A0
          dta 37,$A6, 37,$A6, 37,$A6, 37,$A6, 37,$A5, 37,$A5, 37,$A4, 37,$A4
          dta 37,$A3, 37,$A3, 37,$A2, 37,$A1, 0,0
sfd_click dta 40,$A6, 30,$A4, 0,0
sfd_door  dta 100,$A6, 92,$A6, 110,$A5, 96,$A5, 120,$A4, 104,$A4, 130,$A3, 112,$A2, 0,0
sfd_unlock dta 50,$AA, 50,$A0, 35,$A8, 35,$A0, 25,$A6, 25,$A4, 0,0
sfd_locked dta 220,$C6, 230,$C5, 240,$C3, 250,$C2, 0,0
sfd_pick  dta 60,$A8, 60,$A8, 45,$A8, 45,$A8, 30,$A8, 30,$A6, 30,$A4, 30,$A2, 0,0
sfd_bow   dta 10,$A8, 12,$A7, 14,$A5, 16,$A3, 18,$A1, 0,0
sfd_fire  dta 8,$88, 6,$8A, 5,$8B, 4,$8A, 3,$88, 3,$86, 2,$84, 2,$82, 0,0
sfd_frost dta 20,$A8, 15,$A6, 25,$A6, 18,$A5, 30,$A4, 22,$A3, 35,$A2, 0,0
sfd_heal  dta 80,$A8, 70,$A8, 60,$A8, 50,$A8, 45,$A7, 40,$A6, 35,$A4, 30,$A2, 0,0
sfd_shld  dta 100,$C6, 98,$C6, 96,$C6, 94,$C5, 92,$C4, 90,$C3, 88,$C2, 0,0
sfd_zap   dta 2,$8F, 4,$8E, 3,$8E, 8,$8C, 12,$8A, 16,$88, 20,$86, 30,$84, 40,$82, 0,0
sfd_reveal dta 40,$A6, 40,$A6, 32,$A6, 32,$A6, 27,$A6, 27,$A6, 20,$A6, 20,$A4, 20,$A2, 0,0
sfd_fizzle dta 200,$84, 180,$83, 220,$82, 0,0
sfd_shrine dta 60,$A8, 48,$A8, 40,$A8, 30,$A8, 30,$A7, 30,$A6, 30,$A5, 30,$A4, 30,$A3, 30,$A2, 0,0
sfd_swing dta 5,$84, 4,$86, 3,$87, 2,$86, 2,$84, 3,$83, 4,$82, 5,$81, 0,0
sfd_hit   dta 20,$8C, 30,$8A, 70,$2A, 90,$28, 110,$26, 130,$24, 150,$22, 0,0
sfd_hurt  dta 60,$AC, 70,$AB, 80,$AA, 95,$A9, 110,$A8, 130,$A6, 150,$A4, 170,$A2, 0,0
sfd_skdie dta 30,$8A, 120,$2A, 30,$88, 140,$28, 40,$87, 160,$26, 40,$85, 180,$24, 50,$83, 200,$22, 0,0
sfd_warn  dta 200,$C3, 200,$C4, 180,$C4, 180,$C5, 160,$C4, 160,$C3, 0,0
sfd_die   dta 40,$AC, 40,$AC, 50,$AB, 50,$AB, 60,$AA, 60,$AA, 75,$A9, 75,$A9
          dta 90,$A8, 90,$A8, 110,$A7, 110,$A7, 130,$A6, 130,$A6, 155,$A5, 155,$A5
          dta 180,$A4, 180,$A3, 210,$A2, 240,$A1, 0,0


glyph_lo
        .rept NGLYPHS
        dta b(<(VR_FONT+#*48))
        .endr
glyph_mid
        .rept NGLYPHS
        dta b(>(VR_FONT+#*48))
        .endr
col_lo
        .rept 32
        dta b(<(#*16))
        .endr
col_mid
        .rept 32
        dta b(>(#*16))
        .endr
row_mid
        .rept 20
        dta b(>(#*16*STEP))
        .endr
row_hi
        .rept 20
        dta b(^(#*16*STEP))
        .endr
probe_x dta 8, 8, 2, 13
probe_y dta 24, 15, 20, 20
mcol    dta 0, MAPC_FLOOR, MAPC_WALL, MAPC_DOOR, MAPC_GATE, MAPC_STAIRS, MAPC_SHRINE, MAPC_WALL, MAPC_SECRET, MAPC_WATER, MAPC_PIT
kind_class dta 3, 4, 2, 4             ; closed door, gate, hidden secret (looks like wall), sealed
mul9    dta 0, 9, 18, 27
bitv    dta 1, 2, 4, 8, 16, 32, 64, 128
spell_cost dta 5, 6, 5, 6, 8, 4
arm_def  dta 0, 3, 4, 6                    ; what each armour takes off a blow
amu_mp   dta 20, 30, 45                 ; max mana: no amulet, small, large
; projectile launch point (from the heroine's top-left) and speed per direction
pl_x    dta 8, 8, 0, 16,  1, 15, 1, 15
pl_y    dta 22, 2, 14, 14,  21, 21, 4, 4
pdx     dta 0, 0, $FF, 1,  $FF, 1, $FF, 1
bow_ox  dta 1, 1, $FE, 13,  $FE, 13, $FE, 13
bow_oy  dta 15, 4, 6, 6,  10, 10, 2, 2
pdy     dta 1, $FF, 0, 0,  1, 1, $FF, $FF

        icl '../build/msgs.inc'
        icl '../build/sfont.inc'
        icl '../build/ending.inc'
        icl '../build/title.inc'
        icl '../build/level.inc'

xdl_tpl dta a(XDLC_OVOFF|XDLC_RPTL), 23
        dta a(XDLC_GMON|XDLC_RPTL|XDLC_OVADR|XDLC_ATT), VIEW_H-1
xdl_ov1 = *-xdl_tpl
        dta b(<VR_DISP), b(>VR_DISP), b(^VR_DISP), a(STEP)
        dta b($11), b($FF)
        dta a(XDLC_GMON|XDLC_RPTL|XDLC_OVADR|XDLC_END), PANEL_H-1
xdl_pan = *-xdl_tpl
        dta b(<VR_PANEL), b(>VR_PANEL), b(^VR_PANEL), a(320)
xdl_len = *-xdl_tpl

bcb_tile
        dta 0,0,0, a(16), 1
        dta 0,0,0, a(STEP), 1
        dta a(15), 15, $FF, 0, 0, 0, 0, BM_COPY|BM_NEXT
bcb_copy_room
        dta b(<VR_CLEAN), b(>VR_CLEAN), b(^VR_CLEAN), a(STEP), 1
        dta b(<VR_DISP), b(>VR_DISP), b(^VR_DISP), a(STEP), 1
        dta a(STEP-1), 159, $FF, 0, 0, 0, 0, BM_COPY|BM_NEXT
bcb_restore
        dta 0,0,0, a(STEP), 1
        dta 0,0,0, a(STEP), 1
        dta a(15), 23, $FF, 0, 0, 0, 0, BM_COPY|BM_NEXT
bcb_draw
        dta 0,0,0, a(16), 1
        dta 0,0,0, a(STEP), 1
        dta a(15), 23, $FF, 0, 0, 0, 0, BM_TRANS|BM_NEXT
bcb_icon                                ; 16x16 spell icon -> panel slot
        dta 0,0,0, a(16), 1
        dta b(<(VR_PANEL+5*320+148)), b(>(VR_PANEL+5*320+148)), b(^(VR_PANEL+5*320+148)), a(320), 1
        dta a(15), 15, $FF, 0, 0, 0, 0, BM_COPY|BM_NEXT
bcb_pkeep                               ; whole panel -> spare copy
        dta b(<VR_PANEL), b(>VR_PANEL), b(^VR_PANEL), a(320), 1
        dta b(<VR_PANEL_CLEAN), b(>VR_PANEL_CLEAN), b(^VR_PANEL_CLEAN), a(320), 1
        dta a(319), PANEL_H-1, $FF, 0, 0, 0, 0, BM_COPY|BM_NEXT
bcb_pclean                              ; banner area back from the copy
        dta b(<(VR_PANEL_CLEAN+2*320+124)), b(>(VR_PANEL_CLEAN+2*320+124)), b(^(VR_PANEL_CLEAN+2*320+124)), a(320), 1
        dta b(<(VR_PANEL+2*320+124)), b(>(VR_PANEL+2*320+124)), b(^(VR_PANEL+2*320+124)), a(320), 1
        dta a(MSG_W-1), 21, $FF, 0, 0, 0, 0, BM_COPY|BM_NEXT
bcb_glyph
        dta 0,0,0, a(6), 1
        dta 0,0,0, a(320), 1
        dta a(5), 7, $FF, 0, 0, 0, 0, BM_COPY|BM_NEXT
bcb_clear                               ; 512 x 160 of black in a room bitmap
        dta 0,0,0, a(0), 0
        dta 0,0,0, a(STEP), 1
        dta a(STEP-1), 159, 0, 0, 0, 0, 0, BM_COPY|BM_NEXT
bcb_mfill                               ; automap rectangle
        dta 0,0,0, a(0), 0
        dta 0,0,0, a(STEP), 1
        dta a(3), 3, 0, 0, 0, 0, 0, BM_COPY|BM_NEXT
bcb_fill
        dta 0,0,0, a(0), 0
        dta 0,0,0, a(320), 1
        dta a(0), 0, 0, 0, 0, 0, 0, BM_COPY|BM_NEXT

msg_novbxe
        dta c'SHADOWS OF THE DEEP needs a VBXE (FX core).', $9B
msg_end

; ---- low health: a heartbeat, and the health bar flashes with it
beat_tick
        lda hst
        cmp #HS_DEAD
        beq @off
        lda hpmax                       ; under a quarter of her health
        lsr @
        lsr @
        cmp hp
        beq @off
        bcc @off
        dec beat_t
        bpl @fl
        lda #48
        sta beat_t
        lda #SFX_BEAT
        ldx #1
        jsr sfx_play
        lda #8
        sta beat_f
        lda #1
        jmp hp_col
@fl     lda beat_f
        beq @x
        dec beat_f
        bne @x
        lda #0
        jmp hp_col
@off    lda beat_f
        beq @x
        lda #0
        sta beat_f
        jmp hp_col
@x      rts

; the health bar's two reds: A = 0 as they are, 1 flashed white
hp_col  sta hc_m
        ldy #VB_PSEL
        lda #1
        sta (vbx),y
        ldy #VB_CSEL
        lda #COL_HP_FULL
        sta (vbx),y
        ldx #0
@e      ldy #VB_CR
@c      lda hc_m
        beq @n
        lda #$FE
        bne @w
@n      lda pal_data+COL_HP_FULL*3,x
@w      sta (vbx),y
        inx
        iny
        cpy #VB_CB+1
        bne @c
        cpx #6
        bne @e
        rts

flame_data  ins '../build/flame.bin', 0, 60
shrine_data ins '../build/flame.bin', 60, 36

code_end
        .print "code end ", code_end

        .if code_end > LOADBUF
        .error "code overlaps the load buffer"
        .endif

; ---- uninitialised RAM, under the OS ROM (switched off while the game runs) --
OSRAM   = $D800
        org OSRAM
bcbt    .ds BCB_SIZE
sp_n    .ds 1
sp_xl   .ds MAXSPR
sp_xh   .ds MAXSPR
sp_yl   .ds MAXSPR
sp_yh   .ds MAXSPR
sp_id   .ds MAXSPR
sp_md   .ds MAXSPR
sp_cl   .ds MAXSPR
sp_fl   .ds MAXSPR
sp_fh   .ds MAXSPR
order   .ds MAXSPR
pv_n    .ds 1
pv_xl   .ds MAXSPR
pv_xh   .ds MAXSPR
pv_yl   .ds MAXSPR
pv_yh   .ds MAXSPR
pv_w    .ds MAXSPR
pv_h    .ds MAXSPR
e_st    .ds MAXE
e_tm    .ds MAXE
e_th    .ds MAXE
e_dir   .ds MAXE
e_hp    .ds MAXE
e_xl    .ds MAXE+1                   ; +1: the boss, for sight tests
e_xh    .ds MAXE+1                   ; +1: the boss, for sight tests
e_yl    .ds MAXE+1                   ; +1: the boss, for sight tests
e_yh    .ds MAXE+1                   ; +1: the boss, for sight tests
e_fr    .ds MAXE
e_an    .ds MAXE
e_hit   .ds MAXE
e_kb    .ds MAXE
e_type  .ds MAXE
e_ns    .ds 1
edmg    .ds 1
sk_t    .ds MAXFX
sk_id   .ds MAXFX
sk_xl   .ds MAXFX
sk_xh   .ds MAXFX
sk_yl   .ds MAXFX
sk_yh   .ds MAXFX
p_t     .ds MAXP
p_dir   .ds MAXP
p_life  .ds MAXP
p_xl    .ds MAXP
p_xh    .ds MAXP
p_yl    .ds MAXP
p_yh    .ds MAXP
fxid    .ds 1
fxt     .ds 1
fxo     .ds 1
hitdir  .ds 1
hitdmg  .ds 1
spells  .ds 1
cur_spell .ds 1
shield_t .ds 1
castreq .ds 1
bowreq  .ds 1
selprev .ds 1
optprev .ds 1
msg_t   .ds 1
swdmg .ds 1
h_magic .ds 1                       ; a spell is striking (no shield turns it)
armor   .ds 1                       ; 0 leather, 1 reinforced, 2 scale, 3 enchanted chainmail
amulet  .ds 1
obj_flag .ds MAXOBJS
sh_used .ds MAXSHRINES
ob_i    .ds 1
pois_n  .ds 1
pois_t  .ds 1
cl_t    .ds MAXCL
e_sum   .ds MAXE                        ; summoned by the boss (never returns)
e_grd   .ds MAXE                        ; a knight's shield is up (once struck)
tm_f    .ds 1                           ; time played
tt_n    .ds 1                           ; title: frames shown
tr_shr  .ds 1                           ; the shrine she walked into
tr_lock .ds 1                           ; traded at a shrine: until she steps
tr_sel  .ds 1                           ; the trader's chosen row
tr_jp   .ds 1                           ; the stick, last frame (trader)
tm_s    .ds 1
tm_m    .ds 1
tm_h    .ds 1
ge_i    .ds 1                           ; the ending's page
glanced .ds 1                           ; the last blow was turned by a shield
kn_hint .ds 1                           ; the knights' hint has been shown
bs_st   .ds 1
bs_tm   .ds 1
bs_hp   .ds 1
bs_fl   .ds 1
bs_seq  .ds 1
bs_hit  .ds 1
bs_iv   .ds 1
st_fast .ds 1
adir    .ds 1                           ; the way she attacks: 0-3 as dir, 4-7 diagonals
last8   .ds 1                           ; the stick's last 8-way direction
wmsg    .ds 1                           ; water hint shown in this room
sol_p   .ds 1                           ; is_solid for a projectile (water is open)
sol_w   .ds 1                           ; ... and it is over still water at
sol_x   .ds 1                           ;     (sol_x, sol_y)
sol_y   .ds 1
ty_s    .ds 1
ice_n   .ds 1
ice_t   .ds 1
ice_cr  .ds 1
ice_tx  .ds ICE_MAX
ice_ty  .ds ICE_MAX
ice_or  .ds ICE_MAX
st_g    .ds 1
st_t    .ds 1
st_y    .ds 1
st_n    .ds 1
bt_kind .ds 1                           ; 1 while bcbt holds the sprite-draw template
bs_n    .ds 1
bs_txl  .ds 1
bs_txh  .ds 1
bs_tyl  .ds 1
bs_tyh  .ds 1
bs_ox   .ds 2
boss_dead .ds 1
cl_xl   .ds MAXCL
cl_xh   .ds MAXCL
cl_yl   .ds MAXCL
cl_yh   .ds MAXCL
fl_n    .ds 1
fl_pend .ds 1
fl_cx   .ds 1
fl_cy   .ds 1
fl_x    .ds FL_MAX
fl_y    .ds FL_MAX
p_ltx   .ds MAXP
p_lty   .ds MAXP
cur_level .ds 1
lvchg   .ds 1
ll_n    .ds 1
ll_kind .ds 1
ll_d    .ds 3
ll_len  .ds 2
        .if XFULL
lldir   .ds 64                          ; a level's directory, from the banks
z_mode  .ds 1
z_pb    .ds 1
z_bk    .ds 1
z_pg    .ds 1
z_p0    .ds 1
z_p1    .ds 1
z_p2    .ds 1
z_rp    .ds 1
z_nb    .ds 1
z_fl    .ds 1
z_t     .ds 1
z_t2    .ds 1
z_n     .ds 1
z_ry    .ds 1
        .endif
ll_bank .ds 1
ll_src  .ds 2
ll_dir  .ds 2
mus_on  .ds 1
mus_t   .ds 1
mus_pos .ds 1
mus_mv  .ds 1
mus_bv  .ds 1
stairs_done .ds 1
pz_t    .ds 1
msgreq  .ds 1
msgid   .ds 1
mready  .ds 1
weapon  .ds 1
frame   .ds 1
cp_room .ds 1
cp_xl   .ds 1
cp_xh   .ds 1
cp_yl   .ds 1
cp_yh   .ds 1
pi      .ds 1
ch_pl   .ds 2
ch_ph   .ds 2
ra_x0   .ds 2
ra_x1   .ds 2
ra_y0   .ds 2
ra_y1   .ds 2
rb_x0   .ds 2
rb_x1   .ds 2
rb_y0   .ds 2
rb_y1   .ds 2
ddx     .ds 2
ddy     .ds 2
adx     .ds 1
ady     .ds 1
oex     .ds 2
oey     .ds 2
e_sxl   .ds MAXE
e_sxh   .ds MAXE
e_syl   .ds MAXE
e_syh   .ds MAXE
room    .ds 1
rw      .ds 1
rh      .ds 1
maxcx   .ds 1
maxcy   .ds 1
stamp   .ds 1
pstamp  .ds 1
ftx     .ds 1
fty     .ds 1
lftx    .ds 1
lfty    .ds 1
fq_h    .ds 1
fq_t    .ds 1
fogx    .ds 1
fogskip .ds 1
vpend   .ds 1
mapreq  .ds 1
invreq  .ds 1
iv_wl   .ds 1
iv_wh   .ds 1
door_cd .ds 1
nold    .ds 1
pk_i    .ds 1
pk_e    .ds 1
mr      .ds 1
mw      .ds 1
mh      .ds 1
mxl     .ds 1
mxh     .ds 1
myy     .ds 1
runc    .ds 1
runx    .ds 1
blink   .ds 1
maprow_lo .ds 20
maprow_hi .ds 20
exprow_lo .ds 20
exprow_hi .ds 20
visrow_lo .ds 20
visrow_hi .ds 20
vt      .ds 256                         ; [255] stays 0: 'no such tile'
voff_lo .ds NVIS
voff_hi .ds NVIS
lhalf   .ds 1
wi      .ds 1
oldpend .ds 1
vstage  .ds 1
ohalf   .ds 1
busy    .ds 1
plpage  .ds 1
fidx    .ds 1
vend    .ds 1
vbm     .ds 2
vbe     .ds 2
oftx    .ds 1
ofty    .ds 1
list_ftx .ds 2
list_fty .ds 2
door_flag .ds MAXDOORS
taken   .ds MAXPICKUPS
        .align $100
fq_x    .ds 256
fq_y    .ds 256
fq_m    .ds 256
lk0     .ds 256
lk1     .ds 256
cur_map .ds $300                        ; visa must sit a whole number of pages after
visa    .ds $300
explored .ds $300                       ; this room only; the rest is in VRAM
vxl     .ds 2
vxp     .ds 1
; Milestone 16-19 state (cleared at power-on)
rwon    .ds 32
amb_sv  .ds 8
e_champ .ds MAXE
drp_t   .ds 2
drp_k   .ds 2
drp_tx  .ds 2
drp_ty  .ds 2
beat_t  .ds 1
beat_f  .ds 1
hc_m    .ds 1
amb_on  .ds 1
amb_m   .ds 1
amb_i   .ds 1
amb_e   .ds 1
amb_n   .ds 1
drp_e   .ds 1
drp_g   .ds 1
drp_i   .ds 1
note_req .ds 1
n_sec   .ds 1
n_fall  .ds 1
tut_f   .ds 1
pausereq .ds 1
readreq .ds 1
rd_n    .ds 1
rd_i    .ds 1
mt_s    .ds 1
blind_t .ds 2
hstop   .ds 1
shake   .ds 1
bd_prev .ds 1
lvs_m   .ds 1
lvs_i   .ds 1
lv_tgt  .ds 1
pk_full .ds 1
ram_end
        .if ram_end > HI_B
        .error "work RAM runs into the HI_B tables"
        .endif
        .print "code $2000-", code_end, "  ram to ", ram_end

        ini detect

; ---------------------------------------------------------------------------
;  data chunks: loaded to LOADBUF, then copied to VRAM by vram_chunk
; ---------------------------------------------------------------------------
.macro VCHUNK file, offset, length, dest
        org LOADBUF
        dta a(:length)
        dta b(<(:dest)), b(>(:dest)), b(^(:dest))
        ins :file, :offset, :length
        ini vram_chunk
.endm

        .if XFULL
.macro ZCHUNK file, length, dest
        org LOADBUF
        dta a(:length)
        dta b(<(:dest)), b(>(:dest)), b(^(:dest))
        ins :file
        ini vram_zchunk
.endm
        org $8F80                       ; (past LOADBUF's largest chunk; CODE2,
                                        ; loaded after the chunks, writes over it)
; INIT for each boot chunk at LOADBUF: raw length, VRAM address, crunched data
vram_zchunk
        lda vbx+1
        beq @x
        sei
        lda #0
        sta NMIEN
        lda PORTB                       ; (the history is under the OS ROM)
        pha
        and #$FE
        sta PORTB
        ldy #VB_MEMAC_CTRL
        lda #MEMAC_CTRL_VAL
        sta (vbx),y
        lda LOADBUF                     ; raw length, VRAM address
        sta ll_len
        lda LOADBUF+1
        sta ll_len+1
        lda LOADBUF+2
        sta ll_d
        lda LOADBUF+3
        sta ll_d+1
        lda LOADBUF+4
        sta ll_d+2
        lda #1
        sta ll_kind
        lda #0
        sta z_mode
        lda #<(LOADBUF+5)
        sta z_in+1
        lda #>(LOADBUF+5)
        sta z_in+2
        jsr z_oinit
        jsr z_unpack
        lda #0
        ldy #VB_MEMAC_BANK
        sta (vbx),y
        pla
        sta PORTB
        lda #$40
        sta NMIEN
        cli
@x      rts

        .if * > $9000
        .error "vram_zchunk too big"
        .endif
        icl '../build/chunks_x.inc'
        .else
        org CARTFLAG                    ; not from the cartridge (its loader sets $C7 last)
        dta 0
        icl '../build/chunks.inc'
        .endif

; ---------------------------------------------------------------------------
;  tables that live under the OS ROM.  The XEX can't load there (the OS - and
;  SpartaDOS X - own that RAM while loading), so they load to STAGE and main
;  copies them up once the OS is off.  They come after the VRAM chunks: those
;  borrow the MEMAC window at $9000.
; ---------------------------------------------------------------------------
        org HI_A, STAGE                 ; $C600-$CFFF: sight tables
hia_beg
        icl '../build/vis.inc'
; cold code that runs only with the OS off lives here too
; ===========================================================================
;  THE SHRINE OFFERING: gold for potions and arrows, over the dungeon view
; ===========================================================================
TR_N   = 4                              ; rows: 3 wares and Leave
TR_X   = 36                             ; the rows' left edge
; row 0 is Leave (where the cursor starts: a stray press only leaves);
; rows 1-3 the wares (tables indexed by row)
tr_price dta 0, 30, 30, 15              ; healing potion, mana potion, 10 arrows
tr_most  dta 0, POT_MAX, POT_MAX, 99                ; (no more than this carried)
tr_zp    dta 0, pot_h, pot_m, arrows
tr_add   dta 0, 1, 1, 10
tr_name  dta ITX_LEAVE, ITX_HPOT, ITX_MPOT, ITX_ARR10
tr_spr   dta 0, SPR_PICK+2, SPR_PICK+3, SPR_PICK+4
tr_y     dta 40, 62, 84, 106

trade_screen
        lda #0
        sta tr_sel
        sta fire
        jsr scr_flush
        jsr blit_wait
        lda #0
        sta WIN+xdl_ov1
        sta WIN+xdl_ov1+1
        lda #^VR_DISP
        sta WIN+xdl_ov1+2
        lda joy
        sta tr_jp
@draw   jsr tr_draw
@wait   jsr wait_safe
        jsr flame_anim
        jsr mus_update
        jsr read_input
        lda quit
        beq @nq
        jmp @close
@nq     lda joy                         ; up and down: a new push moves
        tax
        eor tr_jp
        and joy
        stx tr_jp
        tax
        and #1
        beq @nu
        lda tr_sel
        beq @wait
        dec tr_sel
        jmp @mv
@nu     txa
        and #2
        beq @nd
        lda tr_sel
        cmp #TR_N-1
        bcs @wait
        inc tr_sel
@mv     lda #SFX_CLICK
        ldx #1
        jsr sfx_play
        jmp @draw
@nd     lda fire
        beq @wait
        ldx tr_sel
        beq @close
        lda gold                        ; can she pay, and carry it?
        cmp tr_price,x
        bcc @no
        ldy tr_zp,x
        lda $0000,y
        cmp tr_most,x
        bcs @no
        clc
        adc tr_add,x
        cmp tr_most,x
        bcc @st
        lda tr_most,x
@st     sta $0000,y
        lda gold
        sec
        sbc tr_price,x
        sta gold
        lda #4
        jsr set_dirty
        lda #SFX_PICK
        ldx #0
        jsr sfx_play
        jmp @draw
@no     lda #SFX_LOCKED
        ldx #0
        jsr sfx_play
        jmp @wait
@close  lda #1
        sta tr_lock
        jmp scr_close

tr_draw jsr bat_init
        ldx #0                          ; frame, panel, rule (the inventory's)
@r      stx ob_i
        lda iv_rx,x
        sta px
        lda iv_rxh,x
        sta px+1
        lda iv_ry,x
        sta py
        lda iv_rw,x
        sta iv_wl
        lda iv_rwh,x
        sta iv_wh
        lda iv_rh,x
        sta mh
        lda iv_rc,x
        jsr iv_rect
        ldx ob_i
        inx
        cpx #3
        bne @r
        ldx #3                          ; a frame round the chosen row
@f      stx ob_i
        lda tr_fx,x
        sta px
        lda #0
        sta px+1
        ldy tr_sel
        lda tr_y,y
        clc
        adc tr_fy,x
        sta py
        lda tr_fw,x
        sta iv_wl
        lda #0
        sta iv_wh
        lda tr_fh,x
        sta mh
        lda #COL_UI4
        jsr iv_rect
        ldx ob_i
        dex
        bpl @f
        ldx #0                          ; labels
@l      stx ob_i
        lda tr_tx,x
        sta px
        lda tr_txh,x
        sta px+1
        lda tr_ty,x
        sta py
        lda tr_tid,x
        jsr iv_text
        ldx ob_i
        inx
        cpx #TR_NTEXT
        bne @l
        ldx #0                          ; the wares
@w      stx ob_i
        lda #<TR_X
        sta px
        lda #0
        sta px+1
        lda tr_y,x
        sta py
        cpx #0
        beq @nm
        ldy tr_spr,x
        jsr iv_icon
@nm     ldx ob_i
        lda #<(TR_X+22)
        sta px
        lda #0
        sta px+1
        lda tr_y,x
        clc
        adc #4
        sta py
        lda tr_name,x
        jsr iv_text
        ldx ob_i
        beq @nx
        lda #<(TR_X+140)                ; how many she has
        sta px
        lda tr_zp,x
        tay
        lda $0000,y
        jsr iv_num
        ldx ob_i
        lda #<(TR_X+180)                ; its price, in gold
        sta px
        lda #0
        sta px+1
        lda tr_price,x
        jsr iv_num
        ldx ob_i
        lda #<(TR_X+196)
        sta px
        lda #0
        sta px+1
        lda tr_y,x
        sta py
        ldy #SPR_PICK+1
        jsr iv_icon
@nx     ldx ob_i
        inx
        cpx #TR_N
        bne @w
        lda #<(TR_X+140)                ; her gold
        sta px
        lda #0
        sta px+1
        lda #134
        sta py
        lda gold
        jsr iv_num
        lda #<(TR_X+160)
        sta px
        lda #130
        sta py
        ldy #SPR_PICK+1
        jsr iv_icon
        jmp bat_end

tr_fx   dta TR_X-4, TR_X-4, TR_X-4, TR_X+215     ; the frame: top, bottom, left, right
tr_fy   dta $FE, 17, $FE, $FE
tr_fw   dta 220, 220, 1, 1
tr_fh   dta 1, 1, 20, 20
TR_NTEXT = 5
tr_tx   dta <112, <(TR_X+134), <(TR_X+174), <(TR_X+22), <70
tr_txh  dta >112, >(TR_X+134), >(TR_X+174), >(TR_X+22), >70
tr_ty   dta 7, 26, 26, 134, 154
tr_tid  dta ITX_TRADER, ITX_HAVE, ITX_PRICE, ITX_YGOLD, ITX_TRHELP

; ---------------------------------------------------------------------------
;  THE ENDING: the pages (loaded with the final level to VR_ENDPG), the last
;  of them the credits with her time and gold filled in; then it starts over
; ---------------------------------------------------------------------------
game_end
        jsr mus_silence
        jsr sfx_init
        lda #0
        sta ge_i
@pg     lda #<VR_ENDPG
        sta a0
        lda ge_i                        ; (pages $300 apart)
        asl @
        adc ge_i
        adc #>VR_ENDPG
        sta a1
        lda #^VR_ENDPG
        sta a2
        lda #<STORY_BUF
        sta t16
        lda #>STORY_BUF
        sta t16+1
        lda #0
        sta vxl
        lda #3
        sta vxl+1
        lda #0
        jsr vr_xfer
        lda ge_i
        cmp #END_PAGES-1
        bne @show
        jsr ge_fill
@show   jsr story_show
        inc ge_i
        lda ge_i
        cmp #END_PAGES
        bne @pg
        jmp restart

; dead, and no gold for the shrine's offering: the game is over
game_over
        jsr mus_silence
        jsr sfx_init
        ldx #0
@c      lda go_page,x
        sta STORY_BUF,x
        inx
        cpx #go_end-go_page
        bne @c
        jsr story_show
        jmp restart
go_page ins '../build/gameover.bin'
go_end

; the credits' figures: h:mm:ss and gold
ge_fill lda tm_h
        clc
        adc #SF_DIGIT0
        sta STORY_BUF+END_H
        lda tm_m
        jsr ge_div10
        sta STORY_BUF+END_M0
        stx STORY_BUF+END_M1
        lda tm_s
        jsr ge_div10
        sta STORY_BUF+END_S0
        stx STORY_BUF+END_S1
        lda gold
        jsr ge_div10
        sta STORY_BUF+END_G0
        txa
        sec
        sbc #SF_DIGIT0
        jsr ge_div10
        sta STORY_BUF+END_G1
        stx STORY_BUF+END_G2
        cpx #SF_DIGIT0                  ; no leading noughts
        bne @x
        lda #0
        sta STORY_BUF+END_G2
        lda STORY_BUF+END_G1
        cmp #SF_DIGIT0
        bne @x
        lda #0
        sta STORY_BUF+END_G1
@x      jmp ge_fill2                    ; (secrets found, times fallen)

; A -> A = its units' glyph, X = its tens' glyph (tens up to 25)
ge_div10
        ldx #SF_DIGIT0
@l      cmp #10
        bcc @u
        sbc #10
        inx
        bne @l
@u      clc
        adc #SF_DIGIT0
        rts


; the title: left / right picks Normal or Hard, lit gold
tt_diff lda joy
        and #4
        beq @r
        lda #0
        beq @set
@r      lda joy
        and #8
        beq @pal
        lda #1
@set    cmp diff
        beq @pal
        sta diff
        lda #SFX_CLICK
        ldx #0
        jsr sfx_play
@pal    ldx #7                          ; one in 8 champions, 1 in 5 drops
        lda #56
        ldy diff
        beq @d
        ldx #3                          ; Hard: 1 in 4, and 1 in 10
        lda #28
@d      stx dif_ch
        sta dif_dr
        ldy #VB_PSEL
        lda #1
        sta (vbx),y
        ldy #VB_CSEL
        lda #TP_N
        sta (vbx),y
        lda #0
        jsr @word
        lda #1
@word   cmp diff
        bne @dim
        ldx #0
        beq @w
@dim    ldx #12                         ; (tp_dim follows tp_gold)
@w      lda #4
        sta cnt
@e      lda tp_gold,x
        ldy #VB_CR
        sta (vbx),y
        lda tp_gold+1,x
        ldy #VB_CG
        sta (vbx),y
        lda tp_gold+2,x
        ldy #VB_CB
        sta (vbx),y
        inx
        inx
        inx
        dec cnt
        bne @e
        rts


hia_end
        .if hia_end > $D000
        .error "HI_A block too big"
        .endif
        org HI_B, STAGE+(hia_end-hia_beg)   ; $EF00-$F3FF: sprite tables (page aligned)
hib_beg
        icl '../build/sprites.inc'
hib_end
        .if hib_end > BOSS_OVL
        .error "HI_B block runs into the boss overlay"
        .endif
        org STORY_BUF, STAGE+(hia_end-hia_beg)+(hib_end-hib_beg)
stb_beg                                 ; level 0's story page
        ins '../build/level0_story.bin'
stb_end
        .if STAGE+(hia_end-hia_beg)+(hib_end-hib_beg)+(stb_end-stb_beg) > $A000
        .error "staging area overflows"
        .endif
        .print "hi A $C600-", hia_end, "  hi B $EF00-", hib_end, "  overlay $", BOSS_OVL, "-", BOSS_OVL_END

        org LEVEL_RAM                   ; level 0 (the crypt) tables
        ins '../build/level0.blk'

; ---------------------------------------------------------------------------
;  CODE 2: after the level block, before the MEMAC window (plain RAM)
; ---------------------------------------------------------------------------
CODE2   = $85F0
        .if LEVEL_RAM+LEVEL_SIZE > CODE2
        .error "the level block runs into CODE2"
        .endif
        org CODE2
        icl '../build/sprdy.inc'

; ===========================================================================
;  MILESTONE 16: rewards won by clearing a room; the stairs back up, with
;  each level kept as she left it (in VRAM at VR_LVST + 256 * level)
; ===========================================================================
VR_LVST = $03F000

; A nonzero: the room's reward is out (its first foes have all fallen)
room_won
        ldy room
        lda rwon,y
        rts

; every frame: are the room's foes (and its boss) all down?
won_check
        jsr m19_tick                    ; (pause, journal, hints, heartbeat)
        lda note_req
        beq @nn
        jmp note_show
@nn     ldy room
        lda rwon,y
        bne @x
        jsr amb_check                   ; an ambush room seals its way out
        ldy room
        ldx #MAXE-1
@l      lda e_st,x
        beq @n
        cmp #ES_NONE
        bne @x
@n      dex
        bpl @l
        lda room                        ; a boss arena: the boss too
        cmp lv_boss_room
        bne @won
        lda boss_dead
        beq @x
        bne @had
@won    lda #1
        sta rwon,y
        lda sp_first+1,y                ; a room that had no foes: just so
        cmp sp_first,y
        bne @had
@x      rts
@had    lda #1
        sta rwon,y
        jsr amb_open                    ; the ambush is beaten: the way opens
        ldy room
        ldx pk_first,y                  ; a reward appears?
@p      txa
        cmp pk_first+1,y
        bcs @x
        lda pk_type,x
        cmp #6
        bne @pn
        lda taken,x
        beq @rw
@pn     inx
        bne @p
@rw     lda pk_tx,x
        sta tx_
        lda pk_ty,x
        sta ty_
        jsr tile_xy
        lda px
        clc
        adc #8
        sta px
        lda py
        clc
        adc #8
        sta py
        jsr spawn_spark
        lda #MSG_REWARD
        jsr msg_show
        lda #SFX_FANF
        ldx #0
        jsr sfx_play
        lda #SFX_FANF2
        ldx #1
        jmp sfx_play

; equipment A: 0 steel sword, 1 reinforced armour, 2 small amulet,
; 3 Heart of Stone, 4 enchanted chainmail, 5 large amulet
; (armour and amulets only ever go up a tier)
equip   cmp #0
        bne @a7
        lda #STEEL_DMG
@sw     cmp swdmg                       ; (never a step down)
        bcc @a5
        sta swdmg
@a5     rts
@a7     cmp #7                          ; the Silver Sword
        bne @a6
        lda #SILVER_DMG
        bne @sw
@a6     cmp #6                          ; the Runic Sword
        bne @a
        lda #RUNIC_DMG
        bne @sw
@a      cmp #1
        beq @arm
        cmp #8                          ; scale mail
        bne @a4
        lda #2
        bne @arm2
@a4     cmp #4
        bne @m
        lda #3
        bne @arm2
@arm    lda #1
@arm2   cmp armor
        bcc @x
        sta armor
@x      rts
@m      cmp #2
        beq @am1
        cmp #5
        bne @h
        lda #2
        bne @am2
@am1    lda #1
@am2    cmp amulet
        bcc @x
        sta amulet
        tax
        lda amu_mp,x                    ; max mana for that amulet
        sta manamax
        sta mana
        lda #2
        jmp set_dirty
@h      lda hpmax                       ; 3: Heart of Stone, +25 max health
        clc
        adc #25
        cmp #HP_CAP+1
        bcc @hs
        lda #HP_CAP
@hs     sta hpmax
        sta hp
        lda #1
        jmp set_dirty

pickups_update
        jsr drop_tick                   ; (Milestone 17: what creatures left)
        ldx room
        lda pk_first,x
        sta pk_i
        lda pk_first+1,x
        sta pk_e
@l      ldx pk_i
        cpx pk_e
        bcs @x
        lda taken,x
        bne @n
        lda pk_tx,x
        cmp ftx
        bne @n
        lda pk_ty,x
        cmp fty
        bne @n
        lda pk_type,x                   ; a reward waits for the room's
        cmp #6                          ; first foes to fall
        bne @tk
        jsr room_won
        beq @n
@tk     jsr pk_room                     ; can she carry it?
        bcs @full
        jsr take_pickup
@n      inc pk_i
        jmp @l
@x      rts
@full   inx                             ; (said once, not every frame)
        txa
        cmp pk_full
        beq @n
        sta pk_full
        lda #MSG_FULL
        jsr msg_show
        jmp @n


take_pickup
        lda #1
        sta taken,x
        lda pk_type,x
        bne @g
        inc keys
        jmp @d
@g      cmp #1
        bne @p
        lda gold
        clc
        adc #10
        cmp #GOLD_MAX+1
        bcc @gs
        lda #GOLD_MAX
@gs     sta gold
        jmp @d
@p      cmp #2
        bne @pm
        inc pot_h
        jmp @d
@pm     cmp #3
        bne @ar
        inc pot_m
        jmp @d
@ar     cmp #4
        bne @tm
        lda arrows
        clc
        adc #5
        cmp #100
        bcc @as
        lda #99
@as     sta arrows
        jmp @d
@tm     cmp #5
        beq @tome
        cmp #7                          ; a journal page
        bne @eq
        jmp note_take
@eq     lda pk_arg,x                    ; equipment
        jsr equip
        jmp @d
@tome   lda pk_arg,x                    ; spell book
        sta cur_spell
        tay
        lda bitv,y
        ora spells
        sta spells
        lda #8
        jsr set_dirty
@d      lda #4
        jsr set_dirty
        ldx pk_i
        lda pk_type,x                   ; tell her what she found
        tay
        lda pk_msg,y
        cpy #5
        bcc @m
        lda pk_arg,x
        clc
        adc pk_msg,y
@m      jsr msg_show
        ldx pk_i
        lda pk_tx,x
        sta tx_
        lda pk_ty,x
        sta ty_
        jsr tile_xy
        lda px
        clc
        adc #8
        sta px
        lda py
        clc
        adc #8
        sta py
        jsr spawn_spark
        ldx pk_i                        ; a spellbook or equipment: a fanfare
        lda pk_type,x
        cmp #5
        bcs @fan
        lda #SFX_PICK
        ldx #0
        jmp sfx_play
@fan    lda #SFX_FANF
        ldx #0
        jsr sfx_play
        lda #SFX_FANF2                  ; (a harmony on the other channel)
        ldx #1
        jmp sfx_play

; C set: she has no room for pickup X (5 of a potion, 150 gold)
pk_room lda pk_type,x
; C set: no room for a pickup of kind A
kind_full
        cmp #1
        bne @p
        lda gold
        cmp #GOLD_MAX
        rts
@p      cmp #2
        bne @m
        lda pot_h
        cmp #POT_MAX
        rts
@m      cmp #3
        bne @ok
        lda pot_m
        cmp #POT_MAX
        rts
@ok     clc
        rts

; the stair up: back to the level above (cartridge only)
go_up   lda CARTFLAG
        cmp #$C7
        bne @x
        lda cur_level
        beq @x
        sec
        sbc #1
        ldx #1
        jmp go_level
@x      rts

; to level A (X = 1: up), keeping this one as she leaves it
go_level
        sta lv_tgt
        stx lv_up
        lda #$A5
        sta lvs_mk
        lda #1
        jsr lvs_xfer
        lda lv_tgt
        jmp next_level

; after level_reset: the level's kept state (C set: she has been here)
lvs_load
        lda #0
        sta lvs_mk
        jsr lvs_xfer
        lda lvs_mk
        cmp #$A5
        rts

; A = 1 RAM -> VRAM, 0 VRAM -> RAM: every part of cur_level's state
lvs_xfer
        sta lvs_m
        ldx #0
@l      stx lvs_i
        lda lvs_off,x
        sta a0
        lda cur_level
        clc
        adc #>VR_LVST
        sta a1
        lda #^VR_LVST
        sta a2
        lda lvs_lo,x
        sta t16
        lda lvs_hi,x
        sta t16+1
        lda lvs_len,x
        sta vxl
        lda #0
        sta vxl+1
        lda lvs_m
        jsr vr_xfer
        ldx lvs_i
        inx
        cpx #LVS_N
        bne @l
        rts

; a new game: no level visited
lvs_clear
        lda #<VR_LVST
        sta a0
        lda #>VR_LVST
        sta a1
        lda #^VR_LVST
        sta a2
        lda #0
        sta vxl
        sta lv_up
        lda #$09                        ; (not the journal pages after it)
        sta vxl+1
        lda #2
        jmp vr_xfer

; where she comes into the level: A = the room (hx, hy, checkpoint set)
up_place
        lda boss_dead                   ; (a boss beaten before: no fanfare)
        sta bd_prev
        lda lv_up
        bne @up
        lda lv_start_room
        rts
@up     lda #0
        sta lv_up
        lda lv_dn_x
        sta hx
        sta cp_xl
        lda lv_dn_x+1
        sta hx+1
        sta cp_xh
        lda lv_dn_y
        sta hy
        sta cp_yl
        lda lv_dn_y+1
        sta hy+1
        sta cp_yh
        lda lv_dn_room
        sta cp_room
        rts

; ===========================================================================
;  MILESTONE 17: heartbeat, ambushes, champions, drops, journal pages, the
;  ending's secrets and falls
; ===========================================================================
VR_NOTES = $03F900                      ; the level's journal pages, $380 apart

; a simple random byte (X and Y kept)
rnd8    lda rseed
        asl @
        bcc @n
        eor #$1D
@n      sta rseed
        eor frame
        rts

; ---- ambush: entering an ambush room not yet won seals its exits
amb_check
        lda amb_on
        bne @x
        cpy lv_amb
        beq @go
        cpy lv_amb+1
        bne @x
@go     lda sp_first+1,y
        cmp sp_first,y
        beq @x
        lda #1
        sta amb_on
        lda #1
        jsr amb_tiles
        lda #MSG_AMBUSH
        jsr msg_show
        lda #SFX_DOOR
        ldx #1
        jmp sfx_play
@x      rts

; the ambush is beaten: the exits as they were
amb_open
        lda amb_on
        cmp #1
        bne @x
        lda #2
        sta amb_on
        lda #0
        jsr amb_tiles
        lda #MSG_UNSEAL2
        jsr msg_show
        lda #SFX_DOOR
        ldx #1
        jmp sfx_play
@x      rts

; A = 1: seal each exit tile (keeping what was there), 0: put them back
amb_tiles
        sta amb_m
        ldx room
        lda ex_first+1,x
        sta amb_e
        lda ex_first,x
        sta amb_i
        lda #0
        sta amb_n
@l      ldx amb_i
        cpx amb_e
        bcs @x
        ldy ex_ty,x
        sty ty_
        lda maprow_lo,y
        sta mp
        lda maprow_hi,y
        sta mp+1
        ldy ex_tx,x
        sty tx_
        ldx amb_n
        lda amb_m
        beq @put
        lda (mp),y
        sta amb_sv,x
        lda lv_tile_seal
        bne @set
@put    lda amb_sv,x
@set    sta (mp),y
        lda #0
        jsr fog_push
        inc amb_n
        inc amb_i
        bne @l
@x      lda #$FF                        ; what she can see: again
        sta lftx
        rts

; ---- champions: one creature in eight (not a summoned one), red, double health
champ_roll
        lda #0
        sta e_champ,x
        lda e_sum,x
        bne @x
        jsr rnd8
        and dif_ch                      ; (one in 8; on Hard one in 4)
        bne @x
        lda #1
        sta e_champ,x
        lda e_hp,x
        asl @
        bcc @h
        lda #255
@h      sta e_hp,x
@x      rts

; A = a creature's damage (X = ei): half as much again from a champion
set_edmg
        sta edmg
        lda e_champ,x
        beq @h
        jsr @half
@h      lda diff                        ; Hard: half as much again
        beq @x
@half   lda edmg
        lsr @
        clc
        adc edmg
        sta edmg
@x      rts

; drawing creature X (type Y): a champion pulses red as it walks
champ_spr
        lda e_champ,x
        beq @x
        lda frame
        and #8
        beq @x
        lda e_dir,x
        clc
        adc ty_sred,y
        sta sid
@x      rts

; ---- drops: creature X dies and may leave something (a champion always does)
drop_roll
        stx drp_e
        lda e_champ,x
        bne @ch
        jsr rnd8
        cmp dif_dr                      ; about one in five (Hard: one in ten)
        bcs @x
        jsr rnd8
        and #7
        tax
        lda drp_kind,x
        bne @go
@ch     jsr rnd8
        and #3
        tax
        lda drp_kch,x
@go     ldy #0                          ; a free slot (or the first)
        ldx drp_t
        beq @s
        iny
@s      sta drp_k,y
        ldx drp_e
        lda e_xl,x                      ; where its feet were
        clc
        adc #8
        pha
        lda e_xh,x
        adc #0
        tax
        pla
        jsr shr4
        sta drp_tx,y
        ldx drp_e
        lda e_yl,x
        clc
        adc #20
        pha
        lda e_yh,x
        adc #0
        tax
        pla
        jsr shr4
        sta drp_ty,y
        lda #250                        ; (about 8 seconds)
        sta drp_t,y
@x      ldx drp_e
        rts
drp_kind dta 1, 1, 1, 1, 4, 4, 2, 3     ; gold, arrows, a potion
drp_kch  dta 2, 3, 1, 2

; every frame: drops fade, and she picks them up
drop_tick
        ldy #1
@l      lda drp_t,y
        beq @n
        lda frame
        and #1
        bne @k
        lda drp_t,y
        sec
        sbc #1
        sta drp_t,y
        beq @n
@k      lda drp_tx,y
        cmp ftx
        bne @n
        lda drp_ty,y
        cmp fty
        bne @n
        lda hst
        cmp #HS_DEAD
        beq @n
        sty drp_e
        lda drp_k,y
        jsr kind_full
        ldy drp_e
        bcs @n
        jsr drop_give
        ldy drp_e
@n      dey
        bpl @l
        rts

; she takes drop Y
drop_give
        lda #0
        sta drp_t,y
        lda drp_k,y
        sta drp_g                       ; (drp_e still holds the slot)
        cmp #1
        bne @p
        lda gold
        clc
        adc #10
        cmp #GOLD_MAX+1
        bcc @g
        lda #GOLD_MAX
@g      sta gold
        jmp @d
@p      cmp #2
        bne @m
        inc pot_h
        jmp @d
@m      cmp #3
        bne @a
        inc pot_m
        jmp @d
@a      lda arrows
        clc
        adc #5
        cmp #100
        bcc @as
        lda #99
@as     sta arrows
@d      lda #4
        jsr set_dirty
        ldy drp_g
        lda pk_msg,y
        jsr msg_show
        lda #SFX_PICK
        ldx #0
        jmp sfx_play

; the drops, as pickups (blinking before they fade)
drop_sprites
        lda #1
        sta drp_i
@l      ldy drp_i
        lda drp_t,y
        beq @n
        cmp #50
        bcs @on
        lda frame
        and #4
        bne @n
@on     lda drp_tx,y
        sta tx_
        lda drp_ty,y
        sta ty_
        tax
        lda visrow_lo,x
        sta mp
        lda visrow_hi,x
        sta mp+1
        ldy tx_
        lda (mp),y
        cmp stamp
        bne @n
        ldy drp_i
        lda drp_k,y
        clc
        adc #SPR_PICK
        sta sid
        jsr tile_xy
        lda py
        clc
        adc #15
        sta fy
        lda py+1
        adc #0
        sta fy+1
        lda #0
        sta smode
        jsr add_sprite
@n      dec drp_i
        bpl @l
        rts

; ---- journal pages: picked up (X), then read at the next quiet moment
note_take
        lda #1
        sta taken,x
        lda pk_arg,x
        sec
        sbc #7                          ; (page 0, 1 -> 1, 2)
        sta note_req
        jsr secret_count
        lda #4
        jmp set_dirty

note_show
        lda note_req
        ldx #0
        stx note_req
; show page A from VRAM: 1, 2 the level's journal pages, 3-5 the help pages
page_show
        pha
        jsr scr_flush
        jsr sfx_init
        jsr blit_wait
        pla
        tax
        lda pg_lo-1,x
        sta a0
        lda pg_mid-1,x
        sta a1
        lda #^VR_NOTES
        sta a2
        lda #<STORY_BUF
        sta t16
        lda #>STORY_BUF
        sta t16+1
        lda #0
        sta vxl
        lda #3
        sta vxl+1
        lda #0
        jsr vr_xfer
        lda #SFX_REVEAL
        ldx #0
        jsr sfx_play
        jsr story_show
        jsr scr_close
        jsr blit_wait
        ldy #VB_VIDEO_CONTROL
        lda #VC_XDL_ENABLED|VC_NO_TRANS
        sta (vbx),y
        rts

; ---- the ending's figures: secrets found and falls
secret_found
        jsr secret_count
        jmp msg_show
secret_count
        inc n_sec
        bne @x
        dec n_sec
@x      rts
fell_msg
        inc n_fall
        bne @f
        dec n_fall
@f      ldx #4                          ; the first fall: how offerings work
        jsr tut_once
        beq @x
        ldx #5
        stx note_req
@x      jmp msg_show

; X = help bit (1 gold, 2 cyan, 4 falling): Z clear the first time (now marked)
tut_once
        pha
        txa
        and tut_f
        bne @no
        txa
        ora tut_f
        sta tut_f
        pla
        ldx #1
        rts
@no     pla
        ldx #0
        rts

; after a shrine is touched: a help page the first time, then the offerings
shrine_tut
        lda tr_shr
        bne @cy
        ldx #1
        jsr tut_once
        beq @tr
        lda #3
        jsr page_show
@tr     jmp trade_screen
@cy     ldx #2
        jsr tut_once
        beq @x
        lda #4
        jmp page_show
@x      rts

ge_fill2
        lda n_sec
        jsr ge_div10
        sta STORY_BUF+END_C0
        cpx #SF_DIGIT0                  ; (no leading noughts)
        bne @c
        ldx #0
@c      stx STORY_BUF+END_C1
        lda n_fall
        jsr ge_div10
        sta STORY_BUF+END_F0
        txa
        sec
        sbc #SF_DIGIT0
        jsr ge_div10
        sta STORY_BUF+END_F1
        stx STORY_BUF+END_F2
        cpx #SF_DIGIT0
        bne @x
        lda #0
        sta STORY_BUF+END_F2
        lda STORY_BUF+END_F1
        cmp #SF_DIGIT0
        bne @x
        lda #0
        sta STORY_BUF+END_F1
@x      rts

; journal pages and stats start from nothing (a new game)
m17_clear
        lda #0
        sta tut_f
        sta n_sec
        sta n_fall
        sta note_req
        sta beat_f
        rts

sfd_beat dta 230,$C6, 240,$C4, 250,$C2, 0,$C0, 0,$C0, 0,$C0, 0,$C0
         dta 230,$C4, 240,$C3, 250,$C1, 0,0

rseed   dta $A7

; ===========================================================================
;  MILESTONE 19: pause, journal re-reading, hit-stop, shake, automap title,
;  victory fanfare, stair hint, difficulty
; ===========================================================================
m19_tick
        jsr blind_tick
        lda CONSOL                      ; START: pause too
        and #1
        tax
        eor #1
        and st_prev
        stx st_prev
        beq @np
        inc pausereq
@np     lda pausereq
        beq @nr
        jsr pause_run
@nr     lda readreq
        beq @nv
        jsr read_run
@nv     lda boss_dead                   ; a boss has just fallen: the fanfare
        cmp bd_prev
        beq @ns
        sta bd_prev
        tax
        beq @ns
        lda #SFX_VIC
        ldx #0
        jsr sfx_play
        lda #SFX_VIC2
        ldx #1
        jsr sfx_play
@ns     lda tut_f                       ; first time in the room of a stair down
        and #8
        bne @nt
        lda room
        cmp lv_dn_room
        bne @nt
        lda lv_final
        bne @nt
        lda tut_f
        ora #8
        sta tut_f
        lda #MSG_STAIRSH
        jsr msg_show
@nt     jmp beat_tick

; Y = the bolt's type, A = the archer damage: bolts do BOLT_DMG; a wisp's
; also blinds her for BLIND_FR frames
bolt_hit
        cpy #PT_EBOLT
        bcc @x
        beq @b
        lda #<BLIND_FR
        sta blind_t
        lda #>BLIND_FR
        sta blind_t+1
        lda #$FF                        ; (what she can see: again, now)
        sta lftx
@b      lda #BOLT_DMG
@x      rts

blind_tick
        lda blind_t
        ora blind_t+1
        beq @x
        lda blind_t
        bne @d
        dec blind_t+1
@d      dec blind_t
        lda blind_t
        ora blind_t+1
        bne @x
        lda #$FF                        ; sight comes back
        sta lftx
@x      rts

; P or START: everything holds until pressed again
pause_run
        jsr mus_silence
        jsr sfx_init
        lda #MSG_PAUSED
        jsr msg_show
        jsr msg_draw
        jsr scr_flush
        lda #0
        sta pausereq
@w      jsr wait_safe
        jsr read_input
        lda CONSOL
        and #1
        tax
        eor #1
        and st_prev
        stx st_prev
        bne @out
        lda pausereq
        beq @w
@out    lda #0
        sta pausereq
        sta readreq
        sta fire
        sta castreq
        sta invreq
        sta mapreq
        lda #1                          ; (the banner goes next frame)
        sta msg_t
        rts

; R: this level's journal pages found, one after another
read_run
        lda #0
        sta readreq
        sta rd_n
        ldx #0
@l      cpx lv_npickups
        bcs @e
        lda pk_type,x
        cmp #7
        bne @n
        lda taken,x
        beq @n
        stx rd_i
        inc rd_n
        lda pk_arg,x
        sec
        sbc #7
        jsr page_show
        ldx rd_i
@n      inx
        bne @l
@e      lda rd_n
        bne @x
        lda #MSG_NOPAGES
        jmp msg_show
@x      rts

; a blow lands on creature ei: hold 2 frames (a kill 5, a champion's 9)
hit_stop
        ldx ei
        lda #2
        ldy e_hp,x
        bne @s
        lda #5
        ldy e_champ,x
        beq @s
        lda #9
@s      sta hstop
        rts

; every frame: C set while the action holds (music and sounds go on)
stop_tick
        lda hstop
        beq @x
        dec hstop
        jsr mus_update
        jsr sfx_update
        sec
        rts
@x      clc
        rts

; A = the blow she takes: tmp; 12 or more shakes the screen
hit_amt sta tmp
        cmp #12
        bcc @x
        lda #8
        sta shake
@x      rts

; A = camx, two pixels off every other frame of a shake
cam_shx lda shake
        beq @n
        dec shake
        and #2
        clc
        adc camx
        rts
@n      lda camx
        rts

; the automap: the level's name in the message bar, taking turns with its
; journal pages found (the map itself stays clear)
map_title
        lda #0                          ; pages: found / here
        sta rd_n
        sta rd_i
        sta mt_s
        ldx #0
@l      cpx lv_npickups
        bcs @t
        lda pk_type,x
        cmp #7
        bne @n
        inc rd_i
        lda taken,x
        beq @n
        inc rd_n
@n      inx
        bne @l
@t      ldx #MSG_JPG                    ; the figures into "JOURNAL PAGES 0/0"
        lda msg_lo,x
        sta k
        lda msg_hi,x
        sta k+1
        ldy #14
        lda rd_n
        sta (k),y
        ldy #16
        lda rd_i
        sta (k),y
        lda cur_level
        clc
        adc #MSG_LV0
mt_show jsr msg_show
        jsr msg_draw
        jmp scr_flush

; each frame of the automap: every two seconds or so, the other line
map_tick
        lda rd_i
        beq @x
        lda blink
        and #127
        bne @x
        lda mt_s
        eor #1
        sta mt_s
        beq @lv
        lda #MSG_JPG
        bne mt_show
@lv     lda cur_level
        clc
        adc #MSG_LV0
        bne mt_show
@x      rts

; Milestone 19: a boss falls - a rising call, then a held chord
sfd_vic  dta 81,$A8, 81,$A8, 81,$A4, 64,$A8, 64,$A8, 64,$A4, 53,$A8, 53,$A8, 53,$A4
         dta 40,$AA, 40,$AA, 40,$AA, 40,$A9, 40,$A9, 40,$A8, 40,$A8, 40,$A7, 40,$A6
         dta 40,$A5, 40,$A4, 40,$A3, 40,$A2, 40,$A1, 0,0
sfd_vic2 dta 0,$A0, 0,$A0, 0,$A0, 0,$A0, 0,$A0, 0,$A0, 0,$A0, 0,$A0, 0,$A0
         dta 53,$A7, 53,$A7, 53,$A7, 53,$A6, 53,$A6, 53,$A5, 53,$A5, 53,$A4, 53,$A4
         dta 53,$A3, 53,$A3, 53,$A2, 53,$A2, 53,$A1, 0,0
st_prev dta 1
diff    dta 0
dif_ch  dta 7
dif_dr  dta 56

LVS_N = 7
LVS_DR = 2
LVS_OB = LVS_DR+MAXDOORS
LVS_SH = LVS_OB+MAXOBJS
LVS_TK = LVS_SH+MAXSHRINES
LVS_RW = LVS_TK+MAXPICKUPS
        .if LVS_RW+32 > 256
        .error "level state too big"
        .endif
lvs_lo  dta <lvs_mk, <boss_dead, <door_flag, <obj_flag, <sh_used, <taken, <rwon
lvs_hi  dta >lvs_mk, >boss_dead, >door_flag, >obj_flag, >sh_used, >taken, >rwon
lvs_len dta 1, 1, MAXDOORS, MAXOBJS, MAXSHRINES, MAXPICKUPS, 32
lvs_off dta 0, 1, LVS_DR, LVS_OB, LVS_SH, LVS_TK, LVS_RW

lvs_mk  dta 0
lv_up   dta 0
code2_end
        .print "code 2 $85F0-", code2_end
        .if code2_end > $9000
        .error "CODE2 overflows into the window"
        .endif

        run main
