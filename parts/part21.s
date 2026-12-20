P21_PLANES      EQU 5
P21_COLOURS     EQU 32

                SECTION    Part21, CODE_P

; The picture has 19 letters, each in its own colour (1-19); everything else is colour 0.
; From MRocket2: Part21_Index, the colour fading in, Part21_Prev, the colour fading out,
; and Part21_Fade (0-15). Index goes up through the letters and then back down, so Prev
; is not always Index-1. Index or Prev 0 = none. Colour Index is lit with Fade and
; colour Prev with 15-Fade, in grey, so the picture starts all black.

Part21_Init:
                lea        Part21_Picture,a0
                lea        Part21_BitplanePointers+2,a1
                move.l     #BYTES_PER_BITPLANE,d0
                moveq      #P21_PLANES-1,d1
                jsr        SetBitplanes

                clr.w      Part21_Index
                clr.w      Part21_Prev
                clr.w      Part21_Fade

                move.l     #Part21_Copper,COP1LC(a6)
                rts

Part21_Run:
                move.l     FrameCounter,d0
                sub.l      #PART21_START_FRAME,d0         ; d0 = frame within the part
                lea        Part21_Tracks,a0
                jsr        Sync_ApplyTracks               ; Part21_Index, Part21_Prev, Part21_Fade

                lea        Part21_CopperColours+2,a1      ; Value word of the COLOR00 move
                moveq      #0,d2
                moveq      #P21_COLOURS-1,d0
.black:
                move.w     d2,(a1)
                addq.l     #4,a1
                dbf        d0,.black
                lea        Part21_CopperColours+2,a1

                move.w     Part21_Fade,d1
                cmp.w      #15,d1
                bls.s      .fadeok
                moveq      #15,d1
.fadeok:
                move.w     Part21_Prev,d0                 ; Fading out first, so Index wins if they are the same
                beq.s      .noprev
                cmp.w      #P21_COLOURS-1,d0
                bhi.s      .noprev
                lsl.w      #2,d0                          ; Colour * 4, the copper move size
                moveq      #15,d2
                sub.w      d1,d2
                mulu.w     #$111,d2                       ; 0-15 as grey $000-$fff
                move.w     d2,(a1,d0.w)
.noprev:
                move.w     Part21_Index,d0
                beq.s      .done
                cmp.w      #P21_COLOURS-1,d0
                bhi.s      .done
                lsl.w      #2,d0
                move.w     d1,d2
                mulu.w     #$111,d2
                move.w     d2,(a1,d0.w)
.done:
                rts

Part21_Interrupt:
                rts

                SECTION    Part21_Data, DATA_P

; Part21_Index, Part21_Prev (0-31) and Part21_Fade (0-15) are defined in sync/sync_table.s
; and set by Sync_ApplyTracks (Part21_Tracks)

                SECTION    Part21_Copper, DATA_C

Part21_Copper:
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
Part21_BitplanePointers:
                dc.w       BPL1PTH,0,BPL1PTL,0
                dc.w       BPL2PTH,0,BPL2PTL,0
                dc.w       BPL3PTH,0,BPL3PTL,0
                dc.w       BPL4PTH,0,BPL4PTL,0
                dc.w       BPL5PTH,0,BPL5PTL,0
Part21_CopperColours:
CLR             SET        0
                REPT       P21_COLOURS
                dc.w       COLOR0+CLR*2,0                ; All black, lit by Run
CLR             SET        CLR+1
                ENDR
                dc.w       $ffff,$fffe

                SECTION    Part21_Gfx, DATA_C

Part21_Picture:
                INCBIN     "gfx/lag.raw"
                EVEN
