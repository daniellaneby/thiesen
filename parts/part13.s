                 SECTION    Part13, CODE_P

Part13_Init:
                 lea        Part13_Strip,a0
                 jmp        VideoLoop_Init

Part13_Run:
                 jmp        VideoLoop_Run

Part13_Interrupt:
                 rts

                 SECTION    Part13_Data, DATA_P

Part13_Strip:
                 VideoLoop_Strip gfx/t1grin
