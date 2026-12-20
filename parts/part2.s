                 SECTION    Part2, CODE_P

Part2_Init:
                 lea        Part2_Strip,a0
                 jmp        VideoLoop_Init

Part2_Run:
                 VideoLoop_PartRun 2

Part2_Interrupt:
                 rts

                 SECTION    Part2_Data, DATA_P

Part2_Strip:
                 VideoLoop_Strip gfx/t1wave
