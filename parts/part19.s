P19_PLANES      EQU 7
P19_PAL_BYTES   EQU 1056                                  ; pal8, 128 colours: 4 banks of 2 x (BPLCON3 + 32 colour moves)
P19_BANK_BYTES  EQU 264                                   ; One bank: high nibbles, then low nibbles
P19_LO_OFFSET   EQU 132                                   ; Low nibble block within a bank

                SECTION    Part19, CODE_P

Part19_Init:
                lea        Part19_Picture,a0
                lea        Part19_BitplanePointers+2,a1
                move.l     #BYTES_PER_BITPLANE,d0
                move.w     #P19_PLANES-1,d1
                jsr        SetBitplanes

                lea        Part19_Palette,a0              ; Full palette into the copper list,
                lea        Part19_CopperPalette,a1
                move.w     #P19_PAL_BYTES/4-1,d0
.copy:
                move.l     (a0)+,(a1)+
                dbf        d0,.copy

                clr.w      Part19_Fade1                   ; then faded to black until the timeline says otherwise
                moveq      #0,d0
                bsr.s      Part19_ApplyFade
                move.w     #0,Part19_LastFade

                move.l     #Part19_Copper,COP1LC(a6)
                rts

Part19_Run:
                move.l     FrameCounter,d0
                sub.l      #PART19_START_FRAME,d0         ; d0 = frame within the part
                lea        Part19_Tracks,a0
                jsr        Sync_ApplyTracks               ; Part19_Fade1 (0-255, ramps)

                move.w     Part19_Fade1,d0
                cmp.w      Part19_LastFade,d0
                beq.s      .done
                move.w     d0,Part19_LastFade
                bra.s      Part19_ApplyFade
.done:
                rts

Part19_Interrupt:
                rts

;************************************************************************
; Writes the palette into the copper list, every colour scaled by fade.
;
; Input:
; d0.w - fade, 0 (black) - 255 (full)
;
; Output:
; d0-d7/a0-a3 trashed
;************************************************************************
Part19_ApplyFade:
                addq.w     #1,d0                          ; 1-256, so 255 gives the exact colour
                lea        Part19_Palette+6,a0            ; First high nibble value
                lea        Part19_CopperPalette+6,a1
.bank:
                moveq      #31,d7
                lea        P19_LO_OFFSET(a0),a2           ; Low nibble values
                lea        P19_LO_OFFSET(a1),a3
.colour:
                move.w     (a0),d1                        ; $0RGB, high nibbles
                move.w     (a2),d2                        ; $0RGB, low nibbles

                move.w     d1,d3                          ; R = high<<4 | low
                and.w      #$0f00,d3
                lsr.w      #4,d3
                move.w     d2,d6
                and.w      #$0f00,d6
                lsr.w      #8,d6
                or.w       d6,d3

                move.w     d1,d4                          ; G
                and.w      #$00f0,d4
                move.w     d2,d6
                and.w      #$00f0,d6
                lsr.w      #4,d6
                or.w       d6,d4

                move.w     d1,d5                          ; B
                and.w      #$000f,d5
                lsl.w      #4,d5
                move.w     d2,d6
                and.w      #$000f,d6
                or.w       d6,d5

                mulu.w     d0,d3                          ; Scale, 255*256 still fits a word
                lsr.w      #8,d3
                mulu.w     d0,d4
                lsr.w      #8,d4
                mulu.w     d0,d5
                lsr.w      #8,d5

                move.w     d3,d1                          ; High nibbles
                and.w      #$00f0,d1
                lsl.w      #4,d1
                move.w     d4,d6
                and.w      #$00f0,d6
                or.w       d6,d1
                move.w     d5,d6
                and.w      #$00f0,d6
                lsr.w      #4,d6
                or.w       d6,d1
                move.w     d1,(a1)

                move.w     d3,d2                          ; Low nibbles
                and.w      #$000f,d2
                lsl.w      #8,d2
                move.w     d4,d6
                and.w      #$000f,d6
                lsl.w      #4,d6
                or.w       d6,d2
                and.w      #$000f,d5
                or.w       d5,d2
                move.w     d2,(a3)

                addq.l     #4,a0
                addq.l     #4,a1
                addq.l     #4,a2
                addq.l     #4,a3
                dbf        d7,.colour

                lea        P19_BANK_BYTES-128(a0),a0      ; Next bank (a0 is 32 colours on)
                lea        P19_BANK_BYTES-128(a1),a1
                cmp.l      #Part19_PaletteEnd+6,a0
                blo        .bank
                rts

                SECTION    Part19_Data, DATA_P

; Part19_Fade1 (0-255) is defined in sync/sync_table.s and set by Sync_ApplyTracks (Part19_Tracks)
Part19_LastFade: dc.w      0
Part19_Palette:
                INCBIN     "gfx/kfc.pal"
Part19_PaletteEnd:

                SECTION    Part19_Copper, DATA_C

Part19_Copper:
                dc.w       DIWSTRT,$2c81
                dc.w       DIWSTOP,$2cc1
                dc.w       DDFSTRT,$0038
                dc.w       DDFSTOP,$00d0
                dc.w       FMODE,0
                dc.w       BPLCON0,$7200                  ; 7 bitplanes
                dc.w       BPLCON1,0
                dc.w       BPLCON2,0
                dc.w       BPLCON4,$0011
                dc.w       BPL1MOD,0
                dc.w       BPL2MOD,0
Part19_BitplanePointers:
                dc.w       BPL1PTH,0,BPL1PTL,0
                dc.w       BPL2PTH,0,BPL2PTL,0
                dc.w       BPL3PTH,0,BPL3PTL,0
                dc.w       BPL4PTH,0,BPL4PTL,0
                dc.w       BPL5PTH,0,BPL5PTL,0
                dc.w       BPL6PTH,0,BPL6PTL,0
                dc.w       BPL7PTH,0,BPL7PTL,0
Part19_CopperPalette:
                dcb.b      P19_PAL_BYTES,0                ; Filled by Init, faded by Run
                dc.w       BPLCON3,$0c00
                dc.w       $ffff,$fffe

                SECTION    Part19_Gfx, DATA_C

Part19_Picture:
                INCBIN     "gfx/kfc.raw"
                EVEN
