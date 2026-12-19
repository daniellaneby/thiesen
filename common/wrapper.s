
                  *** MiniWrapper by Photon ***

          xref       Demo

;************************************************************************
; Program entry point, called by AmigaDOS. Takes the machine over from the
; OS (saves view, copper lists, INTENA/INTREQ/DMACON and the level 3
; vector, then turns everything off), calls Demo, and puts it all back.
;
; Input:
; -
;
; Output:
; d0.l = 0 - return code to the OS
;************************************************************************
Start:    move.l     4.w,a6                    ;Exec library base address in a6
          sub.l      a4,a4
          btst       #0,297(a6)                ;68000 CPU?
          beq.s      .yes68k
          lea        .GetVBR(PC),a5            ;else fetch vector base address to a4:
          jsr        -30(a6)                   ;enter Supervisor mode

                  *--- save view+coppers ---*

.yes68k:  lea        .GfxLib(PC),a1            ;either way return to here and open
          jsr        -408(a6)                  ;graphics library
          tst.l      d0                        ;if not OK,
          beq.w      .quit                     ;exit program.
          move.l     d0,a5                     ;a5=gfxbase

          move.l     a5,a6
          move.l     34(a6),-(sp)
          sub.l      a1,a1                     ;blank screen to trigger screen switch
          jsr        -222(a6)                  ;on Amigas with graphics cards
          jsr        -270(a6)
          jsr        -270(a6)

                  *--- save int+dma ---*

          lea        CUSTOM,a6
          bsr.w      WaitEOF                   ;wait out the current frame
          move.l     INTENAR(a6),-(sp)         ;save intena+intreq
          move.w     DMACONR(a6),-(sp)         ;and dma
          move.l     IRQ3(a4),-(sp)            ;and also the VB int vector for sport.
          bsr.w      AllOff                    ;turn off all interrupts+DMA
          move.w     #0,FMODE(a6)
          move.w     #$0c00,BPLCON3(a6)
          move.w     #$0011,BPLCON4(a6)

                  *--- call demo ---*

          movem.l    a4-a6,-(sp)
          bsr.w      Demo                      ;call our demo \o/
          movem.l    (sp)+,a4-a6

                  *--- restore all ---*

          bsr.s      WaitEOF                   ;wait out the demo's last frame
          bsr.w      AllOff                    ;turn off all interrupts+DMA
          move.l     (sp)+,IRQ3(a4)            ;restore VB vector
          move.l     38(a5),COP1LC(a6)         ;and copper pointers
          move.l     50(a5),COP2LC(a6)
          addq.w     #1,d2                     ;$7fff->$8000 = master enable bit
          or.w       d2,(sp)
          move.w     (sp)+,DMACON(a6)          ;restore DMA
          or.w       d2,(sp)
          move.w     (sp)+,INTENA(a6)          ;restore interrupt mask
          or.w       (sp)+,d2
          bsr.s      IntReqD2                  ;restore interrupt requests

          move.l     a5,a6
          move.l     (sp)+,a1
          jsr        -222(a6)                  ;restore OS screen
          jsr        -270(a6)
          jsr        -270(a6)

                  *--- close lib+exit ---*

          move.l     a6,a1                     ;close graphics library
          move.l     4.w,a6
          jsr        -414(a6)
.quit:    moveq      #0,d0                     ;clear error return code to OS
          rts                                  ;back to AmigaDOS/Workbench.

.GetVBR:  dc.w       $4e7a,$c801               ;hex for "movec VBR,a4"
          rte                                  ;return from Supervisor mode

.GfxLib:  dc.b       "graphics.library",0,0

;************************************************************************
; Waits for the blitter to finish, then for raster line $138 (end of the
; frame). Falls through into WaitRaster.
;
; Input:
; a6 - CUSTOM
;
; Output:
; d0/d1 trashed
;************************************************************************
WaitEOF:
          bsr.s      WaitBlitter
          move.w     #$138,d0

;************************************************************************
; Busy-waits until the beam reaches a given raster line. If the beam is
; already on it, waits for the next frame's, so a fast CPU can't get
; through twice in one frame.
;
; Input:
; d0.w - raster line to wait for (0-311 PAL)
; a6 - CUSTOM
;
; Output:
; d1 trashed
;************************************************************************
WaitRaster:
.leave:   move.l     VPOSR(a6),d1
          lsr.l      #1,d1
          lsr.w      #7,d1
          cmp.w      d0,d1
          beq.s      .leave

.loop:    move.l     VPOSR(a6),d1
          lsr.l      #1,d1
          lsr.w      #7,d1
          cmp.w      d0,d1
          bne.s      .loop

          RTS

;************************************************************************
; Turns off all DMA and interrupts and clears all interrupt requests.
; Falls through into IntReqD2.
;
; Input:
; a6 - CUSTOM
;
; Output:
; d2.w = $7fff
;************************************************************************
AllOff:   move.w     #$7fff,d2                 ; Clear all bits
          move.w     d2,DMACON(a6)             ; in DMACON,
          move.w     d2,INTENA(a6)             ; INTENA,

;************************************************************************
; Writes INTREQ twice (the second write is for A4000 compatibility).
;
; Input:
; d2.w - INTREQ value (bit 15 set = set the bits, clear = clear them)
; a6 - CUSTOM
;
; Output:
; -
;************************************************************************
IntReqD2:
          move.w     d2,INTREQ(a6)             ; and INTREQ
          move.w     d2,INTREQ(a6)             ; twice for A4000 compatibility

          RTS

;************************************************************************
; Busy-waits until the blitter has finished (DMACONR bit 6 clear).
;
; Input:
; a6 - CUSTOM
;
; Output:
; -
;************************************************************************
WaitBlitter:
          tst.w      (a6)                      ; For compatibility with A1000
.loop:    btst       #6,DMACONR(a6)
          bne.s      .loop

          RTS
