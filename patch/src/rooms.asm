; Mind the Walls: rooms that stay put, for the player's own Berzerk cartridge.
;
; This bank is ours. The player's 4K program sits in the other one, with a few
; small changes that jump here. The title screen is in title.asm and the second
; player in chaser.asm. Nothing in this file is Atari's.
;
; The cartridge is 8K (F8): reading or writing $FFF8 brings this bank in, and
; $FFF9 brings theirs back. The switch happens between two instructions, so a
; program leaves one bank and carries on at the next address in the other.

    processor 6502

ACROSS  = $FA           ; two bytes no instruction in the original touches:
DOWN    = $FB           ; where this room is on the map
RANDOM  = $E3           ; the original's random number, two bytes
ENTERED = $E2           ; the side the player comes in by: 0 top 1 bottom 2 left 3 right
LIVES   = $DA
THEIRS  = $FFF9

    org $F000,$FF
    .byte $FF,$FF,$FF
    jmp Fresh           ; $F003: from the change at $F000, if the console starts in their bank

; A room's number comes from its place on the map, so the same place always
; gives the same walls and the same robots.
NewRoom
    ldx ENTERED
    lda ACROSS
    clc
    adc StepAcross,x
    sta ACROSS
    tay
    lda DOWN
    clc
    adc StepDown,x
    sta DOWN
    clc
    adc Mix,y
    tay
    lda Mix,y
    sta RANDOM
    tay
    lda Mix,y
    ora #1              ; the original's random number must not be all zeros
    sta RANDOM+1
    lda Mix,y
    lsr
    lsr
    lsr
    and #3              ; which of the four wall plans
    jmp RoomDone

; Dying also brings a new room, and the original treats it as walking out to
; the right. Step one to the left first, so that you wake in the same room.
Died
    dec LIVES
    dec ACROSS
    jmp DiedDone

;                 came in by  top bottom left right
StepAcross  .byte              0,  0,  1,  -1
StepDown    .byte              1, -1,  0,   0

    align 256
Mix
    include "mix.inc"

    org $F20C           ; from the change at $F209: SELECT was pressed
    jmp FromGame

    org $F2D8           ; from the change at $F2D5
    jmp Died

    include "title.asm"
    IF * > $F85C
    ERR
    ENDIF
    echo "Title: ", [$F85C - *]d, "bytes free after the program"

    org $F85C
DiedDone
    sta THEIRS          ; carries on at $F85F, where the original changes rooms

    org $F8F2           ; from the change at $F8EF
    jmp NewRoom
    nop
RoomDone
    sta THEIRS          ; carries on at $F8F9, which stores the wall plan

    org $F9AC           ; power on, with no title
PowerOn
    sta THEIRS          ; carries on at $F9AF, the original's own start

    org $F9B1           ; the title is done
ToGame
    sta THEIRS          ; carries on at $F9B4, where RESET clears the memory

    include "title.inc"

; small tables, up here because the program has none to spare
LineCol .byte $0E,$98,$98,$98,$2A
Copies .byte 0,0,1,3
RunLo  .byte <Run0,<Run1,<Run2,<Run3
RunHi  .byte >Run0,>Run1,>Run2,>Run3
BotLo  .byte <Bot0,<Bot1
BotHi  .byte >Bot0,>Bot1
Bounce .byte 20,20,20,15,11,7,4,2,1,0,0,1,3,6,10,15          ; the chaser, below the top of its bounce

    IF * > $FFF8
    ERR
    ENDIF
    echo "Title: ", [$FFF8 - *]d, "bytes free after the pictures"

; The patcher points these at PowerOn instead if no title is wanted.
    org $FFFC
Vectors
    .word Fresh
    .word Fresh
