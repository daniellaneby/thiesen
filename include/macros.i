;************************************************************************
; Saves all registers but a7 on the stack (60 bytes); pop restores them.
;
; Input:
; -
;
; Output:
; All registers preserved
;************************************************************************
push:MACRO
        movem.l  d0-d7/a0-a6,-(sp)
        ENDM

;************************************************************************
; Restores the registers push saved.
;
; Input:
; -
;
; Output:
; d0-d7/a0-a6 as they were at the push
;************************************************************************
pop:MACRO
        movem.l  (sp)+,d0-d7/a0-a6
        ENDM

;************************************************************************
; Multiplies a value by the sine of an angle.
;
; Input:
; a5 - Sintab
; \1 - angle, as a byte offset into the table (0-2046, even)
; \2 - value
;
; Output:
; \2.w - value * sin(angle)
;************************************************************************
SinScale:MACRO
        muls     (a5,\1.w),\2                ; value * sin, sin is -32768..32767 (1.15 fixed point)
        add.l    \2,\2                       ; *2 so the result sits in the upper word
        swap     \2                          ; upper word = (value * sin) >> 15
        ENDM

;************************************************************************
; Multiplies a value by the cosine of an angle.
;
; Input:
; a6 - Costab
; \1 - angle, as a byte offset into the table (0-2046, even)
; \2 - value
;
; Output:
; \2.w - value * cos(angle)
;************************************************************************
CosScale:MACRO
        muls     (a6,\1.w),\2                ; value * cos, cos is -32768..32767 (1.15 fixed point)
        add.l    \2,\2                       ; *2 so the result sits in the upper word
        swap     \2                          ; upper word = (value * cos) >> 15
        ENDM
