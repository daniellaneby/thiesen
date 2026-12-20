****************************
********** TextWriter ******
****************************

; Writes static text into a bitplane with the 8x16 font gfx/AMIGAROM.png.

TEXTWRITER_FONT_BYTES_PER_ROW EQU 136
TEXTWRITER_CHAR_WIDTH         EQU 8
TEXTWRITER_CHAR_HEIGHT        EQU 16
TEXTWRITER_FIRST_CHAR         EQU ' '
TEXTWRITER_CHARS              EQU 136

;************************************************************************
; Writes a 0-terminated string into a bitplane, each glyph replacing the pixels under it.
;
; Input:
; a0 - the string, 0-terminated
; a1 - destination bitplane address (BYTES_PER_ROW bytes a line)
; d0.w - x in pixels, rounded down to a multiple of 8
; d1.w - y in lines
;
; Output:
; All registers preserved
;************************************************************************
TextWriter_DrawString:

                          movem.l         d0-d3/a0-a3,-(sp)

                          mulu            #BYTES_PER_ROW,d1
                          add.l           d1,a1
                          lsr.w           #3,d0

                          .char:

                          moveq           #0,d2
                          move.b          (a0)+,d2
                          beq.s           .done
                          sub.w           #TEXTWRITER_FIRST_CHAR,d2
                          cmp.w           #TEXTWRITER_CHARS,d2
                          bhs.s           .next

                          lea             TextWriter_Font,a2
                          add.w           d2,a2

                          lea             (a1,d0.w),a3

                          moveq           #TEXTWRITER_CHAR_HEIGHT-1,d3

                          .row:

                          move.b          (a2),(a3)
                          lea             TEXTWRITER_FONT_BYTES_PER_ROW(a2),a2
                          lea             BYTES_PER_ROW(a3),a3
                          dbf             d3,.row

                          .next:

                          addq.w          #1,d0
                          bra.s           .char

                          .done:

                          movem.l         (sp)+,d0-d3/a0-a3

                          rts

                          SECTION    TextWriter_Data, DATA_P

TextWriter_Font:          INCBIN     "gfx/amigarom.raw"
                          EVEN
