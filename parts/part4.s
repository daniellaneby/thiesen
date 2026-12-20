; Demoes the text writer: one static line in the AMIGAROM font, drawn
; once by Init into one bitplane of Screen, white on black.

P4_TEXT_X        EQU 48                                                 ; 27 characters: (320-216)/2 = 52, down to a multiple of 8
P4_TEXT_Y        EQU (SCREEN_HEIGHT-TEXTWRITER_CHAR_HEIGHT)/2           ; Centred: 120

                 SECTION    Part4, CODE_P

Part4_Init:
                 lea        Screen,a0                                   ; Only its first plane is shown: clear just that
                 move.w     #(SCREEN_HEIGHT<<6)|(SCREEN_WIDTH>>4),d0
                 jsr        BlitterClear
                 jsr        WaitBlitter                                 ; The CPU draws into it next

                 lea        Part4_Text,a0
                 lea        Screen,a1
                 move.w     #P4_TEXT_X,d0
                 move.w     #P4_TEXT_Y,d1
                 jsr        TextWriter_DrawString

                 lea        Screen,a0
                 lea        Part4_BitplanePointers+2,a1
                 move.l     #BYTES_PER_BITPLANE,d0
                 moveq      #0,d1                                       ; 1 bitplane
                 jsr        SetBitplanes

                 move.l     #Part4_Copper,COP1LC(a6)
                 rts

Part4_Run:
                 rts

Part4_Interrupt:
                 rts

                 SECTION    Part4_Data, DATA_P

Part4_Text:      dc.b       "TRIBUTE TO THIESEN - BY KFC",0
                 EVEN

                 SECTION    Part4_Copper, DATA_C

Part4_Copper:
                 dc.w       DIWSTRT,$2c81
                 dc.w       DIWSTOP,$2cc1
                 dc.w       DDFSTRT,$0038
                 dc.w       DDFSTOP,$00d0
                 dc.w       FMODE,0
                 dc.w       BPLCON0,$1200                               ; 1 bitplane, colour on
                 dc.w       BPLCON1,0
                 dc.w       BPLCON2,0
                 dc.w       BPLCON3,$0c00                               ; Bank 0, colours written to both nibbles
                 dc.w       BPLCON4,$0011
                 dc.w       BPL1MOD,0
                 dc.w       BPL2MOD,0
Part4_BitplanePointers:
                 dc.w       BPL1PTH,0,BPL1PTL,0
                 dc.w       COLOR0,$000
                 dc.w       COLOR1,$fff
                 dc.w       $ffff,$fffe
