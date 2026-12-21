P22_LINES        EQU 5                                               ; In Part22_Text
P22_LINE_HEIGHT  EQU TEXTWRITER_CHAR_HEIGHT+4                        ; 20
P22_TEXT_Y       EQU (SCREEN_HEIGHT-P22_LINES*P22_LINE_HEIGHT)/2     ; Centred block: 78
P22_TEXT_COLUMNS EQU 15                                              ; Widest line in Part22_Text
P22_TEXT_X       EQU ((SCREEN_WIDTH/TEXTWRITER_CHAR_WIDTH-P22_TEXT_COLUMNS)/2)*TEXTWRITER_CHAR_WIDTH ; Block centred, lines left aligned: 96
P22_FRAMES_PER_CHAR EQU 2                                            ; Typing speed: 45 characters take 90 of the part's 252 frames

              SECTION    Part22, CODE_P

Part22_Init:
              lea        Screen,a0                                   ; Only its first plane is shown: clear just that
              move.w     #(SCREEN_HEIGHT<<6)|(SCREEN_WIDTH>>4),d0
              jsr        BlitterClear
              jsr        WaitBlitter                                 ; The CPU draws into it next

              lea        Part22_Text,a0
              lea        Part22_TextEnd,a1
              lea        Screen,a2
              move.w     #P22_TEXT_X,d0
              move.w     #P22_TEXT_Y,d1
              moveq      #P22_LINE_HEIGHT,d2
              moveq      #P22_FRAMES_PER_CHAR,d3
              jsr        TextWriter_Start

              lea        Screen,a0
              lea        Part22_BitplanePointers+2,a1
              move.l     #BYTES_PER_BITPLANE,d0
              moveq      #0,d1                                       ; 1 bitplane
              jsr        SetBitplanes

              move.l     #Part22_Copper,COP1LC(a6)
              rts

Part22_Run:
              jmp        TextWriter_Update

Part22_Interrupt:
              rts

              SECTION    Part22_Data, DATA_P

; P22_LINES lines, 0-terminated, at most P22_TEXT_COLUMNS characters each. The indent is four spaces.
; 133 is the a with a ring in the font (gfx/AMIGAROM.png).
Part22_Text:  dc.b       "Code:",0
              dc.b       "    Dr. Kvarg",0
              dc.b       "    Mc Dog",0
              dc.b       "Music:",0
              dc.b       "    ElQueso",0
Part22_TextEnd:
              EVEN

              SECTION    Part22_Copper, DATA_C

Part22_Copper:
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
Part22_BitplanePointers:
              dc.w       BPL1PTH,0,BPL1PTL,0
              dc.w       COLOR0,$000
              dc.w       COLOR1,$fff
              dc.w       $ffff,$fffe
