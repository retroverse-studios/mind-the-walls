; The game. Once a frame: above the picture the guest moves or the room is built,
; and below it everyone else does.

Start
    sei
    cld
    ldx #0
    txa
S_Clear sta $00,x
    inx
    bne S_Clear
    dex
    txs
    jmp Begin

Again                   ; RESET
    ldx #$FF
    txs
    lda #0
    ldx #$7F
S_Ram sta $80,x
    dex
    bpl S_Ram
    ldx #$FF
    txs
    sta AUDV0
    sta AUDV1
Begin
    lda INTIM
    ora #1
    sta SEED
    lda #1
    sta HELD+2          ; the room that never moved
    sta HELD+4          ; and the lobby
    sta COLM
    lda #4
    sta ROOM
    lda #76
    sta OX
    lda #35
    sta OT
    jsr NewRoom

Frame
    lda #2
    sta WSYNC
    sta VBLANK
    sta VSYNC
    sta WSYNC
    sta WSYNC
    lda #42
    sta WSYNC
    sta TIM64T
    lda #0
    sta VSYNC
    inc FRAME

    lda SWCHB
    lsr
    bcc Again
    jsr Joystick
    lda DARK
    beq F_Awake
    jsr BeingLed
    jmp F_Ready
F_Awake
    lda BSTEP
    bmi F_Walk
    jsr BuildStep
    jmp F_Ready
F_Walk
    jsr Walk
F_Ready
    jsr Dress           ; colours and figures

    ldx #1              ; put the guest and the other one in place
    lda COLM            ; (which holds the other one's place across for now)
F_Place
    jsr Place
    lda FACE            ; he is six dots wide, so turned round he sits two further right
    lsr
    lsr
    eor #$FF
    sec
    adc OX
    dex
    bpl F_Place
    sta WSYNC
    sta HMOVE
F_Wait ldx INTIM
    bne F_Wait
    sta WSYNC
    stx VBLANK
    stx CTRLPF
    stx NUSIZ0
    stx NUSIZ1
    lda #1
    sta VDELP0
    stx VDELP1
    lda WALL
    sta COLUPF
    lda BACK
    sta COLUBK
    lda COL0
    sta COLUP0
    lda COL1
    sta COLUP1
    jsr Picture

; --- under the picture: a line of words, and the rooms that hold still ---
    sta REFP0
    sta REFP1
    sta HMCLR
    ldx #0
    lda #57
    jsr Place
    inx
    lda #65
    jsr Place
    sta WSYNC
    sta HMOVE
    lda #3
    sta NUSIZ0
    sta NUSIZ1
    sta VDELP0
    sta VDELP1
    lda #$0C
    sta COLUP0
    sta COLUP1
    ldx SAY
    lda WordHi,x
    ldy #11
U_Hi sta PW,y
    dey
    dey
    bpl U_Hi
    lda WordLo,x
    ldy #0
    clc
U_Lo sta PW,y
    adc #5
    iny
    iny
    cpy #12
    bne U_Lo
    lda #4
    sta CNT
    sta WSYNC
    jsr Letters

    sta VDELP0          ; (A is 0)
    sta VDELP1
    sta HMCLR
    ldx #0
    lda #64
    jsr Place
    sta WSYNC
    sta HMOVE
    lda #7              ; one figure, four times as wide
    sta NUSIZ0
    lda #$1C
    sta COLUP0
    ldy #0
M_Row
    lda MAP,y
    sta WSYNC
    sta GRP0
    sta WSYNC
    sta WSYNC
    lda #0
    sta WSYNC
    sta GRP0
    iny
    cpy #3
    bne M_Row

; --- below the picture ---
    lda #2
    sta WSYNC
    sta VBLANK
    lda #36
    sta TIM64T
    lda #0
    sta NUSIZ0
    sta HMCLR
    lda DARK
    bne B_Skip
    lda BSTEP
    bpl B_Skip
    jsr Walls
    lda OUT
    beq B_Robot
    jsr Watchman
    jmp B_Skip
B_Robot
    jsr RobotWork
B_Skip
    jsr Words
    jsr Sound
B_Wait lda INTIM
    bne B_Wait
    jmp Frame

; --- put figure X at dot A. Dots run from 0 ---
Place
    clc
    adc #3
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

; --- blocks of wall. COL and ROW, from the top left ---
Find                    ; X: where it is in the extra memory. Y: its column
    ldy COL
    lda #19
    sec
    sbc ROW
    clc
    adc ColOfs,y
    tax
    rts
Solid                   ; not zero if there is wall
    jsr Find
    lda RD,x
    and ColBit,y
    rts
SetBlock
    jsr Find
    lda RD,x
    ora ColBit,y
    sta WR,x
    rts
ClrBlock
    jsr Find
    lda ColBit,y
    eor #$FF
    and RD,x
    sta WR,x
    rts

; a run of N blocks from COL, ROW, going WAY
Run
    jsr SetBlock
    jsr Along
    dec N
    bne Run
    rts
Along
    ldy WAY
    lda COL
    clc
    adc DX,y
    sta COL
    lda ROW
    clc
    adc DT,y
    sta ROW
    rts
Gap                     ; the same, but taking away
    jsr ClrBlock
    jsr Along
    dec N
    bne Gap
    rts
DX  .byte 0,0,-1,1      ; up, down, left, right
DT  .byte -1,1,0,0

; --- a step for figure OBJ, going Y. Carry set if there is wall in the way ---
Step
    ldx OBJ
    lda OX,x
    clc
    adc DX,y
    sta TX
    lda OT,x
    clc
    adc DT,y
    sta TT
    cpy #2
    bcs T_Side
    adc EdgeT,y         ; (carry clear) up or down: look at two corners
    lsr
    lsr
    sta ROW
    lda TX
    clc
    adc #1
    lsr
    lsr
    sta COL
    jsr Solid
    bne T_No
    lda TX
    clc
    adc #5              ; no more than a block from the first
    lsr
    lsr
    sta COL
    jsr Solid
    bne T_No
T_Yes
    ldx OBJ
    lda TX
    sta OX,x
    lda TT
    sta OT,x
    clc
    rts
T_No
    sec
    rts
T_Side
    lda TX              ; left or right: three places down the side
    clc
    adc EdgeT,y
    lsr
    lsr
    sta COL
    lda TT
    clc
    adc #1
    lsr
    lsr
    sta ROW
    jsr Solid
    bne T_No
    lda TT
    clc
    adc #5
    lsr
    lsr
    sta ROW
    jsr Solid
    bne T_No
    lda TT
    clc
    adc #9
    lsr
    lsr
    sta ROW
    jsr Solid
    bne T_No
    beq T_Yes
EdgeT .byte 1,9,1,5

; --- the guest ---
Joystick
    lda SWCHA
    and #$F0
    eor #$F0
    sta JOY
    rts

Walk
    ldx #0
    stx OBJ
    lda JOY
    bne W_Go
    lda STILL
    cmp #PAUSE
    bcs W_Out
    inc STILL
W_Out
    rts
W_Go
    stx STILL
    lda XF
    clc
    adc #WALK
    sta XF
    bcc W_Down
    bit JOY
    bmi W_Right
    bvc W_Down
    lda #8
    sta FACE
    ldy #2
    lda OX
    beq W_Leave
    bne W_Try
W_Right
    lda #0
    sta FACE
    ldy #3
    lda OX
    cmp #152
    beq W_Leave
W_Try
    jsr Step
    bcc W_Down
    jsr Bump
W_Down
    lda TF
    clc
    adc #WALK
    sta TF
    bcc W_Out
    ldy #0
    lda JOY
    and #$30
    beq W_Out
    and #$10
    beq W_South
    lda OT
    beq W_Leave
    bne W_Try2
W_South
    iny
    lda OT
    cmp #70
    beq W_Leave
W_Try2
    jsr Step
    bcc W_Out
Bump                    ; don't lean on one
    ldx ROOM
    lda HELD,x
    bne U_Out
    lda FX
    bne U_Out
    lda HEAT
    clc
    adc #JOLT
    bcs U_Out
    sta HEAT
    lda #6
    ldx #1
    jmp Noise
U_Out
    rts

; out by way Y, and in at the other side of the next room
W_Leave
    ldx ROOM
    lda HELD,x
    bne V_Held
    inc COUNT,x         ; the staff start on it as soon as your back is turned
V_Held
    lda ROOM
    clc
    adc NextRoom,y
    sta ROOM
    ldx #0
    lda EnterX,y        ; 0 is as you were
    beq V_Keep
    sta OX
V_Keep
    lda EnterT,y
    beq V_Both
    sta OT
V_Both
    lda ROOM            ; once through the broken cupboard, it stays open
    cmp #2
    bne NewRoom
    lda #1
    sta OPENED

NewRoom
    lda OX
    sta INX
    lda OT
    sta INT
    ldx ROOM
    lda COUNT,x         ; which arrangement: the place, and how often it has been rebuilt
    asl
    asl
    asl
    asl
    adc COUNT,x
    adc RoomSeed,x
    and #63
    sta LAY
    tay
    lda LayLo,y
    sta LB
    lda LayHi,y
    sta LB+1
    lda ExFrom,x
    sta EXN
    tya
    and #3
    tay
    lda BotX,y
    sta OX+1
    lda BotT,y
    sta OT+1
    cpx #5              ; the workshop's robot is in the cupboard
    beq V_Mid
    cpx #2
    bne V_Bot
V_Mid
    lda #76
    sta OX+1
    lda #10
    sta OT+1
V_Bot
    stx SAY
    lda #0
    sta BSTEP
    sta BWAIT
    sta HEAT
    sta HF
    sta EAR
    sta OUT
    sta STILL
    sta SAYT
    rts
NextRoom .byte -3,3,-1,1
EnterX  .byte 0,0,150,2
EnterT  .byte 68,2,0,0
RoomSeed .byte 3,22,0,41,0,58,11,35,50
BotX    .byte 12,140,12,140
BotT    .byte 8,8,60,60

; --- building the room, a wall at a time ---
BuildStep
    lda BWAIT
    beq D_Now
    dec BWAIT
    rts
D_Now
    ldy BSTEP
    inc BSTEP
    cpy #0
    bne D_Doors
    ldx #19             ; the sides
D_Edge
    tya                 ; (0)
    sta WR+20,x
    sta WR+40,x
    sta WR+60,x
    sta WR+80,x
    lda #$10
    sta WR,x
    lda #$80
    sta WR+100,x
    dex
    bpl D_Edge
    ldx #19             ; the top, and then the bottom
    lda #$FF
D_Ends
    sta WR,x
    sta WR+20,x
    sta WR+40,x
    sta WR+60,x
    sta WR+80,x
    sta WR+100,x
    cpx #0
    beq D_End
    ldx #0
    beq D_Ends
D_End
    rts
D_Doors
    dey                 ; now 0 to 3 for the doors
    cpy #4
    bcs D_Pillars
    ldx ROOM
    lda Ways,x
    and DoorB,y
    beq D_Wall
    lda DoorC,y
    sta COL
    lda DoorR,y
    sta ROW
    lda DoorW,y
    sta WAY
    lda DoorN,y
    sta N
    jmp Gap
D_Wall
    rts
DoorB .byte 1,2,4,8
DoorC .byte 17,17,0,39
DoorR .byte 0,19,8,8
DoorW .byte 3,3,1,1
DoorN .byte 6,6,4,4

D_Pillars               ; 4 to 11 for the pillars
    cpy #12
    bcs D_Extra
    lda PilC-4,y
    sta COL
    lda PilR-4,y
    sta ROW
    lda LB
    and #3
    sta WAY
    lsr LB+1
    ror LB
    lsr LB+1
    ror LB
    tay
    lda Long,y
    ldx ROOM            ; the lobby and the room that never moved have pillars only
    cpx #4
    beq D_Bare
    cpx #2
    bne D_Full
D_Bare
    lda #1
D_Full
    sta N
    jsr Run
D_Slow
    ldx ROOM
    lda HELD,x
    bne D_Out
    lda #BUILD          ; a room that has been changed goes up while you watch
    sta BWAIT
    lda #3
    ldx #2
    jmp Noise
D_Out
    rts
Long .byte 7,7,8,8

D_Extra
    ldx ROOM
    cpx #5
    bne D_More
    lda OPENED
    bne D_Done
D_More
    ldy EXN
    tya
    cmp ExFrom+1,x
    beq D_Done
    inc EXN
    lda ExC,y
    sta COL
    lda ExR,y
    sta ROW
    lda ExW,y
    sta WAY
    lda ExN,y
    sta N
    jsr Run
    jmp D_Slow
D_Done
    lda #$FF
    sta BSTEP
    ldx ROOM
    lda HELD,x
    beq D_Out
    lda #10             ; a soft note: nobody has touched it
    ldx #3
    jmp Noise

; --- the walls notice when you stay ---
Walls
    ldx ROOM
    lda HELD,x
    beq H_Live
    lda #0
    sta HEAT
H_No
    rts
H_Live
    lda OUT
    bne H_No
    lda STILL
    cmp #PAUSE
    bcs H_Warm
    lda FRAME
    and #COOL
    bne H_No
    lda HEAT
    beq H_No
    dec HEAT
    rts
H_Warm
    lda HELDN
    asl
    asl
    asl
    adc #WARM
    adc HF
    sta HF
    bcc H_No
    inc HEAT
H_Check
    lda HEAT
    cmp #240
    bcc H_No
    lda #90             ; he is heard first, and then comes in the way you did
    sta OUT
    lda INX
    sta OX+2
    lda INT
    sta OT+2
    lda #11
    sta SAY
    lda #120
    sta SAYT
    lda #30
    ldx #4
    jmp Noise

; --- the watchman. Straight at you, and walls are no matter ---
Watchman
    lda OUT
    cmp #2
    bcc I_Here
    dec OUT
    rts
I_Here
    lda WF
    clc
    adc #TREAD
    sta WF
    bcc I_Break
    lda OX+2
    cmp OX
    beq I_Down
    bcc I_East
    dec OX+2
    bcs I_Down
I_East
    inc OX+2
I_Down
    lda OT+2
    cmp OT
    beq I_Break
    bcc I_South
    dec OT+2
    bcs I_Break
I_South
    inc OT+2
I_Break
    jsr I_Bit           ; two of the sixteen blocks around him every frame
    jsr I_Bit
    lda OX+2            ; has he reached you?
    sec
    sbc OX
    bcs I_Pos
    eor #$FF
    adc #1
I_Pos
    cmp #7
    bcs I_Out
    lda OT+2
    sec
    sbc OT
    bcs I_Pos2
    eor #$FF
    adc #1
I_Pos2
    cmp #9
    bcs I_Out
    lda #100
    sta DARK
    lda #9
    sta SAY
    lda #130
    sta SAYT
    lda #40
    ldx #5
    jmp Noise
I_Bit
    inc PHASE
    lda PHASE
    and #3
    sta TMP
    lda OX+2
    lsr
    lsr
    clc
    adc TMP
    beq I_Out
    cmp #39             ; never the outside
    bcs I_Out
    sta COL
    lda PHASE
    lsr
    lsr
    and #3
    sta TMP
    lda OT+2
    lsr
    lsr
    clc
    adc TMP
    beq I_Out
    cmp #19
    bcs I_Out
    sta ROW
    jsr Solid
    beq I_Out
    jsr ClrBlock
    lda #5
    ldx #1
    jmp Noise
I_Out
    rts

; he walks you out: dark, and then the lobby
BeingLed
    dec DARK
    bne I_Out
    ldx ROOM
    inc COUNT,x
    lda #4
    sta ROOM
    lda #76
    sta OX
    lda #35
    sta OT
    jsr NewRoom
    lda #9
    sta SAY
    lda #60
    sta SAYT
    rts

; --- the robot: it works, unless you stand still beside it ---
RobotWork
    ldx ROOM
    lda HELD,x
    bne I_Out
    lda STILL
    cmp #PAUSE
    bcc R_Busy
    lda OX+1
    sec
    sbc OX
    bcs R_Pos
    eor #$FF
    adc #1
R_Pos
    cmp #NEARX
    bcs R_Busy
    lda OT+1
    sec
    sbc OT
    bcs R_Pos2
    eor #$FF
    adc #1
R_Pos2
    cmp #NEARY
    bcs R_Busy
    lda FRAME           ; it has stopped to look at you
    and #3
    beq R_Out
    inc EAR
    lda EAR
    and #31
    bne R_Full
    lda #8
    ldx #6
    jsr Noise
R_Full
    lda EAR
    cmp #LISTEN
    bcc R_Out
    ldx ROOM            ; it puts its tools down. The room holds still
    inc HELD,x
    inc HELDN
    cpx #5
    bne R_Open
    stx OPENED          ; and you must be in the cupboard, so that stays open
R_Open
    lda #0
    sta HEAT
    lda #10
    sta SAY
    ldx HELDN
    cpx #7
    bne R_Thanks
    lda #12
    sta SAY
R_Thanks
    lda #200
    sta SAYT
    lda #48
    ldx #7
    jmp Noise
R_Out
    rts
R_Busy
    lda EAR             ; it forgets, slowly
    beq R_Go
    lda FRAME
    and #1
    beq R_Go
    dec EAR
R_Go
    lda FRAME
    and #3
    bne R_Out
    ldx ROOM
    cpx #5              ; the one in the cupboard stands still, out of earshot
    beq R_Out
    ldx #1
    stx OBJ
    ldy RDIR
    lda RoomOx,y        ; not out of the door
    beq R_Low
    lda OX+1
    cpy #2
    bcs R_Edge
    lda OT+1
R_Edge
    cmp RoomOx,y
    bcs R_Turn
    bcc R_Try
R_Low
    lda OX+1
    cpy #2
    bcs R_Edge2
    lda OT+1
R_Edge2
    cmp #7
    bcc R_Turn
R_Try
    jsr Step
    bcs R_Turn
    jsr Random          ; and it changes its mind now and then
    cmp #3
    bcs R_Out
R_Turn
    jsr Random
    and #3
    sta RDIR
    rts
RoomOx .byte 0,64,0,144 ; up, down, left, right: the far limits, or 0 for a near one

Random
    lda SEED
    asl
    bcc N_No
    eor #$1D
N_No
    sta SEED
    rts

; --- what the line under the picture says ---
Words
    lda SAYT
    beq Y_Room
    dec SAYT
    rts
Y_Room
    ldx ROOM
    stx SAY
    rts

; --- colours and figures ---
Dress
    ldx ROOM
    lda HELD,x
    beq E_Live
    lda #$F2            ; held: the light is on
    sta BACK
    lda Hue,x
    ora #$0A
    ldy BSTEP           ; and it is not shown until it is all there
    bmi E_Wall
    lda #0
    sta BACK
    beq E_Wall
E_Live
    lda #0
    sta BACK
    ldy BSTEP
    cpy #6
    bcc E_Wall
    lda HEAT
    lsr
    lsr
    lsr
    lsr
    lsr
    tay
    cpy #3
    bcs E_Hot
    lda Hue,x
    ora Glow,y
    bne E_Wall
E_Hot
    lda Glow,y
    cpy #7
    bne E_Wall
    sta TMP
    lda FRAME
    and #4
    lsr
    ora TMP
E_Wall
    sta WALL

    lda #$0E            ; the guest
    sta COL0
    lda FACE
    sta REFP0
    ldy #0
    lda STILL
    bne E_Stand
    lda FRAME
    lsr
    lsr
    lsr
    and #1
    tay
    iny
E_Stand
    lda GuestLo,y
    clc
    adc OT
    sta P0
    lda GuestHi,y
    adc #0
    sta P0+1

    lda OUT             ; the watchman, or the robot
    cmp #1
    bne E_Robot
    lda FRAME
    lsr
    lsr
    lsr
    lsr
    and #1
    tay
    lda FRAME           ; his lamp swings
    and #$18
    lsr
    lsr
    ora #$18
    sta COL1
    lda OX
    cmp OX+2
    lda #0
    bcs E_Right
    lda #8
E_Right
    sta REFP1
    lda LampLo,y
    clc
    adc OT+2
    sta P1
    lda LampHi,y
    adc #0
    sta P1+1
    lda OX+2
    jmp E_Other
E_Robot
    lda #0
    sta REFP1
    ldx ROOM
    ldy HELD,x
    bne E_Calm
    lda EAR
    beq E_Grey
    lsr
    lsr
    lsr
    lsr
    ora #$10            ; it brightens as it listens
    bne E_Tint
E_Calm
    lda #$1C
    bne E_Tint
E_Grey
    lda #$08
E_Tint
    sta COL1
    ldy #2
    ldx ROOM
    lda HELD,x
    bne E_Bot
    lda STILL
    cmp #PAUSE
    bcc E_Legs
    lda EAR
    bne E_Bot
E_Legs
    lda FRAME
    lsr
    lsr
    lsr
    lsr
    and #1
    tay
E_Bot
    lda RobotLo,y
    clc
    adc OT+1
    sta P1
    lda RobotHi,y
    adc #0
    sta P1+1
    lda OX+1
E_Other
    sta COLM

    lda BSTEP           ; nobody is drawn until the room is up
    bmi E_Seen
    lda #0
    sta COL1
E_Seen
    lda DARK
    beq E_Map
    lda #$06            ; you can just be seen, going with him
    sta COL0
    lda #0
    sta WALL
    sta BACK
E_Map                   ; the rooms that hold still, and where you are
    ldx #2
    ldy #8
E_Row
    lda #0
    sta TMP
E_Cell
    lda HELD,y
    cpy ROOM
    bne E_Lit
    lda FRAME
    and #16
E_Lit
    cmp #1              ; carry if lit
    rol TMP
    dey
    bmi E_End
    cpy #5
    beq E_End
    cpy #2
    bne E_Cell
E_End
    stx TMP2
    ldx TMP
    lda Dots,x
    ldx TMP2
    sta MAP,x
    dex
    bpl E_Row
    rts
Glow .byte $04,$06,$08,$28,$36,$38,$44,$46
Dots .byte %000,%11000000,%00011000,%11011000,%00000011,%11000011,%00011011,%11011011

; pointers one less, for the picture's early fetch, and 70 less, for a figure at the top
GuestLo .byte <(Guest0-71),<(Guest1-71),<(Guest2-71)
GuestHi .byte >(Guest0-71),>(Guest1-71),>(Guest2-71)
RobotLo .byte <(Robot0-71),<(Robot1-71),<(Robot2-71)
RobotHi .byte >(Robot0-71),>(Robot1-71),>(Robot2-71)
LampLo  .byte <(Lamp0-71),<(Lamp1-71)
LampHi  .byte >(Lamp0-71),>(Lamp1-71)

; --- sound. Channel 0 is the walls and the watchman's tread, channel 1 is everything else ---
Noise                   ; kind X for A frames
    sta FX
    stx FXK
    rts
Sound
    lda OUT
    beq O_Hum
    lda FRAME           ; his tread
    and #31
    cmp #4
    lda #0
    bcs O_Vol0
    lda #6
    sta AUDC0
    lda #12
    sta AUDF0
    lda #8
    bne O_Vol0
O_Hum
    lda #1
    sta AUDC0
    lda HEAT
    lsr
    lsr
    lsr
    lsr
    eor #$1F            ; higher as they warm
    sta AUDF0
    lda HEAT
    lsr
    lsr
    lsr
    lsr
    lsr
    lsr
O_Vol0
    sta AUDV0
    lda FX
    beq O_Vol1
    dec FX
    ldx FXK
    lda FxC,x
    sta AUDC1
    lda FxF,x
    cpx #6
    bne O_Chime
    lda EAR             ; the robot's questions rise
    lsr
    lsr
    lsr
    lsr
    eor #$1F
O_Chime
    cpx #7
    bne O_Set
    lda FX
    lsr
    lsr
    lsr
    lsr
    tay
    lda Tune,y
O_Set
    sta AUDF1
    lda FxV,x
O_Vol1
    sta AUDV1
    rts
;         -  bump wall held him  out  ask  thanks
FxC .byte 0, 3,  8,  12,  1,  6,  4,  12
FxF .byte 0, 20, 20, 14,  18, 24, 0,  0
FxV .byte 0, 7,  4,  4,   8,  6,  5,  7
Tune .byte 9,11,14
