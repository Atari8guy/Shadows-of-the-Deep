; Shadows of the Deep - cartridge boot stub (bank 0, and a copy in bank 127)
; The OS calls INIT, then RUN.  RUN copies the loader to page 6 and starts it.
        opt h-
        org $A000
init    rts
run     sta $D500               ; bank 0 (the old Atarimax powers up in bank 127)
        ldx #0
@c      lda $A100,x             ; loader image
        sta $0600,x
        inx
        bne @c
        jmp $0600
