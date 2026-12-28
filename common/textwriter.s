****************************
********** TextWriter ******
****************************

; Types text into a bitplane with the 8x16 font gfx/AMIGAROM.png, one character every few frames.
; A part calls TextWriter_Start in its Init, then TextWriter_Update once a frame in its Run.

TEXTWRITER_FONT_BYTES_PER_ROW EQU 136
TEXTWRITER_CHAR_WIDTH         EQU 8
TEXTWRITER_CHAR_HEIGHT        EQU 16
TEXTWRITER_FIRST_CHAR         EQU ' '
TEXTWRITER_CHARS              EQU 136
TEXTWRITER_COLUMNS            EQU SCREEN_WIDTH/TEXTWRITER_CHAR_WIDTH ; 40 characters a line

; Commands, written into the text between characters:
TEXTWRITER_WAIT               EQU 1                                  ; Then a byte, 1-255: frames to wait on top of the usual interval. dc.b "Hello",TEXTWRITER_WAIT,50," world",0
TEXTWRITER_CLEAR              EQU 2                                  ; Clears the whole bitplane; what follows is typed from the first line again. dc.b "Page 1",0,TEXTWRITER_CLEAR,"Page 2",0

;************************************************************************
; Sets up a block of text for TextWriter_Update to type. The lines are
; 0-terminated and follow each other; an empty line (a lone 0) leaves a gap.
; Typing a 0 takes no frames: the next line's first character comes
; one interval after the last character of the line before.
; TEXTWRITER_WAIT,n anywhere in a line holds the next character back n more frames.
; TEXTWRITER_CLEAR blanks the whole bitplane and moves back up to d1's y. It takes
; one character's interval, and a wait just before it holds the old text on screen.
;
; Input:
; a0 - the first line
; a1 - the end of the text, just past the last line's 0
; a2 - destination bitplane address (BYTES_PER_ROW bytes a line, BYTES_PER_BITPLANE in all, in chip memory)
; d0.w - x in pixels of every line, rounded down to a multiple of 8; -1 centres each line
; d1.w - y in lines of the first line
; d2.w - line height in lines
; d3.w - frames per character, 1 or more
;
; Output:
; All registers preserved
;************************************************************************
TextWriter_Start:

                          movem.l         d1-d2/a2,-(sp)

                          move.l          a0,TextWriter_Next
                          move.l          a1,TextWriter_End
                          move.w          d0,TextWriter_X
                          move.l          a2,TextWriter_Bitplane
                          mulu            #BYTES_PER_ROW,d1
                          add.l           d1,a2
                          move.l          a2,TextWriter_Row
                          move.l          a2,TextWriter_FirstRow
                          mulu            #BYTES_PER_ROW,d2
                          move.w          d2,TextWriter_LineBytes
                          move.w          d3,TextWriter_FramesPerChar
                          move.w          #1,TextWriter_Countdown                ; First character on the first update
                          bsr.w           TextWriter_StartLine

                          movem.l         (sp)+,d1-d2/a2

                          rts

;************************************************************************
; Sets the column of a line's first character, from TextWriter_X.
;
; Input:
; a0 - the line, ended by 0 or TEXTWRITER_CLEAR, at most TEXTWRITER_COLUMNS characters (commands not counted)
;
; Output:
; TextWriter_Column set
; All registers preserved
;************************************************************************
TextWriter_StartLine:

                          movem.l         d0/a0,-(sp)

                          move.w          TextWriter_X,d0
                          bmi.s           .centre
                          lsr.w           #3,d0                                  ; Pixels to columns
                          bra.s           .set

                          .centre:

                          moveq           #TEXTWRITER_COLUMNS,d0

                          .length:

                          tst.b           (a0)
                          beq.s           .measured
                          cmp.b           #TEXTWRITER_CLEAR,(a0)
                          beq.s           .measured                              ; What follows is measured after the clear
                          cmp.b           #TEXTWRITER_WAIT,(a0)+
                          bne.s           .count
                          addq.l          #1,a0                                  ; Past the frame count: takes no column
                          bra.s           .length

                          .count:

                          subq.w          #1,d0
                          bra.s           .length

                          .measured:

                          lsr.w           #1,d0                                  ; Half the free columns on the left

                          .set:

                          move.w          d0,TextWriter_Column

                          movem.l         (sp)+,d0/a0

                          rts

;************************************************************************
; Counts a frame and, every TextWriter_FramesPerChar frames, types the next
; character, each glyph replacing the pixels under it, or starts a
; TEXTWRITER_WAIT or does a TEXTWRITER_CLEAR, which take that frame without
; typing. Does nothing once the text is typed, or before TextWriter_Start.
;
; Input:
; a6 - CUSTOM
;
; Output:
; All registers preserved
;************************************************************************
TextWriter_Update:

                          movem.l         d0-d3/a0/a2-a3,-(sp)

                          move.l          TextWriter_Next,a0
                          cmp.l           TextWriter_End,a0
                          bhs.w           .done                                  ; All typed
                          subq.w          #1,TextWriter_Countdown
                          bne.w           .done
                          move.w          TextWriter_FramesPerChar,TextWriter_Countdown

                          .char:

                          moveq           #0,d2
                          move.b          (a0)+,d2
                          bne.s           .draw

                          moveq           #0,d0                                  ; End of the line: down to the next
                          move.w          TextWriter_LineBytes,d0
                          add.l           d0,TextWriter_Row
                          cmp.l           TextWriter_End,a0
                          bhs.s           .store                                 ; That was the last line
                          bsr.w           TextWriter_StartLine
                          bra.s           .char

                          .draw:

                          cmp.b           #TEXTWRITER_WAIT,d2
                          bne.s           .notWait
                          move.b          (a0)+,d2                               ; Frames to wait
                          beq.s           .char                                  ; 0: no wait
                          move.w          d2,TextWriter_Countdown
                          bra.s           .store

                          .notWait:

                          cmp.b           #TEXTWRITER_CLEAR,d2
                          bne.s           .glyph
                          move.l          a0,a2
                          move.l          TextWriter_Bitplane,a0
                          move.w          #(SCREEN_HEIGHT<<6)|(SCREEN_WIDTH>>4),d0
                          jsr             BlitterClear                           ; Trashes d1
                          jsr             WaitBlitter                            ; The CPU draws into it next
                          move.l          a2,a0
                          move.l          TextWriter_FirstRow,TextWriter_Row
                          bsr.w           TextWriter_StartLine
                          bra.s           .store

                          .glyph:

                          sub.w           #TEXTWRITER_FIRST_CHAR,d2
                          cmp.w           #TEXTWRITER_CHARS,d2
                          bhs.s           .next                                  ; Not in the font: a blank column

                          lea             TextWriter_Font,a2
                          add.w           d2,a2

                          move.l          TextWriter_Row,a3
                          add.w           TextWriter_Column,a3

                          moveq           #TEXTWRITER_CHAR_HEIGHT-1,d3

                          .row:

                          move.b          (a2),(a3)
                          lea             TEXTWRITER_FONT_BYTES_PER_ROW(a2),a2
                          lea             BYTES_PER_ROW(a3),a3
                          dbf             d3,.row

                          .next:

                          addq.w          #1,TextWriter_Column

                          .store:

                          move.l          a0,TextWriter_Next

                          .done:

                          movem.l         (sp)+,d0-d3/a0/a2-a3

                          rts

                          SECTION    TextWriter_Data, DATA_P

TextWriter_Next:          dc.l       0                                           ; Next character to type
TextWriter_End:           dc.l       0                                           ; Just past the text
TextWriter_Row:           dc.l       0                                           ; Top of the current line in the bitplane
TextWriter_FirstRow:      dc.l       0                                           ; Row of the first line, for TEXTWRITER_CLEAR
TextWriter_Bitplane:      dc.l       0                                           ; Start of the bitplane, for TEXTWRITER_CLEAR
TextWriter_LineBytes:     dc.w       0                                           ; Line height * BYTES_PER_ROW
TextWriter_X:             dc.w       0                                           ; x in pixels of every line; -1 centres each line
TextWriter_Column:        dc.w       0                                           ; Of the next character
TextWriter_FramesPerChar: dc.w       0
TextWriter_Countdown:     dc.w       0                                           ; Frames to the next character

TextWriter_Font:          INCBIN     "gfx/amigarom.raw"
                          EVEN
