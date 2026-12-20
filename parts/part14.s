                 SECTION    Part14, CODE_P

Part14_Init:
                 lea        Part14_Strip,a0
                 jmp        VideoLoop_Init

Part14_Run:
                 VideoLoop_PartRun 14

Part14_Interrupt:
                 rts

                 SECTION    Part14_Data, DATA_P

Part14_Strip:
                 VideoLoop_Strip gfx/t1tongue
