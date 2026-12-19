*******************************
********** Music **************
*******************************

               INCLUDE    "common/LightSpeedPlayer_cia.s"
               INCLUDE    "common/LightSpeedPlayer.s"

;************************************************************************
; Starts the music (installs the LSP CIA interrupt). Call it in the same
; frame as the demo's VBL is enabled, so frame 0 of the timeline and the
; start of the song line up.
;
; Input:
; a4 - VBR
;
; Output:
; All registers trashed
;************************************************************************
Music_Start:
               lea        LSPBank,a1
               lea        LSPMusic,a0
               move.l     a4,a2
               moveq      #0,d0                              ; 0=PAL, 1=NTSC
               jmp        LSP_MusicDriver_CIA_Start

;************************************************************************
; Stops the music.
;
; Input:
; -
;
; Output:
; All registers trashed
;************************************************************************
Music_Stop:
               jmp        LSP_MusicDriver_CIA_Stop

               SECTION    Music_ChipData,DATA_C

LSPBank:       INCBIN     "music/thiesen.lsbank"
               EVEN

               SECTION    Music_Data,DATA_P

LSPMusic:      INCBIN     "music/thiesen.lsmusic"
               EVEN
