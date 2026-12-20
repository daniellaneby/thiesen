                 SECTION    Part11, CODE_P

Part11_Init:
                 lea        Part11_Strip,a0
                 jmp        VideoLoop_Init

Part11_Run:
                 VideoLoop_PartRun 11

Part11_Interrupt:
                 rts

                 SECTION    Part11_Data, DATA_P

Part11_Strip:
                 VideoLoop_Strip gfx/t1lunge
