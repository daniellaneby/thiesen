*******************************
********** Interrupt **********
*******************************

;************************************************************************
; Level 3 interrupt handler (install at IRQ3(a4)). On every vertical
; blank it steps FrameCounter, moves on to the next PartTable row when the
; current part's end frame is reached, and calls the current part's
; Interrupt.
; The main loop works at line 300 on the NEXT displayed frame, so it moves
; on one VBL earlier: on the last frame of a part it gets the next part's
; Init, which then sets up the copper in time for that part's first frame.
;
; Input:
; -
;
; Output:
; FrameCounter - the frame being displayed, stepped by one per VBL
; PartPointer - the part of that frame, advanced when a part ends
; MainPartPointer, PartInitPointer - the next part, set one VBL before it starts
; All registers preserved. Only d0/a0/a6 are saved around the part's
; Interrupt, so that routine may only change d0 and a0 (a6 = CUSTOM).
;************************************************************************
VerticalBlankInterrupt:
        movem.l    d0/a0/a6,-(sp)
        lea        CUSTOM,a6
        btst       #5,INTREQR+1(a6)
        beq.w      .notvb

        move.l     PartPointer,a0                 ; Current part initial position
        cmp.l      #-1,(a0)                       ; Demo finished?
        beq.s      .done

        addq.l     #1,FrameCounter                ; Increase global frame counter by 1
        move.l     FrameCounter,d0
        cmp.l      (a0),d0                        ; Part is done?
        bne.s      .next
        lea        16(a0),a0                      ; This frame is the next part's first
        move.l     a0,PartPointer
        cmp.l      #-1,(a0)                       ; Demo finished?
        beq.s      .done

.next:
        addq.l     #1,d0                          ; Does the next frame start the next part?
        cmp.l      (a0),d0
        bne.s      .runInterrupt
        move.l     a0,d0
        add.l      #16,d0
        move.l     d0,MainPartPointer             ; Main loop: Run of the next part
        addq.l     #4,d0
        move.l     d0,PartInitPointer             ; after its Init, at line 300 of this frame

.runInterrupt:
        move.l     12(a0),a0                      ; Run interrupt
        jsr        (a0)

.done:
        moveq      #$20,d0                        ; Poll irq bit
        move.w     d0,INTREQ(a6)
        move.w     d0,INTREQ(a6)
.notvb:
        movem.l    (sp)+,d0/a0/a6

        rte
