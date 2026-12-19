; Devil horns from gfx/t1.mpg (frames 327-343, every other one: the video
; is 15 fps doubled to 30), played forward and back, centred on the screen.
; The 9 frames lie in chip RAM, stacked top to bottom in one 192x1278
; picture (gfx/t1horns.png, made by tools/mpg2strip.py), so showing a frame
; only moves the copper's bitplane pointers.

P3_PLANES             EQU 8
P3_WIDTH              EQU 192                                                       ; Pixels, the video's size
P3_HEIGHT             EQU 142                                                       ; Lines
P3_FRAMES             EQU 9                                                         ; In the strip
P3_BYTES_PER_ROW      EQU P3_WIDTH/8                                                ; 24
P3_FRAME_PLANE_BYTES  EQU P3_BYTES_PER_ROW*P3_HEIGHT                                ; 3408, one frame of one plane
P3_PLANE_BYTES        EQU P3_FRAME_PLANE_BYTES*P3_FRAMES                            ; 30672, one plane of the whole strip
P3_FRAME_VBLS         EQU 3                                                         ; 50/3 = 16.7 fps, the video's own speed

                      SECTION    Part3, CODE_P

Part3_Init:
                      move.w     #P3_FRAME_VBLS,Part3_Delay
                      clr.w      Part3_Step
                      moveq      #0,d0
                      bsr.s      Part3_ShowFrame

                      move.l     #Part3_Copper,COP1LC(a6)
                      rts

;************************************************************************
; Steps the animation once every P3_FRAME_VBLS frames. Runs at line 300,
; so the copper shows the new frame from the next vertical blank.
;************************************************************************
Part3_Run:
                      subq.w     #1,Part3_Delay
                      bne.s      .done
                      move.w     #P3_FRAME_VBLS,Part3_Delay

                      move.w     Part3_Step,d0
                      addq.w     #2,d0
                      cmp.w      #Part3_SequenceEnd-Part3_Sequence,d0
                      blo.s      .show
                      moveq      #0,d0                                              ; Back to the start of the sequence
.show:
                      move.w     d0,Part3_Step
                      lea        Part3_Sequence,a0
                      move.w     (a0,d0.w),d0
                      bra.s      Part3_ShowFrame
.done:
                      rts

Part3_Interrupt:
                      rts

;************************************************************************
; Points the copper's bitplanes at one frame of the strip.
;
; Input:
; d0.w - frame, 0 to P3_FRAMES-1
;
; Output:
; d0-d2/a0/a1 trashed
;************************************************************************
Part3_ShowFrame:
                      mulu.w     #P3_FRAME_PLANE_BYTES,d0
                      lea        Part3_Frames,a0
                      add.l      d0,a0
                      lea        Part3_BitplanePointers+2,a1
                      move.l     #P3_PLANE_BYTES,d0
                      move.w     #P3_PLANES-1,d1
                      jmp        SetBitplanes

                      SECTION    Part3_Data, DATA_P

; The frames in the order shown: forward, then back without repeating the
; ends, so the loop has no pause at the turns.
Part3_Sequence:
                      dc.w       0,1,2,3,4,5,6,7,8
                      dc.w       7,6,5,4,3,2,1
Part3_SequenceEnd:

Part3_Delay:          dc.w       0                                                  ; Frames until the next step
Part3_Step:           dc.w       0                                                  ; Byte offset into Part3_Sequence

                      SECTION    Part3_Copper, DATA_C

; A 192x142 window in the middle of the 320x256 screen: 64 pixels in from
; the left ($81+64 = $c1), 57 lines down ($2c+57 = $65). Colour 0 is black,
; so the border around it is black too.
Part3_Copper:
                      dc.w       DIWSTRT,$65c1
                      dc.w       DIWSTOP,$f381                                      ; $65+142 = $f3, $c1+192 = $181
                      dc.w       DDFSTRT,$0058                                      ; ($c1-$11)/2
                      dc.w       DDFSTOP,$00b0                                      ; $58 + 8*(12 words-1)
                      dc.w       FMODE,0
                      dc.w       BPLCON0,$0210
                      dc.w       BPLCON1,0
                      dc.w       BPLCON2,0
                      dc.w       BPLCON4,$0011
                      dc.w       BPL1MOD,0
                      dc.w       BPL2MOD,0
Part3_BitplanePointers:
                      dc.w       BPL1PTH,0,BPL1PTL,0
                      dc.w       BPL2PTH,0,BPL2PTL,0
                      dc.w       BPL3PTH,0,BPL3PTL,0
                      dc.w       BPL4PTH,0,BPL4PTL,0
                      dc.w       BPL5PTH,0,BPL5PTL,0
                      dc.w       BPL6PTH,0,BPL6PTL,0
                      dc.w       BPL7PTH,0,BPL7PTL,0
                      dc.w       BPL8PTH,0,BPL8PTL,0
                      INCBIN     "gfx/t1horns.pal"
                      dc.w       BPLCON3,$0c00
                      dc.w       $ffff,$fffe

                      SECTION    Part3_Gfx, DATA_C

Part3_Frames:
                      INCBIN     "gfx/t1horns.raw"
                      EVEN
