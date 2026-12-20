P4_LINES         EQU 6                                                  ; In Part4_Text
P4_LINE_HEIGHT   EQU TEXTWRITER_CHAR_HEIGHT+4                           ; 20
P4_TEXT_Y        EQU (SCREEN_HEIGHT-P4_LINES*P4_LINE_HEIGHT)/2          ; Centred block: 68

                 SECTION    Part4, CODE_P

Part4_Init:
                 lea        Screen,a0                                   ; Only its first plane is shown: clear just that
                 move.w     #(SCREEN_HEIGHT<<6)|(SCREEN_WIDTH>>4),d0
                 jsr        BlitterClear
                 jsr        WaitBlitter                                 ; The CPU draws into it next

                 lea        Part4_Text,a0
                 move.w     #P4_TEXT_Y,d1
.line:
                 move.l     a0,a2
.length:
                 tst.b      (a2)+
                 bne.s      .length                                     ; a2 = next line
                 move.l     a0,d0
                 sub.l      a2,d0                                       ; -(length+1)
                 add.w      #SCREEN_WIDTH/TEXTWRITER_CHAR_WIDTH+1,d0    ; Free characters
                 lsr.w      #1,d0                                       ; Half on the left
                 lsl.w      #3,d0                                       ; Pixels
                 lea        Screen,a1
                 jsr        TextWriter_DrawString
                 move.l     a2,a0
                 add.w      #P4_LINE_HEIGHT,d1
                 cmp.l      #Part4_TextEnd,a0
                 blo.s      .line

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

; P4_LINES lines, 0-terminated, at most 40 characters each.
Part4_Text:      dc.b       "This little unfinished gem was",0
                 dc.b       "recently discovered. it has been",0
                 dc.b       "hidden away for 28 years and now",0
                 dc.b       "it was time to finish it .",0
                 dc.b       0
                 dc.b       "tribute to thiesen/keso",0
Part4_TextEnd:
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
