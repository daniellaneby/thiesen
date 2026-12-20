                 SECTION    Part3, CODE_P

Part3_Init:
                 lea        Part3_Strip,a0
                 jmp        VideoLoop_Init

Part3_Run:
                 jmp        VideoLoop_Run

Part3_Interrupt:
                 rts

                 SECTION    Part3_Data, DATA_P

Part3_Strip:
                 VideoLoop_Strip gfx/t1horns
