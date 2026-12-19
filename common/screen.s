****************************
********** Screen **********
****************************

;************************************************************************
; Swaps DrawBuffer and ViewBuffer, so the buffer drawn last frame becomes
; the one shown and the one shown becomes the one to draw into.
;
; Input:
; -
;
; Output:
; DrawBuffer, ViewBuffer - swapped
; a2/a3 trashed
;************************************************************************
SwapBuffers:
        movem.l    DrawBuffer,a2-a3
        exg        a2,a3
        movem.l    a2-a3,DrawBuffer

        rts

;************************************************************************
; Writes the addresses of consecutive bitplanes into a copper list's
; BPLxPTH/BPLxPTL moves.
;
; Input:
; a0 - screen buffer (address of the first bitplane)
; a1 - value word of the first BPL1PTH move (copper label + 2)
; d0.l - bytes from one bitplane to the next
; d1.w - number of bitplanes - 1
;
; Output:
; a0 - one bitplane past the last one written
; a1 - one pointer pair past the last one written
; d1.w = -1, d2 trashed
;************************************************************************
SetBitplanes:
.loop:  move.l     a0,d2
        swap       d2
        move.w     d2,(a1)                        ; high word of address
        move.w     a0,4(a1)                       ; low word of address
        addq.w     #8,a1                          ; skip two copper instructions
        add.l      d0,a0                          ; next ptr
        dbf        d1,.loop

        rts

;************************************************************************
; Sets up the screens for a new part: clears Screen and Screen2, waits
; for the blitter, and makes Screen the one to draw into and Screen2 the
; one shown.
;
; Input:
; a6 - CUSTOM
;
; Output:
; DrawBuffer, ViewBuffer - Screen, Screen2
; a0/d0/d1/d7 trashed
;************************************************************************
InitScreens:
        bsr        BlitterClearScreens
        bsr        WaitBlitter
        move.l     #Screen,DrawBuffer
        move.l     #Screen2,ViewBuffer
        rts

;************************************************************************
; Points the current part's copper list at ViewBuffer. The part's Init
; sets ViewBitplanePointers and ViewBitplanes first.
;
; Input:
; -
;
; Output:
; d0-d2/a0/a1 trashed
;************************************************************************
ShowViewBuffer:
        move.l     ViewBuffer,a0
        move.l     ViewBitplanePointers,a1
        move.w     ViewBitplanes,d1
        move.l     #BYTES_PER_BITPLANE,d0
        bra        SetBitplanes
