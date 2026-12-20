                 SECTION    Part18, CODE_P

Part18_Init:
                 lea        Part18_Strip,a0
                 jmp        VideoLoop_Init

Part18_Run:
                 jmp        VideoLoop_Run

Part18_Interrupt:
                 rts

                 SECTION    Part18_Data, DATA_P

Part18_Strip:
                 VideoLoop_Strip gfx/t2arm
