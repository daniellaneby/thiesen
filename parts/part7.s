                 SECTION    Part7, CODE_P

Part7_Init:
                 lea        Part7_Strip,a0
                 jmp        VideoLoop_Init

Part7_Run:
                 jmp        VideoLoop_Run

Part7_Interrupt:
                 rts

                 SECTION    Part7_Data, DATA_P

Part7_Strip:
                 VideoLoop_Strip gfx/t1claw
