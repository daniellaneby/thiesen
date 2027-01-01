
******************************
********** Settings **********
******************************

TEST_PART            EQU 0                                                                                                                    ; 0=the whole PartTable, N=only PartN until the mouse button
SHOW_RASTER          EQU 0                                                                                                                    ; 1=COLOR0 turns RASTER_COLOUR when the part's _Run returns, to see how much of the frame it takes
RASTER_COLOUR        EQU $f00                                                                                                                 ; The SHOW_RASTER colour

PLAY_MUSIC           EQU 1                                                                                                                    ; 1=play the music, 0=silent

SCREEN_WIDTH         EQU 320                                                                                                                  ; Pixels
SCREEN_HEIGHT        EQU 256                                                                                                                  ; Lines
SCREEN_CENTER_WIDTH  EQU SCREEN_WIDTH/2                                                                                                       ; Middle column
SCREEN_CENTER_HEIGHT EQU SCREEN_HEIGHT/2                                                                                                      ; Middle line
BYTES_PER_ROW        EQU SCREEN_WIDTH/8                                                                                                       ; 40 bytes a line of one plane
BYTES_PER_BITPLANE   EQU SCREEN_HEIGHT*BYTES_PER_ROW                                                                                          ; 10240 bytes a full-screen plane
SCREEN_MAX_PLANES    EQU 8                                                                                                                    ; Most full-screen planes Screen / Screen2 hold
SCREEN_SIZE          EQU BYTES_PER_BITPLANE*SCREEN_MAX_PLANES                                                                                 ; 81920 bytes each, what a part may use of them

*******************************
********** Startup ************
*******************************

                       INCLUDE        "sync/sync_data.i"                                                                                      ; Timeline from MRocket2, EQUs only; SYNC_AGA is defined for an AGA project

                       IFND           SYNC_AGA
                       FAIL           "This demo needs the AGA setting in MRocket2 (Settings > Export > Chipset > AGA), then export again"
                       ENDIF

                       INCLUDE        "include/macros.i"                                                                                      ; push/pop, SinScale/CosScale; no code, before anything uses them
                       INCLUDE        "common/wrapper.s"

Demo:

                       move.l         #VerticalBlankInterrupt,IRQ3(a4)                                                                        ; Set our new VERTB vector,

                       IFEQ           PLAY_MUSIC-1

                       jsr            Music_Start                                                                                             ; Song starts in the same frame as FrameCounter; keeps a6, all we need from here

                       ENDIF

                       move.w         #$c020,INTENA(a6)                                                                                       ; and enable the interrupt.
                       move.w         #$87c0,DMACON(a6)                                                                                       ; Enable Blitter, Bitplane, Copper DMA

*******************************
********** Main loop **********
*******************************

MainLoop:

                       move.w         #300,d0                                                                                                 ; Wait for scanline 300 (44+256)
                       bsr.w          WaitRaster

                       move.l         PartInitPointer,a0
                       cmp.l          #-1,a0                                                                                                  ; Part already initiated?
                       beq.s          .runEffect
                       move.l         (a0),a0
                       cmp.l          #-1,a0
                       beq.s          .runEffect
                       push
                       jsr            (a0)                                                                                                    ; Initiate part
                       pop
                       move.l         #-1,PartInitPointer                                                                                     ; Make sure only once
                       bra            .mouse

.runEffect:
                       move.l         MainPartPointer,a0                                                                                      ; Make sure not end of demo
                       cmp.l          #-1,(a0)
                       beq.s          .end
                       move.l         8(a0),a0                                                                                                ; Point to part run
                       push
                       jsr            (a0)                                                                                                    ; Run part
                       pop

.mouse:

                       IFEQ           SHOW_RASTER-1
                       move.w         #RASTER_COLOUR,COLOR0(a6)
                       ENDIF

                       btst           #6,CIAA                                                                                                 ; Check left mouse button
                       bne.w          MainLoop                                                                                                ; Not pressed? continue demo

.end:
                       IFEQ           PLAY_MUSIC-1

                       jsr            Music_Stop

                       ENDIF

                       rts

****************************
********** Common **********
****************************

                       INCLUDE        "common/screen.s"                                                                                       ; DrawBuffer/ViewBuffer, SwapBuffers, InitScreens
                       INCLUDE        "common/blitter.s"                                                                                      ; Clear, fill and copy
                       INCLUDE        "common/interrupt.s"                                                                                    ; Level 3 VBL, the part sequencer
                       IFEQ           PLAY_MUSIC-1
                       INCLUDE        "common/music.s"                                                                                        ; LightSpeedPlayer
                       ENDIF
                       INCLUDE        "common/textwriter.s"                                                                                   ; Static text into a bitplane; after music.s, as it ends in a data section
                       INCLUDE        "common/videoloop.s"                                                                                    ; Video strip player for parts 5 and up; defines VideoLoop_Strip, so before the parts
                       INCLUDE        "common/c2p.s"                                                                                          ; Kalms' c2p2x2_8_c5_gen, chunky to 8 bitplanes, for part 23

***********************************
********** Definitions ************
***********************************

                       INCLUDE        "include/offsets.i"                                                                                     ; Custom chip, CIA and IRQ vector EQUs

                       INCLUDE        "common/sintab.s"                                                                                       ; Sintab/Costab, used by SinScale/CosScale

***********************************
********** Parts *****************
***********************************

                       INCLUDE        "parts/part1.s"
                       INCLUDE        "parts/part2.s"
                       INCLUDE        "parts/part3.s"
                       INCLUDE        "parts/part4.s"
                       INCLUDE        "parts/part5.s"
                       INCLUDE        "parts/part6.s"
                       INCLUDE        "parts/part7.s"
                       INCLUDE        "parts/part8.s"
                       INCLUDE        "parts/part9.s"
                       INCLUDE        "parts/part10.s"
                       INCLUDE        "parts/part11.s"
                       INCLUDE        "parts/part12.s"
                       INCLUDE        "parts/part13.s"
                       INCLUDE        "parts/part14.s"
                       INCLUDE        "parts/part15.s"
                       INCLUDE        "parts/part16.s"
                       INCLUDE        "parts/part17.s"
                       INCLUDE        "parts/part18.s"
                       INCLUDE        "parts/part19.s"
                       INCLUDE        "parts/part20.s"
                       INCLUDE        "parts/part21.s"
                       INCLUDE        "parts/part22.s"
                       INCLUDE        "parts/part23.s"
                       INCLUDE        "sync/sync_code.s"                                                                                      ; Sync_ApplyTracks, Sync_FindSub

***********************************
********** PartData **************
***********************************

                       SECTION        PartData, DATA_P

                       INCLUDE        "sync/sync_table.s"                                                                                     ; PartTable and the emulator probe, generated by MRocket2 (sync/thiesen.mrkt)

                       IFEQ           TEST_PART

PartPointer:           dc.l           PartTable                                                                                               ; Part of the displayed frame (VBL)
MainPartPointer:       dc.l           PartTable                                                                                               ; Part the main loop runs: one frame ahead
PartInitPointer:       dc.l           PartTable+4

                       ELSE

; One-row table that runs only PartN (TEST_PART EQU N). FrameCounter never reaches its end frame.
TestPartRow:           MACRO
                       dc.l           $7fffffff,Part\<TEST_PART>_Init,Part\<TEST_PART>_Run,Part\<TEST_PART>_Interrupt
                       ENDM

TestPartTable:         TestPartRow
                       dc.l           -1,-1

PartPointer:           dc.l           TestPartTable
MainPartPointer:       dc.l           TestPartTable
PartInitPointer:       dc.l           TestPartTable+4

                       ENDIF

***********************************
********** Fastmem data ***********
***********************************

                       SECTION        Main_FastData,DATA_P

DrawBuffer:            dc.l           Screen
ViewBuffer:            dc.l           Screen2

; Set by each part's Init, read by ShowViewBuffer to point the part's
; copper list at ViewBuffer.
ViewBitplanePointers:  dc.l           0                                                                                                       ; copper list BPL1PTH move value word (label + 2)

ViewBitplanes:         dc.w           0                                                                                                       ; number of bitplanes - 1 (dbf count)
                       even
FrameCounter:          dc.l           0

***********************************
********** BSS data ***************
***********************************

                       SECTION        Main_BssData,BSS_C

Screen:                ds.b           SCREEN_SIZE
Screen2:               ds.b           SCREEN_SIZE

                       END
