                 SECTION    Part5, CODE_P

Part5_Init:
                 lea        Part5_Strip,a0
                 jmp        VideoLoop_Init

Part5_Run:
                 VideoLoop_PartRun 5

Part5_Interrupt:
                 rts

                 SECTION    Part5_Data, DATA_P

Part5_Strip:
                 VideoLoop_Strip gfx/t1finger
