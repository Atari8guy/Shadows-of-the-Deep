; Shadows of the Deep - cartridge loader, runs in page 6.
; Replays the XEX: a table in bank 0 at $A200 lists
;   1, dest(2), len(2), bank, src(2)   copy len bytes from cart bank:src to dest
;   2, addr(2)                         call an INIT routine
;   0, run(2)                          start the game
; Source data runs on across banks ($BFFF -> next bank $A000).
        opt h-
        org $0600
start
next    sta $D500               ; table lives in bank 0
        jsr rdt
        bne @go
        jmp done
@go     cmp #2
        beq init
        jsr rdt                 ; load segment
        sta dst1+1
        sta dst2+1
        jsr rdt
        sta dst1+2
        sta dst2+2
        jsr rdt
        sta len
        jsr rdt
        sta len+1
        jsr rdt
        sta cbank
        jsr rdt
        sta src1+1
        sta src2+1
        jsr rdt
        sta src1+2
        sta src2+2
        ldx cbank               ; segments never straddle a bank
        sta $D500,x
cl      lda len+1               ; whole pages
        beq part
        ldx #0
src1    lda $A000,x
dst1    sta $2000,x
        inx
        bne src1
        inc src1+2
        inc src2+2
        inc dst1+2
        inc dst2+2
        dec len+1
        jmp cl
part    ldx #0                  ; the rest
pl      cpx len
        bne src2
        jmp next
src2    lda $A000,x
dst2    sta $2000,x
        inx
        bne pl
        jmp next
init    jsr rdt
        sta jmpi+1
        jsr rdt
        sta jmpi+2
        jsr jmpi
        jmp next
done    lda #$C7                ; tell the game it came from the cartridge
        sta cartflag
        jsr rdt
        sta jmpi+1
        jsr rdt
        sta jmpi+2
        sta $D500               ; leave bank 0 in (cart header for RESET)
jmpi    jmp $FFFF
rdt     lda $A200
        inc rdt+1
        bne @x
        inc rdt+2
@x      cmp #0
        rts
len     .ds 2
cbank   .ds 1
        org $06FF
cartflag .ds 1
