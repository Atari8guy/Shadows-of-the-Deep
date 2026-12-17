; ---------------------------------------------------------------------------
; Shadows of the Deep - hardware equates
; ---------------------------------------------------------------------------

; ANTIC / GTIA / POKEY / PIA
DMACTL  = $D400
NMIEN   = $D40E
VCOUNT  = $D40B
COLBK   = $D01A
PRIOR   = $D01B
TRIG0   = $D010
CONSOL  = $D01F
KBCODE  = $D209
IRQEN   = $D20E
SKSTAT  = $D20F
PORTA   = $D300
PORTB   = $D301

; OS shadows (only used when returning to DOS)
SDMCTL  = $022F
POKMSK  = $0010
RUNAD   = $02E0
INITAD  = $02E2

; CIO (no-VBXE message only)
ICCOM   = $0342
ICBAL   = $0344
ICBAH   = $0345
ICBLL   = $0348
ICBLH   = $0349
CIOV    = $E456

; VBXE register offsets from the core base ($D640 or $D740)
VB_VIDEO_CONTROL = $00      ; W
VB_CORE_VERSION  = $00      ; R  ($10 = FX core)
VB_XDL_ADR0      = $01
VB_XDL_ADR1      = $02
VB_XDL_ADR2      = $03
VB_CSEL          = $04
VB_PSEL          = $05
VB_CR            = $06
VB_CG            = $07
VB_CB            = $08
VB_BL_ADR0       = $10
VB_BL_ADR1       = $11
VB_BL_ADR2       = $12
VB_BLITTER       = $13      ; W: 1 = start, R: busy
VB_MEMAC_CTRL    = $1E
VB_MEMAC_BANK    = $1F

VC_XDL_ENABLED   = $01
VC_XCOLOR        = $02
VC_NO_TRANS      = $04

; XDL control bits
XDLC_TMON   = $0001
XDLC_GMON   = $0002
XDLC_OVOFF  = $0004
XDLC_MAPON  = $0008
XDLC_MAPOFF = $0010
XDLC_RPTL   = $0020
XDLC_OVADR  = $0040
XDLC_OVSCRL = $0080
XDLC_CHBASE = $0100
XDLC_MAPADR = $0200
XDLC_MAPPAR = $0400
XDLC_ATT    = $0800
XDLC_HR     = $1000
XDLC_LR     = $2000
XDLC_END    = $8000

; blitter control-block field offsets (21 bytes per BCB)
BCB_SRC     = 0
BCB_SSTEPY  = 3
BCB_SSTEPX  = 5
BCB_DST     = 6
BCB_DSTEPY  = 9
BCB_DSTEPX  = 11
BCB_W       = 12
BCB_H       = 14
BCB_AND     = 15
BCB_XOR     = 16
BCB_COLL    = 17
BCB_ZOOM    = 18
BCB_PATT    = 19
BCB_CTRL    = 20
BCB_SIZE    = 21

BM_COPY     = 0
BM_TRANS    = 1
BM_NEXT     = 8
