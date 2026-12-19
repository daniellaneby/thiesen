*****************************
********** Blitter **********
*****************************

;************************************************************************
; Clears a block of memory to zero with the blitter (D only, minterm 0,
; no modulo). Starts the blit and returns without waiting for it.
;
; Input:
; a0 - buffer to clear
; d0.w - BLTSIZE value: (height<<6)|widthInWords
; a6 - CUSTOM
;
; Output:
; d1 trashed
;************************************************************************
BlitterClear:
  moveq     #0,d1                                       ; no modulo, then on into BlitterClearArea

;************************************************************************
; Clears a box inside a wider bitplane with the blitter. Starts the blit
; and returns without waiting for it.
;
; Input:
; a0 - top left word of the box
; d0.w - BLTSIZE value: (height<<6)|widthInWords
; d1.w - bytes to skip from the end of one row to the next
; a6 - CUSTOM
;
; Output:
; -
;************************************************************************
BlitterClearArea:
  bsr       WaitBlitter
  move.w    d1,BLTDMOD(a6)
  move.l    #$01000000,BLTCON0(a6)
  move.l    a0,BLTDPTH(a6)
  move.w    d0,BLTSIZE(a6)

  rts

;************************************************************************
; Clears all SCREEN_MAX_PLANES bitplanes of both Screen and Screen2. The
; last blit is still running on return.
;
; Input:
; a6 - CUSTOM
;
; Output:
; a0/d0/d1/d7 trashed
;************************************************************************
BlitterClearScreens:
  move.l    #(SCREEN_HEIGHT<<6)|(SCREEN_WIDTH>>4),d0
  lea.l     Screen,a0
  move.w    #2*SCREEN_MAX_PLANES-1,d7
.clear:
  jsr       BlitterClear
  add.l     #BYTES_PER_BITPLANE,a0
  dbf       d7,.clear
  rts

;************************************************************************
; Fills a block of memory between its boundary pixels with the blitter
; (descending, inclusive fill), in place. The block has no modulo, like
; a whole bitplane. Starts the blit and returns without waiting for it.
;
; Input:
; a0 - start of the block
; d0.w - BLTSIZE value: (height<<6)|widthInWords
; a6 - CUSTOM
;
; Output:
; d1/d2/a0 trashed
;************************************************************************
BlitterFill:
  move.w    d0,d1
  lsr.w     #6,d1                                       ; d1 = rows
  moveq     #63,d2
  and.w     d0,d2                                       ; d2 = words per row
  mulu      d2,d1
  add.l     d1,d1                                       ; d1 = bytes in the block
  lea       -2(a0,d1.l),a0                              ; descending, so it starts at the last word

  bsr       WaitBlitter
  move.w    #$09f0,BLTCON0(a6)                          ; A to D
  move.w    #$000a,BLTCON1(a6)                          ; descending, inclusive fill
  move.l    #$ffffffff,BLTAFWM(a6)
  clr.w     BLTAMOD(a6)
  clr.w     BLTDMOD(a6)
  move.l    a0,BLTAPT(a6)
  move.l    a0,BLTDPT(a6)
  move.w    d0,BLTSIZE(a6)

  rts

