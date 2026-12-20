                 SECTION    Part8, CODE_P

Part8_Init:
                 lea        Part8_Strip,a0
                 jmp        VideoLoop_Init

Part8_Run:
                 VideoLoop_PartRun 8

Part8_Interrupt:
                 rts

                 SECTION    Part8_Data, DATA_P

Part8_Strip:
                 VideoLoop_Strip gfx/t1claw2
