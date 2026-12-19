;*****************************************************************
;
;	Light Speed Player v1.31
;	Fastest Amiga MOD player ever :)
;	Written By Arnaud Carr� (aka Leonard / OXYGENE)
;	https://github.com/arnaud-carre/LSPlayer
;	twitter: @leonard_coder
;
;	"small & fast" standard player version ( average time: 1 scanline )
;	Less than 512 bytes of code!
;
;	You can also use "micro" mode for tiny disk footprint 4KiB demo ("-micro" option)
;	Or you can use generated "ultra fast" player code for half scanline replayer ("-insane" option)
;
;	LSP_MusicInit		Initialize a LSP driver + relocate score&bank music data
;	LSP_MusicPlayTick	Play a LSP music (call it per frame)
;	LSP_MusicGetPos		Get mod seq pos (see -getpos option in LSPConvert)
;	LSP_MusicSetPos		Set mod seq pos (see -setpos option in LSPConvert)
;
;*****************************************************************

;------------------------------------------------------------------
;
;	LSP_MusicInit
;
;		In:	a0: LSP music data(any memory)
;			a1: LSP sound bank(chip memory)
;			a2: DMACON patching value low byte address (should be odd address!)
;		Out:a0: music BPM pointer (16bits)
;			(d0: not the music length, as the stock player returns)
;
;------------------------------------------------------------------
LSP_MusicInit:
                   lea        10(a0),a0                                          ; 'LSP1', bank id, version: not checked, the score is built with the demo

                   lea        LSP_State(pc),a3
                   move.l     a2,m_dmaconPatch(a3)
                   movea.l    a0,a4                                              ; relocation flag ad
                   addq.w     #2,a0                                              ; skip relocation flag
                   move.w     (a0)+,m_currentBpm(a3)                             ; default BPM
                   move.w     (a0)+,m_escCodeRewind(a3)
                   move.w     (a0)+,m_escCodeSetBpm(a3)
                   move.w     (a0)+,m_escCodeGetPos(a3)
                   addq.w     #4,a0                                              ; music len in frame ticks: not used

		; ADPCM decoding: commented out, the scores are not converted with -adpcm (music/convertmusic.cmd)
;                   btst       #2,1(a4)                                           ; -adpcm option?
;                   beq.s      .reloc
;                   move.l     (a0)+,d2                                           ; dpcm offset		
;                   move.l     (a0)+,d4                                           ; lossless mask
;                   lea        4(a1,d2.l),a2
;                   addq.w     #4,a1
;                   lea        .dpcmTable(pc),a5
;.dpcmLoop:         move.w     (a0)+,d2                                           ; word count-1
;                   beq.s      .reloc                                             ; end
;                   tst.b      (a4)                                               ; already depacked/relocated?
;                   bne.s      .dpcmLoop
;                   add.l      d4,d4                                              ; ADPCM packed or not
;                   bcs.s      .copy
;                   moveq      #0,d6                                              ; current sample
;                   moveq      #0,d0
;.dLoop:            move.b     (a2)+,d0
;                   moveq      #15,d3
;                   and.w      d0,d3
;                   lsr.w      #4,d0
;                   add.b      0(a5,d0.w),d6
;                   move.b     d6,(a1)+
;                   add.b      0(a5,d3.w),d6
;                   move.b     d6,(a1)+
;                   dbf        d2,.dLoop
;                   bra.s      .dpcmLoop
;.copy:             move.b     (a2)+,(a1)+
;                   move.b     (a2)+,(a1)+
;                   dbf        d2,.copy
;                   bra.s      .dpcmLoop

.reloc:            move.w     (a0)+,d0                                           ; instrument count
                   lea        -12(a0),a2                                         ; LSP data has -12 offset on instrument tab ( to win 2 cycles in insane player :) )
                   move.l     a2,m_lspInstruments(a3)                            ; instrument tab addr ( minus 4 )
                   subq.w     #1,d0
                   move.l     a1,d1                                              ; Bank address
.relocLoop:        tst.b      (a4)                                               ; relocation guard
                   bne.s      .relocated
                   add.l      d1,(a0)
                   add.l      d1,6(a0)
.relocated:        lea        12(a0),a0
                   dbf        d0,.relocLoop
                   move.w     (a0)+,d0                                           ; codes table size
                   move.l     a0,m_codeTableAddr(a3)                             ; code table
                   add.w      d0,d0
                   add.w      d0,a0

		; read sequence timing infos (if any)
                   addq.w     #2,a0                                              ; Sequence count: 0, the scores are converted without -getpos/-setpos (music/convertmusic.cmd)

                   movem.l    (a0)+,d0-d2                                        ; word stream size, byte stream loop point, word stream loop point
                   st         (a4)                                               ; mark this music score as "relocated"
                   move.l     a0,m_wordStream(a3)
                   lea        0(a0,d0.l),a1                                      ; byte stream
                   move.l     a1,m_byteStream(a3)
                   add.l      d2,a0
                   add.l      d1,a1
                   move.l     a0,m_wordStreamLoop(a3)
                   move.l     a1,m_byteStreamLoop(a3)
                   bset.b     #1,$bfe001                                         ; disabling this fucking Low pass filter!!
                   lea        m_currentBpm(a3),a0
                   rts

;.dpcmTable:
;                   dc.b       0,1,2,4,8,16,32,64,-128,-64,-32,-16,-8,-4,-2,-1

;------------------------------------------------------------------
;
;	LSP_MusicPlayTick
;
;		In:	a6: should be $dff0a0
;			Scratched regs: d0/d1/d2/a0/a1/a2/a3/a4/a5
;		Out:None
;
;------------------------------------------------------------------
LSP_MusicPlayTick:
                   lea        LSP_State(pc),a1
                   move.l     (a1),a0                                            ; byte stream
                   move.l     m_codeTableAddr(a1),a2                             ; code table
.process:          moveq      #0,d0
.cloop:            move.b     (a0)+,d0
                   beq        .cextended
                   add.w      d0,d0
                   move.w     0(a2,d0.w),d0                                      ; code
                   beq        .noInst

.cmdExec:          add.b      d0,d0
                   bcc.s      .noVd
                   move.b     (a0)+,$d9-$a0(a6)                                   ; AUD3VOL
.noVd:             add.b      d0,d0
                   bcc.s      .noVc
                   move.b     (a0)+,$c9-$a0(a6)                                   ; AUD2VOL
.noVc:             add.b      d0,d0
                   bcc.s      .noVb
                   move.b     (a0)+,$b9-$a0(a6)                                   ; AUD1VOL
.noVb:             add.b      d0,d0
                   bcc.s      .noVa
                   move.b     (a0)+,$a9-$a0(a6)                                   ; AUD0VOL
.noVa:		
                   move.l     a0,(a1)+                                           ; store byte stream ptr
                   move.l     (a1),a0                                            ; word stream

                   tst.b      d0
                   beq.s      .noPa

                   add.b      d0,d0
                   bcc.s      .noPd
                   move.w     (a0)+,$d6-$a0(a6)
.noPd:             add.b      d0,d0
                   bcc.s      .noPc
                   move.w     (a0)+,$c6-$a0(a6)
.noPc:             add.b      d0,d0
                   bcc.s      .noPb
                   move.w     (a0)+,$b6-$a0(a6)
.noPb:             add.b      d0,d0
                   bcc.s      .noPa
                   move.w     (a0)+,$a6-$a0(a6)
.noPa:		
                   tst.w      d0
                   beq.s      .noInst

                   moveq      #0,d1
                   move.l     m_lspInstruments-4(a1),a2                          ; instrument table
                   lea        .resetv+12(pc),a4

                   lea        3*16(a6),a5
                   moveq      #4-1,d2

.vloop:            add.w      d0,d0
                   bcs.s      .setIns
                   add.w      d0,d0
                   bcc.s      .skip
                   move.l     (a4),a3
                   move.l     (a3)+,(a5)
                   move.w     (a3)+,4(a5)
                   bra.s      .skip
.setIns:           add.w      (a0)+,a2
                   add.w      d0,d0
                   bcc.s      .noReset
                   bset       d2,d1
                   move.w     d1,$96-$a0(a6)
.noReset:          move.l     (a2)+,(a5)
                   move.w     (a2)+,4(a5)
                   move.l     a2,(a4)
.skip:             subq.w     #4,a4
                   lea        -16(a5),a5
                   dbf        d2,.vloop

                   move.l     m_dmaconPatch-4(a1),a3                             ; dmacon patch
                   move.b     d1,(a3)                                            ; dmacon			

.noInst:           move.l     a0,(a1)                                            ; store word stream (or byte stream if coming from early out)


                   rts

.cextended:        addi.w     #$100,d0
                   move.b     (a0)+,d0
                   beq.s      .cextended
                   add.w      d0,d0
                   move.w     0(a2,d0.w),d0                                      ; code

                   cmp.w      m_escCodeRewind(a1),d0
                   beq.s      .r_rewind
                   cmp.w      m_escCodeSetBpm(a1),d0
                   beq.s      .r_chgbpm
                   cmp.w      m_escCodeGetPos(a1),d0
                   bne        .cmdExec

.r_setPos:         move.b     (a0)+,(m_currentSeq+1)(a1)
                   bra        .process

.r_rewind:	
                   move.l     m_byteStreamLoop(a1),a0
                   move.l     m_wordStreamLoop(a1),m_wordStream(a1)
                   bra        .process

.r_chgbpm:         move.b     (a0)+,(m_currentBpm+1)(a1)                         ; BPM
                   bra        .process

.resetv:           dc.l       0,0,0,0

                   rsreset
	
m_byteStream:      rs.l       1                                                  ;  0 byte stream
m_wordStream:      rs.l       1                                                  ;  4 word stream
m_dmaconPatch:     rs.l       1                                                  ;  8 m_lfmDmaConPatch
m_codeTableAddr:   rs.l       1                                                  ; 12 code table addr
m_escCodeRewind:   rs.w       1                                                  ; 16 rewind special escape code
m_escCodeSetBpm:   rs.w       1                                                  ; 18 set BPM escape code
m_lspInstruments:  rs.l       1                                                  ; 20 LSP instruments table addr
m_relocDone:       rs.w       1                                                  ; 24 reloc done flag
m_currentBpm:      rs.w       1                                                  ; 26 current BPM
m_byteStreamLoop:  rs.l       1                                                  ; 28 byte stream loop point
m_wordStreamLoop:  rs.l       1                                                  ; 32 word stream loop point
m_seqCount:        rs.w       1
m_seqTable:        rs.l       1
m_currentSeq:      rs.w       1
m_escCodeGetPos:   rs.w       1
sizeof_LSPVars:    rs.w       0

LSP_State:         ds.b       sizeof_LSPVars


