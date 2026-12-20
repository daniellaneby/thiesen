                 SECTION    Part16, CODE_P

Part16_Init:
                 lea        Part16_Strip,a0
                 jmp        VideoLoop_Init

Part16_Run:
                 jmp        VideoLoop_Run

Part16_Interrupt:
                 rts

                 SECTION    Part16_Data, DATA_P

Part16_Strip:
                 VideoLoop_Strip gfx/t2jazz
