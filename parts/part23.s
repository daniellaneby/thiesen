P23_WIDTH       EQU 160                                       ; Chunky pixels, shown doubled in x and y by the c2p
P23_HEIGHT      EQU 100
P23_FRAMES      EQU 10                                        ; Video frames in gfx/c2pclaw.raw
P23_FRAME_BYTES EQU P23_WIDTH*P23_HEIGHT                      ; 16000
P23_STEPS       EQU (P23_FRAMES-1)*2                          ; Forward and back: 18
P23_FRAME_VBLS  EQU 3                                         ; VBLs a video frame is shown, as in VideoLoop
P23_TEX_STRIDE  EQU 256+P23_WIDTH                             ; Plasma texture row, its first P23_WIDTH columns repeated at the end
P23_WOBBLE      EQU 14                                        ; Pixels a plasma row sways sideways
P23_HUE_MASK    EQU $1f1f1f1f                                 ; Hue is 0-31 in the low 5 bits of a byte, brightness 0-7 in the top 3

; A screen pixel byte is brightness<<5 | hue. The video (gfx/c2pclaw.raw) holds only the brightness,
; the plasma (gfx/c2pplasma.raw) only the hue, so mixing them is an OR. The palette (gfx/c2p.pal) has each
; hue's rainbow colour at each brightness. Both come from tools/mkc2p.js.
;
; Every frame: a window of the plasma texture is copied out, row by row, swaying sideways, with the hue
; stepped on to cycle the rainbow, and the video frame is ORed in. The chunky buffer then goes through
; Kalms' c2p2x2_8_c5_gen (common/c2p.s) into the 8 bitplanes of DrawBuffer, which is then shown.

                  SECTION    Part23, CODE_P

Part23_Init:
                  jsr        InitScreens                      ; Clear both screens; Screen is drawn into, Screen2 shown

                  move.l     #Part23_BitplanePointers+2,ViewBitplanePointers
                  move.w     #8-1,ViewBitplanes
                  jsr        ShowViewBuffer

                  move.w     #P23_WIDTH,d0                    ; Chunky size
                  move.w     #P23_HEIGHT,d1
                  moveq      #0,d2                            ; Screen offset
                  moveq      #0,d3
                  move.l     #BYTES_PER_ROW,d4
                  move.l     #BYTES_PER_BITPLANE,d5
                  move.l     #P23_WIDTH,d6                    ; Chunky row
                  jsr        c2p2x2_8_c5_gen_init

                  move.l     #Part23_Copper,COP1LC(a6)
                  rts

Part23_Run:
                  move.l     FrameCounter,d7
                  sub.l      #PART23_START_FRAME,d7
                  bpl.s      .started
                  moveq      #0,d7
.started:                                                     ; d7 = frame within the part

                  move.l     d7,d0                            ; Video frame, forward and back
                  divu.w     #P23_FRAME_VBLS,d0
                  and.l      #$ffff,d0
                  divu.w     #P23_STEPS,d0
                  swap       d0                               ; Step 0-17
                  cmp.w      #P23_FRAMES,d0
                  blo.s      .forward
                  neg.w      d0
                  add.w      #P23_STEPS,d0                    ; 10-17 is 8-1
.forward:
                  mulu.w     #P23_FRAME_BYTES,d0
                  lea        Part23_Video,a2
                  add.l      d0,a2

                  lea        Sintab,a5                        ; Texture window: x and y each swing over the 256x256 texture
                  move.w     d7,d1
                  lsl.w      #3,d1                            ; 4 table steps a frame, in bytes
                  and.w      #2046,d1
                  moveq      #127,d2
                  SinScale   d1,d2
                  add.w      #128,d2                          ; d2 = x of the window, 1-255

                  move.w     d7,d1
                  add.w      d1,d1
                  add.w      d7,d1                            ; 3 table steps a frame
                  add.w      d1,d1                            ; In bytes
                  add.w      #512,d1                          ; A quarter turn after x
                  and.w      #2046,d1
                  moveq      #127,d3
                  SinScale   d1,d3
                  add.w      #128,d3                          ; d3 = y of the window, the row of the texture to start on

                  move.w     d7,d5                            ; Hue shift, two steps a frame, in every byte
                  add.w      d5,d5
                  and.w      #31,d5
                  mulu.l     #$01010101,d5
                  move.l     #P23_HUE_MASK,d6

                  lsl.w      #4,d7                            ; Sway of the first row: the angle in bytes
                  lea        Part23_Chunky,a1
                  lea        Part23_Plasma,a4
                  move.w     #P23_HEIGHT-1,d4
.row:
                  and.w      #2046,d7
                  moveq      #P23_WOBBLE,d1
                  SinScale   d7,d1
                  add.w      d2,d1
                  and.w      #255,d1                          ; x of this row's start in the texture
                  add.w      #14,d7                           ; Sway angle, 7 steps a row

                  move.w     d3,d0
                  and.w      #255,d0                          ; Texture wraps at 256 rows
                  mulu.w     #P23_TEX_STRIDE,d0
                  lea        (a4,d0.l),a0
                  lea        (a0,d1.w),a0                     ; Not aligned; fine from the 68020 on
                  addq.w     #1,d3

                  moveq      #P23_WIDTH/16-1,d0               ; 4 longwords, 16 pixels, a pass
.pixels:
                  REPT       4
                  move.l     (a0)+,d1
                  add.l      d5,d1                            ; Hue + shift: at most 31+31, no carry into the next byte
                  and.l      d6,d1                            ; Wrap the hue to 0-31
                  or.l       (a2)+,d1                         ; Brightness from the video
                  move.l     d1,(a1)+
                  ENDR
                  dbf        d0,.pixels
                  dbf        d4,.row

                  lea        Part23_Chunky,a0
                  move.l     DrawBuffer,a1
                  jsr        c2p2x2_8_c5_gen

                  move.l     VPOSR(a6),d1                     ; The copper reads the bitplane pointers in the first lines:
                  lsr.l      #1,d1                            ; keep out of the way of that
                  lsr.w      #7,d1                            ; Current line
                  cmp.w      #8,d1
                  bhi.s      .swap
                  moveq      #12,d0
                  jsr        WaitRaster
.swap:
                  jsr        SwapBuffers
                  jmp        ShowViewBuffer

Part23_Interrupt:
                  rts

                  SECTION    Part23_Data, DATA_P

Part23_Video:
                  INCBIN     "gfx/c2pclaw.raw"                ; P23_FRAMES frames of brightness<<5, P23_WIDTH x P23_HEIGHT
Part23_Plasma:
                  INCBIN     "gfx/c2pplasma.raw"              ; 256 rows of P23_TEX_STRIDE hues

                  SECTION    Part23_Bss, BSS_P

Part23_Chunky:    ds.b       P23_FRAME_BYTES

                  SECTION    Part23_Copper, DATA_C

Part23_Copper:
                  dc.w       DIWSTRT,$4881                    ; 320x200, centred
                  dc.w       DIWSTOP,$10c1
                  dc.w       DDFSTRT,$0038
                  dc.w       DDFSTOP,$00d0
                  dc.w       FMODE,0
                  dc.w       BPLCON0,$0210                    ; 8 bitplanes, colour on
                  dc.w       BPLCON1,0
                  dc.w       BPLCON2,0
                  dc.w       BPLCON3,$0c00
                  dc.w       BPLCON4,$0011
                  dc.w       BPL1MOD,0
                  dc.w       BPL2MOD,0
Part23_BitplanePointers:
                  dc.w       BPL1PTH,0,BPL1PTL,0
                  dc.w       BPL2PTH,0,BPL2PTL,0
                  dc.w       BPL3PTH,0,BPL3PTL,0
                  dc.w       BPL4PTH,0,BPL4PTL,0
                  dc.w       BPL5PTH,0,BPL5PTL,0
                  dc.w       BPL6PTH,0,BPL6PTL,0
                  dc.w       BPL7PTH,0,BPL7PTL,0
                  dc.w       BPL8PTH,0,BPL8PTL,0
                  INCBIN     "gfx/c2p.pal"                    ; 256 colours, the banks of both nibbles
                  dc.w       BPLCON3,$0c00
                  dc.w       $ffff,$fffe
