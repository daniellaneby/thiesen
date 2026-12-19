****************************************
********** Shared memory pools *********
****************************************

; The blocks of memory that parts share, see include/sharedpool.i. INCLUDE this after the
; parts: each block's size is the largest reservation made by them.

                      IFEQ       TEST_PART                       ; The timeline only runs without TEST_PART
                      IFNE       SHARED_FAST_EARLY
                      IFGT       SHARED_FAST_EARLY_END-SHARED_FAST_FIRST
                      FAIL       "SharedFast: the part that fills it at startup must end before every other user starts"
                      ENDIF
                      ENDIF
                      ENDIF

                      SECTION    SharedChip_Code, CODE_P

;************************************************************************
; Takes the shared chip block for a part's Init: shows the given copper
; list from the next frame, waits for the blitter and then until the
; vertical blank has passed, so nothing of the part before reads the
; block any more. Call it from Init, which MainLoop runs at line 300.
;
; Input:
; a0 - copper list to show while Init runs (SharedChip_Copper: blank)
; a6 - CUSTOM
;
; Output:
; d0/d1 trashed
;************************************************************************
SharedChip_Claim:
                      move.l     a0,COP1LC(a6)                   ; The copper restarts there at the next vertical blank
                      jsr        WaitBlitter
                      move.w     #10,d0                          ; Past the vertical blank
                      jsr        WaitRaster
                      rts

;************************************************************************
; Copies data into the shared chip block with the CPU.
;
; Input:
; a0 - source
; a1 - destination
; d0.l - bytes, even
;
; Output:
; d0/a0/a1 trashed
;************************************************************************
SharedChip_Copy:
                      lsr.l      #1,d0                           ; Words
                      bra.s      .start
.loop:
                      move.w     (a0)+,(a1)+
.start:
                      subq.l     #1,d0
                      bpl.s      .loop
                      rts

                      SECTION    SharedChip_Copper, CODE_C

; Background only, for SharedChip_Claim.
SharedChip_Copper:
                      dc.w       BPLCON0,$0200                   ; 0 bitplanes, color enabled
                      dc.w       COLOR0,$000
                      dc.w       $ffff,$fffe                     ; End copper list

                      SECTION    SharedChip_Bss, BSS_C           ; Copper, display and blitter read it

SharedChip:           ds.b       SHARED_CHIP_BYTES

                      SECTION    SharedFast_Bss, BSS_P           ; Only the CPU reads it

SharedFast:           ds.b       SHARED_FAST_BYTES
