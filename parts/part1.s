P1_PLANES        EQU 8

                 SECTION    Part1, CODE_P

Part1_Init:
                 lea        Part1_Picture,a0
                 lea        Part1_BitplanePointers+2,a1
                 move.l     #BYTES_PER_BITPLANE,d0
                 move.w     #P1_PLANES-1,d1
                 jsr        SetBitplanes

                 move.l     #Part1_Copper,COP1LC(a6)
                 rts

Part1_Run:
                 rts

Part1_Interrupt:
                 rts

                 SECTION    Part1_Copper, DATA_C

Part1_Copper:
                 dc.w       DIWSTRT,$2c81
                 dc.w       DIWSTOP,$2cc1
                 dc.w       DDFSTRT,$0038
                 dc.w       DDFSTOP,$00d0
                 dc.w       FMODE,0
                 dc.w       BPLCON0,$0210
                 dc.w       BPLCON1,0
                 dc.w       BPLCON2,0
                 dc.w       BPLCON4,$0011
                 dc.w       BPL1MOD,0
                 dc.w       BPL2MOD,0
Part1_BitplanePointers:
                 dc.w       BPL1PTH,0,BPL1PTL,0
                 dc.w       BPL2PTH,0,BPL2PTL,0
                 dc.w       BPL3PTH,0,BPL3PTL,0
                 dc.w       BPL4PTH,0,BPL4PTL,0
                 dc.w       BPL5PTH,0,BPL5PTL,0
                 dc.w       BPL6PTH,0,BPL6PTL,0
                 dc.w       BPL7PTH,0,BPL7PTL,0
                 dc.w       BPL8PTH,0,BPL8PTL,0
                 INCBIN     "gfx/space.pal"
                 dc.w       BPLCON3,$0c00
                 dc.w       $ffff,$fffe

                 SECTION    Part1_Gfx, DATA_C

Part1_Picture:
                 INCBIN     "gfx/space6.raw"
                 EVEN
