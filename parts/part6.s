                 SECTION    Part6, CODE_P

Part6_Init:
                 lea        Part6_Strip,a0
                 jmp        VideoLoop_Init

Part6_Run:
                 jmp        VideoLoop_Run

Part6_Interrupt:
                 rts

                 SECTION    Part6_Data, DATA_P

Part6_Strip:
                 VideoLoop_Strip gfx/t1veyes
