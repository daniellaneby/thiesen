P4_LINES           EQU 8                                                                         ; In Part4_Text
P4_LINE_HEIGHT     EQU TEXTWRITER_CHAR_HEIGHT+4                                                  ; 20
P4_TEXT_Y          EQU (SCREEN_HEIGHT-P4_LINES*P4_LINE_HEIGHT)/2                                 ; Centred block: 48
P4_FRAMES_PER_CHAR EQU 3                                                                         ; Typing speed
P4_SENTENCE_WAIT   EQU 40                                                                        ; 0.8 seconds (PAL) after each sentence
; Last character at frame 1 + 245 * 3 + 2 * 40 = 816 of the part's 882 (PART4_LENGTH): ~1.3 seconds held at the end

             SECTION    Part4, CODE_P

Part4_Init:
             lea        Screen,a0                                                                ; Only its first plane is shown: clear just that
             move.w     #(SCREEN_HEIGHT<<6)|(SCREEN_WIDTH>>4),d0
             jsr        BlitterClear
             jsr        WaitBlitter                                                              ; The CPU draws into it next

             lea        Part4_Text,a0
             lea        Part4_TextEnd,a1
             lea        Screen,a2
             moveq      #-1,d0                                                                   ; Each line centred
             move.w     #P4_TEXT_Y,d1
             moveq      #P4_LINE_HEIGHT,d2
             moveq      #P4_FRAMES_PER_CHAR,d3
             jsr        TextWriter_Start

             lea        Screen,a0
             lea        Part4_BitplanePointers+2,a1
             move.l     #BYTES_PER_BITPLANE,d0
             moveq      #0,d1                                                                    ; 1 bitplane
             jsr        SetBitplanes

             move.l     #Part4_Copper,COP1LC(a6)
             rts

Part4_Run:
             jmp        TextWriter_Update

Part4_Interrupt:
             rts

             SECTION    Part4_Data, DATA_P

; P4_LINES lines, 0-terminated, at most 40 characters each.
Part4_Text:  dc.b       "Almost 30 years ago, a couple of",0
             dc.b       "teenagers started working on a demo.",TEXTWRITER_WAIT,P4_SENTENCE_WAIT,0
             dc.b       "It was never finished and",0
             dc.b       "has remained buried deep down on",0
             dc.b       "someone's hard drive ever since.",TEXTWRITER_WAIT,P4_SENTENCE_WAIT,0
             dc.b       "It was recently rediscovered, and",0
             dc.b       "soon the decision was made to",0
             dc.b       "finish it once and for all.",TEXTWRITER_WAIT,P4_SENTENCE_WAIT,0             
Part4_TextEnd:
             EVEN

             SECTION    Part4_Copper, DATA_C

Part4_Copper:
             dc.w       DIWSTRT,$2c81
             dc.w       DIWSTOP,$2cc1
             dc.w       DDFSTRT,$0038
             dc.w       DDFSTOP,$00d0
             dc.w       FMODE,0
             dc.w       BPLCON0,$1200                                                            ; 1 bitplane, colour on
             dc.w       BPLCON1,0
             dc.w       BPLCON2,0
             dc.w       BPLCON3,$0c00                                                            ; Bank 0, colours written to both nibbles
             dc.w       BPLCON4,$0011
             dc.w       BPL1MOD,0
             dc.w       BPL2MOD,0
Part4_BitplanePointers:
             dc.w       BPL1PTH,0,BPL1PTL,0
             dc.w       COLOR0,$000
             dc.w       COLOR1,$fff
             dc.w       $ffff,$fffe
