; A hand-wave from gfx/t1.mpg (frames 241-259, every other one: the video
; is 15 fps doubled to 30), played forward and back, centred on the screen.
; The 10 frames lie in chip RAM, stacked top to bottom in one 192x1420
; picture (gfx/t1wave.png, made by tools/mpg2strip.py), so showing a frame
; only moves the copper's bitplane pointers.

P2_PLANES             EQU 8
P2_WIDTH              EQU 192                                                       ; Pixels, the video's size
P2_HEIGHT             EQU 142                                                       ; Lines
P2_FRAMES             EQU 10                                                        ; In the strip
P2_BYTES_PER_ROW      EQU P2_WIDTH/8                                                ; 24
P2_FRAME_PLANE_BYTES  EQU P2_BYTES_PER_ROW*P2_HEIGHT                                ; 3408, one frame of one plane
P2_PLANE_BYTES        EQU P2_FRAME_PLANE_BYTES*P2_FRAMES                            ; 34080, one plane of the whole strip
P2_FRAME_VBLS         EQU 3                                                         ; 50/3 = 16.7 fps, the video's own speed

                      SECTION    Part2, CODE_P

Part2_Init:
                      move.w     #P2_FRAME_VBLS,Part2_Delay
                      clr.w      Part2_Step
                      moveq      #0,d0
                      bsr.s      Part2_ShowFrame

                      move.l     #Part2_Copper,COP1LC(a6)
                      rts

;************************************************************************
; Steps the animation once every P2_FRAME_VBLS frames. Runs at line 300,
; so the copper shows the new frame from the next vertical blank.
;************************************************************************
Part2_Run:
                      subq.w     #1,Part2_Delay
                      bne.s      .done
                      move.w     #P2_FRAME_VBLS,Part2_Delay

                      move.w     Part2_Step,d0
                      addq.w     #2,d0
                      cmp.w      #Part2_SequenceEnd-Part2_Sequence,d0
                      blo.s      .show
                      moveq      #0,d0                                              ; Back to the start of the sequence
.show:
                      move.w     d0,Part2_Step
                      lea        Part2_Sequence,a0
                      move.w     (a0,d0.w),d0
                      bra.s      Part2_ShowFrame
.done:
                      rts

Part2_Interrupt:
                      rts

;************************************************************************
; Points the copper's bitplanes at one frame of the strip.
;
; Input:
; d0.w - frame, 0 to P2_FRAMES-1
;
; Output:
; d0-d2/a0/a1 trashed
;************************************************************************
Part2_ShowFrame:
                      mulu.w     #P2_FRAME_PLANE_BYTES,d0
                      lea        Part2_Frames,a0
                      add.l      d0,a0
                      lea        Part2_BitplanePointers+2,a1
                      move.l     #P2_PLANE_BYTES,d0
                      move.w     #P2_PLANES-1,d1
                      jmp        SetBitplanes

                      SECTION    Part2_Data, DATA_P

; The frames in the order shown: forward, then back without repeating the
; ends, so the loop has no pause at the turns.
Part2_Sequence:
                      dc.w       0,1,2,3,4,5,6,7,8,9
                      dc.w       8,7,6,5,4,3,2,1
Part2_SequenceEnd:

Part2_Delay:          dc.w       0                                                  ; Frames until the next step
Part2_Step:           dc.w       0                                                  ; Byte offset into Part2_Sequence

                      SECTION    Part2_Copper, DATA_C

; A 192x142 window in the middle of the 320x256 screen: 64 pixels in from
; the left ($81+64 = $c1), 57 lines down ($2c+57 = $65). Colour 0 is black,
; so the border around it is black too.
Part2_Copper:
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
Part2_BitplanePointers:
                      dc.w       BPL1PTH,0,BPL1PTL,0
                      dc.w       BPL2PTH,0,BPL2PTL,0
                      dc.w       BPL3PTH,0,BPL3PTL,0
                      dc.w       BPL4PTH,0,BPL4PTL,0
                      dc.w       BPL5PTH,0,BPL5PTL,0
                      dc.w       BPL6PTH,0,BPL6PTL,0
                      dc.w       BPL7PTH,0,BPL7PTL,0
                      dc.w       BPL8PTH,0,BPL8PTL,0
                      INCBIN     "gfx/t1wave.pal"
                      dc.w       BPLCON3,$0c00
                      dc.w       $ffff,$fffe

                      SECTION    Part2_Gfx, DATA_C

Part2_Frames:
                      INCBIN     "gfx/t1wave.raw"
                      EVEN
