; Nine rooms: a small test for the open-world half of Mind the Walls. No story,
; no gun and no title. All our own work; nothing here comes from Berzerk.
;
; 8K, F8, with 128 bytes of extra memory (a Superchip), which holds the walls.
; That is how the watchman can break them. Only the second 4K is used.

    processor 6502

; --- numbers to play with ---
WALK    = 192           ; the guest, in 256ths of a step a frame
TREAD   = 80           ; the watchman
WARM    = 128           ; how fast the walls warm while you stand still: 128 is full in eight seconds
WARMER  = 8             ; and this much faster for every room that holds still
COOL    = 7             ; they cool one step in this many frames and one, while you move. One less than a power of two
JOLT    = 10            ; what a bump adds
NEARX   = 18            ; how close is close to a robot
NEARY   = 14
LISTEN  = 240           ; how long it takes to stop: three steps in four frames
PAUSE   = 12            ; stand still this many frames before anyone notices
BUILD   = 3             ; frames between one wall and the next

VSYNC   = $00
VBLANK  = $01
WSYNC   = $02
NUSIZ0  = $04
NUSIZ1  = $05
COLUP0  = $06
COLUP1  = $07
COLUPF  = $08
COLUBK  = $09
CTRLPF  = $0A
REFP0   = $0B
REFP1   = $0C
PF0     = $0D
PF1     = $0E
PF2     = $0F
RESP0   = $10
AUDC0   = $15
AUDC1   = $16
AUDF0   = $17
AUDF1   = $18
AUDV0   = $19
AUDV1   = $1A
GRP0    = $1B
GRP1    = $1C
HMP0    = $20
VDELP0  = $25
VDELP1  = $26
HMOVE   = $2A
HMCLR   = $2B
SWCHA   = $0280
SWCHB   = $0282
INTIM   = $0284
TIM64T  = $0296

    SEG.U RAM
    org $80
FRAME   ds 1
SEED    ds 1
OX      ds 3            ; guest, robot, watchman: across, 0 to 152
OT      ds 3            ; and down, 0 to 70, two TV lines each
XF      ds 1            ; parts of a step
TF      ds 1
WF      ds 1
HF      ds 1
JOY     ds 1
FACE    ds 1            ; 8 if the guest faces left
STILL   ds 1            ; frames stood still, up to PAUSE
ROOM    ds 1
HELD    ds 9            ; 1: this room holds still
COUNT   ds 9            ; times it has been rebuilt
HELDN   ds 1            ; how many hold still, the lobby not counted
OPENED  ds 1            ; the cupboard in the workshop has been broken open
LAY     ds 1            ; which of the 64 arrangements this is
LB      ds 2            ; its pillars, as they are used up
BSTEP   ds 1            ; building the room: which step, or $FF when done
BWAIT   ds 1
EXN     ds 1            ; the next extra wall
HEAT    ds 1            ; the walls
EAR     ds 1            ; the robot beside you has been listening this long
RDIR    ds 1            ; which way the robot is walking
OUT     ds 1            ; 1: the watchman is here
INX     ds 1            ; where you came in
INT     ds 1
PHASE   ds 1            ; which bit of wall he breaks next
DARK    ds 1            ; frames left of being walked out
SAY     ds 1            ; words under the picture
SAYT    ds 1            ; for this long
FX      ds 1            ; sound: frames left, kind
FXK     ds 1
WALL    ds 1            ; colours for the picture
BACK    ds 1
COL0    ds 1
COL1    ds 1
COLM    ds 1
MAP     ds 3
P0      ds 2            ; figures
P1      ds 2
PW      ds 12           ; letters
COL     ds 1            ; a block
ROW     ds 1
N       ds 1
TX      ds 1
TT      ds 1
OBJ     ds 1
WAY     ds 1
TMP     ds 1
CNT     ds 1
TMP2    ds 1
    echo "Memory: ", [$F8 - *]d, "bytes free, leaving 8 for the stack"

WR      = $F000         ; the extra memory: write here
RD      = $F080         ; and read here. Six columns of 20, bottom row first

    SEG CODE
; --- first bank: only a way into the second ---
    org $0000
    rorg $D000
    ds 256,0
    .byte "MIND THE WALLS: NINE ROOMS, A TEST"
    org $0F00
    rorg $DF00
Stub    sta $FFF9
    jmp Stub
    org $0FFC
    rorg $DFFC
    .word Stub,Stub

; --- second bank ---
    org $1000
    rorg $F000
    ds 256,0

; the picture. X is the row of blocks, Y counts pairs of lines. The figures are
; fetched a pair early, so their pointers are one less than you would expect
Picture
    ldy #80
    lda (P0),y
    sta GRP0            ; waits there until GRP1 is written
    lda (P1),y
    sta TMP
    dey
    ldx #19
K_Next
    lda TMP
    sta WSYNC
    sta GRP1            ; 3
    lda RD,x
    sta PF0             ; 10
    lda RD+20,x
    sta PF1             ; 17
    lda RD+40,x
    sta PF2             ; 24
    nop
    lda RD+60,x
    sta PF0             ; 33
    lda RD+80,x
    nop
    sta PF1             ; 42
    lda RD+100,x
    nop
    nop
    sta PF2             ; 53
    lda (P0),y
    sta GRP0
    lda (P1),y
    sta TMP             ; 71 at most
    sta WSYNC
    lda RD,x
    sta PF0             ; 7
    lda RD+20,x
    sta PF1
    lda RD+40,x
    sta PF2             ; 21
    nop
    nop
    lda RD+60,x
    sta PF0             ; 32
    lda RD+80,x
    nop
    nop
    sta PF1             ; 43
    lda RD+100,x
    nop
    sta PF2             ; 52
    dey
    bmi K_Done
    tya
    and #3
    eor #3
    bne K_Next
    dex
    jmp K_Next          ; 69
K_Done
    lda #0
    sta WSYNC
    sta COLUBK
    sta GRP1
    sta GRP0
    sta GRP1
    sta PF0
    sta PF1
    sta PF2
    rts

Letters                 ; five rows of letters, ten TV lines
L_Row
    REPEAT 2
    ldy CNT
    lda (PW),y
    sta GRP0
    sta WSYNC
    lda (PW+2),y
    sta GRP1
    lda (PW+4),y
    sta GRP0
    lda (PW+6),y
    sta TMP2
    lda (PW+10),y
    tax
    lda (PW+8),y
    tay
    lda TMP2
    sta GRP1
    sty GRP0
    stx GRP1
    sta GRP0
    REPEND
    dec CNT
    bpl L_Row
    lda #0
    sta WSYNC
    sta GRP0
    sta GRP1
    sta GRP0
    sta GRP1
    rts

    include "game.asm"
    include "rooms.inc"
    echo "Program: ", [$FFF8 - *]d, "bytes free"
    org $1FFC
    rorg $FFFC
    .word Start,Start
