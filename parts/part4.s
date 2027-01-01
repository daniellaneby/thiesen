P4_LINES           EQU 8                                                                             ; In the first block of Part4_Text, the tallest
P4_LINE_HEIGHT     EQU TEXTWRITER_CHAR_HEIGHT+4                                                      ; 20
P4_TEXT_Y          EQU (SCREEN_HEIGHT-P4_LINES*P4_LINE_HEIGHT)/2                                     ; Centred block: 48
P4_FRAMES_PER_CHAR EQU 3                                                                             ; Typing speed
P4_SENTENCE_WAIT   EQU 12                                                                            ; 0.24 seconds (PAL) after a sentence
P4_CLEAR_WAIT      EQU 80                                                                            ; 1.6 seconds with the whole first block before it is cleared
; Last character at frame 1 + 386 * 3 + 2 * 12 + 80 = 1263 of the part's 1362 (PART4_LENGTH): ~2 seconds held at the end

             SECTION    Part4, CODE_P

Part4_Init:
             lea        Screen,a0                                                                    ; Only its first plane is shown: clear just that
             move.w     #(SCREEN_HEIGHT<<6)|(SCREEN_WIDTH>>4),d0
             jsr        BlitterClear
             jsr        WaitBlitter                                                                  ; The CPU draws into it next

             lea        Part4_Text,a0
             lea        Part4_TextEnd,a1
             lea        Screen,a2
             moveq      #-1,d0                                                                       ; Each line centred
             move.w     #P4_TEXT_Y,d1
             moveq      #P4_LINE_HEIGHT,d2
             moveq      #P4_FRAMES_PER_CHAR,d3
             jsr        TextWriter_Start

             lea        Screen,a0
             lea        Part4_BitplanePointers+2,a1
             move.l     #BYTES_PER_BITPLANE,d0
             moveq      #0,d1                                                                        ; 1 bitplane
             jsr        SetBitplanes

             move.l     #Part4_Copper,COP1LC(a6)
             rts

Part4_Run:
             jmp        TextWriter_Update

Part4_Interrupt:
             rts

             SECTION    Part4_Data, DATA_P

; Two blocks of 0-terminated lines, at most 40 characters each. 159 is the a with dots in the font (gfx/AMIGAROM.png).
Part4_Text:  dc.b       "Almost 30 years ago, a couple of",0
             dc.b       "teenagers started working on a demo.",TEXTWRITER_WAIT,P4_SENTENCE_WAIT,0
             dc.b       "It was never finished and",0
             dc.b       "has remained buried deep down on",0
             dc.b       "someone's hard drive ever since.",TEXTWRITER_WAIT,P4_SENTENCE_WAIT,0
             dc.b       "It was recently rediscovered, and",0
             dc.b       "soon the decision was made to",0
             dc.b       "finish it.",TEXTWRITER_WAIT,P4_CLEAR_WAIT,0

             dc.b       TEXTWRITER_CLEAR                                                             ; 8 lines with the gaps around the title and its makers
             dc.b       "The name of the demo was",0
             dc.b       0
             dc.b       "Tribune to Thiessen",0
             dc.b       "by M",159,"n i cyckel byxor",0
             dc.b       0
             dc.b       "which is probably some kind of",0
             dc.b       "world record for most spelling",0
             dc.b       "errors in a scene release.",0
Part4_TextEnd:
             EVEN

             SECTION    Part4_Copper, DATA_C

Part4_Copper:
             dc.w       DIWSTRT,$2c81
             dc.w       DIWSTOP,$2cc1
             dc.w       DDFSTRT,$0038
             dc.w       DDFSTOP,$00d0
             dc.w       FMODE,0
             dc.w       BPLCON0,$1200                                                                ; 1 bitplane, colour on
             dc.w       BPLCON1,0
             dc.w       BPLCON2,0
             dc.w       BPLCON3,$0c00                                                                ; Bank 0, colours written to both nibbles
             dc.w       BPLCON4,$0011
             dc.w       BPL1MOD,0
             dc.w       BPL2MOD,0
Part4_BitplanePointers:
             dc.w       BPL1PTH,0,BPL1PTL,0
             dc.w       COLOR0,$000
             dc.w       COLOR1,$fff
             dc.w       $ffff,$fffe
