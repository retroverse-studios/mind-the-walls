; The title screen: the word in colours, a runner and three robots in a
; corridor, and the game chosen in words. Left and right change the game, SELECT
; steps on, and the button (or RESET) starts.
;
; All of this is our own work. Going out to the right the robots chase the
; runner. Coming back, he chases them, and shoots the last two.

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
AUDF0   = $17
AUDV0   = $19
GRP0    = $1B
GRP1    = $1C
ENAM0   = $1D
HMP0    = $20
VDELP0  = $25
VDELP1  = $26
HMOVE   = $2A
HMCLR   = $2B
INPT4   = $3C
SWCHA   = $0280
SWCHB   = $0282
INTIM   = $0284
TIM64T  = $0296

; --- the title's own memory. The original clears all of it when a game starts ---
GAME    = $90           ; the game, from 0
TICK    = $91
PREV    = $92           ; joystick, button and SELECT, last time
HELD    = $93
ARMED   = $94           ; the button has been up since we got here
GO      = $95           ; start, at the end of this frame
BEEP    = $96
ROAD    = $97           ; how far along the corridor the leader is
BACKW   = $98           ; 0 heading right, 8 heading left
ALIVE   = $99           ; robots still going
SHOT    = $9A           ; how far along the shot is, or 0
HIT     = $9B           ; the last robot has been hit: it blinks until this runs out
XRUN    = $9C           ; runner, robots and shot across the screen. In this order
XBOT    = $9D
XSHOT   = $9E
MANY    = $9F           ; robots on the screen
TMP     = $A0
TMP2    = $A1
CNT     = $A2
LIVE    = $A3           ; the walls' colour
SR      = $A4           ; pointers: the runner, the robots, the robots' colours
SB      = $A6
CB      = $A8
ROWS    = $AA           ; the five lines: where their words are
COLS    = $B4           ; and their colours
P       = $BA           ; six pointers for the line being drawn
WHICH   = $C6           ; the robot being looked at

GAP     = 44            ; from the leaders to whoever follows
FAR     = 152           ; the far end: a figure is eight dots wide, and hidden by the wall
APART   = 16            ; from one robot to the next

Fresh
    sei
    cld
    lda #0
    tax
F_Clear sta $00,x
    inx
    bne F_Clear
    beq Title           ; game 0, which is game 1

; SELECT in the game brings us here. The original is below its picture, with
; its timer running.
FromGame
    lda $80             ; the game's number, in tens and units
    cmp #$10
    bcc G_Low
    sbc #6
G_Low
    tay
    dey
    lda #0
    ldx #$7F
G_Clear sta $80,x
    dex
    bpl G_Clear
    ldx #$2C
G_Tia sta $00,x         ; (not VSYNC or VBLANK)
    dex
    cpx #2
    bne G_Tia
    sty GAME
    lda #2
    sta VBLANK
G_Wait lda INTIM
    bne G_Wait

Title
    ldx #$FF
    txs
    lda #3
    sta ALIVE

Frame
    lda #2
    ldx #3
    sta WSYNC
    sta VBLANK
    sta WSYNC
    sta VSYNC
F_Sync sta WSYNC
    dex
    bne F_Sync
    stx VSYNC
    lda #43
    sta TIM64T

    inc TICK
    jsr Controls
    jsr Words
    jsr Chase

    ldx #2              ; put the shot, the robots and the runner in place
F_Place lda XRUN,x
    jsr Place
    dex
    bpl F_Place
    sta WSYNC
    sta HMOVE

F_Wait ldx INTIM
    bne F_Wait
    sta WSYNC
    stx VBLANK

; --- the picture, 192 lines ---
    stx CTRLPF          ; the two halves of the word are different
    ldx #16
    jsr Skip

    ldy #39
N_Line lda NameCol,y
    cpy CNT             ; a glint runs down it now and then
    bne N_Dull
    lda #$0E
N_Dull sta WSYNC
    sta COLUPF
    lda PF0L,y
    sta PF0
    lda PF1L,y
    sta PF1
    lda PF2L,y
    sta PF2
    nop
    lda PF0R,y
    sta PF0
    lda PF1R,y
    sta PF1
    nop
    lda PF2R,y
    sta PF2
    dey
    bpl N_Line
    ldx #0
    sta WSYNC
    stx PF0
    stx PF1
    stx PF2
    lda #5              ; from here both halves match, and the walls hide the figures
    sta CTRLPF
    ldx #9
    jsr Skip

; the corridor: a wall above, one at each end, and one below
    lda LIVE
    sta COLUPF
    ldx #4
    jsr Wall
    lda #$30
    ldx #0
    ldy #31
    sta WSYNC
    sta PF0
    stx PF1
    stx PF2
    lda (SR),y
    ldx RunCol,y
C_Line sta WSYNC
    sta GRP0            ; all four before the picture starts
    stx COLUP0
    lda (SB),y
    sta GRP1
    lda (CB),y
    sta COLUP1
    lda ShotRow,y
    and SHOT            ; (bit 1 of it is always set while a shot is out)
    sta ENAM0
    dey
    bmi C_Done
    ldx RunCol,y
    lda (SR),y
    jmp C_Line
C_Done
    iny
    sta WSYNC
    sty GRP0
    sty GRP1
    sty ENAM0
    ldx #4
    jsr Wall
    sta WSYNC
    sty PF0
    sty PF1
    sty PF2
    sty REFP0
    sty REFP1
    sta HMCLR

    lda #3              ; now the sprites become the letters
    sta NUSIZ0
    sta NUSIZ1
    sta VDELP0
    sta VDELP1
    ldx #0
    lda #59
    jsr Place
    inx
    lda #67
    jsr Place
    sta WSYNC
    sta HMOVE
    ldx #4
    jsr Skip

    ldx #0
W_Row stx TMP
    sta WSYNC
    lda COLS,x
    sta COLUP0
    sta COLUP1
    txa
    asl
    tax
    lda ROWS+1,x
    sta P+1
    sta P+3
    sta P+5
    sta P+7
    sta P+9
    sta P+11
    lda ROWS,x
    clc
    sta P
    adc #5
    sta P+2
    adc #5
    sta P+4
    adc #5
    sta P+6
    adc #5
    sta P+8
    adc #5
    sta P+10
    sta WSYNC
    sta WSYNC
    lda #4
    sta CNT
    jsr Letters
    ldx TMP
    inx
    cpx #5
    bne W_Row
    ldx #5
    jsr Skip

; --- below the picture ---
    lda #2
    sta WSYNC
    sta VBLANK
    lda #$24            ; the original's own timing, so that a game can start from here
    sta TIM64T
    lda #0
    sta VDELP0
    sta VDELP1
    lda GO
    bne Start           ; at once: the original's setting up nearly fills this time
    jsr Sound
    lda TICK            ; the glint: CNT is the line of the word that it is on
    lsr
    and #$7F
    sta CNT
    lda #60
    sec
    sbc CNT
    sta CNT
F_Over lda INTIM
    bne F_Over
    jmp Frame

; Leave things as the original's own RESET does, and go where it goes.
Start
    lda #0              ; (everything else is as it should be by now)
    sta NUSIZ0
    sta NUSIZ1
    sta AUDV0
    sta HMCLR
    ldx GAME
    inx
    txa
    cmp #10
    bcc S_Low
    adc #5              ; (and the carry) tens and units
S_Low
    sta $80
    lda #2              ; in play
    sta $81
    ldy TICK            ; where its random numbers begin
    lda #0
    sta $82
    sta $83
    sta $84
    ldx #$FF
    txs
    ldx #$85
    jmp ToGame

Wall
    lda #$FF
    sta WSYNC
    sta PF0
    sta PF1
    sta PF2
    dex
Skip
    sta WSYNC
    dex
    bne Skip
    rts

; --- put sprite X at dot A ---
Place
    sec
    sta WSYNC
P_Step sbc #15
    bcs P_Step
    eor #7
    asl
    asl
    asl
    asl
    sta HMP0,x
    sta RESP0,x
    rts

; --- the joystick and the switches ---
Controls
    lda SWCHB           ; RESET starts at once
    lsr
    bcs C_NoRes
C_Go
    lda #1
    sta GO
    rts
C_NoRes
    lsr                 ; SELECT, in the carry
    lda SWCHA
    and #$F0
    bcc C_Sel
    ora #$01            ; bit 0: SELECT is up
C_Sel
    bit INPT4
    bpl C_Down
    ora #$02            ; bit 1: the button is up
C_Down
    ldx PREV
    stx TMP
    sta PREV
    tay
    and #$02
    beq C_Stick
    txa                 ; the button is up. Was it down, and pressed since we got here?
    and #$02
    bne C_Up
    lda ARMED
    bne C_Go
C_Up
    lda #1
    sta ARMED
C_Stick
    txa                 ; the first time: only look
    beq C_Out
    cpy TMP
    beq C_Same
    lda #0
    sta HELD
    beq C_Act
C_Same
    inc HELD
    lda HELD
    cmp #26
    bcc C_Out
    lda #19
    sta HELD
C_Act
    tya
    lsr
    bcc C_Next          ; SELECT
    tya
    bpl C_Next          ; right
    asl
    bpl C_Back          ; left
C_Out
    rts
C_Next
    ldx GAME
    inx
    cpx #12
    bcc C_Set
    ldx #0
    beq C_Set
C_Back
    ldx GAME
    dex
    bpl C_Set
    ldx #11
C_Set
    stx GAME
    lda #12
    sta AUDF0
    lda #4
    sta AUDC0
    sta BEEP
    rts

Sound
    lda BEEP
    beq B_Off
    dec BEEP
B_Off
    sta AUDV0
    rts

; --- which words and colours ---
Words
    ldy GAME
    tya                 ; the first twelve words are the games' numbers
    ldx #0
    jsr Word
    lda ShootWord,y
    jsr Word
    lda ChaserWord,y
    jsr Word
    lda LifeWord,y
    jsr Word
    lda #HINT
    jsr Word
    ldx #4
W_Col lda LineCol,x
    sta COLS,x
    dex
    bpl W_Col
    lda TICK            ; FIRE STARTS comes and goes
    and #$20
    bne W_On
    sta COLS+4
W_On
    lda TICK            ; the walls are live: a flicker now and then
    lsr
    eor TICK
    and #$1D
    cmp #$11
    lda #$86
    bcs W_Live
    lda #$84
W_Live
    sta LIVE
    rts

Word                    ; keeps Y
    sty TMP
    tay
    lda WordLo,y
    sta ROWS,x
    inx
    lda WordHi,y
    sta ROWS,x
    inx
    ldy TMP
    rts

LineCol .byte $0E,$98,$98,$98,$2A

; --- the chase. Everyone's place is how far along the corridor they are ---
Chase
    inc ROAD
    lda ROAD
    cmp #246
    bcc H_On
    lda #0              ; all gone: back the other way
    sta ROAD
    sta SHOT
    sta HIT
    lda #3
    sta ALIVE
    lda BACKW
    eor #8
    sta BACKW
H_On
    lda BACKW
    sta REFP0
    sta REFP1

    lda ROAD            ; legs
    lsr
    lsr
    tax
    and #3
    tay
    lda RunLo,y
    sta SR
    lda RunHi,y
    sta SR+1
    txa
    lsr
    and #1
    tay
    lda BotLo,y
    sta SB
    lda BotHi,y
    sta SB+1
    lda #<BotCol
    sta CB
    lda #>BotCol
    sta CB+1

; where the runner is
    lda ROAD
    ldx BACKW
    beq H_Run
    sec                 ; heading left he comes after the last robot
    sbc #GAP+2*APART
    bcc H_NoRun
H_Run
    cmp #FAR+1
    bcs H_NoRun
    sta TMP2
    jsr Across
    sta XRUN
    jmp H_Shoot
H_NoRun
    lda #0
    sta TMP2
    sta XRUN
    lda #<Nothing
    sta SR
    lda #>Nothing
    sta SR+1

; he shoots twice on the way back
H_Shoot
    lda HIT
    beq H_NoHit
    dec HIT
    bne H_NoHit
    dec ALIVE           ; it has finished blinking
H_NoHit
    lda SHOT
    bne H_Fly
    lda BACKW
    beq H_ShotAt
    lda TMP2
    cmp #24
    beq H_Fire
    cmp #56
    bne H_ShotAt
H_Fire
    clc
    adc #10
    ora #2
    sta SHOT
    bne H_ShotAt
H_Fly
    clc
    adc #4              ; (so bit 1 stays set)
    sta SHOT
    ldx ALIVE           ; where the last robot is
    lda ROAD
    sec
H_Last dex
    beq H_Reach
    sbc #APART
    bcs H_Last
H_Reach
    cmp SHOT
    bcs H_ShotAt
    lda #0
    sta SHOT
    lda #16
    sta HIT
H_ShotAt
    lda SHOT
    clc
    adc #4
    jsr Across
    sta XSHOT

; how many robots can be seen, and which is furthest left
    lda #0
    sta MANY
    ldx ALIVE
    lda HIT
    and #4
    beq H_All
    dex                 ; the one that was hit blinks
H_All
    lda HIT
    beq H_Calm
    lda #<HitCol        ; and they all light up
    sta CB
    lda #>HitCol
    sta CB+1
H_Calm
    lda ROAD
    ldy BACKW
    bne H_Bots
    sec                 ; heading right they come after him
    sbc #GAP
    bcc H_Count
H_Bots
    dex                 ; robot X, counting from 0 at the front, is X lots of APART behind
    bmi H_Count
    sta TMP
    stx WHICH
    cpx #0
    beq H_See
H_Behind sec
    sbc #APART
    bcc H_Unseen
    dex
    bne H_Behind
H_See
    cmp #FAR+1
    bcs H_Unseen
    inc MANY
    jsr Across
    ldx BACKW
    bne H_Lefter        ; heading left, the front one is furthest left: keep the last found
    ldx MANY
    cpx #2
    bcs H_Unseen        ; heading right, it is the one at the back: keep the first
H_Lefter
    sta XBOT
H_Unseen
    ldx WHICH
    lda TMP
    jmp H_Bots
H_Count
    ldx MANY
    bne H_Some
    stx XBOT
    lda #<Nothing
    sta SB
    lda #>Nothing
    sta SB+1
H_Some
    lda Copies,x
    sta NUSIZ1
    lda #$20            ; the shot is four dots long
    sta NUSIZ0
    rts

; A along the corridor, to A across the screen
Across
    ldy BACKW
    beq A_Out
    eor #$FF
    sec
    adc #FAR
A_Out
    rts

Copies .byte 0,0,1,3
RunLo  .byte <Run0,<Run1,<Run2,<Run3
RunHi  .byte >Run0,>Run1,>Run2,>Run3
BotLo  .byte <Bot0,<Bot1
BotHi  .byte >Bot0,>Bot1

; --- one line of letters, ten TV lines ---
    IF (* & $FF) > $A0
    align 256
    ENDIF
Letters
L_Row
    REPEAT 2
    ldy CNT
    lda (P),y
    sta GRP0
    sta WSYNC
    lda (P+2),y
    sta GRP1
    lda (P+4),y
    sta GRP0
    lda (P+6),y
    sta TMP2
    lda (P+10),y
    tax
    lda (P+8),y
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
