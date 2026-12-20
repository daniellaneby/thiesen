*******************************
********** Video loop *********
*******************************

; Plays a 192x142 video strip forward and back, copied from fast RAM into one chip buffer.

VIDEOLOOP_PLANES            EQU 6
VIDEOLOOP_WIDTH             EQU 192                                                       ; Pixels
VIDEOLOOP_HEIGHT            EQU 142                                                       ; Lines
VIDEOLOOP_MAX_FRAMES        EQU 15                                                        ; Longest strip
VIDEOLOOP_BYTES_PER_ROW     EQU VIDEOLOOP_WIDTH/8                                         ; 24
VIDEOLOOP_FRAME_PLANE_BYTES EQU VIDEOLOOP_BYTES_PER_ROW*VIDEOLOOP_HEIGHT                  ; 3408
VIDEOLOOP_FRAME_BYTES       EQU VIDEOLOOP_FRAME_PLANE_BYTES*VIDEOLOOP_PLANES              ; 20448
VIDEOLOOP_PALETTE_BYTES     EQU 528                                                       ; pal8, 64 colours
VIDEOLOOP_FRAME_VBLS        EQU 3                                                         ; 16.7 fps

; Strip data for VideoLoop_Init; \1 = path without extension.
VideoLoop_Strip:            MACRO
                            dc.l       VideoLoop_Raw\@,VideoLoop_RawEnd\@,VideoLoop_Pal\@
VideoLoop_Pal\@:
                            INCBIN     "\1.pal"
VideoLoop_Raw\@:
                            INCBIN     "\1.raw"
VideoLoop_RawEnd\@:
                            ENDM

; Body of PartN_Run for a part showing a strip; \1 = part number.
; With keys on the Frame channel in MRocket2 (PARTN_FRAME_SYNCED), the strip frame is PartN_Frame,
; otherwise the strip plays forward and back by itself.
VideoLoop_PartRun:          MACRO
                            IFD        PART\1_FRAME_SYNCED
                            move.l     FrameCounter,d0
                            sub.l      #PART\1_START_FRAME,d0                             ; d0 = frame within the part
                            lea        Part\1_Tracks,a0
                            jsr        Sync_ApplyTracks                                   ; Part\1_Frame
                            move.w     Part\1_Frame,d0
                            jmp        VideoLoop_SetFrame
                            ELSE
                            jmp        VideoLoop_Run
                            ENDC
                            ENDM

                            SECTION    VideoLoop, CODE_P

; a0 = strip, a6 = CUSTOM; trashes d0-d2/a0-a2.
VideoLoop_Init:
                            move.l     a0,a2
                            move.l     #VideoLoop_BlankCopper,COP1LC(a6)                  ; Blank while copying
                            move.w     #10,d0                                             ; Past the vertical blank
                            jsr        WaitRaster

                            move.l     8(a2),a0
                            lea        VideoLoop_Palette,a1
                            move.w     #VIDEOLOOP_PALETTE_BYTES/4-1,d0
.palette:
                            move.l     (a0)+,(a1)+
                            dbf        d0,.palette

                            move.l     (a2),a0
                            move.l     4(a2),d0
                            sub.l      a0,d0                                              ; Strip bytes
                            move.l     d0,d1
                            divu.w     #VIDEOLOOP_PLANES,d1
                            and.l      #$ffff,d1                                          ; Plane bytes
                            move.l     d1,VideoLoop_PlaneBytes
                            divu.w     #VIDEOLOOP_FRAME_PLANE_BYTES,d1                    ; Frames
                            subq.w     #1,d1
                            move.w     d1,VideoLoop_LastFrame

                            lsr.l      #2,d0                                              ; Strip longwords
                            lea        VideoLoop_Frames,a1
                            bra.s      .start
.copy:
                            move.l     (a0)+,(a1)+
.start:
                            subq.l     #1,d0
                            bpl.s      .copy

                            move.w     #VIDEOLOOP_FRAME_VBLS,VideoLoop_Delay
                            move.w     #1,VideoLoop_Direction
                            clr.w      VideoLoop_Frame
                            moveq      #0,d0
                            bsr.s      VideoLoop_ShowFrame

                            move.l     #VideoLoop_Copper,COP1LC(a6)
                            rts

; Steps one frame every VIDEOLOOP_FRAME_VBLS; trashes d0-d2/a0/a1.
VideoLoop_Run:
                            subq.w     #1,VideoLoop_Delay
                            bne.s      .done
                            move.w     #VIDEOLOOP_FRAME_VBLS,VideoLoop_Delay

                            move.w     VideoLoop_Frame,d0
                            add.w      VideoLoop_Direction,d0
                            beq.s      .turn                                              ; First frame
                            cmp.w      VideoLoop_LastFrame,d0
                            bne.s      .show
.turn:
                            neg.w      VideoLoop_Direction
.show:
                            move.w     d0,VideoLoop_Frame
                            bra.s      VideoLoop_ShowFrame
.done:
                            rts

; Shows strip frame d0.w (clamped to the strip) if it is not already shown; trashes d0-d2/a0/a1.
VideoLoop_SetFrame:
                            tst.w      d0
                            bpl.s      .notneg
                            moveq      #0,d0
.notneg:
                            cmp.w      VideoLoop_LastFrame,d0
                            bls.s      .clamped
                            move.w     VideoLoop_LastFrame,d0
.clamped:
                            cmp.w      VideoLoop_Frame,d0
                            beq.s      .same
                            move.w     d0,VideoLoop_Frame
                            bra.s      VideoLoop_ShowFrame
.same:
                            rts

; d0.w = frame; trashes d0-d2/a0/a1.
VideoLoop_ShowFrame:
                            mulu.w     #VIDEOLOOP_FRAME_PLANE_BYTES,d0
                            lea        VideoLoop_Frames,a0
                            add.l      d0,a0
                            lea        VideoLoop_BitplanePointers+2,a1
                            move.l     VideoLoop_PlaneBytes,d0
                            move.w     #VIDEOLOOP_PLANES-1,d1
                            jmp        SetBitplanes

                            SECTION    VideoLoop_Data, DATA_P

VideoLoop_PlaneBytes:       dc.l       0                                                  ; Plane to plane
VideoLoop_LastFrame:        dc.w       0
VideoLoop_Frame:            dc.w       0
VideoLoop_Direction:        dc.w       0                                                  ; 1 or -1
VideoLoop_Delay:            dc.w       0                                                  ; VBLs to next step

                            SECTION    VideoLoop_Copper, DATA_C

; 192x142 window, centred.
VideoLoop_Copper:
                            dc.w       DIWSTRT,$65c1
                            dc.w       DIWSTOP,$f381
                            dc.w       DDFSTRT,$0058
                            dc.w       DDFSTOP,$00b0
                            dc.w       FMODE,0
                            dc.w       BPLCON0,$6200                                      ; 6 bitplanes
                            dc.w       BPLCON1,0
                            dc.w       BPLCON2,$0200                                      ; KILLEHB: 64 colours
                            dc.w       BPLCON4,$0011
                            dc.w       BPL1MOD,0
                            dc.w       BPL2MOD,0
VideoLoop_BitplanePointers:
                            dc.w       BPL1PTH,0,BPL1PTL,0
                            dc.w       BPL2PTH,0,BPL2PTL,0
                            dc.w       BPL3PTH,0,BPL3PTL,0
                            dc.w       BPL4PTH,0,BPL4PTL,0
                            dc.w       BPL5PTH,0,BPL5PTL,0
                            dc.w       BPL6PTH,0,BPL6PTL,0
VideoLoop_Palette:
                            dcb.b      VIDEOLOOP_PALETTE_BYTES,0                          ; Filled by Init
                            dc.w       BPLCON3,$0c00
                            dc.w       $ffff,$fffe

; Black screen while Init copies.
VideoLoop_BlankCopper:
                            dc.w       BPLCON0,$0200
                            dc.w       COLOR0,$000
                            dc.w       $ffff,$fffe

                            SECTION    VideoLoop_Bss, BSS_C

VideoLoop_Frames:           ds.b       VIDEOLOOP_MAX_FRAMES*VIDEOLOOP_FRAME_BYTES         ; Strip shown
