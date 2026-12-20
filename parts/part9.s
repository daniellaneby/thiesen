                 SECTION    Part9, CODE_P

Part9_Init:
                 lea        Part9_Strip,a0
                 jmp        VideoLoop_Init

Part9_Run:
                 jmp        VideoLoop_Run

Part9_Interrupt:
                 rts

                 SECTION    Part9_Data, DATA_P

Part9_Strip:
                 VideoLoop_Strip gfx/t1point
