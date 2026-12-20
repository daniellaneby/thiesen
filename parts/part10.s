                 SECTION    Part10, CODE_P

Part10_Init:
                 lea        Part10_Strip,a0
                 jmp        VideoLoop_Init

Part10_Run:
                 jmp        VideoLoop_Run

Part10_Interrupt:
                 rts

                 SECTION    Part10_Data, DATA_P

Part10_Strip:
                 VideoLoop_Strip gfx/t1peace
