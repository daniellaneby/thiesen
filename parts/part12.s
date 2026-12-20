                 SECTION    Part12, CODE_P

Part12_Init:
                 lea        Part12_Strip,a0
                 jmp        VideoLoop_Init

Part12_Run:
                 jmp        VideoLoop_Run

Part12_Interrupt:
                 rts

                 SECTION    Part12_Data, DATA_P

Part12_Strip:
                 VideoLoop_Strip gfx/t1eye
