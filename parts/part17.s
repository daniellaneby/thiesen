                 SECTION    Part17, CODE_P

Part17_Init:
                 lea        Part17_Strip,a0
                 jmp        VideoLoop_Init

Part17_Run:
                 jmp        VideoLoop_Run

Part17_Interrupt:
                 rts

                 SECTION    Part17_Data, DATA_P

Part17_Strip:
                 VideoLoop_Strip gfx/t2spread
