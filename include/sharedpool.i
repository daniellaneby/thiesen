****************************************
********** Shared memory pools *********
****************************************

; Parts that never run at the same time can share memory. There are two pools, each a block as
; big as its largest user needs (common/sharedpool.s):
; - SharedChip (chip RAM): for what the custom chips read (copper lists, bitplanes, blitter
;   sources).
; - SharedFast (any memory): for what only the CPU reads (tables, generated code, chunky
;   buffers).
;
; To use a pool from a part:
; - Lay out the part's buffers as EQUs from the pool, at even offsets (DMA and words need it),
;   e.g. PartN_Buffer EQU SharedFast+PartN_OFFSET.
; - At the end of the part file, where all its sizes are known, reserve its bytes:
;       SharedChip_Reserve PartN_SHARED_BYTES
;       SharedFast_Reserve PartN_FAST_BYTES,PN_START
; - The pools are overwritten by every user and never cleared: Init must write everything the
;   part reads. Keep data the custom chips read (textures, images) in DATA_P and copy it into
;   SharedChip from Init (SharedChip_Copy).
; - Call SharedChip_Claim in Init before writing to SharedChip: the part before may still read it
;   (its last blits, its copper list until the vertical blank).
;
; Startup precalc in SharedFast: one part may fill its share before the demo starts (a precalc
; too slow for Init), with SharedFast_ReserveEarly PartN_FAST_BYTES,PN_END. Its data
; survives only until another user's Init, so it must end before every other user starts on the
; timeline. The build fails when it does not (unless TEST_PART runs a single part).
;
; Startup scratch: before the VBL starts (demo.s), SharedFast is also work memory that is free
; again when the routine returns. A startup precalc that fills SharedFast with
; SharedFast_ReserveEarly must run after all of them.
; common/sharedpool.s makes the pool big enough for the scratch too.
;
; INCLUDE this before the parts, and common/sharedpool.s after them.

SHARED_CHIP_BYTES     SET        0                               ; Grow to the largest reservation
SHARED_FAST_BYTES     SET        0
SHARED_FAST_EARLY     SET        0                               ; 1 once a part fills SharedFast at startup
SHARED_FAST_EARLY_END SET        0                               ; Its end frame
SHARED_FAST_FIRST     SET        $7fffffff                       ; First start frame of the other users

; Open the pools' sections here, empty, so they come before the parts' sections in the
; executable; common/sharedpool.s fills them once their sizes are known. LoadSeg allocates the
; hunks in file order, and a block this big only finds room while memory is still free.
                      SECTION    SharedFast_Bss,BSS_P
                      SECTION    SharedChip_Bss,BSS_C

;************************************************************************
; Reserves bytes of the shared chip pool: the pool is made at least this
; big.
;
; Input:
; \1 - bytes used by the part, even, known at this point in the source
;************************************************************************
SharedChip_Reserve:   MACRO
                      IFNE       (\1)&1
                      FAIL       "SharedChip_Reserve: the size must be even"
                      ENDIF
                      IFGT       (\1)-SHARED_CHIP_BYTES
SHARED_CHIP_BYTES     SET        (\1)
                      ENDIF
                      ENDM

;************************************************************************
; Reserves bytes of the shared fast pool for a part that fills them in
; its Init.
;
; Input:
; \1 - bytes used by the part, even, known at this point in the source
; \2 - optional: the part's start frame (an EQU matching its PartTable row);
;      without it the part is not checked
;************************************************************************
SharedFast_Reserve:   MACRO
                      IFNE       (\1)&1
                      FAIL       "SharedFast_Reserve: the size must be even"
                      ENDIF
                      IFGT       (\1)-SHARED_FAST_BYTES
SHARED_FAST_BYTES     SET        (\1)
                      ENDIF
                      IFD        \2
                      IFLT       (\2)-SHARED_FAST_FIRST
SHARED_FAST_FIRST     SET        (\2)
                      ENDIF
                      ENDIF
                      ENDM

;************************************************************************
; Reserves bytes of the shared fast pool for the one part that fills them
; before the demo starts (startup precalc), see above.
;
; Input:
; \1 - bytes used by the part, even, known at this point in the source
; \2 - optional: the part's end frame (its PartTable row's); without it
;      the part is not checked
;************************************************************************
SharedFast_ReserveEarly: MACRO
                      IFNE       SHARED_FAST_EARLY
                      FAIL       "SharedFast_ReserveEarly: only one part may fill SharedFast at startup"
                      ENDIF
SHARED_FAST_EARLY     SET        1
                      IFNE       (\1)&1
                      FAIL       "SharedFast_ReserveEarly: the size must be even"
                      ENDIF
                      IFGT       (\1)-SHARED_FAST_BYTES
SHARED_FAST_BYTES     SET        (\1)
                      ENDIF
                      IFD        \2
SHARED_FAST_EARLY_END SET        (\2)
                      ENDIF
                      ENDM
