.MODEL SMALL
.STACK 100h
.DATA



;=========================
; DATA
;=========================

playerHP      DB 30
playerMP      DB 20
playerLevel   DB 1
playerEXP     DB 0
gold          DB 0
potion        DB 2

monsterHP     DB 20
bossHP        DB 40
bossFlag      DB 0

healCount     DB 3

msgTitle      DB 13,10,'=== TEXT RPG GAME ===',13,10,'$'

msgName       DB 13,10,'Masukkan nama karakter: $'

msgHero       DB 13,10
              DB 'Pilih Hero',13,10
              DB '1. Warrior',13,10
              DB '2. Mage',13,10
              DB '3. Archer',13,10
              DB 'Pilihan: $'

msgWelcome    DB 13,10,'Selamat datang, $'

msgBattle     DB 13,10,'Monster muncul!',13,10,'$'

msgBoss       DB 13,10
              DB '=== BOSS BATTLE ===',13,10
              DB 'DRAGON KING MUNCUL!',13,10,'$'

msgMenu       DB 13,10
              DB '1. Attack',13,10
              DB '2. Heal',13,10
              DB '3. Potion',13,10
              DB '4. Run',13,10
              DB 'Pilih aksi: $'

msgAttack     DB 13,10,'Kamu menyerang monster!',13,10,'$'

msgMonster    DB 13,10,'Monster menyerang balik!',13,10,'$'

msgHeal       DB 13,10,'Kamu menggunakan heal!',13,10,'$'

msgPotion     DB 13,10,'Potion digunakan!',13,10,'$'

msgRun        DB 13,10,'Kamu kabur dari pertarungan!',13,10,'$'

msgWin        DB 13,10,'KAMU MENANG!',13,10,'$'

msgLose       DB 13,10,'KAMU KALAH!',13,10,'$'

msgLevelUp    DB 13,10,'LEVEL UP!',13,10,'$'

msgGold       DB 13,10,'Gold +20',13,10,'$'

msgPHP        DB 13,10,'HP Player : $'
msgMHP        DB 13,10,'HP Monster: $'
msgLVL        DB 13,10,'Level     : $'
msgEXP        DB 13,10,'EXP       : $'
msgGLD        DB 13,10,'Gold      : $'
msgPOT        DB 13,10,'Potion    : $'

newline       DB 13,10,'$'

playerName    DB 20 DUP('$')

;=========================
; PRINT STRING
;=========================

PRINT PROC
    MOV AH,09H
    INT 21H
    RET
PRINT ENDP

;=========================
; INPUT CHAR
;=========================

INPUTCHAR PROC
    MOV AH,01H
    INT 21H
    RET
INPUTCHAR ENDP

;=========================
; PRINT NUMBER (00-99)
;=========================

PRINTNUM PROC

    AAM
    ADD AX,3030H

    MOV DL,AH
    MOV AH,02H
    INT 21H

    MOV DL,AL
    MOV AH,02H
    INT 21H

    RET
PRINTNUM ENDP

;=========================
; START
;=========================

MAIN PROC

    mov ax,@data
    mov ds,ax

    MOV DX,OFFSET msgTitle
    CALL PRINT

    MOV DX,OFFSET msgName
    CALL PRINT

    MOV SI,OFFSET playerName

INPUT_NAME:

    CALL INPUTCHAR

    CMP AL,13
    JE DONE_NAME

    MOV [SI],AL
    INC SI

    JMP INPUT_NAME

DONE_NAME:

    MOV BYTE PTR [SI],'$'

    MOV DX,OFFSET msgHero
    CALL PRINT

    CALL INPUTCHAR

    CMP AL,'1'
    JE WARRIOR

    CMP AL,'2'
    JE MAGE

    CMP AL,'3'
    JE ARCHER

WARRIOR:
    MOV playerHP,40
    MOV playerMP,10
    JMP HERO_DONE

MAGE:
    MOV playerHP,25
    MOV playerMP,30
    JMP HERO_DONE

ARCHER:
    MOV playerHP,30
    MOV playerMP,20

HERO_DONE:

    MOV DX,OFFSET msgWelcome
    CALL PRINT

    MOV DX,OFFSET playerName
    CALL PRINT

    MOV DX,OFFSET newline
    CALL PRINT

    MOV DX,OFFSET msgBattle
    CALL PRINT

;=========================
; GAME LOOP
;=========================

GAME_LOOP:

    MOV DX,OFFSET msgLVL
    CALL PRINT

    MOV AL,playerLevel
    XOR AH,AH
    CALL PRINTNUM

    MOV DX,OFFSET msgEXP
    CALL PRINT

    MOV AL,playerEXP
    XOR AH,AH
    CALL PRINTNUM

    MOV DX,OFFSET msgGLD
    CALL PRINT

    MOV AL,gold
    XOR AH,AH
    CALL PRINTNUM

    MOV DX,OFFSET msgPOT
    CALL PRINT

    MOV AL,potion
    XOR AH,AH
    CALL PRINTNUM

    MOV DX,OFFSET msgPHP
    CALL PRINT

    MOV AL,playerHP
    XOR AH,AH
    CALL PRINTNUM

    MOV DX,OFFSET msgMHP
    CALL PRINT

    MOV AL,monsterHP
    XOR AH,AH
    CALL PRINTNUM

    MOV DX,OFFSET msgMenu
    CALL PRINT

    CALL INPUTCHAR

    CMP AL,'1'
    JE ATTACK

    CMP AL,'2'
    JE HEAL

    CMP AL,'3'
    JE USE_POTION

    CMP AL,'4'
    JE RUN

    JMP GAME_LOOP

;=========================
; ATTACK
;=========================

ATTACK:

    MOV DX,OFFSET msgAttack
    CALL PRINT

    SUB monsterHP,5

    CMP monsterHP,0
    JLE PLAYER_WIN

    MOV DX,OFFSET msgMonster
    CALL PRINT

    CMP bossFlag,1
    JE BOSS_DAMAGE

    SUB playerHP,4
    JMP CHECK_HP

BOSS_DAMAGE:

    SUB playerHP,8

CHECK_HP:

    CMP playerHP,0
    JLE PLAYER_LOSE

    JMP GAME_LOOP

;=========================
; HEAL
;=========================

HEAL:

    CMP healCount,0
    JE GAME_LOOP

    MOV DX,OFFSET msgHeal
    CALL PRINT

    ADD playerHP,5
    DEC healCount

    JMP GAME_LOOP

;=========================
; POTION
;=========================

USE_POTION:

    CMP potion,0
    JE GAME_LOOP

    DEC potion

    MOV DX,OFFSET msgPotion
    CALL PRINT

    ADD playerHP,10

    JMP GAME_LOOP

;=========================
; RUN
;=========================

RUN:

    MOV DX,OFFSET msgRun
    CALL PRINT

    JMP EXIT

;=========================
; PLAYER WIN
;=========================

PLAYER_WIN:

    ADD playerEXP,10
    ADD gold,20

    MOV DX,OFFSET msgGold
    CALL PRINT

    CMP playerEXP,30
    JL CHECK_BOSS

    INC playerLevel
    MOV playerEXP,0

    ADD playerHP,10

    MOV DX,OFFSET msgLevelUp
    CALL PRINT

CHECK_BOSS:

    CMP bossFlag,0
    JE START_BOSS

    MOV DX,OFFSET msgWin
    CALL PRINT

    JMP EXIT

;=========================
; START BOSS
;=========================

START_BOSS:

    MOV bossFlag,1

    MOV DX,OFFSET msgBoss
    CALL PRINT

    MOV AL,bossHP
    MOV monsterHP,AL

    JMP GAME_LOOP

;=========================
; PLAYER LOSE
;=========================

PLAYER_LOSE:

    MOV DX,OFFSET msgLose
    CALL PRINT

    JMP EXIT

;=========================
; EXIT
;=========================

EXIT:

    mov ah,4Ch
    int 21h

MAIN ENDP
END MAIN