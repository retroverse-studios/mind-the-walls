; The second player: push the other joystick and you are the chaser.
;
; The original comes here every other frame, at the point where it asks whether
; this game has a chaser (the change at $F44F). We go back to one of four places:
;   Launch    put one at the way in
;   None      not yet: draw the walker, as usual
;   Computer  the original moves it, as it always did
;   Draw      we have moved it, and A says which picture
;
; Two bytes of the original's do all the remembering. TIMER counts to 3 while the
; chaser is on its way, and stays there once it is out, so from 4 up it can tell
; how long since the second player let go. DELTA is the computer's bounce, which
; nobody needs while it waits or while a person has it, so there it holds JOIN
; or TAKEN.

TIMER   = $F6
DELTA   = $F9
KIND    = $88           ; bits 4 and 5: this game has a chaser
FRAME   = $84
READY   = $E5           ; $FF when the original lets everyone move
ROBOT   = $B8           ; $7F when the last robot has gone
OTTOX   = $AE           ; the chaser, across
BASE    = $D1           ; the top of its bounce
FLOOR   = $C8           ; the bottom
OTTOY   = $D9           ; where it is drawn

JOIN    = $5A           ; the second player is waiting for it
TAKEN   = $5B           ; and has it
IDLE    = 150           ; let go for five seconds and the computer has it back

; The fixed addresses leave small gaps, and the pieces below are sized to fill them.

K_Wait
    lda DELTA
    cmp #JOIN
    beq K_Soon
    lda KIND
    and #$30
    beq None
    lda FRAME           ; the original's own wait
    bne None
    lda #1
    sta DELTA
K_Count
    inc TIMER
    lda TIMER
    cmp #3
    bcc K_Go
    lda DELTA
    cmp #JOIN
    bne K_Go
    inc DELTA           ; TAKEN: it is the second player's from the start
    lda #3+IDLE
    sta TIMER
K_Go
    clc                 ; the original adds next, and expects this
    bcc Launch

    IF * > $F452
    ERR
    ENDIF
    org $F452
    jmp Gate

K_Low                   ; A below the top of the bounce, but not off the bottom
    clc
    adc BASE
    cmp #155
    bcc K_In
    lda #154
K_In
    rts

    IF * > $F462
    ERR
    ENDIF
    org $F462
Launch
    sta THEIRS          ; carries on at $F465

K_Soon                  ; somebody is waiting to play: about five seconds, not twelve
    ldy READY
    iny
    bne None
    lda FRAME
    and #$7F
    bne None
    jmp K_Count

    IF * > $F474
    ERR
    ENDIF
    org $F474
None
    sta THEIRS          ; carries on at $F477
Computer
    sta THEIRS          ; carries on at $F47A

Gate
    lda SWCHA           ; the second stick is the low half, and 0 is pushed
    eor #$0F
    and #$0F
    tax
    lda TIMER
    cmp #3
    bcs K_Out
    lda DELTA           ; on its way
    cmp #TAKEN
    bne K_Ask
    lda #0              ; it was just shot, or the room has changed: a full wait
    sta TIMER
    beq K_Join
K_Ask
    txa
    bne K_Join
    jmp K_Wait
K_Join
    lda #JOIN
    sta DELTA
    bne K_Soon
K_Out
    cpx #0
    beq K_Still
    lda #TAKEN
    sta DELTA
    lda #3+IDLE
    sta TIMER
    bne Person
K_Still
    cmp #3
    beq K_Comp
    dec TIMER
    cmp #4
    bne Person
    lda #3              ; let go for too long
    sta DELTA
K_Comp
    lda KIND
    and #$30
    bne Computer
    sta TIMER           ; this game has none of its own, so it goes
    beq None

    IF * > $F4D7
    ERR
    ENDIF
    org $F4D7
Draw
    sta THEIRS          ; carries on at $F4DA

; The second player moves it: a little slower than the walker while there are
; robots, a little faster when they have gone. Walls do not stop it.
Person
    lda ROBOT
    cmp #$7F
    beq K_Move
    lda FRAME
    and #6
    beq K_Pose
K_Move
    txa
    ldy BASE
    lsr
    bcc K_NoUp
    cpy #3
    bcc K_NoUp
    dec BASE
K_NoUp
    lsr
    bcc K_NoDown
    cpy #151
    bcs K_NoDown
    inc BASE
K_NoDown
    ldy OTTOX
    lsr
    bcc K_NoLeft
    cpy #3
    bcc K_NoLeft
    dec OTTOX
K_NoLeft
    lsr
    bcc K_Pose
    cpy #145
    bcs K_Pose
    inc OTTOX
K_Pose
    lda #20
    jsr K_Low
    sta FLOOR
    lda FRAME
    lsr
    and #15
    tay
    lda Bounce,y
    jsr K_Low
    sta OTTOY
    cmp FLOOR
    beq K_Flat
    lda #$01            ; round
    bne Draw
K_Flat
    lda #$0E            ; and squashed on the floor
    bne Draw

