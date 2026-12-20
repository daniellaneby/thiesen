P20_PLANES      EQU 5
P20_COLOURS     EQU 32

                SECTION    Part20, CODE_P

; The picture has 20 letters, each in its own colour (1-20); everything else is colour 0.
; Part20_Index (the colour fading in) and Part20_Fade (0-15) come from MRocket2.
; The colour before it, Index-1, fades out with 15-Fade, so while a letter goes in
; the previous one goes out, and a letter fades out when the next one starts.
; Only these two colours are lit, in grey, so the picture starts all black.

Part20_Init:
                lea        Part20_Picture,a0
                lea        Part20_BitplanePointers+2,a1
                move.l     #BYTES_PER_BITPLANE,d0
                moveq      #P20_PLANES-1,d1
                jsr        SetBitplanes

                clr.w      Part20_Index
                clr.w      Part20_Fade

                move.l     #Part20_Copper,COP1LC(a6)
                rts

Part20_Run:
                move.l     FrameCounter,d0
                sub.l      #PART20_START_FRAME,d0         ; d0 = frame within the part
                lea        Part20_Tracks,a0
                jsr        Sync_ApplyTracks               ; Part20_Index, Part20_Fade

                lea        Part20_CopperColours+2,a1      ; Value word of the COLOR00 move
                moveq      #0,d2
                moveq      #P20_COLOURS-1,d0
.black:
                move.w     d2,(a1)
                addq.l     #4,a1
                dbf        d0,.black
                lea        Part20_CopperColours+2,a1

                move.w     Part20_Index,d0
                beq.s      .done                          ; 0 = nothing lit yet
                cmp.w      #P20_COLOURS-1,d0
                bhi.s      .done
                move.w     Part20_Fade,d1
                cmp.w      #15,d1
                bls.s      .fadeok
                moveq      #15,d1
.fadeok:
                lsl.w      #2,d0                          ; Index * 4, the copper move size
                move.w     d1,d2
                mulu.w     #$111,d2                       ; Fade 0-15 as grey $000-$fff
                move.w     d2,(a1,d0.w)                   ; Colour Index fades in

                cmp.w      #4,d0
                bls.s      .done                          ; Index 1 has no letter before it
                moveq      #15,d2
                sub.w      d1,d2
                mulu.w     #$111,d2
                move.w     d2,-4(a1,d0.w)                 ; Colour Index-1 fades out
.done:
                rts

Part20_Interrupt:
                rts

                SECTION    Part20_Data, DATA_P

; Part20_Index (1-21) and Part20_Fade (0-15) are defined in sync/sync_table.s
; and set by Sync_ApplyTracks (Part20_Tracks)

                SECTION    Part20_Copper, DATA_C

Part20_Copper:
                dc.w       DIWSTRT,$2c81
                dc.w       DIWSTOP,$2cc1
                dc.w       DDFSTRT,$0038
                dc.w       DDFSTOP,$00d0
                dc.w       FMODE,0
                dc.w       BPLCON0,$5200                  ; 5 bitplanes
                dc.w       BPLCON1,0
                dc.w       BPLCON2,0
                dc.w       BPLCON3,$0c00
                dc.w       BPLCON4,$0011
                dc.w       BPL1MOD,0
                dc.w       BPL2MOD,0
Part20_BitplanePointers:
                dc.w       BPL1PTH,0,BPL1PTL,0
                dc.w       BPL2PTH,0,BPL2PTL,0
                dc.w       BPL3PTH,0,BPL3PTL,0
                dc.w       BPL4PTH,0,BPL4PTL,0
                dc.w       BPL5PTH,0,BPL5PTL,0
Part20_CopperColours:
CLR             SET        0
                REPT       P20_COLOURS
                dc.w       COLOR0+CLR*2,0                ; All black, lit by Run
CLR             SET        CLR+1
                ENDR
                dc.w       $ffff,$fffe

                SECTION    Part20_Gfx, DATA_C

Part20_Picture:
                INCBIN     "gfx/amiga1.raw"
                EVEN
