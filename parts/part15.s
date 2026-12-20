                 SECTION    Part15, CODE_P

Part15_Init:
                 lea        Part15_Strip,a0
                 jmp        VideoLoop_Init

Part15_Run:
                 VideoLoop_PartRun 15

Part15_Interrupt:
                 rts

                 SECTION    Part15_Data, DATA_P

Part15_Strip:
                 VideoLoop_Strip gfx/t2tongue
