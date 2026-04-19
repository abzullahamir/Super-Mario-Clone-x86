INCLUDE Irvine32.inc
INCLUDELIB user32.lib
INCLUDELIB winmm.lib          ; for PlaySoundA

PlaySoundA PROTO :DWORD, :DWORD, :DWORD

SND_ASYNC     EQU 0001h
SND_FILENAME  EQU 00020000h


GetAsyncKeyState PROTO, vKey:DWORD

.data



; Virtual Key Codes
VK_W EQU 57h    ; 'W' key = 0x57
VK_D EQU 44h    ; 'D' key = 0x44  
VK_A EQU 41h    ; 'A' key = 0x41
VK_SPACE EQU 20h ; Space bar = 0x20

MAX_NAME_LEN      EQU 20          ; max characters for player name

; --- Player info in RAM ---
playerName        BYTE MAX_NAME_LEN+1 DUP(0)
playerNameLen     DWORD 0


; --- File handling ---
scoreFileName     BYTE "scores.dat",0
scoreFileHandle   DWORD ?


; one mega coin
megaCoinActive   BYTE  0
megaCoinX        DWORD 0
megaCoinY        DWORD 0


; --- Buffers for loading back from file ---
savedScore        DWORD 0
savedLevel        DWORD 0
L2BossDefeated BYTE 0




MAX_TURBOSTARS EQU 3

turboStarActive  BYTE  MAX_TURBOSTARS DUP(0)
turboStarX       DWORD MAX_TURBOSTARS DUP(0)
turboStarY       DWORD MAX_TURBOSTARS DUP(0)

TURBO_DURATION   EQU 480    ; 8 seconds at 60 FPS, adjust to your frame rate


; prompt / messages
namePrompt        BYTE "Enter your name: ",0
noScoreMsg        BYTE "No score file found yet.",0
scoreHeaderMsg    BYTE "Last run:",0
labelNameMsg      BYTE "  Name: ",0
labelScoreMsg     BYTE "  Score: ",0
labelLevelMsg     BYTE "  Level: ",0
princessRescuedMsg BYTE "PRINCESS RESCUED!",0
tryAgainMsg        BYTE "Time for Next Level, MARIO!",0
pressKeyMsg2       BYTE "Press any key to continue...",0

bgm_title    BYTE "bgm_title.wav",0
bgm_level1   BYTE "bgm_level1.wav",0
bgm_level4   BYTE "bgm_level4.wav",0
bgm_flagpole BYTE "bgm_flagpole.wav",0


MAX_LPOWERUPS      EQU 5          ; how many L items you want

lPowerupActive     BYTE  MAX_LPOWERUPS DUP(0)
lPowerupX          DWORD MAX_LPOWERUPS DUP(0)
lPowerupY          DWORD MAX_LPOWERUPS DUP(0)

speedMultiplier   DWORD 125     ; represents 1.25x (scaled by 100)
turboActive       BYTE  0
turboTimer        DWORD 0       ; frames left while Turbo is active


; ===== COLOR CONSTANTS =====
colorBlack        EQU 0
colorGreen        EQU 2
colorCyan         EQU 3
colorRed          EQU 4
colorWhite        EQU 7
colorYellow       EQU 14
colorLightCyan    EQU 11
colorLightBlue    EQU 9
colorLightGreen   EQU 10
colorBrown        EQU 6
colorBlue         EQU 1
colorDarkGray     EQU 8  

; ===== GAME CONSTANTS =====
GROUND_LEVEL      EQU 24
SCREEN_WIDTH      EQU 80
LEVEL_WIDTH       EQU 200
FLAGPOLE_X        EQU 180

; ===== CAMERA/SCROLLING =====
cameraX           DWORD 0
oldCameraX        DWORD 0

; ===== LEVEL 2 BOSS SYSTEM =====
L2BossActive   BYTE 0         ; 0 = not spawned, 1 = alive, 2 = dead
L2BossX        DWORD 0        ; world X
L2BossY        DWORD 18       ; world Y row
L2BossHP       DWORD 4        ; needs 4 hits
L2BossDirection BYTE 1        ; 0 = left, 1 = right
L2BossChar     BYTE 'B',0     ; boss glyph

; Boss fireballs
L2_MAX_FIREBALLS EQU 6
L2FireActive   BYTE  L2_MAX_FIREBALLS DUP(0)
L2FireX        DWORD L2_MAX_FIREBALLS DUP(0)
L2FireY        DWORD L2_MAX_FIREBALLS DUP(0)
L2FireVelX     SDWORD L2_MAX_FIREBALLS DUP(0)
L2FireChar     BYTE '/',0     ; red slash


; ===== GAME STATE VARIABLES =====
gameState         BYTE 0
currentLevel      DWORD 1
score             DWORD 0
coins             BYTE 0
lives             BYTE 3
worldTime         DWORD 400
frameCounter      DWORD 0
levelComplete     BYTE 0

; ===== MARIO VARIABLES =====
marioX            DWORD 10
marioY            DWORD 23
marioOldX         DWORD 10
marioOldY         DWORD 23
marioPrevY        DWORD 23
marioVelY         SDWORD 0
marioJumping      BYTE 0
marioDirection    BYTE 1
marioChar         BYTE 'M', 0
marioInvincible   BYTE 0
marioHP           DWORD 100
invincibleTimer   DWORD 0

comboCount  DWORD 0    ; number of consecutive enemy kills in current chain
comboTimer  DWORD 0    ; frames since last enemy kill (to decide if chain continues)

; ===== FLAGPOLE SYSTEM =====
flagpoleHeight    DWORD 10
marioFlagY        DWORD 0

; ===== KOOPA SYSTEM =====
MAX_KOOPAS       EQU 6

koopaActive      BYTE  MAX_KOOPAS DUP(0)
koopaX           DWORD MAX_KOOPAS DUP(0)
koopaY           DWORD MAX_KOOPAS DUP(0)
koopaOldX        DWORD MAX_KOOPAS DUP(0)
koopaOldY        DWORD MAX_KOOPAS DUP(0)
koopaDirection   BYTE  MAX_KOOPAS DUP(0)   ; 0 = left, 1 = right
koopaState       BYTE  MAX_KOOPAS DUP(0)   ; 0 walk, 1 shell, 2 shell moving
koopaType        BYTE  MAX_KOOPAS DUP(0)   ; 0 green, 1 red
koopaCharWalk    BYTE  'K',0
koopaCharShell   BYTE  '@',0


; ===== GOOMBA SYSTEM =====
MAX_GOOMBAS       EQU 8                  ; INCREASED from 5 to 8
goombaActive      BYTE MAX_GOOMBAS DUP(0)
goombaX           DWORD MAX_GOOMBAS DUP(0)
goombaY           DWORD MAX_GOOMBAS DUP(0)
goombaOldX        DWORD MAX_GOOMBAS DUP(0)
goombaOldY        DWORD MAX_GOOMBAS DUP(0)
goombaDirection   BYTE MAX_GOOMBAS DUP(0)
goombaChar        BYTE 'G', 0
goombaFrameCounter DWORD 0


; ===== NEW LEVEL 3: SIMPLE FORTRESS =====
level3WallX       EQU 25          ; Single wall X coordinate
level3WallTop     EQU 8           ; Wall from Y=8 to Y=23
level3WallOpening EQU 21          ; Opening Y=21-23 (2 blocks)
level3RoomEnd     EQU 60          ; Room ends at X=60

; Boss inside fortress
level3BowserX     DWORD 50        ; Start on platform P1
level3BowserY     DWORD 20

; Platforms inside fortress
level3Plat1X      EQU 30        ; P1: X=30-38, Y=20
level3Plat1End    EQU 38
level3Plat1Y      EQU 20
level3Plat2X      EQU 45        ; P2: X=45-50, Y=17  
level3Plat2End    EQU 50
level3Plat2Y      EQU 17
level3Plat3X      EQU 55        ; P3: X=55-60, Y=14
level3Plat3End    EQU 60
level3Plat3Y      EQU 14

; Princess rescue
princessX         EQU 70
princessY         EQU 21
princessActive    BYTE 1
princessChar      BYTE 'q', 0



; ===== LEVEL 3: TERRAIN SYSTEM =====
MAX_TERRAIN       EQU 300
terrainActive     BYTE MAX_TERRAIN DUP(0)
terrainX          DWORD MAX_TERRAIN DUP(0)
terrainY          DWORD MAX_TERRAIN DUP(0)
level3Title BYTE "LEVEL 3: CASTLE FORTRESS - BOWSER'S CHALLENGE", 0
bossWarning BYTE "WARNING: BOWSER AHEAD!", 0



; ===== PLATFORM SYSTEM =====
MAX_PLATFORMS     EQU 5
; P0 starts after Hill 1 (which now ends at X=75)
platformX         DWORD 80, 165, 0, 0, 0
platformY         DWORD 18, 15, 17, 0, 0
platformWidth     DWORD 18, 12, 8, 0, 0

; ===== SPEED RACER CUSTOMIZATION =====
speedBoostActive  BYTE 0
speedBoostTimer   DWORD 0

; ===== PAUSE STATE =====
pauseActive       BYTE 0

; ===== POWERUP: SUPER MUSHROOM =====
MAX_MUSHROOMS   EQU 2

mushActive      BYTE  MAX_MUSHROOMS DUP(0)
mushX           DWORD MAX_MUSHROOMS DUP(0)
mushY           DWORD MAX_MUSHROOMS DUP(0)
mushChar        BYTE  'H',0          ; or choose another symbol

marioBig        BYTE 0               ; 0 = normal, 1 = super

marioHasFireFlower BYTE 0  ; NEW: Fire Flower flag


; Terrain (175 blocks max)
level3TerrainCount    DWORD 0
level3TerrainX        DWORD 175 DUP(0)
level3TerrainY        DWORD 175 DUP(0)

; Firebars (3 rotating obstacles)
level3FirebarCount    DWORD 3
level3FirebarCenterX  DWORD 55, 70, 85
level3FirebarCenterY  DWORD 18, 16, 18
level3FirebarRadius   DWORD 4, 5, 4
level3FirebarAngle    DWORD 0, 0, 0

; Moving Platforms (3 elevators)
level3MovingPlatformCount DWORD 3
level3PlatformX       DWORD 110, 130, 150
level3PlatformY       DWORD 20, 18, 20
level3PlatformYBase   DWORD 20, 18, 20
level3PlatformWidth   DWORD 8, 8, 8
level3PlatformPhase   DWORD 0, 4, 0
level3PlatformMoving  DWORD 1, 1, 1

; Lava Zones (2 instant-death areas)
level3LavaCount       DWORD 2
level3LavaXStart      DWORD 176, 200
level3LavaXEnd        DWORD 190, 250
level3LavaY           DWORD 23, 23



; Axe (win condition)
level3AxeX            EQU 240
level3AxeY            EQU 17

; Fireballs (10 max, shared Mario/Bowser)
level3FireballMax     DWORD 10
level3FireballCount   DWORD 0
level3FireballActive  DWORD 10 DUP(0)
level3FireballX       DWORD 10 DUP(0)
level3FireballY       DWORD 10 DUP(0)
level3FireballVelX    DWORD 10 DUP(0)
level3FireballVelY    DWORD 10 DUP(0)
level3FireballOwner   DWORD 10 DUP(0)

; Color constants for Level 3

colorLavaPit          DWORD 4


; ===== COIN SYSTEM =====
MAX_COINS         EQU 25
coinActive        BYTE MAX_COINS DUP(0)
coinX             DWORD MAX_COINS DUP(0)
coinY             DWORD MAX_COINS DUP(0)


; ===== TERRAIN SYSTEM (# CHARACTER) =====
MAX_TERRAIN       EQU 300

; ===== PIPE SYSTEM =====
MAX_PIPES         EQU 10
pipeActive        BYTE MAX_PIPES DUP(0)
pipeX             DWORD MAX_PIPES DUP(0)
pipeHeight        DWORD MAX_PIPES DUP(0)


; ===== FIREBAR SYSTEM (NEW - Rotating Fire) =====
MAX_FIREBARS      EQU 3
firebarActive     BYTE MAX_FIREBARS DUP(0)
firebarCenterX    DWORD MAX_FIREBARS DUP(0)
firebarCenterY    DWORD MAX_FIREBARS DUP(0)
firebarRadius     DWORD MAX_FIREBARS DUP(0)
firebarAngle      DWORD MAX_FIREBARS DUP(0)  ; In eighths of circle (0-7)

; ===== LAVA SYSTEM (NEW - Instant Death Hazard) =====
MAX_LAVA_ZONES    EQU 2
lavaActive        BYTE MAX_LAVA_ZONES DUP(0)
lavaXStart        DWORD MAX_LAVA_ZONES DUP(0)
lavaXEnd          DWORD MAX_LAVA_ZONES DUP(0)
lavaY             DWORD MAX_LAVA_ZONES DUP(0)

; ===== BOWSER BOSS SYSTEM (NEW) =====
bowserActive      BYTE 1                      ; Boss is always present
bowserX           DWORD 235
bowserY           DWORD 17
bowserVelY        SDWORD 0
bowserState       BYTE 0                      ; 0=idle, 1=approach, 2=jump, 3=breathe
bowserStateTimer  DWORD 0
bowserDirection   BYTE 1                      ; 0=left, 1=right
bowserHP          DWORD 5                     ; Health (defeats with 3-5 fireballs)
axeX              DWORD 240
axeY              DWORD 17

; ===== FIREBALL PROJECTILES (NEW) =====
MAX_FIREBALLS     EQU 10
fireballActive    BYTE MAX_FIREBALLS DUP(0)
fireballX         DWORD MAX_FIREBALLS DUP(0)
fireballY         DWORD MAX_FIREBALLS DUP(0)
fireballVelX      SDWORD MAX_FIREBALLS DUP(0)
fireballVelY      SDWORD MAX_FIREBALLS DUP(0)
fireballOwner     BYTE MAX_FIREBALLS DUP(0)  ; 0=Mario, 1=Bowser

; ===== TITLE SCREEN ASCII ART =====
borderTop         BYTE "   /========================================================\",0
borderBottom      BYTE "   \========================================================/",0
title1            BYTE "     ___  _  _  ___  ___ ___    __  __  __  ___  ___  ___ ",0
title2            BYTE "    / __|| || || _ \| __| _ \  |  \/  |/  \| _ \|_ _||   |",0
title3            BYTE "    \__ \| \/ ||  _/| _||   /  | |\/| | /\ |   / | | | | |",0
title4            BYTE "    |___/ \__/ |_|  |___|_|_\  |_|  |_|_||_|_|_\|___||___|",0
brosLine          BYTE "                        - B R O S -",0
masmLine          BYTE "                      | IN MASM 32-BIT |",0
speedLine         BYTE "                   > SPEED RACER EDITION <",0
rollText          BYTE "YOUR ROLL NUMBER: ",0
rollNumber        BYTE "24i-0793",0

menu1             BYTE "[1] START GAME",0
menu2             BYTE "[2] HIGH SCORES",0
menu3             BYTE "[3] INSTRUCTIONS",0
menu4             BYTE "[X] EXIT",0
menu5             BYTE "[L] LEVEL SELECT",0


instrTitle        BYTE "--- INSTRUCTIONS ---",0
instr1            BYTE "W - Jump",0
instr2            BYTE "A - Move Left",0
instr3            BYTE "D - Move Right",0
instr4            BYTE "P - Pause",0
instr5            BYTE "X - Exit to Menu",0
instr6            BYTE "Jump on Goombas (G) to defeat them!",0
instr7            BYTE "Reach the flagpole (|) to complete the level!",0
instrExit         BYTE "Press any key to return...",0

pauseTitle        BYTE "--- PAUSED ---",0
pauseResume       BYTE "[R] Resume",0
pauseExit         BYTE "[X] Exit to Menu",0
gameOverMsg       BYTE "GAME OVER!",0
gameOverMsg2      BYTE "Press any key to return...",0

levelCompleteMsg  BYTE "LEVEL COMPLETE!",0
scoreMsg          BYTE "TOTAL SCORE: ",0
pressKeyMsg       BYTE "Press any key to continue...",0

scoreBuffer       BYTE "000000",0

marioLabel        BYTE "MARIO ",0
coinsLabel        BYTE "Coins x ",0
worldLabel        BYTE "WORLD ",0
timeLabel         BYTE "TIME ",0

.code

main PROC
    call DisplayTitleScreen
    exit
main ENDP

DisplayTitleScreen PROC

; title BGM
    mov edx, OFFSET bgm_title
    mov eax, SND_ASYNC OR SND_FILENAME
    push eax
    push 0
    push edx
    call PlaySoundA
    add esp, 12
    call Clrscr
    mov eax, colorCyan + (colorBlack * 16)
    call SetTextColor
    mov dl, 30
    mov dh, 2
    call Gotoxy
    mov edx, OFFSET borderTop
    call WriteString
    mov dl, 30
    mov dh, 22
    call Gotoxy
    mov edx, OFFSET borderBottom
    call WriteString

    mov eax, colorLightCyan + (colorBlack * 16)
    call SetTextColor
    mov dl, 32
    mov dh, 5
    call Gotoxy
    mov edx, OFFSET title1
    call WriteString
    mov dl, 32
    mov dh, 6
    call Gotoxy
    mov edx, OFFSET title2
    call WriteString
    mov dl, 32
    mov dh, 7
    call Gotoxy
    mov edx, OFFSET title3
    call WriteString
    mov dl, 32
    mov dh, 8
    call Gotoxy
    mov edx, OFFSET title4
    call WriteString

    mov eax, colorRed + (colorBlack * 16)
    call SetTextColor
    mov dl, 32
    mov dh, 10
    call Gotoxy
    mov edx, OFFSET brosLine
    call WriteString

    mov eax, colorWhite + (colorBlack * 16)
    call SetTextColor
    mov dl, 32
    mov dh, 12
    call Gotoxy
    mov edx, OFFSET masmLine
    call WriteString

    mov eax, colorYellow + (colorBlack * 16)
    call SetTextColor
    mov dl, 32
    mov dh, 15
    call Gotoxy
    mov edx, OFFSET speedLine
    call WriteString

    mov eax, colorWhite + (colorBlack * 16)
    call SetTextColor
    mov dl, 46
    mov dh, 18
    call Gotoxy
    mov edx, OFFSET rollText
    call WriteString

    mov eax, colorYellow + (colorBlack * 16)
    call SetTextColor
    mov edx, OFFSET rollNumber
    call WriteString

    call DisplayMainMenu
    ret
DisplayTitleScreen ENDP

DisplayMainMenu PROC
    mov eax, colorGreen + (colorBlack * 16)
    call SetTextColor
    mov dl, 30
    mov dh, 24
    call Gotoxy
    mov edx, OFFSET menu1
    call WriteString
    mov dl, 50
    mov dh, 24
    call Gotoxy
    mov edx, OFFSET menu2
    call WriteString
    mov dl, 70
    mov dh, 24
    call Gotoxy
    mov edx, OFFSET menu3
    call WriteString
    mov dl, 90
    mov dh, 24
    call Gotoxy
    mov edx, OFFSET menu4
    call WriteString
        mov dl, 120
    mov dh, 24
    call Gotoxy
    mov edx, OFFSET menu5
    call WriteString


menuLoop:
    call ReadChar
    
    cmp al, '1'
    je startGame          
    cmp al, '2'
    je highScores
    cmp al, '3'
    je instructions
    cmp al, 'l'
    je levelSelect
    cmp al, 'L'
    je levelSelect
    cmp al, 'x'
    je exitGame
    cmp al, 'X'
    je exitGame
    jmp menuLoop


startGame:
    call AskPlayerName  
    call InitializeGame
    call StartGameplay
    call DisplayTitleScreen
    jmp menuLoop

highScores:
call ShowHighScores
    jmp menuLoop

instructions:
    call DisplayInstructions
    call DisplayTitleScreen
    jmp menuLoop


levelSelect:
    ; simple 1/2/3 selector
    call ReadChar

    cmp al, '1'
    je ls_level1
    cmp al, '2'
    je ls_level2
    cmp al, '3'
    je ls_level3
    jmp menuLoop

ls_level1:
    mov DWORD PTR currentLevel, 1
    call InitializeGame
    call StartGameplay
    call DisplayTitleScreen
    jmp menuLoop

ls_level2:
    mov DWORD PTR currentLevel, 2
    call InitializeGame
    call StartGameplay
    call DisplayTitleScreen
    jmp menuLoop

ls_level3:
    mov DWORD PTR currentLevel, 3
    call InitializeGame
    call StartGameplay
    call DisplayTitleScreen
    jmp menuLoop


exitGame:
    mov eax, colorWhite + (colorBlack * 16)
    call SetTextColor
    call Clrscr
    exit


DisplayMainMenu ENDP

DisplayInstructions PROC
    call Clrscr
    mov eax, colorYellow + (colorBlack * 16)
    call SetTextColor
    mov dl, 50
    mov dh, 8
    call Gotoxy
    mov edx, OFFSET instrTitle
    call WriteString

    mov eax, colorWhite + (colorBlack * 16)
    call SetTextColor
    mov dl, 50
    mov dh, 11
    call Gotoxy
    mov edx, OFFSET instr1
    call WriteString
    mov dl, 50
    mov dh, 12
    call Gotoxy
    mov edx, OFFSET instr2
    call WriteString
    mov dl, 50
    mov dh, 13
    call Gotoxy
    mov edx, OFFSET instr3
    call WriteString
    mov dl, 50
    mov dh, 14
    call Gotoxy
    mov edx, OFFSET instr4
    call WriteString
    mov dl, 50
    mov dh, 15
    call Gotoxy
    mov edx, OFFSET instr5
    call WriteString
    
    mov eax, colorRed + (colorBlack * 16)
    call SetTextColor
    mov dl, 40
    mov dh, 17
    call Gotoxy
    mov edx, OFFSET instr6
    call WriteString
    mov dl, 30
    mov dh, 18
    call Gotoxy
    mov edx, OFFSET instr7
    call WriteString

    mov eax, colorGreen + (colorBlack * 16)
    call SetTextColor
    mov dl, 45
    mov dh, 21
    call Gotoxy
    mov edx, OFFSET instrExit
    call WriteString

    call ReadChar
    ret
DisplayInstructions ENDP
InitializeGame PROC
    ; ===== GAME STATE RESET =====
    mov BYTE PTR gameState, 1
    mov DWORD PTR score, 0
    mov DWORD PTR comboCount, 0
    mov DWORD PTR comboTimer, 0

    mov BYTE PTR coins, 0
    mov BYTE PTR lives, 3
    mov DWORD PTR marioHP, 100
    mov DWORD PTR worldTime, 400
    mov DWORD PTR frameCounter, 0
    mov DWORD PTR goombaFrameCounter, 0
    mov DWORD PTR cameraX, 0
    mov DWORD PTR oldCameraX, 0
    mov BYTE PTR levelComplete, 0

    mov BYTE PTR gameState, 1
    mov DWORD PTR score, 0

    ; ===== MARIO RESET =====
    mov DWORD PTR marioX, 10
    mov DWORD PTR marioY, 23
    mov DWORD PTR marioOldX, 10
    mov DWORD PTR marioOldY, 23
    mov DWORD PTR marioPrevY, 23
    mov DWORD PTR marioVelY, 0
    mov BYTE PTR marioJumping, 0
    mov BYTE PTR marioDirection, 1
    mov BYTE PTR marioInvincible, 0
    mov DWORD PTR invincibleTimer, 0


    mov BYTE PTR speedBoostActive, 0
    mov DWORD PTR speedBoostTimer, 0

    ; ===== POWERUP RESET =====
    mov BYTE PTR marioBig, 0

    ; Clear mushroom array
    mov ecx, MAX_MUSHROOMS
    mov esi, 0
clearMushLoop:
    mov BYTE PTR mushActive[esi], 0
    inc esi
    loop clearMushLoop

    ; Only place mushrooms in level 2 for now
    cmp DWORD PTR currentLevel, 2
    jne skipMushInit

    ; M0: on first plateau in 1-2 (adjust X/Y to taste)
    mov BYTE PTR mushActive, 1
    mov DWORD PTR mushX, 95
    mov DWORD PTR mushY, 18

    ; M1: near end of level
    mov BYTE PTR mushActive+1, 1
    mov DWORD PTR mushX+4, 160
    mov DWORD PTR mushY+4, 23

skipMushInit:

    ; ---- choose layout by level ----
    cmp DWORD PTR currentLevel, 1
    je  initLevel1

    cmp DWORD PTR currentLevel, 2
    je  initLevel2

    ; default: Level 3 (castle boss)
    jmp initLevel3

initLevel2:
    ; ===== LEVEL 2 =====
    call InitLevel2Layout
    call InitLevel2Koopas
    jmp initDone


initLevel1:
    ; ==========================
    ; Initialize Coins (15 total)
    ; ==========================
    ; Early Flat
    mov BYTE PTR coinActive, 1
    mov DWORD PTR coinX, 15
    mov DWORD PTR coinY, 18
    mov BYTE PTR coinActive+1, 1
    mov DWORD PTR coinX+4, 20
    mov DWORD PTR coinY+4, 18

    ; Hill 1 Slope (Left)
    mov BYTE PTR coinActive+2, 1
    mov DWORD PTR coinX+8, 30
    mov DWORD PTR coinY+8, 17
    mov BYTE PTR coinActive+3, 1
    mov DWORD PTR coinX+12, 35
    mov DWORD PTR coinY+12, 14

    ; Hill 1 Top (Massive Plateau)
    mov BYTE PTR coinActive+4, 1
    mov DWORD PTR coinX+16, 45
    mov DWORD PTR coinY+16, 14
    mov BYTE PTR coinActive+5, 1
    mov DWORD PTR coinX+20, 55
    mov DWORD PTR coinY+20, 14
    mov BYTE PTR coinActive+6, 1
    mov DWORD PTR coinX+24, 65
    mov DWORD PTR coinY+24, 14

    ; Platform P0
    mov BYTE PTR coinActive+7, 1
    mov DWORD PTR coinX+28, 86
    mov DWORD PTR coinY+28, 16

    ; Flat Ground after Pipe 1
    mov BYTE PTR coinActive+8, 1
    mov DWORD PTR coinX+32, 105
    mov DWORD PTR coinY+32, 18

    ; Hill 2 Top (Massive Plateau)
    mov BYTE PTR coinActive+9, 1
    mov DWORD PTR coinX+36, 125
    mov DWORD PTR coinY+36, 12
    mov BYTE PTR coinActive+10, 1
    mov DWORD PTR coinX+40, 135
    mov DWORD PTR coinY+40, 12
    mov BYTE PTR coinActive+11, 1
    mov DWORD PTR coinX+44, 145
    mov DWORD PTR coinY+44, 12
    mov BYTE PTR coinActive+12, 1
    mov DWORD PTR coinX+48, 155
    mov DWORD PTR coinY+48, 12

    ; End Game
    mov BYTE PTR coinActive+13, 1
    mov DWORD PTR coinX+52, 180
    mov DWORD PTR coinY+52, 15
    mov BYTE PTR coinActive+14, 1
    mov DWORD PTR coinX+56, 190
    mov DWORD PTR coinY+56, 15

    ; ==========================
    ; Initialize Goombas (8 total)
    ; ==========================
    ; G0: Start Ground
    mov BYTE PTR goombaActive, 1
    mov DWORD PTR goombaX, 22
    mov DWORD PTR goombaY, 23
    mov DWORD PTR goombaOldX, 22
    mov DWORD PTR goombaOldY, 23
    mov BYTE PTR goombaDirection, 1

    ; G1: Hill 1 Top Left
    mov BYTE PTR goombaActive+1, 1
    mov DWORD PTR goombaX+4, 40
    mov DWORD PTR goombaY+4, 14
    mov DWORD PTR goombaOldX+4, 40
    mov DWORD PTR goombaOldY+4, 14
    mov BYTE PTR goombaDirection+1, 0

    ; G2: Hill 1 Top Right
    mov BYTE PTR goombaActive+2, 1
    mov DWORD PTR goombaX+8, 60
    mov DWORD PTR goombaY+8, 14
    mov DWORD PTR goombaOldX+8, 60
    mov DWORD PTR goombaOldY+8, 14
    mov BYTE PTR goombaDirection+2, 1

    ; G3: Flat Ground (after Pipe 1)
    mov BYTE PTR goombaActive+3, 1
    mov DWORD PTR goombaX+12, 102
    mov DWORD PTR goombaY+12, 23
    mov DWORD PTR goombaOldX+12, 102
    mov DWORD PTR goombaOldY+12, 23
    mov BYTE PTR goombaDirection+3, 1

    ; G4: Hill 2 Slope
    mov BYTE PTR goombaActive+4, 1
    mov DWORD PTR goombaX+16, 115
    mov DWORD PTR goombaY+16, 20
    mov DWORD PTR goombaOldX+16, 115
    mov DWORD PTR goombaOldY+16, 20
    mov BYTE PTR goombaDirection+4, 0

    ; G5: Hill 2 Top
    mov BYTE PTR goombaActive+5, 1
    mov DWORD PTR goombaX+20, 140
    mov DWORD PTR goombaY+20, 13
    mov DWORD PTR goombaOldX+20, 140
    mov DWORD PTR goombaOldY+20, 13
    mov BYTE PTR goombaDirection+5, 1

    ; G6: Hill 2 Top (Far)
    mov BYTE PTR goombaActive+6, 1
    mov DWORD PTR goombaX+24, 155
    mov DWORD PTR goombaY+24, 13
    mov DWORD PTR goombaOldX+24, 155
    mov DWORD PTR goombaOldY+24, 13
    mov BYTE PTR goombaDirection+6, 0

    ; G7: End Ground
    mov BYTE PTR goombaActive+7, 1
    mov DWORD PTR goombaX+28, 182
    mov DWORD PTR goombaY+28, 23
    mov DWORD PTR goombaOldX+28, 182
    mov DWORD PTR goombaOldY+28, 23
    mov BYTE PTR goombaDirection+7, 1

    ; ==========================
    ; Initialize Pipes (height 2)
    ; ==========================
    ; P0: Start Decoration
    mov BYTE PTR pipeActive, 1
    mov DWORD PTR pipeX, 18
    mov DWORD PTR pipeHeight, 2

    ; P1: After Hill 1 & Platform
    mov BYTE PTR pipeActive+1, 1
    mov DWORD PTR pipeX+4, 95
    mov DWORD PTR pipeHeight+4, 2

    ; P2: After Hill 2
    mov BYTE PTR pipeActive+2, 1
    mov DWORD PTR pipeX+8, 175
    mov DWORD PTR pipeHeight+8, 2

    mov BYTE PTR pipeActive+3, 1
    mov DWORD PTR pipeX+8, 37
    mov DWORD PTR pipeHeight+8, 11

    mov BYTE PTR pipeActive+4, 0
    mov BYTE PTR pipeActive+5, 0

    ; ==========================================
    ; Initialize Terrain - MASSIVE TRAPEZIUMS
    ; ==========================================
    mov esi, 0

    ; ----- HILL 1 (X=25 to 75) -----
    ; Left Slope (25-30)
    mov BYTE PTR terrainActive[esi], 1
    mov DWORD PTR terrainX[esi*4], 25
    mov DWORD PTR terrainY[esi*4], 23
    inc esi
    mov BYTE PTR terrainActive[esi], 1
    mov DWORD PTR terrainX[esi*4], 26
    mov DWORD PTR terrainY[esi*4], 22
    inc esi
    mov BYTE PTR terrainActive[esi], 1
    mov DWORD PTR terrainX[esi*4], 27
    mov DWORD PTR terrainY[esi*4], 21
    inc esi
    mov BYTE PTR terrainActive[esi], 1
    mov DWORD PTR terrainX[esi*4], 28
    mov DWORD PTR terrainY[esi*4], 20
    inc esi
    mov BYTE PTR terrainActive[esi], 1
    mov DWORD PTR terrainX[esi*4], 29
    mov DWORD PTR terrainY[esi*4], 19
    inc esi
    mov BYTE PTR terrainActive[esi], 1
    mov DWORD PTR terrainX[esi*4], 30
    mov DWORD PTR terrainY[esi*4], 18
    inc esi
    mov BYTE PTR terrainActive[esi], 1
    mov DWORD PTR terrainX[esi*4], 31
    mov DWORD PTR terrainY[esi*4], 17
    inc esi
    mov BYTE PTR terrainActive[esi], 1
    mov DWORD PTR terrainX[esi*4], 32
    mov DWORD PTR terrainY[esi*4], 16
    inc esi
    mov BYTE PTR terrainActive[esi], 1
    mov DWORD PTR terrainX[esi*4], 33
    mov DWORD PTR terrainY[esi*4], 15
    inc esi

    ; Huge Plateau (34-66) - 33 blocks long!
    mov ecx, 33
    mov eax, 34
hill1BigFlat:
    mov BYTE PTR terrainActive[esi], 1
    mov DWORD PTR terrainX[esi*4], eax
    mov DWORD PTR terrainY[esi*4], 15
    inc esi
    inc eax
    loop hill1BigFlat

    ; Right Slope (67-75)
    mov BYTE PTR terrainActive[esi], 1
    mov DWORD PTR terrainX[esi*4], 67
    mov DWORD PTR terrainY[esi*4], 16
    inc esi
    mov BYTE PTR terrainActive[esi], 1
    mov DWORD PTR terrainX[esi*4], 68
    mov DWORD PTR terrainY[esi*4], 17
    inc esi
    mov BYTE PTR terrainActive[esi], 1
    mov DWORD PTR terrainX[esi*4], 69
    mov DWORD PTR terrainY[esi*4], 18
    inc esi
    mov BYTE PTR terrainActive[esi], 1
    mov DWORD PTR terrainX[esi*4], 70
    mov DWORD PTR terrainY[esi*4], 19
    inc esi
    mov BYTE PTR terrainActive[esi], 1
    mov DWORD PTR terrainX[esi*4], 71
    mov DWORD PTR terrainY[esi*4], 20
    inc esi
    mov BYTE PTR terrainActive[esi], 1
    mov DWORD PTR terrainX[esi*4], 72
    mov DWORD PTR terrainY[esi*4], 21
    inc esi
    mov BYTE PTR terrainActive[esi], 1
    mov DWORD PTR terrainX[esi*4], 73
    mov DWORD PTR terrainY[esi*4], 22
    inc esi
    mov BYTE PTR terrainActive[esi], 1
    mov DWORD PTR terrainX[esi*4], 74
    mov DWORD PTR terrainY[esi*4], 23
    inc esi
    mov BYTE PTR terrainActive[esi], 1
    mov DWORD PTR terrainX[esi*4], 75
    mov DWORD PTR terrainY[esi*4], 23
    inc esi

    ; ----- HILL 2 (X=110 to 170) -----
    ; Left Slope (110-119)
    mov BYTE PTR terrainActive[esi], 1
    mov DWORD PTR terrainX[esi*4], 110
    mov DWORD PTR terrainY[esi*4], 23
    inc esi
    mov BYTE PTR terrainActive[esi], 1
    mov DWORD PTR terrainX[esi*4], 111
    mov DWORD PTR terrainY[esi*4], 22
    inc esi
    mov BYTE PTR terrainActive[esi], 1
    mov DWORD PTR terrainX[esi*4], 112
    mov DWORD PTR terrainY[esi*4], 21
    inc esi
    mov BYTE PTR terrainActive[esi], 1
    mov DWORD PTR terrainX[esi*4], 113
    mov DWORD PTR terrainY[esi*4], 20
    inc esi
    mov BYTE PTR terrainActive[esi], 1
    mov DWORD PTR terrainX[esi*4], 114
    mov DWORD PTR terrainY[esi*4], 19
    inc esi
    mov BYTE PTR terrainActive[esi], 1
    mov DWORD PTR terrainX[esi*4], 115
    mov DWORD PTR terrainY[esi*4], 18
    inc esi
    mov BYTE PTR terrainActive[esi], 1
    mov DWORD PTR terrainX[esi*4], 116
    mov DWORD PTR terrainY[esi*4], 17
    inc esi
    mov BYTE PTR terrainActive[esi], 1
    mov DWORD PTR terrainX[esi*4], 117
    mov DWORD PTR terrainY[esi*4], 16
    inc esi
    mov BYTE PTR terrainActive[esi], 1
    mov DWORD PTR terrainX[esi*4], 118
    mov DWORD PTR terrainY[esi*4], 15
    inc esi
    mov BYTE PTR terrainActive[esi], 1
    mov DWORD PTR terrainX[esi*4], 119
    mov DWORD PTR terrainY[esi*4], 14
    inc esi

    ; Massive Plateau (120-160) - 41 blocks long!
    mov ecx, 41
    mov eax, 120
hill2BigFlat:
    mov BYTE PTR terrainActive[esi], 1
    mov DWORD PTR terrainX[esi*4], eax
    mov DWORD PTR terrainY[esi*4], 14
    inc esi
    inc eax
    loop hill2BigFlat

    ; Right Slope (161-170)
    mov BYTE PTR terrainActive[esi], 1
    mov DWORD PTR terrainX[esi*4], 161
    mov DWORD PTR terrainY[esi*4], 15
    inc esi
    mov BYTE PTR terrainActive[esi], 1
    mov DWORD PTR terrainX[esi*4], 162
    mov DWORD PTR terrainY[esi*4], 16
    inc esi
    mov BYTE PTR terrainActive[esi], 1
    mov DWORD PTR terrainX[esi*4], 163
    mov DWORD PTR terrainY[esi*4], 17
    inc esi
    mov BYTE PTR terrainActive[esi], 1
    mov DWORD PTR terrainX[esi*4], 164
    mov DWORD PTR terrainY[esi*4], 18
    inc esi
    mov BYTE PTR terrainActive[esi], 1
    mov DWORD PTR terrainX[esi*4], 165
    mov DWORD PTR terrainY[esi*4], 19
    inc esi
    mov BYTE PTR terrainActive[esi], 1
    mov DWORD PTR terrainX[esi*4], 166
    mov DWORD PTR terrainY[esi*4], 20
    inc esi
    mov BYTE PTR terrainActive[esi], 1
    mov DWORD PTR terrainX[esi*4], 167
    mov DWORD PTR terrainY[esi*4], 21
    inc esi
    mov BYTE PTR terrainActive[esi], 1
    mov DWORD PTR terrainX[esi*4], 168
    mov DWORD PTR terrainY[esi*4], 22
    inc esi
    mov BYTE PTR terrainActive[esi], 1
    mov DWORD PTR terrainX[esi*4], 169
    mov DWORD PTR terrainY[esi*4], 23
    inc esi
    mov BYTE PTR terrainActive[esi], 1
    mov DWORD PTR terrainX[esi*4], 170
    mov DWORD PTR terrainY[esi*4], 23
    inc esi


    
    jmp initDone         

initLevel3:
call InitLevel3Layout
call InitLevel3Goombas
call InitLevel3Koopas
call InitLevel3Coins
call InitLevel3Firebars    ; NEW
call InitLevel3MovingPlatforms ; NEW
call InitLevel3Lava        ; NEW
call InitLevel3Boss        ; NEW




initDone:

    ; example: 2 L powerups in the level
    mov BYTE PTR lPowerupActive, 1        ; L0 on
    mov DWORD PTR lPowerupX, 30           ; tile X
    mov DWORD PTR lPowerupY, 18           ; tile Y

    mov BYTE PTR lPowerupActive+1, 1      ; L1 on
    mov DWORD PTR lPowerupX+4, 110
    mov DWORD PTR lPowerupY+4, 17
        mov megaCoinActive, 1
    mov DWORD PTR megaCoinX, 170     ; example tile X
    mov DWORD PTR megaCoinY, 16       ; example tile Y (row)
        mov turboStarActive, 1
    mov DWORD PTR turboStarX, 75
    mov DWORD PTR turboStarY, 16
    ; more stars if you want



    ret
InitializeGame ENDP


StartGameplay PROC
    call Clrscr
    call DrawInitialBackground
        ; start level-specific BGM
   
  
   
    
gameLoop:
    cmp BYTE PTR levelComplete, 1
    je levelDone
    
    cmp BYTE PTR pauseActive, 1
    je pauseLoop

    mov eax, marioY
    mov marioPrevY, eax

      ; ===== LEVEL 3 PRE-COLLISIONS (LAVA + FIREBARS) =====
    cmp DWORD PTR currentLevel, 3
    jne skipLevel3PreCollisions

    ; NEW: Lava check before terrain resolution
    call CheckDamagingFloor



skipLevel3PreCollisions:
    ; ===== LEVEL 2 LAVA PRE-COLLISION =====
    cmp DWORD PTR currentLevel, 2
    jne skipLevel2Lava
    call CheckLavaGeneric
skipLevel2Lava:


    call HandleInput
    call UpdatePhysics
    call CheckPlatformCollision
    call CheckTerrainCollision
    call CheckPipeCollision
    call CheckCoinCollision
    call CheckMushroomCollision
    call CheckLPowerupCollision 
    call CheckMegaCoinCollision   
    call CheckFlagpoleCollision
    call UpdateTurbo
    call CheckTurboCollision 
    
    
    cmp BYTE PTR marioInvincible, 1
    jne skipInvTimer
    dec DWORD PTR invincibleTimer
    cmp DWORD PTR invincibleTimer, 0
    jg skipInvTimer
    mov BYTE PTR marioInvincible, 0
skipInvTimer:

    call UpdateGoombas
    call CheckGoombaCollision
    call UpdateKoopas 
      call CheckKoopaCollision
      call L2_CheckBossCollision 
        ; ===== LEVEL 3 GAME LOOP ADDITIONS =====
    cmp DWORD PTR currentLevel, 3
    jne skipLevel3LoopExtras

    call UpdateMovingPlatforms    ; NEW
    call UpdateFirebars           ; NEW
    call UpdateBowser             ; NEW
    call UpdateFireballs          ; NEW
    call CheckFireballCollision   ; NEW
    call CheckBowserCollision     ; NEW
    call CheckAxeCollision        ; NEW

skipLevel3LoopExtras:
; ===== LEVEL 2 BOSS UPDATES =====
    cmp DWORD PTR currentLevel, 2
    jne skipLevel2Boss
    call L2_UpdateBoss
    call L2_UpdateBossFireballs
skipLevel2Boss:

    mov eax, cameraX
    mov oldCameraX, eax
    call UpdateCamera
    mov eax, cameraX
    cmp eax, oldCameraX
    jne fullRedraw
    
    call DrawCompleteFrame
    jmp skipFullRedraw
    
fullRedraw:
    call DrawInitialBackground
    call DrawPipes

    ; ===== LEVEL-SPECIFIC TERRAIN =====
    cmp DWORD PTR currentLevel, 3
    je fr_drawCastleTerrain

    call DrawTerrain
    jmp fr_afterTerrain

fr_drawCastleTerrain:
    call DrawLevel3Terrain

fr_afterTerrain:

    call DrawFlagpole
    ; ===== LEVEL 2 BOSS DRAW =====
    cmp DWORD PTR currentLevel, 2
    jne skipLevel2BossDraw
    call L2_DrawBoss
    call L2_DrawBossFireballs
skipLevel2BossDraw:

    ; ===== LEVEL 3 EXTRA OBJECTS =====
    cmp DWORD PTR currentLevel, 3
    jne fr_skipLevel3Draw


fr_skipLevel3Draw:

    call DrawPlatforms
    call DrawCoins
    call DrawMegaCoin
    call DrawLPowerups
    call DrawTurboStars
    call DrawMushrooms
    call DrawGoombas
    call DrawKoopas
    call DrawMario

    
skipFullRedraw:
    call DrawHUD

    inc DWORD PTR frameCounter
    mov eax, frameCounter
    cmp eax, 20
    jl skipTimeUpdate
    mov DWORD PTR frameCounter, 0
    dec DWORD PTR worldTime
skipTimeUpdate:
    ; --- Combo timer update ---
    cmp DWORD PTR comboCount, 0
    je  skipComboTimer          ; no active combo, nothing to time

    inc DWORD PTR comboTimer
    ; if more than, say, 60 frames (~3s at 20 fps), break the chain
    cmp DWORD PTR comboTimer, 60
    jle skipComboTimer

    mov DWORD PTR comboCount, 0
    mov DWORD PTR comboTimer, 0
skipComboTimer:


    cmp DWORD PTR worldTime, 0
    je gameOver
    cmp BYTE PTR lives, 0
    je gameOver

     mov eax, cameraX
    cmp eax, oldCameraX
    jne noDelay      
    push eax
    mov eax, 30
    call Delay
    pop eax
    noDelay:
    cmp BYTE PTR gameState, 1
    je gameLoop
    ret

levelDone:


    call FlagpoleSequence
   ; call PlayFlagpoleBGM 
    call SaveScoreToFile
    cmp DWORD PTR currentLevel, 2
    jne afterPrincess
    call ShowPrincessOrRetry
afterPrincess:
    
    ret

pauseLoop:
    call ShowPauseMenu
    cmp BYTE PTR pauseActive, 0
    je resumeAfterRedraw
    mov BYTE PTR gameState, 0
    ret

resumeAfterRedraw:
    call DrawInitialBackground
    jmp gameLoop

gameOver:
    call ShowGameOver
    ret
StartGameplay ENDP

DrawCompleteFrame PROC
    push eax
    
    call EraseOldMario
    call EraseOldGoombas
    call EraseOldKoopas

    ; ===== LEVEL-SPECIFIC TERRAIN =====
    cmp DWORD PTR currentLevel, 3
    je drawCastleTerrain

    ; Level 1?2: normal terrain
    call DrawTerrain
    jmp afterTerrainDraw

drawCastleTerrain:
    ; Level 3: custom castle terrain
    call DrawLevel3Terrain

afterTerrainDraw:

    call DrawPipes
    call DrawFlagpole

        ; LEVEL 2 LAVA DRAW
    cmp DWORD PTR currentLevel, 2
    jne skipLevel2LavaDraw
   ; call DrawLavaGeneric
skipLevel2LavaDraw:

    cmp DWORD PTR currentLevel, 3
    jne skipLevel3Draw

    call DrawLava          ; NEW ? lava pits
    call DrawFirebars      ; NEW ? rotating fire chains
    call DrawBowser        ; NEW ? boss sprite
    call DrawFireballs     ; NEW ? projectiles
    call DrawPrincess

skipLevel3Draw:

    call DrawPlatforms
    call DrawCoins
    call DrawMushrooms
    call DrawGoombas
    call DrawKoopas
    call DrawMario

    
    pop eax
    ret
DrawCompleteFrame ENDP


DrawTerrain PROC
    push eax
    push ecx
    push edx
    push esi

    ; Choose brick color by level
    cmp DWORD PTR currentLevel, 2
    jne terrainOverworld

    ; ===== LEVEL 2: underground (brown on black) =====
    mov eax, colorBrown + (colorBlack * 16)
    jmp setTerrainColor

terrainOverworld:
    ; ===== LEVEL 1: overworld (brown on light blue) =====
    mov eax, colorBrown + (colorLightBlue * 16)

setTerrainColor:
    call SetTextColor

    mov esi, 0
terrainLoop:
    cmp esi, MAX_TERRAIN
    jge terrainDone

    cmp BYTE PTR terrainActive[esi], 0
    je nextTerrain

    mov eax, terrainX[esi*4]
    sub eax, cameraX

    cmp eax, 0
    jl nextTerrain
    cmp eax, SCREEN_WIDTH
    jge nextTerrain

    mov dl, al
    mov dh, BYTE PTR terrainY[esi*4]
    call Gotoxy
    mov al, '#'
    call WriteChar

nextTerrain:
    inc esi
    jmp terrainLoop

terrainDone:
    pop esi
    pop edx
    pop ecx
    pop eax
    ret
DrawTerrain ENDP


DrawPipes PROC
    push eax
    push ebx
    push ecx
    push edx
    push esi
    
    mov esi, 0
pipeLoop:
    cmp esi, MAX_PIPES
    jge pipeDone
    
    cmp BYTE PTR pipeActive[esi], 0
    je nextPipe
    
    mov eax, pipeX[esi*4]
    sub eax, cameraX
    
    cmp eax, 0
    jl nextPipe
    cmp eax, SCREEN_WIDTH - 2
    jge nextPipe
    
    mov ecx, pipeHeight[esi*4]
    mov ebx, 0
    
drawPipeHeight:
    cmp ebx, ecx
    jge nextPipe
    
    push ebx
    push ecx
    
    mov eax, GROUND_LEVEL
    sub eax, ebx
    dec eax
    mov dh, al
    
    mov eax, pipeX[esi*4]
    sub eax, cameraX
    mov dl, al
    call Gotoxy
    
        ; choose pipe color by level
    cmp DWORD PTR currentLevel, 2
    jne pipeOver

    ; LEVEL 2: green pipes on black
    mov eax, colorGreen + (colorBlack * 16)
    jmp pipeSet

pipeOver:
    mov eax, colorBlue + (colorLightBlue * 16)

pipeSet:
    call SetTextColor

    mov al, '|'
    call WriteChar
    mov al, '|'
    call WriteChar

    
    pop ecx
    pop ebx
    inc ebx
    jmp drawPipeHeight
    
nextPipe:
    inc esi
    jmp pipeLoop
    
pipeDone:
    pop esi
    pop edx
    pop ecx
    pop ebx
    pop eax
    ret
DrawPipes ENDP


CheckPipeCollision PROC
    push eax
    push ebx
    push ecx
    push esi
    
    mov esi, 0
pipeCollLoop:
    cmp esi, MAX_PIPES
    jge pipeCollDone
    
    cmp BYTE PTR pipeActive[esi], 0
    je nextPipeColl
    
    mov eax, pipeX[esi*4]
    mov ebx, marioX
    
    cmp ebx, eax
    je hitPipe
    
    inc eax
    cmp ebx, eax
    je hitPipe
    
    jmp nextPipeColl
    
hitPipe:
    mov ecx, pipeHeight[esi*4]
    mov ebx, GROUND_LEVEL
    sub ebx, ecx
    
    cmp DWORD PTR marioY, ebx
    jl nextPipeColl
    
    cmp BYTE PTR marioDirection, 1
    je pushMarioLeft
    
    inc DWORD PTR marioX
    jmp nextPipeColl
    
pushMarioLeft:
    dec DWORD PTR marioX
    
nextPipeColl:
    inc esi
    jmp pipeCollLoop
    
pipeCollDone:
    pop esi
    pop ecx
    pop ebx
    pop eax
    ret
CheckPipeCollision ENDP
UpdateGoombas PROC
    push eax
    push ebx
    push ecx
    push edx
    push esi
    push edi

    ; Update only every 3 frames for smoother movement
    inc DWORD PTR goombaFrameCounter
    mov eax, goombaFrameCounter
    cmp eax, 6
    jl skipMove
    mov DWORD PTR goombaFrameCounter, 0

    mov ecx, 0
updateLoop:
    cmp ecx, MAX_GOOMBAS
    jge updateDone
    cmp BYTE PTR goombaActive[ecx], 0
    je nextUpdate

    mov esi, ecx
    shl esi, 2

    ; Save old position
    mov eax, goombaX[esi]
    mov goombaOldX[esi], eax
    mov eax, goombaY[esi]
    mov goombaOldY[esi], eax

    ; ==========================================
    ; STEP 1: CHECK IF GOOMBA HAS GROUND SUPPORT
    ; ==========================================
    mov byte ptr [esp-1], 0  ; groundSupport flag (use stack space)

    ; Check if at ground level (Y=23)
    mov eax, goombaY[esi]
    cmp eax, 23
    je hasGroundSupport

    ; Check if on platform
    push ecx
    push esi
    mov edi, 0
checkPlatformSupport:
    cmp edi, MAX_PLATFORMS
    jge checkTerrainSupport
    
    mov eax, platformY[edi*4]
    mov ebx, goombaY[esi]
    cmp eax, ebx
    jne nextPlatformSupport

    mov eax, platformX[edi*4]
    mov ebx, platformWidth[edi*4]
    add ebx, eax
    mov edx, goombaX[esi]
    
    cmp edx, eax
    jl nextPlatformSupport
    cmp edx, ebx
    jge nextPlatformSupport

    ; On platform!
    pop esi
    pop ecx
    jmp hasGroundSupport

nextPlatformSupport:
    inc edi
    jmp checkPlatformSupport

checkTerrainSupport:
    ; Check if standing on terrain
    mov edi, 0
checkTerrainLoop:
    cmp edi, MAX_TERRAIN
    jge noGroundSupport
    cmp BYTE PTR terrainActive[edi], 0
    je nextTerrainSupport

    ; Check X match
    mov eax, terrainX[edi*4]
    mov ebx, goombaX[esi]
    cmp eax, ebx
    jne nextTerrainSupport

    ; Check if Y position is surface (one above terrain)
    mov eax, terrainY[edi*4]
    dec eax  ; Surface position
    mov ebx, goombaY[esi]
    cmp ebx, eax
    jne nextTerrainSupport

    ; On terrain!
    pop esi
    pop ecx
    jmp hasGroundSupport

nextTerrainSupport:
    inc edi
    jmp checkTerrainLoop

noGroundSupport:
    pop esi
    pop ecx
    ; APPLY GRAVITY - Move down
    mov eax, goombaY[esi]
    inc eax
    mov goombaY[esi], eax

    ; Check if hit ground level
    cmp eax, 23
    jl nextUpdate  ; Still falling
    
    ; Snap to ground
    mov DWORD PTR goombaY[esi], 23
    jmp nextUpdate

hasGroundSupport:
    ; ==========================================
    ; STEP 2: MOVE HORIZONTALLY (Only if on ground)
    ; ==========================================
    
    ; Determine movement direction
    cmp BYTE PTR goombaDirection[ecx], 0
    je moveLeft

    ; Move RIGHT
    mov eax, goombaX[esi]
    inc eax
    
    ; Check for obstacles ahead
    push ecx
    push esi
    call CheckGoombaObstacle  ; Returns: AL = 1 if obstacle, 0 if clear
    pop esi
    pop ecx
    
    cmp al, 1
    je turnAround
    
    ; Safe to move
    mov eax, goombaX[esi]
    inc eax
    mov goombaX[esi], eax
    jmp checkBounds

moveLeft:
    ; Move LEFT
    mov eax, goombaX[esi]
    dec eax
    
    ; Check for obstacles ahead
    push ecx
    push esi
    call CheckGoombaObstacle
    pop esi
    pop ecx
    
    cmp al, 1
    je turnAround
    
    ; Safe to move
    mov eax, goombaX[esi]
    dec eax
    mov goombaX[esi], eax
    jmp checkBounds

turnAround:
    xor BYTE PTR goombaDirection[ecx], 1
    jmp nextUpdate

checkBounds:
    ; Check level boundaries
    cmp DWORD PTR goombaX[esi], 5
    jle reverseBounds
    cmp DWORD PTR goombaX[esi], LEVEL_WIDTH - 5
    jge reverseBounds
    jmp nextUpdate

reverseBounds:
    xor BYTE PTR goombaDirection[ecx], 1

nextUpdate:
    inc ecx
    jmp updateLoop

skipMove:
updateDone:
    pop edi
    pop esi
    pop edx
    pop ecx
    pop ebx
    pop eax
    ret
UpdateGoombas ENDP

; ==========================================
; HELPER: Check if obstacle ahead of Goomba
; ==========================================
CheckGoombaObstacle PROC
    ; Input: ESI = goomba index * 4, ECX = goomba index
    ; Output: AL = 1 if obstacle, 0 if clear
    push ebx
    push edx
    push edi

    mov eax, goombaX[esi]
    
    ; Get next position based on direction
    cmp BYTE PTR goombaDirection[ecx], 0
    je checkLeftObstacle
    inc eax  ; Check right
    jmp doObstacleCheck
    
checkLeftObstacle:
    dec eax  ; Check left

doObstacleCheck:
    ; Check pipes
    mov edi, 0
checkPipes:
    cmp edi, MAX_PIPES
    jge checkTerrainWall
    cmp BYTE PTR pipeActive[edi], 0
    je nextPipe

    mov ebx, pipeX[edi*4]
    cmp eax, ebx
    je foundObstacle
    inc ebx
    cmp eax, ebx
    je foundObstacle

nextPipe:
    inc edi
    jmp checkPipes

checkTerrainWall:
    ; Check if terrain wall ahead at same Y level
    mov edi, 0
checkWall:
    cmp edi, MAX_TERRAIN
    jge checkEdge
    cmp BYTE PTR terrainActive[edi], 0
    je nextWall

    mov ebx, terrainX[edi*4]
    cmp eax, ebx
    jne nextWall

    ; Check if at same level or blocking
    mov ebx, terrainY[edi*4]
    dec ebx  ; Surface
    mov edx, goombaY[esi]
    cmp edx, ebx
    je foundObstacle  ; Wall at same level

nextWall:
    inc edi
    jmp checkWall

checkEdge:
    ; Check if ground exists ahead (edge detection)
    mov edx, goombaY[esi]
    inc edx  ; Check one below current position
    
    ; Check if terrain exists below next position
    mov edi, 0
checkGroundAhead:
    cmp edi, MAX_TERRAIN
    jge noGroundAhead
    cmp BYTE PTR terrainActive[edi], 0
    je nextGroundCheck

    mov ebx, terrainX[edi*4]
    cmp eax, ebx
    jne nextGroundCheck

    mov ebx, terrainY[edi*4]
    dec ebx  ; Surface
    cmp edx, ebx
    jge clearPath  ; Ground exists

nextGroundCheck:
    inc edi
    jmp checkGroundAhead

noGroundAhead:
    ; Check if at ground level (always safe)
    cmp DWORD PTR goombaY[esi], 23
    jge clearPath
    ; Edge detected!
    jmp foundObstacle

foundObstacle:
    mov al, 1
    jmp obstacleCheckDone

clearPath:
    mov al, 0

obstacleCheckDone:
    pop edi
    pop edx
    pop ebx
    ret
CheckGoombaObstacle ENDP
CheckGoombaCollision PROC
    push eax
    push ebx
    push ecx
    push edx
    push esi

    ; Skip if Mario is invincible
    cmp BYTE PTR marioInvincible, 1
    je noHit

    mov ecx, 0                  ; Goomba index

goombaCollLoop:
    cmp ecx, MAX_GOOMBAS
    jge noHit

    cmp BYTE PTR goombaActive[ecx], 0
    je nextGoomba

    mov esi, ecx
    shl esi, 2                  ; esi = index * 4 for DWORD arrays

    ; =======================================
    ; 1) HORIZONTAL PROXIMITY: |dx| <= 2
    ; =======================================
    mov eax, marioX
    sub eax, goombaX[esi]       ; dx = marioX - goombaX
    jge dxPos
    neg eax                     ; abs(dx)
dxPos:
    cmp eax, 2
    jg nextGoomba               ; too far horizontally

    ; =======================================
    ; 2) VERTICAL RELATION
    ;    dy = goombaY - marioY
    ; =======================================
    mov eax, goombaY[esi]
    mov ebx, marioY
    sub eax, ebx                ; dy = goombaY - marioY
    mov edx, eax                ; save dy

    ; -------- STOMP WINDOW --------
    ; Mario above Goomba by 1..4 blocks and falling
    cmp edx, 1
    jl checkSideDamage          ; dy <= 0 -> same or below
    cmp edx, 4
    jg checkSideDamage          ; too high above

    ; must be moving down (velY > 0)
    cmp DWORD PTR marioVelY, 0
    jle checkSideDamage

    ; ===== VALID STOMP =====
    mov BYTE PTR goombaActive[ecx], 0
    call AwardComboPoints

    mov BYTE PTR marioJumping, 1
    mov DWORD PTR marioVelY, -4
    jmp noHit

checkSideDamage:
    ; Only hurt Mario if very close vertically: |marioY - goombaY| <= 1
    mov eax, marioY
    sub eax, goombaY[esi]       ; marioY - goombaY
    jge yDiffPos
    neg eax                     ; abs diff
yDiffPos:
    cmp eax, 1
    jg nextGoomba               ; vertically separated -> no collision

    ; Side / bottom hit -> Mario takes damage
    call TakeDamage
    jmp noHit

nextGoomba:
    inc ecx
    jmp goombaCollLoop

noHit:
    pop esi
    pop edx
    pop ecx
    pop ebx
    pop eax
    ret
CheckGoombaCollision ENDP

EraseOldMario PROC
    push eax
    push ebx
    push edx
    push esi

    ; Base on-screen X, Y from old position
    mov esi, marioOldX
    sub esi, oldCameraX          ; base screen X in ESI
    mov ebx, marioOldY           ; base screen Y in BL

    ; Choose background color (not critical, will be overdrawn)
    cmp DWORD PTR currentLevel, 2
    jne em_over
    mov eax, colorWhite + (colorBlack * 16)      ; LEVEL 2
    jmp em_setClr
em_over:
    mov eax, colorBlack + (colorLightBlue * 16)  ; LEVEL 1
em_setClr:
    call SetTextColor

    ; Helper macrolike pattern: erase one cell if on screen
    ; Bottomleft (x,y)
    mov eax, esi
    cmp eax, 0
    jl em_skipBL
    cmp eax, SCREEN_WIDTH-1
    jg em_skipBL
    mov dl, al
    mov dh, bl
    call Gotoxy
    mov al, ' '
    call WriteChar
em_skipBL:

    ; Bottomright (x+1,y)
    mov eax, esi
    inc eax
    cmp eax, 0
    jl em_skipBR
    cmp eax, SCREEN_WIDTH-1
    jg em_skipBR
    mov dl, al
    mov dh, bl
    call Gotoxy
    mov al, ' '
    call WriteChar
em_skipBR:

    ; Topleft (x,y-=-1)
    mov eax, esi
    cmp eax, 0
    jl em_skipTL
    cmp eax, SCREEN_WIDTH-1
    jg em_skipTL
    mov dl, al
    mov dh, bl
    dec dh
    call Gotoxy
    mov al, ' '
    call WriteChar
em_skipTL:

    ; Topright (x+1,y-1)
    mov eax, esi
    inc eax
    cmp eax, 0
    jl em_skipTR
    cmp eax, SCREEN_WIDTH-1
    jg em_skipTR
    mov dl, al
    mov dh, bl
    dec dh
    call Gotoxy
    mov al, ' '
    call WriteChar
em_skipTR:

    pop esi
    pop edx
    pop ebx
    pop eax
    ret
EraseOldMario ENDP


EraseOldGoombas PROC
    push eax
    push ebx
    push ecx
    push edx
    push esi
    
    mov ecx, 0
eraseLoop:
    cmp ecx, MAX_GOOMBAS
    jge eraseDone
    
    cmp BYTE PTR goombaActive[ecx], 0
    je nextErase
    
    mov esi, ecx
    shl esi, 2
    
    mov eax, goombaOldX[esi]
    sub eax, oldCameraX
    
    cmp eax, 0
    jl nextErase
    cmp eax, SCREEN_WIDTH
    jge nextErase
    
    mov dl, al
    mov dh, BYTE PTR goombaOldY[esi]
    
    cmp dh, GROUND_LEVEL
    je restoreGroundGoomba
    
    push edi
    
    mov edi, 0
checkGoombaPlat:
    cmp edi, MAX_PLATFORMS
    jge checkGoombaTerrain
    
    mov eax, platformY[edi*4]
    movzx ebx, dh
    cmp eax, ebx
    jne nextGoombaPlat
    
    mov eax, platformX[edi*4]
    mov ebx, platformWidth[edi*4]
    add ebx, eax
    
    movzx eax, dl
    add eax, oldCameraX
    mov ebx, platformX[edi*4]
    cmp eax, ebx
    jl nextGoombaPlat
    
    mov ebx, platformX[edi*4]
    add ebx, platformWidth[edi*4]
    cmp eax, ebx
    jge nextGoombaPlat
        ; Platform color depends on level
    cmp DWORD PTR currentLevel, 2
    jne egPlatOver

    ; LEVEL 2: light green on black
    mov eax, colorLightGreen + (colorBlack * 16)
    jmp egPlatClrSet

egPlatOver:
    mov eax, colorLightGreen + (colorLightBlue * 16)

egPlatClrSet:
    call SetTextColor
    call Gotoxy
    mov al, '-'
    call WriteChar
    pop edi
    jmp nextErase

    
nextGoombaPlat:
    inc edi
    jmp checkGoombaPlat

checkGoombaTerrain:
    push ebp
    mov ebp, 0
checkGoombaTerrainLoop:
    cmp ebp, MAX_TERRAIN
    jge restoreSkyGoomba
    
    cmp BYTE PTR terrainActive[ebp], 0
    je nextGoombaTerrain
    
    mov eax, terrainY[ebp*4]
    movzx ebx, dh
    cmp eax, ebx
    jne nextGoombaTerrain
    
    movzx eax, dl
    add eax, oldCameraX
    mov ebx, terrainX[ebp*4]
    cmp eax, ebx
    jne nextGoombaTerrain
    
    mov eax, colorBrown + (colorLightBlue * 16)
    call SetTextColor
    call Gotoxy
    mov al, '#'
    call WriteChar
    pop ebp
    pop edi
    jmp nextErase
    
nextGoombaTerrain:
    inc ebp
    jmp checkGoombaTerrainLoop
    
restoreSkyGoomba:
    pop ebp
    pop edi
        ; sky / cave background restore
    cmp DWORD PTR currentLevel, 2
    jne skyOver

    ; LEVEL 2: pure black background
    mov eax, colorWhite + (colorBlack * 16)  ; fg doesn't matter for ' '
    jmp skySet

skyOver:
    mov eax, colorBlack + (colorLightBlue * 16)

skySet:
    call SetTextColor
    call Gotoxy
    mov al, ' '
    call WriteChar

    jmp nextErase
    
restoreGroundGoomba:
    mov eax, colorGreen + (colorGreen * 16)
    call SetTextColor
    call Gotoxy
    mov al, '='
    call WriteChar
    
nextErase:
    inc ecx
    jmp eraseLoop
    
eraseDone:
    pop esi
    pop edx
    pop ecx
    pop ebx
    pop eax
    ret
EraseOldGoombas ENDP
DrawInitialBackground PROC
    push eax
    push ecx
    push edx
    
    ; Check current level: 1 = overworld, 2 = underground
    cmp DWORD PTR currentLevel, 2
    je undergroundBG
    overworldBG:

    ; ==========================
    ; 1. SKY FILL (Light Blue)
    ; ==========================
    mov eax, colorBlack + (colorLightBlue * 16)
    call SetTextColor

    mov dh, 2              ; start drawing from row 2
skyLoop:
    cmp dh, GROUND_LEVEL
    jge skyDone
    mov dl, 0
    call Gotoxy
    mov ecx, SCREEN_WIDTH
skyRow:
    push ecx
    mov al, ' '
    call WriteChar
    pop ecx
    loop skyRow
    inc dh
    jmp skyLoop

skyDone:

    ; ==========================
    ; 2. CLOUDS (White on Blue)
    ; ==========================
    mov eax, colorWhite + (colorLightBlue * 16)
    call SetTextColor

    ; Cloud A
    mov dh, 3
    mov dl, 15
    call Gotoxy
    mov ecx, 8
cloudALoop:
    push ecx
    mov al, '*'    ; Using * for safety, can be ~ if typed manually
    call WriteChar
    pop ecx
    inc dl
    loop cloudALoop

    ; Cloud B
    mov dh, 4
    mov dl, 55
    call Gotoxy
    mov ecx, 11
cloudBLoop:
    push ecx
    mov al, '*'
    call WriteChar
    pop ecx
    inc dl
    loop cloudBLoop

    ; Cloud C
    mov dh, 3
    mov dl, 95
    call Gotoxy
    mov ecx, 11
cloudCLoop:
    push ecx
    mov al, '*'
    call WriteChar
    pop ecx
    inc dl
    loop cloudCLoop

    ; Cloud D
    mov dh, 2
    mov dl, 125
    call Gotoxy
    mov ecx, 14
cloudDLoop:
    push ecx
    mov al, '*'
    call WriteChar
    pop ecx
    inc dl
    loop cloudDLoop

    ; Cloud E
    mov dh, 4
    mov dl, 160
    call Gotoxy
    mov ecx, 19
cloudELoop:
    push ecx
    mov al, '*'
    call WriteChar
    pop ecx
    inc dl
    loop cloudELoop

    ; ==========================
    ; 3. GROUND (Green)
    ; ==========================
    mov eax, colorGreen + (colorGreen * 16)
    call SetTextColor

    mov dh, GROUND_LEVEL
    mov dl, 0
    call Gotoxy
    mov ecx, SCREEN_WIDTH
groundLoop:
    push ecx
    mov al, '='
    call WriteChar
    pop ecx
    loop groundLoop

    jmp bgDone
    ; ==========================
; LEVEL 2: Underground cave
; ==========================
undergroundBG:
    ; 1) Fill whole game area with black background
    mov eax, colorWhite + (colorBlack * 16) ; white fg, black bg
    call SetTextColor

    mov dh, 2
ugRowLoop:
    cmp dh, GROUND_LEVEL
    jge ugGround
    mov dl, 0
    call Gotoxy
    mov ecx, SCREEN_WIDTH
ugRowFill:
    push ecx
    mov al, ' '           ; black cave background
    call WriteChar
    pop ecx
    loop ugRowFill
    inc dh
    jmp ugRowLoop

ugGround:
    ; 2) Draw brick ground on last row
    mov eax, colorBrown + (colorBlack * 16)
    call SetTextColor
    mov dh, GROUND_LEVEL
    mov dl, 0
    call Gotoxy
    mov ecx, SCREEN_WIDTH
ugGroundLoop:
    push ecx
    mov al, '='           ; or '#' if you prefer
    call WriteChar
    pop ecx
    loop ugGroundLoop

bgDone:
    pop edx
    pop ecx
    pop eax
    ret
DrawInitialBackground ENDP




UpdateCamera PROC
    push eax
    
    mov eax, marioX
    sub eax, cameraX
    cmp eax, 40
    jle noCameraMove
    
    mov eax, marioX
    sub eax, 40
    mov cameraX, eax
    
    cmp DWORD PTR cameraX, 0
    jge checkMaxCamera
    mov DWORD PTR cameraX, 0
    
checkMaxCamera:
    mov eax, LEVEL_WIDTH
    sub eax, SCREEN_WIDTH
    cmp cameraX, eax
    jle noCameraMove
    mov cameraX, eax
    
noCameraMove:
    pop eax
    ret
UpdateCamera ENDP

DrawFlagpole PROC
    push eax
    push ecx
    push edx

    mov eax, FLAGPOLE_X
    sub eax, cameraX

    cmp eax, 0
    jl flagNotVisible
    cmp eax, SCREEN_WIDTH
    jge flagNotVisible

    mov dl, al

    ; Level-based flagpole color
    cmp DWORD PTR currentLevel, 2
    jne flagOver

    ; LEVEL 2: yellow on black
    mov eax, colorYellow + (colorBlack * 16)
    jmp flagClrSet

flagOver:
    ; LEVEL 1: yellow on light blue
    mov eax, colorYellow + (colorLightBlue * 16)

flagClrSet:
    call SetTextColor

    mov eax, GROUND_LEVEL
    sub eax, flagpoleHeight
    mov dh, al
    mov ecx, flagpoleHeight

drawPoleLoop:
    push ecx
    call Gotoxy
    mov al, '|'
    call WriteChar
    inc dh
    pop ecx
    loop drawPoleLoop

flagNotVisible:
    pop edx
    pop ecx
    pop eax
    ret
DrawFlagpole ENDP


DrawPlatforms PROC
    push eax
    push ebx
    push ecx
    push edx
    push esi

    ; Level-based platform color
    cmp DWORD PTR currentLevel, 2
    jne platOver

    ; LEVEL 2: light green on black
    mov eax, colorLightGreen + (colorBlack * 16)
    jmp platColorSet

platOver:
    ; LEVEL 1: original light green on light blue
    mov eax, colorLightGreen + (colorLightBlue * 16)

platColorSet:
    call SetTextColor

    mov esi, 0
platLoop:
    cmp esi, MAX_PLATFORMS
    jge platDone
    
    ; Get X position and adjust for camera
    mov eax, platformX[esi*4]
    sub eax, cameraX
    
    ; Bounds check
    cmp eax, 0
    jl nextPlat
    cmp eax, SCREEN_WIDTH
    jge nextPlat
    
    ; Get platform width (CORRECTED NAME)
    mov ecx, platformWidth[esi*4]

    ; Get platform Y (access as DWORD, move to byte register DH)
    mov ebx, platformY[esi*4]
    mov dh, bl
    
    mov dl, al    ; X position in DL

platRowLoop:
    cmp dl, SCREEN_WIDTH
    jge nextPlat
    push ecx
    call Gotoxy
    mov al, '-'
    call WriteChar
    inc dl
    pop ecx
    loop platRowLoop
    
nextPlat:
    inc esi
    jmp platLoop
    
platDone:
    pop esi
    pop edx
    pop ecx
    pop ebx
    pop eax
    ret
DrawPlatforms ENDP

DrawCoins PROC
    push eax
    push ecx
    push edx
    push esi
        cmp DWORD PTR currentLevel, 2
    jne coinOver

    mov eax, colorYellow + (colorBlack * 16)     ; LEVEL 2
    jmp coinClrSet

coinOver:
    mov eax, colorYellow + (colorLightBlue * 16) ; LEVEL 1

coinClrSet:
    call SetTextColor

    mov ecx, 0
coinLoop:
    cmp ecx, MAX_COINS
    jge coinDone
    cmp BYTE PTR coinActive[ecx], 0
    je nextCoin
    
    mov esi, ecx
    shl esi, 2
    
    mov eax, coinX[esi]
    sub eax, cameraX
    
    cmp eax, 0
    jl nextCoin
    cmp eax, SCREEN_WIDTH
    jge nextCoin
    
    mov dl, al
    mov dh, BYTE PTR coinY[esi]
    call Gotoxy
    mov al, 'o'
    call WriteChar
    
nextCoin:
    inc ecx
    jmp coinLoop
coinDone:
    pop esi
    pop edx
    pop ecx
    pop eax
    ret
DrawCoins ENDP

DrawGoombas PROC
    push eax
    push ecx
    push edx
    push esi
        cmp DWORD PTR currentLevel, 2
    jne goobOver

    mov eax, colorBrown + (colorBlack * 16)      ; LEVEL 2
    jmp goobClrSet

goobOver:
    mov eax, colorBrown + (colorLightBlue * 16)  ; LEVEL 1

goobClrSet:
    call SetTextColor

    mov ecx, 0
goombaLoop:
    cmp ecx, MAX_GOOMBAS
    jge goombaDone
    
    cmp BYTE PTR goombaActive[ecx], 0
    je nextGoomba
    
    mov esi, ecx
    shl esi, 2
    
    mov eax, goombaX[esi]
    sub eax, cameraX
    
    cmp eax, 0
    jl nextGoomba
    cmp eax, SCREEN_WIDTH
    jge nextGoomba
    
    mov dl, al
    mov dh, BYTE PTR goombaY[esi]
    call Gotoxy
    mov edx, OFFSET goombaChar
    call WriteString
    
nextGoomba:
    inc ecx
    jmp goombaLoop
    
goombaDone:
    pop esi
    pop edx
    pop ecx
    pop eax
    ret
DrawGoombas ENDP

DrawMario PROC
    push eax
    push edx

    ; Invincibility blink
    cmp BYTE PTR marioInvincible, 1
    jne dm_drawNormal
    mov eax, invincibleTimer
    and eax, 4
    cmp eax, 0
    je dm_skipDraw

dm_drawNormal:
    ; Save old position for erasing
    mov eax, marioX
    mov marioOldX, eax
    mov eax, marioY
    mov marioOldY, eax

    ; ===== Base Mario color by level =====
    cmp DWORD PTR currentLevel, 2
    jne dm_marioOver

    ; LEVEL 2: green on black
    mov eax, colorGreen + (colorBlack * 16)
    jmp dm_marioSetBase

dm_marioOver:
    ; LEVEL 1: green on light blue
    mov eax, colorGreen + (colorLightBlue * 16)

dm_marioSetBase:
    call SetTextColor

    ; ===== Speed?boost tint (keeps background) =====
    cmp BYTE PTR speedBoostActive, 1
    jne dm_checkBig

    cmp DWORD PTR currentLevel, 2
    jne dm_marioBoostOver

    ; LEVEL 2 boost
    mov eax, colorYellow + (colorBlack * 16)
    jmp dm_marioBoostSet

dm_marioBoostOver:
    ; LEVEL 1 boost
    mov eax, colorYellow + (colorLightBlue * 16)

dm_marioBoostSet:
    call SetTextColor

dm_checkBig:
    ; ===== Super Mario tint if marioBig = 1 =====
    cmp BYTE PTR marioBig, 1
    jne dm_drawSprite

    cmp DWORD PTR currentLevel, 2
    jne dm_bigOver

    ; LEVEL 2 big: red on black
    mov eax, colorRed + (colorBlack * 16)
    jmp dm_bigClrSet

dm_bigOver:
    ; LEVEL 1 big: red on sky
    mov eax, colorRed + (colorLightBlue * 16)

dm_bigClrSet:
    call SetTextColor

dm_drawSprite:
    ; Compute base on-screen position (bottom?left foot)
    mov eax, marioX
    sub eax, cameraX
    mov bl, al                  ; base screen X
    mov al, BYTE PTR marioY
    mov bh, al                  ; base screen Y

    ; Big vs small sprite
    cmp BYTE PTR marioBig, 1
    jne dm_drawSmall

    ; ===== BIG MARIO: 2x2 block of 'M' =====
    ; bottom-left
    mov dl, bl
    mov dh, bh
    call Gotoxy
    mov edx, OFFSET marioChar
    call WriteString

    ; bottom-right (x+1,y) ? only if on screen
    mov dl, bl
    inc dl
    cmp dl, SCREEN_WIDTH
    jge dm_skipTopRow
    mov dh, bh
    call Gotoxy
    mov edx, OFFSET marioChar
    call WriteString

dm_skipTopRow:
    ; top-left (x,y-1)
    mov dl, bl
    mov dh, bh
    dec dh
    call Gotoxy
    mov edx, OFFSET marioChar
    call WriteString

    ; top-right (x+1,y-1) ? only if on screen
    mov dl, bl
    inc dl
    cmp dl, SCREEN_WIDTH
    jge dm_endDraw
    mov dh, bh
    dec dh
    call Gotoxy
    mov edx, OFFSET marioChar
    call WriteString
    jmp dm_endDraw

dm_drawSmall:
    ; ===== SMALL MARIO: single 'M' =====
    mov dl, bl
    mov dh, bh
    call Gotoxy
    mov edx, OFFSET marioChar
    call WriteString

dm_endDraw:
dm_skipDraw:
    pop edx
    pop eax
    ret
DrawMario ENDP




CheckFlagpoleCollision PROC
    push eax
    push ebx
    
    mov eax, marioX
    mov ebx, FLAGPOLE_X      
    sub eax, ebx
    cmp eax, 0
    jge absFlag
    neg eax
absFlag:
    cmp eax, 2
    jg noFlagTouch          ; not close enough to pole

    ; ===== Level 2: only finish if boss defeated =====
    cmp DWORD PTR currentLevel, 2
    jne cf_normalFinish     ; other levels: always allow

    cmp BYTE PTR L2BossDefeated, 1
    jne noFlagTouch         ; boss still alive -> ignore flag

cf_normalFinish:
    mov BYTE PTR levelComplete, 1

noFlagTouch:
    pop ebx
    pop eax
    ret
CheckFlagpoleCollision ENDP


FlagpoleSequence PROC
    push eax
    push ebx
    push ecx
    push edx
    
    mov eax, GROUND_LEVEL
    sub eax, marioY
    imul eax, 500
    add score, eax
    
    mov eax, FLAGPOLE_X
    sub eax, 40
    cmp eax, 0
    jge cameraOK
    mov eax, 0
cameraOK:
    mov cameraX, eax
    mov oldCameraX, eax
    
    mov eax, marioY
    mov marioFlagY, eax
    
    slideDownLoop:
    cmp DWORD PTR currentLevel, 2
    jne slideOver

    ; LEVEL 2: clear with black background
    mov eax, colorWhite + (colorBlack * 16)
    jmp slideClrSet

slideOver:
    mov eax, colorBlack + (colorLightBlue * 16)  ; LEVEL 1

slideClrSet:
    call SetTextColor
    mov dh, 2
clearLoop:
    cmp dh, GROUND_LEVEL
    jge clearDone
    mov dl, 0
    call Gotoxy
    mov ecx, SCREEN_WIDTH
clearRow:
    push ecx
    mov al, ' '
    call WriteChar
    pop ecx
    loop clearRow
    inc dh
    jmp clearLoop
clearDone:

    mov eax, colorGreen + (colorGreen * 16)
    call SetTextColor
    mov dh, GROUND_LEVEL
    mov dl, 0
    call Gotoxy
    mov ecx, SCREEN_WIDTH
groundDraw:
    push ecx
    mov al, '='
    call WriteChar
    pop ecx
    loop groundDraw
    
    mov eax, FLAGPOLE_X
    sub eax, cameraX
        mov dl, al
    cmp DWORD PTR currentLevel, 2
    jne flagOver

    mov eax, colorYellow + (colorBlack * 16)     ; LEVEL 2
    jmp flagClrSet

flagOver:
    mov eax, colorYellow + (colorLightBlue * 16) ; LEVEL 1

flagClrSet:
    call SetTextColor

    
    mov eax, GROUND_LEVEL
    sub eax, flagpoleHeight
    mov dh, al
    mov ecx, flagpoleHeight
poleLoop:
    push ecx
    call Gotoxy
    mov al, '|'
    call WriteChar
    inc dh
    pop ecx
    loop poleLoop
    
    mov eax, FLAGPOLE_X
    sub eax, cameraX
    mov dl, al
    mov eax, marioFlagY
    mov dh, al
    call Gotoxy
    mov eax, colorGreen + (colorLightBlue * 16)
    call SetTextColor
    mov edx, OFFSET marioChar
    call WriteString
    
    call DrawHUD
    
    mov eax, marioFlagY
    cmp eax, GROUND_LEVEL
    jge slideFinished
    
    inc DWORD PTR marioFlagY
    push eax
    mov eax, 80
    call Delay
    pop eax
    jmp slideDownLoop
    
slideFinished:
    mov eax, worldTime
    imul eax, 50
    add score, eax
     ; Decide next level
    cmp DWORD PTR currentLevel, 1
    jne staySame
    mov DWORD PTR currentLevel, 2     ; go to 1-2 once 1-1 is cleared
    staySame:
    call ShowLevelComplete
    
    pop edx
    pop ecx
    pop ebx
    pop eax
    ret
FlagpoleSequence ENDP

ShowLevelComplete PROC
    push eax
    push edx
    
    call Clrscr
    
    mov eax, colorYellow + (colorBlack * 16)
    call SetTextColor
    mov dl, 33
    mov dh, 8
    call Gotoxy
    mov edx, OFFSET levelCompleteMsg
    call WriteString
    
    mov eax, colorWhite + (colorBlack * 16)
    call SetTextColor
    mov dl, 28
    mov dh, 12
    call Gotoxy
    mov edx, OFFSET scoreMsg
    call WriteString
    call ScoreToString
    mov edx, OFFSET scoreBuffer
    call WriteString
    
    mov eax, colorGreen + (colorBlack * 16)
    call SetTextColor
    mov dl, 28
    mov dh, 18
    call Gotoxy
    mov edx, OFFSET pressKeyMsg
    call WriteString
    
    call ReadChar
    
    pop edx
    pop eax
    ret
ShowLevelComplete ENDP

TakeDamage PROC
    push eax
    
    sub DWORD PTR marioHP, 30
    
    cmp DWORD PTR marioHP, 0
    jg stillAlive
    
    dec BYTE PTR lives
    mov DWORD PTR marioHP, 100
    
    mov DWORD PTR marioX, 10
    mov DWORD PTR marioY, 23
    mov BYTE PTR marioJumping, 0
    mov DWORD PTR marioVelY, 0
    mov DWORD PTR cameraX, 0
    mov DWORD PTR oldCameraX, 0
    
    call DrawInitialBackground
     call DrawCompleteFrame  
    jmp damageEnd
    
stillAlive:
    mov BYTE PTR marioInvincible, 1
    mov DWORD PTR invincibleTimer, 30
    
damageEnd:
    pop eax
    ret
TakeDamage ENDP

ScoreToString PROC
    push eax
    push ebx
    push ecx
    push edx

    mov eax, score
    mov ebx, 100000
    mov ecx, 0

convertLoop:
    cmp ecx, 6
    jge doneConvert

    mov edx, 0
    div ebx
    add al, '0'
    mov scoreBuffer[ecx], al
    mov eax, edx

    push eax
    mov eax, ebx
    mov edx, 0
    mov ebx, 10
    div ebx
    mov ebx, eax
    pop eax

    inc ecx
    jmp convertLoop

doneConvert:
    mov BYTE PTR scoreBuffer[6], 0

    pop edx
    pop ecx
    pop ebx
    pop eax
    ret
ScoreToString ENDP
DrawHUD PROC
    push eax
    push edx

    ; --- SCORE (MARIO ######) ---
    mov eax, colorWhite + (colorBlack * 16)
    call SetTextColor

    mov dl, 0
    mov dh, 0
    call Gotoxy
    mov edx, OFFSET marioLabel
    call WriteString
    call ScoreToString
    mov edx, OFFSET scoreBuffer
    call WriteString

    ; --- COINS (Coins x N) ---
    mov dl, 34
    mov dh, 0
    call Gotoxy
    mov edx, OFFSET coinsLabel
    call WriteString
    movzx eax, coins
    call WriteDec

    ; --- WORLD (WORLD 1-x) ---
    mov dl, 52
    mov dh, 0
    call Gotoxy
    mov edx, OFFSET worldLabel
    call WriteString
    mov al, '1'
    call WriteChar
    mov al, '-'
    call WriteChar
    mov eax, currentLevel
    call WriteDec

    ; --- TIME (blue when speed boost active) ---
    cmp BYTE PTR turboActive, 1

    jne normalTimeColor

    ; boosted: light blue timer
    mov eax, colorLightBlue + (colorBlack * 16)
    call SetTextColor
    jmp drawTime

normalTimeColor:
    mov eax, colorWhite + (colorBlack * 16)
    call SetTextColor

drawTime:
    mov dl, 67
    mov dh, 0
    call Gotoxy
    mov edx, OFFSET timeLabel
    call WriteString
    mov eax, worldTime
    call WriteDec

    ; --- LIVES + HP LINE (red) ---
    mov eax, colorRed + (colorBlack * 16)
    call SetTextColor
    mov dl, 0
    mov dh, 1
    call Gotoxy
    mov edx, OFFSET marioLabel
    call WriteString
    mov al, 'x'
    call WriteChar
    mov al, ' '
    call WriteChar
    movzx eax, lives
    call WriteDec
    
    mov al, ' '
    call WriteChar
    mov al, '('
    call WriteChar
    mov eax, marioHP
    call WriteDec
    mov al, 'h'
    call WriteChar
    mov al, 'p'
    call WriteChar
    mov al, ')'
    call WriteChar

        ; --- LEVEL 2 BOSS HP LINE ---
    cmp DWORD PTR currentLevel, 2
    jne skipBossHUD
    cmp BYTE PTR L2BossActive, 1
    jne skipBossHUD

    mov eax, colorRed + (colorBlack * 16)
    call SetTextColor

    mov dl, 40            ; HUD row 1, somewhere after HP
    mov dh, 1
    call Gotoxy

    ; print "BOSS:" then HP value
    mov al, 'B'
    call WriteChar
    mov al, 'O'
    call WriteChar
    mov al, 'S'
    call WriteChar
    mov al, 'S'
    call WriteChar
    mov al, ':'
    call WriteChar
    mov al, ' '
    call WriteChar

    mov eax, L2BossHP
    cmp eax,1
    jne ul
    mov eax,0
    ul:

    call WriteDec

skipBossHUD:
    pop edx
    pop eax
    ret

DrawHUD ENDP


HandleInput PROC
    push eax
    push ebx
    
    ; ===== CHECK W KEY (JUMP + MOVE RIGHT) =====
    INVOKE GetAsyncKeyState, VK_W
    test ax, 8000h              ; Check if most significant bit is set
    jz checkD                   ; If not pressed, check D key
    
    ; W is pressed - Jump AND move right
    cmp BYTE PTR marioJumping, 0
    jne checkD                  ; Already jumping, skip jump init
    
    ; Start jump
    mov BYTE PTR marioJumping, 1
    mov DWORD PTR marioVelY, -4
    mov BYTE PTR marioDirection, 1
    
    ; Move right while jumping
    mov eax, LEVEL_WIDTH
    sub eax, 2
    cmp marioX, eax
    jge checkD                  ; Too close to edge
    
    ; Save old position
    mov eax, marioX
    push eax
    
    ; ---- scaled step to the RIGHT (+1 * speedMultiplier/100) ----
    mov eax, 1                  ; base step
    mov ebx, speedMultiplier
    imul ebx                    ; EDX:EAX = EAX * EBX
    cdq
    mov ecx, 100
    idiv ecx                    ; EAX = scaled step
    add DWORD PTR marioX, eax
    
    ; Check collision
    call CheckTerrainBlockAtMario
    cmp al, 1
    jne wKeyOK
    
    ; Blocked! Restore
    pop eax
    mov marioX, eax
    jmp checkD
    
wKeyOK:
    pop eax
    
checkD:
    ; ===== CHECK D KEY (MOVE RIGHT) =====
    INVOKE GetAsyncKeyState, VK_D
    test ax, 8000h
    jz checkA                   ; If not pressed, check A key
    
    ; D is pressed - Move right
    mov eax, LEVEL_WIDTH
    sub eax, 2
    cmp marioX, eax
    jge checkA
    
    mov eax, marioX
    push eax
    
    ; ---- scaled step to the RIGHT ----
    mov eax, 1
    mov ebx, speedMultiplier
    imul ebx
    cdq
    mov ecx, 100
    idiv ecx
    add DWORD PTR marioX, eax
    mov BYTE PTR marioDirection, 1
    
    call CheckTerrainBlockAtMario
    cmp al, 1
    jne dKeyOK
    
    pop eax
    mov marioX, eax
    jmp checkA
    
dKeyOK:
    pop eax
    
checkA:
    ; ===== CHECK A KEY (MOVE LEFT) =====
    INVOKE GetAsyncKeyState, VK_A
    test ax, 8000h
    jz checkPause
    
    cmp DWORD PTR marioX, 1
    jle checkPause
    
    mov eax, marioX
    push eax
    
    ; ---- scaled step to the LEFT (?1 * speedMultiplier/100) ----
    mov eax, -1
    mov ebx, speedMultiplier
    imul ebx
    cdq
    mov ecx, 100
    idiv ecx
    add DWORD PTR marioX, eax
    mov BYTE PTR marioDirection, 0
    
    call CheckTerrainBlockAtMario
    cmp al, 1
    jne aKeyOK
    
    pop eax
    mov marioX, eax
    jmp checkPause
    
aKeyOK:
    pop eax
    
checkPause:
    ; ===== CHECK OTHER KEYS (Using Irvine's ReadKey) =====
    call ReadKey
    jz noInput
    
    cmp al, 'p'
    je pauseAction
    cmp al, 'P'
    je pauseAction
    cmp al, 'x'
    je exitAction
    cmp al, 'X'
    je exitAction
    
noInput:
    pop ebx
    pop eax
    ret

pauseAction:
    mov BYTE PTR pauseActive, 1
    pop ebx
    pop eax
    ret

exitAction:
    mov BYTE PTR gameState, 0
    pop ebx
    pop eax
    ret
HandleInput ENDP


UpdatePhysics PROC
    push eax
    push ebx
    push ecx
    push esi

    ; ---------------------------------------
    ; 1. SUBTLE AIR MOMENTUM CHECK
    ; ---------------------------------------
    cmp BYTE PTR marioJumping, 1
    jne verticalPhysics

    cmp BYTE PTR marioDirection, 1
    jne verticalPhysics

    ; --- NEW: Only apply momentum every 2nd frame ---
    mov eax, frameCounter
    and eax, 1              ; Check if frame is odd/even
    cmp eax, 0
    jne verticalPhysics     ; Skip on odd frames (50% speed boost)
    ; -----------------------------------------------

    ; Boundary Check
    mov eax, LEVEL_WIDTH
    sub eax, 2
    cmp marioX, eax
    jge verticalPhysics

    ; Apply "Nudge"
    inc DWORD PTR marioX

    ; Safety Check
    push eax
    call CheckTerrainBlockAtMario
    cmp al, 1
    pop eax
    jne momentumSafe

    dec DWORD PTR marioX    ; Hit wall, undo

momentumSafe:
    ; (Continue...)

verticalPhysics:
    ; ---------------------------------------
    ; 2. VERTICAL PHYSICS (Standard)
    ; ---------------------------------------
    cmp BYTE PTR marioJumping, 0
    jne DoJump

    ; Ground Check
    cmp DWORD PTR marioY, 23
    je PhysicsDone

    ; Platform Check
    mov esi, 0
StandCheck:
    cmp esi, MAX_PLATFORMS
    jge checkTerrainStand

    mov eax, platformY[esi*4]
    cmp eax, marioY
    jne NextPlat

    mov eax, platformX[esi*4]
    mov ebx, platformWidth[esi*4]
    add ebx, eax

    mov ecx, marioX
    cmp ecx, eax
    jl NextPlat
    cmp ecx, ebx
    jg NextPlat

    jmp PhysicsDone

NextPlat:
    inc esi
    jmp StandCheck

    ; Terrain Check
checkTerrainStand:
    mov esi, 0
standTerrainLoop:
    cmp esi, MAX_TERRAIN
    jge StartFall
    
    cmp BYTE PTR terrainActive[esi], 0
    je nextTerrainStand
    
    mov eax, terrainX[esi*4]
    cmp eax, marioX
    jne nextTerrainStand
    
    mov eax, terrainY[esi*4]
    dec eax
    cmp eax, marioY
    jne nextTerrainStand
    
    jmp PhysicsDone
    
nextTerrainStand:
    inc esi
    jmp standTerrainLoop

StartFall:
    mov BYTE PTR marioJumping, 1
    mov DWORD PTR marioVelY, 1

DoJump:
    inc DWORD PTR marioVelY
    mov eax, marioY
    add eax, marioVelY
    mov marioY, eax

    cmp DWORD PTR marioY, 23
    jl PhysicsDone
    
    mov DWORD PTR marioY, 23
    mov BYTE PTR marioJumping, 0
    mov DWORD PTR marioVelY, 0

PhysicsDone:
    pop esi
    pop ecx
    pop ebx
    pop eax
    ret
UpdatePhysics ENDP

CheckTerrainCollision PROC
    push eax
    push ebx
    push ecx
    push edx
    push esi

    ; ==========================================
    ; PART 1: VERTICAL COLLISION (Landing on top)
    ; ==========================================
    ; Only check landing if Mario is falling or on ground
    cmp DWORD PTR marioVelY, 0
    jl checkHorizontalTerrain   ; Moving UP -> skip landing check

    mov esi, 0
terrainVerticalCheck:
    cmp esi, MAX_TERRAIN
    jge checkHorizontalTerrain
    cmp BYTE PTR terrainActive[esi], 0
    je nextTerrainV

    ; Check X match
    mov eax, terrainX[esi*4]
    cmp eax, marioX
    jne nextTerrainV

    ; Surface is one above terrain block
    mov eax, terrainY[esi*4]
    dec eax  ; Surface position (e.g., block at 23 -> surface 22)

    ; Check if Mario is close to the surface
    mov ebx, marioY
    
    ; If Mario is strictly above surface (Y < Surface), he hasn't landed yet -> continue falling
    cmp ebx, eax
    jl nextTerrainV
    
    ; If Mario is WAY below surface (Y > Surface + 2), he's under it -> ignore
    mov edx, eax
    add edx, 3
    cmp ebx, edx
    jg nextTerrainV

    ; LAND ON SURFACE
    mov marioY, eax
    mov BYTE PTR marioJumping, 0
    mov DWORD PTR marioVelY, 0
    jmp terrainDone

nextTerrainV:
    inc esi
    jmp terrainVerticalCheck

    ; ==========================================
    ; PART 2: HORIZONTAL COLLISION (Walking into walls)
    ; ==========================================
checkHorizontalTerrain:
    mov esi, 0
terrainHorizontalLoop:
    cmp esi, MAX_TERRAIN
    jge checkHeadBonk
    cmp BYTE PTR terrainActive[esi], 0
    je nextTerrainH

    ; Get terrain block position
    mov eax, terrainX[esi*4]
    mov ebx, terrainY[esi*4]

    ; Check if Mario's Y position intersects with terrain block
    mov ecx, marioY
    cmp ecx, ebx
    jne nextTerrainH  ; Not at same Y level

    ; Check if Mario just moved into this X position
    mov edx, marioX
    cmp edx, eax
    jne nextTerrainH  ; Not at same X

    ; COLLISION! Push Mario back based on direction
    cmp BYTE PTR marioDirection, 1
    je pushLeft
    
    ; Moving left, push right
    inc DWORD PTR marioX
    jmp nextTerrainH

pushLeft:
    ; Moving right, push left
    dec DWORD PTR marioX

nextTerrainH:
    inc esi
    jmp terrainHorizontalLoop

    ; ==========================================
    ; PART 3: HEAD BONK (Jumping up into terrain)
    ; ==========================================
checkHeadBonk:
    cmp BYTE PTR marioJumping, 1
    jne terrainDone
    cmp DWORD PTR marioVelY, 0
    jge terrainDone  ; Not moving upward

    mov esi, 0
terrainHeadLoop:
    cmp esi, MAX_TERRAIN
    jge terrainDone
    cmp BYTE PTR terrainActive[esi], 0
    je nextTerrainHead

    ; Check X match
    mov eax, terrainX[esi*4]
    cmp eax, marioX
    jne nextTerrainHead

    ; Check if Mario's head hit the bottom of terrain
    mov eax, terrainY[esi*4]
    ; Mario hits terrain from below
    mov ebx, marioY
    cmp ebx, eax
    jge nextTerrainHead  ; Mario is at or below terrain
    
    ; Check if Mario just reached terrain level
    inc ebx
    cmp ebx, eax
    jne nextTerrainHead

    ; HEAD BONK! Stop upward movement
    mov DWORD PTR marioVelY, 1
    inc DWORD PTR marioY

nextTerrainHead:
    inc esi
    jmp terrainHeadLoop

terrainDone:
    pop esi
    pop edx
    pop ecx
    pop ebx
    pop eax
    ret
CheckTerrainCollision ENDP

CheckPlatformCollision PROC
    push eax
    push ebx
    push ecx
    push esi
    
    cmp BYTE PTR marioJumping, 1
    jne noPlat

    cmp DWORD PTR marioVelY, 0
    jle noPlat

    mov esi, 0
platLoop:
    cmp esi, MAX_PLATFORMS
    jge noPlat

    mov eax, platformX[esi*4]
    mov ebx, platformWidth[esi*4]
    add ebx, eax

    mov ecx, marioX
    cmp ecx, eax
    jl nextPlat
    cmp ecx, ebx
    jge nextPlat

    mov eax, platformY[esi*4]
    
    mov ebx, marioPrevY
    cmp ebx, eax
    jge nextPlat
    
    cmp DWORD PTR marioY, eax
    jl nextPlat

    mov marioY, eax
    mov BYTE PTR marioJumping, 0
    mov DWORD PTR marioVelY, 0
    jmp noPlat

nextPlat:
    inc esi
    jmp platLoop

noPlat:
    pop esi
    pop ecx
    pop ebx
    pop eax
    ret
CheckPlatformCollision ENDP

CheckCoinCollision PROC
    push ebx
    push ecx
    push esi
    
    mov ecx, 0
coinCheck:
    cmp ecx, MAX_COINS
    jge coinDone
    cmp BYTE PTR coinActive[ecx], 0
    je nextCoin

    mov esi, ecx
    shl esi, 2

    mov eax, coinX[esi]
    mov ebx, marioX
    sub eax, ebx
    cmp eax, 0
    jge absX
    neg eax
absX:
    cmp eax, 1
    jg nextCoin

    mov eax, coinY[esi]
    mov ebx, marioY
    sub eax, ebx
    cmp eax, 0
    jge absY
    neg eax
absY:
    cmp eax, 1
    jg nextCoin
    
    mov BYTE PTR coinActive[ecx], 0
    call EraseCoinAtIndex  
    inc BYTE PTR coins
    add DWORD PTR score, 100

nextCoin:
    inc ecx
    jmp coinCheck

coinDone:
    pop esi
    pop ecx
    pop ebx
    ret
CheckCoinCollision ENDP

ShowPauseMenu PROC
    mov eax, colorYellow + (colorBlack * 16)
    call SetTextColor
    mov dl, 55
    mov dh, 12
    call Gotoxy
    mov edx, OFFSET pauseTitle
    call WriteString
    mov eax, colorWhite + (colorBlack * 16)
    call SetTextColor
    mov dl, 50
    mov dh, 14
    call Gotoxy
    mov edx, OFFSET pauseResume
    call WriteString
    mov dl, 50
    mov dh, 15
    call Gotoxy
    mov edx, OFFSET pauseExit
    call WriteString

pauseLoop:
    call ReadChar
    cmp al, 'r'
    je resume
    cmp al, 'R'
    je resume
    cmp al, 'x'
    je exitMenu
    cmp al, 'X'
    je exitMenu
    jmp pauseLoop

resume:
    mov BYTE PTR pauseActive, 0
    ret
exitMenu:
    mov BYTE PTR pauseActive, 0
    mov BYTE PTR gameState, 0
    ret
ShowPauseMenu ENDP

ShowGameOver PROC
    call Clrscr
    mov eax, colorRed + (colorBlack * 16)
    call SetTextColor
    mov dl, 50
    mov dh, 12
    call Gotoxy
    mov edx, OFFSET gameOverMsg
    call WriteString
    mov eax, colorWhite + (colorBlack * 16)
    call SetTextColor
    mov dl, 40
    mov dh, 15
    call Gotoxy
    mov edx, OFFSET gameOverMsg2
    call WriteString
    call ReadChar
    ret
ShowGameOver ENDP
CheckTerrainBlockAtMario PROC
    ; Returns AL = 1 if Mario is inside terrain block, 0 if clear
    push ebx
    push ecx
    push esi
    
    mov esi, 0
checkTerrainAtMario:
    cmp esi, MAX_TERRAIN
    jge marioPositionClear
    cmp BYTE PTR terrainActive[esi], 0
    je nextTerrainAtMario
    
    mov eax, terrainX[esi*4]
    cmp eax, marioX
    jne nextTerrainAtMario
    
    mov eax, terrainY[esi*4]
    cmp eax, marioY
    jne nextTerrainAtMario
    
    ; Mario is inside terrain block!
    mov al, 1
    jmp checkDone
    
nextTerrainAtMario:
    inc esi
    jmp checkTerrainAtMario
    
marioPositionClear:
    mov al, 0
    
checkDone:
    pop esi
    pop ecx
    pop ebx
    ret
CheckTerrainBlockAtMario ENDP
DrawBlueStrip PROC
    push eax
    push ecx
    push edx

    ; Calculate Screen X: LevelX (37) - CameraX
    mov eax, 37
    sub eax, cameraX

    ; Check if visible on screen (0 to 79)
    cmp eax, 0
    jl skipDraw
    cmp eax, 79
    jg skipDraw

    mov dl, al          ; DL = Screen X position

    ; Set Color: Blue Background + Blue Foreground (Solid look)
    mov eax, colorBlue + (colorBlue * 16)
    call SetTextColor

    ; Draw Loop
    mov ecx, 9          ; Height = 9 blocks
    mov dh, 24          ; Start at Ground Level (24)

drawLoop:
    dec dh              ; Move up one row
    push ecx
    call Gotoxy         ; Go to (X, Y)
    mov al, ' '         ; Write a space (appears solid blue)
    call WriteChar
    pop ecx
    loop drawLoop

skipDraw:
    pop edx
    pop ecx
    pop eax
    ret
DrawBlueStrip ENDP

InitLevel2Layout PROC
    push eax
    push ebx
    push ecx
    push edx
    push esi

    ; ======================================
    ; 1) CLEAR TERRAIN, COINS, GOOMBAS
    ; ======================================

    mov ecx, MAX_TERRAIN
    mov esi, 0
L2_clearTerrain:
    mov BYTE PTR terrainActive[esi], 0
    inc esi
    loop L2_clearTerrain

    mov ecx, MAX_COINS
    mov esi, 0
L2_clearCoins:
    mov BYTE PTR coinActive[esi], 0
    inc esi
    loop L2_clearCoins

    mov ecx, MAX_GOOMBAS
    mov esi, 0
L2_clearGoombas:
    mov BYTE PTR goombaActive[esi], 0
    inc esi
    loop L2_clearGoombas

    ; ======================================
    ; 2) START HILL (x ~ 20?40)
    ; ======================================
        ; ======================================
    ; 2) BLOCKING WALL AT X = 10
    ;     - Uses terrain (#) in terrainX/Y
    ;     - Covers from near top (y=2) down to y=16
    ;     - Leaves bottom 7 rows (y=17..23) open
    ; ======================================

        mov esi, 0           ; start filling terrain from index 0

    ; Vertical column at x = 10, y = 2..16  (15 tiles)
    mov ecx, 19         ; number of rows
    mov edx, 3              ; starting Y
L2_wallColumn:
    mov BYTE PTR terrainActive[esi], 1
    mov DWORD PTR terrainX[esi*4], 15   ; X coordinate of wall
    mov DWORD PTR terrainY[esi*4], edx    ; current Y
    inc esi
    inc edx
    loop L2_wallColumn



    ; bump at y=23, x=20..24
    mov ecx, 5
    mov ebx, 20
L2_startBump:
    mov BYTE PTR terrainActive[esi], 1
    mov DWORD PTR terrainX[esi*4], ebx
    mov DWORD PTR terrainY[esi*4], 23
    inc esi
    inc ebx
    loop L2_startBump

    ; step at y=22, x=25..29
    mov ecx, 5
    mov ebx, 25
L2_startStep:
    mov BYTE PTR terrainActive[esi], 1
    mov DWORD PTR terrainX[esi*4], ebx
    mov DWORD PTR terrainY[esi*4], 22
    inc esi
    inc ebx
    loop L2_startStep

    ; ledge at y=21, x=30..35
    mov ecx, 6
    mov ebx, 30
L2_startLedge:
    mov BYTE PTR terrainActive[esi], 1
    mov DWORD PTR terrainX[esi*4], ebx
    mov DWORD PTR terrainY[esi*4], 21
    inc esi
    inc ebx
    loop L2_startLedge


        ; ======================================
    ; 2b) SIMPLE JUMPABLE PLATFORMS (TERRAIN)
    ;     All drawn as '#' using DrawTerrain
    ; ======================================

    ; Platform A: short ledge at y = 19, x = 20..27 (8 tiles)
    mov ecx, 8
    mov ebx, 20                 ; start X
L2_platA:
    mov BYTE PTR terrainActive[esi], 1
    mov DWORD PTR terrainX[esi*4], ebx
    mov DWORD PTR terrainY[esi*4], 19
    inc esi
    inc ebx
    loop L2_platA

    ; Platform B: mid?height at y = 16, x = 35..42 (8 tiles)
    mov ecx, 8
    mov ebx, 28
L2_platB:
    mov BYTE PTR terrainActive[esi], 1
    mov DWORD PTR terrainX[esi*4], ebx
    mov DWORD PTR terrainY[esi*4], 16
    inc esi
    inc ebx
    loop L2_platB

    ; Platform C: high ledge at y = 13, x = 50..57 (8 tiles)
    mov ecx, 15
    mov ebx, 44
L2_platC:
    mov BYTE PTR terrainActive[esi], 1
    mov DWORD PTR terrainX[esi*4], ebx
    mov DWORD PTR terrainY[esi*4], 13
    inc esi
    inc ebx
    loop L2_platC

     mov ecx, 36
    mov ebx, 50
L2_platD:
    mov BYTE PTR terrainActive[esi], 1
    mov DWORD PTR terrainX[esi*4], ebx
    mov DWORD PTR terrainY[esi*4], 17
    inc esi
    inc ebx
    loop L2_platD
    ; y = 19, x = 140..180
    mov ecx, 41
    mov ebx, 139
L2_platE:
    mov BYTE PTR terrainActive[esi], 1
    mov DWORD PTR terrainX[esi*4], ebx
    mov DWORD PTR terrainY[esi*4], 19
    inc esi
    inc ebx
    loop L2_platE


    ; ======================================
    ; 3) COIN ROOM 
    ;    Room: x = 95..115, y = 18..22
    ;    Ceiling gap at x = 105,106
    ; ======================================

    ; left wall at x=95, y=18..22
    mov ecx, 5
    mov edx, 18
L2_leftWall:
    mov BYTE PTR terrainActive[esi], 1
    mov DWORD PTR terrainX[esi*4], 105
    mov DWORD PTR terrainY[esi*4], edx
    inc esi
    inc edx
    loop L2_leftWall

    ; right wall at x=115, y=18..22
    mov ecx, 5
    mov edx, 18
L2_rightWall:
    mov BYTE PTR terrainActive[esi], 1
    mov DWORD PTR terrainX[esi*4], 125
    mov DWORD PTR terrainY[esi*4], edx
    inc esi
    inc edx
    loop L2_rightWall

    ; floor y=22, x=96..114 (19 tiles)
    mov ecx, 19
    mov ebx, 106
L2_floor:
    mov BYTE PTR terrainActive[esi], 1
    mov DWORD PTR terrainX[esi*4], ebx
    mov DWORD PTR terrainY[esi*4], 22
    inc esi
    inc ebx
    loop L2_floor

    ; ceiling y=18, x=96..114, gap at 105?106
    mov ecx, 19
    mov ebx, 106
L2_ceiling:
    cmp ebx, 105
    je  L2_skipCeil
    cmp ebx, 106
    je  L2_skipCeil
    mov BYTE PTR terrainActive[esi], 1
    mov DWORD PTR terrainX[esi*4], ebx
    mov DWORD PTR terrainY[esi*4], 18
    inc esi
L2_skipCeil:
    inc ebx
    loop L2_ceiling

    ; ======================================
    ; 4) END OVERHEAD PLATFORMS (unchanged)
    ;    x = 150..160, y = 19
    ; ======================================

    mov ecx, 11
    mov ebx, 150
L2_endPlatforms:
    mov BYTE PTR terrainActive[esi], 1
    mov DWORD PTR terrainX[esi*4], ebx
    mov DWORD PTR terrainY[esi*4], 19
    inc esi
    inc ebx
    loop L2_endPlatforms
    ; ======================================
    ; 5) COINS (25 total: 0..24)
    ; NOTE: ensure MAXCOINS >= 25 and arrays sized accordingly
    ; ======================================

    ; Room lower row y=21: x=108,110,112,116,118,120  (0?5)
    mov BYTE PTR coinActive[0], 1
    mov DWORD PTR coinX[0*4], 108
    mov DWORD PTR coinY[0*4], 21

    mov BYTE PTR coinActive[1], 1
    mov DWORD PTR coinX[1*4], 110
    mov DWORD PTR coinY[1*4], 21

    mov BYTE PTR coinActive[2], 1
    mov DWORD PTR coinX[2*4], 112
    mov DWORD PTR coinY[2*4], 21

    mov BYTE PTR coinActive[3], 1
    mov DWORD PTR coinX[3*4], 116
    mov DWORD PTR coinY[3*4], 21

    mov BYTE PTR coinActive[4], 1
    mov DWORD PTR coinX[4*4], 118
    mov DWORD PTR coinY[4*4], 21

    mov BYTE PTR coinActive[5], 1
    mov DWORD PTR coinX[5*4], 120
    mov DWORD PTR coinY[5*4], 21

    ; Room upper row y=19: x=108,110,112,116,118,120 (6?11)
    mov BYTE PTR coinActive[6], 1
    mov DWORD PTR coinX[6*4], 108
    mov DWORD PTR coinY[6*4], 19

    mov BYTE PTR coinActive[7], 1
    mov DWORD PTR coinX[7*4], 110
    mov DWORD PTR coinY[7*4], 19

    mov BYTE PTR coinActive[8], 1
    mov DWORD PTR coinX[8*4], 112
    mov DWORD PTR coinY[8*4], 19

    mov BYTE PTR coinActive[9], 1
    mov DWORD PTR coinX[9*4], 116
    mov DWORD PTR coinY[9*4], 19

    mov BYTE PTR coinActive[10], 1
    mov DWORD PTR coinX[10*4], 118
    mov DWORD PTR coinY[10*4], 19

    mov BYTE PTR coinActive[11], 1
    mov DWORD PTR coinX[11*4], 120
    mov DWORD PTR coinY[11*4], 19

    ; Hint column above entrance: x=115, y=17,16,15 (12?14)
    mov BYTE PTR coinActive[12], 1
    mov DWORD PTR coinX[12*4], 115
    mov DWORD PTR coinY[12*4], 17

    mov BYTE PTR coinActive[13], 1
    mov DWORD PTR coinX[13*4], 115
    mov DWORD PTR coinY[13*4], 16

    mov BYTE PTR coinActive[14], 1
    mov DWORD PTR coinX[14*4], 115
    mov DWORD PTR coinY[14*4], 15

    ; Extra cluster inside room center (15?18):
    ; (112,20), (115,20), (118,20), (115,21)
    mov BYTE PTR coinActive[15], 1
    mov DWORD PTR coinX[15*4], 112
    mov DWORD PTR coinY[15*4], 20

    mov BYTE PTR coinActive[16], 1
    mov DWORD PTR coinX[16*4], 115
    mov DWORD PTR coinY[16*4], 20

    mov BYTE PTR coinActive[17], 1
    mov DWORD PTR coinX[17*4], 118
    mov DWORD PTR coinY[17*4], 20

    mov BYTE PTR coinActive[18], 1
    mov DWORD PTR coinX[18*4], 115
    mov DWORD PTR coinY[18*4], 21

    ; Start?hill rewards (19?21) ? unchanged
    mov BYTE PTR coinActive[19], 1
    mov DWORD PTR coinX[19*4], 32
    mov DWORD PTR coinY[19*4], 19

    mov BYTE PTR coinActive[20], 1
    mov DWORD PTR coinX[20*4], 34
    mov DWORD PTR coinY[20*4], 19

    mov BYTE PTR coinActive[21], 1
    mov DWORD PTR coinX[21*4], 36
    mov DWORD PTR coinY[21*4], 20

    ; End?section above platforms (22?24) ? unchanged
    mov BYTE PTR coinActive[22], 1
    mov DWORD PTR coinX[22*4], 152
    mov DWORD PTR coinY[22*4], 17

    mov BYTE PTR coinActive[23], 1
    mov DWORD PTR coinX[23*4], 156
    mov DWORD PTR coinY[23*4], 17

    mov BYTE PTR coinActive[24], 1
    mov DWORD PTR coinX[24*4], 160
    mov DWORD PTR coinY[24*4], 17


    ; ======================================
    ; 6) GOOMBAS ? aligned with new room
    ; (Level 2 still using Goombas here)
    ; ======================================

    ; G0: start hill ledge
    mov BYTE PTR goombaActive[0], 1
    mov DWORD PTR goombaX[0*4], 32
    mov DWORD PTR goombaY[0*4], 21
    mov DWORD PTR goombaOldX[0*4], 32
    mov DWORD PTR goombaOldY[0*4], 21
    mov BYTE PTR goombaDirection[0], 1

    ; G1: outside room entrance on ground
    mov BYTE PTR goombaActive[1], 1
    mov DWORD PTR goombaX[1*4], 88
    mov DWORD PTR goombaY[1*4], 23
    mov DWORD PTR goombaOldX[1*4], 88
    mov DWORD PTR goombaOldY[1*4], 23
    mov BYTE PTR goombaDirection[1], 1

    ; G2: room left floor (around x=100)
    mov BYTE PTR goombaActive[2], 1
    mov DWORD PTR goombaX[2*4], 100
    mov DWORD PTR goombaY[2*4], 22
    mov DWORD PTR goombaOldX[2*4], 100
    mov DWORD PTR goombaOldY[2*4], 22
    mov BYTE PTR goombaDirection[2], 1

    ; G3: room right floor (around x=110)
    mov BYTE PTR goombaActive[3], 1
    mov DWORD PTR goombaX[3*4], 110
    mov DWORD PTR goombaY[3*4], 22
    mov DWORD PTR goombaOldX[3*4], 110
    mov DWORD PTR goombaOldY[3*4], 22
    mov BYTE PTR goombaDirection[3], 0

    ; G4: under end platforms
    mov BYTE PTR goombaActive[4], 1
    mov DWORD PTR goombaX[4*4], 155
    mov DWORD PTR goombaY[4*4], 23
    mov DWORD PTR goombaOldX[4*4], 155
    mov DWORD PTR goombaOldY[4*4], 23
    mov BYTE PTR goombaDirection[4], 1

    ; Goombas 5..7 remain inactive from the clear
        ; ======================================



    ; 7) LAVA STRIPS FOR LEVEL 2 (red '~')
    ; ======================================

    ; Clear existing lava entries
    mov ecx, MAX_LAVA_ZONES
    mov esi, 0
L2_clearLava:
    mov BYTE PTR lavaActive[esi], 0
    inc esi
    loop L2_clearLava

    ; L0: under / around coin room
    ; X = 100..135, Y = 23
    mov BYTE PTR lavaActive[0], 1
    mov DWORD PTR lavaXStart[0*4], 100
    mov DWORD PTR lavaXEnd[0*4],   135
    mov DWORD PTR lavaY[0*4],      23

    ; L1: after coin room toward level end
    ; X = 140..190, Y = 23
    mov BYTE PTR lavaActive[1], 1
    mov DWORD PTR lavaXStart[1*4], 140
    mov DWORD PTR lavaXEnd[1*4],   190
    mov DWORD PTR lavaY[1*4],      23


        ; ===== INIT LEVEL 2 BOSS =====
    mov BYTE PTR L2BossActive, 1
    mov DWORD PTR L2BossX, 130    ; place near end section
    mov DWORD PTR L2BossY, 15     ; on a mid-height ledge
    mov DWORD PTR L2BossHP, 4
    mov BYTE PTR L2BossDirection, 0 ; start looking left

    ; Clear boss fireballs
    mov ecx, L2_MAX_FIREBALLS
    mov esi, 0
L2_clearFire:
    mov BYTE PTR L2FireActive[esi], 0
    inc esi
    loop L2_clearFire


    pop esi
    pop edx
    pop ecx
    pop ebx
    pop eax
    ret
InitLevel2Layout ENDP



DrawKoopas PROC
    push eax
    push ecx
    push edx
    push esi

    mov eax, colorGreen + (colorBlack * 16)
    call SetTextColor

    mov ecx, 0
koopaLoop:
    cmp ecx, MAX_KOOPAS
    jge koopaDone

    cmp BYTE PTR koopaActive[ecx], 0
    je nextKoopa

    mov esi, ecx
    shl esi, 2

    mov eax, koopaX[esi]
    sub eax, cameraX
    cmp eax, 0
    jl nextKoopa
    cmp eax, SCREEN_WIDTH
    jge nextKoopa

    mov dl, al
    mov dh, BYTE PTR koopaY[esi]
    call Gotoxy

    ; choose char based on state
    cmp BYTE PTR koopaState[ecx], 0
    jne drawShell
    mov edx, OFFSET koopaCharWalk
    call WriteString
    jmp nextKoopa

drawShell:
    mov edx, OFFSET koopaCharShell
    call WriteString

nextKoopa:
    inc ecx
    jmp koopaLoop

koopaDone:
    pop esi
    pop edx
    pop ecx
    pop eax
    ret
DrawKoopas ENDP

InitLevel2Koopas PROC
    ; Clear all Koopas first
    mov ecx, MAX_KOOPAS
    mov esi, 0
L2clearKoopas:
    mov BYTE PTR koopaActive[esi], 0
    inc esi
    loop L2clearKoopas

    ; K0 on start hill bump (x=22), moved from y=23 -> y=22
    mov BYTE PTR koopaActive[0], 1
    mov DWORD PTR koopaX[0*4], 22
    mov DWORD PTR koopaY[0*4], 22
    mov DWORD PTR koopaOldX[0*4], 22
    mov DWORD PTR koopaOldY[0*4], 22
    mov BYTE PTR koopaDirection[0], 1      ; walks right
    mov BYTE PTR koopaState[0], 0          ; walking
    mov BYTE PTR koopaType[0], 0           ; green

    ; K1 on start ledge (x?33), moved from y=21 -> y=20
    mov BYTE PTR koopaActive[1], 1
    mov DWORD PTR koopaX[1*4], 33
    mov DWORD PTR koopaY[1*4], 20
    mov DWORD PTR koopaOldX[1*4], 33
    mov DWORD PTR koopaOldY[1*4], 20
    mov BYTE PTR koopaDirection[1], 0      ; walks left
    mov BYTE PTR koopaState[1], 0
    mov BYTE PTR koopaType[1], 1           ; red

    ; K2 inside coin room, left floor (x=108),
    ; moved from y=22 -> y=21
    mov BYTE PTR koopaActive[2], 1
    mov DWORD PTR koopaX[2*4], 108
    mov DWORD PTR koopaY[2*4], 21
    mov DWORD PTR koopaOldX[2*4], 108
    mov DWORD PTR koopaOldY[2*4], 21
    mov BYTE PTR koopaDirection[2], 1      ; walks right
    mov BYTE PTR koopaState[2], 0
    mov BYTE PTR koopaType[2], 0           ; green

    ; K3 inside coin room, right floor (x=120),
    ; moved from y=22 -> y=21
    mov BYTE PTR koopaActive[3], 1
    mov DWORD PTR koopaX[3*4], 120
    mov DWORD PTR koopaY[3*4], 21
    mov DWORD PTR koopaOldX[3*4], 120
    mov DWORD PTR koopaOldY[3*4], 21
    mov BYTE PTR koopaDirection[3], 0      ; walks left
    mov BYTE PTR koopaState[3], 0
    mov BYTE PTR koopaType[3], 1           ; red

    ; K4 on top of the room (x=115),
    ; moved from y=18 -> y=17
    mov BYTE PTR koopaActive[4], 1
    mov DWORD PTR koopaX[4*4], 115
    mov DWORD PTR koopaY[4*4], 17
    mov DWORD PTR koopaOldX[4*4], 115
    mov DWORD PTR koopaOldY[4*4], 17
    mov BYTE PTR koopaDirection[4], 1      ; walks right
    mov BYTE PTR koopaState[4], 0
    mov BYTE PTR koopaType[4], 0           ; green

    ; K5 under end overhead platforms (x=155),
    ; stays on ground at y=23
    mov BYTE PTR koopaActive[5], 1
    mov DWORD PTR koopaX[5*4], 155
    mov DWORD PTR koopaY[5*4], 23
    mov DWORD PTR koopaOldX[5*4], 155
    mov DWORD PTR koopaOldY[5*4], 23
    mov BYTE PTR koopaDirection[5], 0      ; walks left
    mov BYTE PTR koopaState[5], 0
    mov BYTE PTR koopaType[5], 1           ; red

    ret
InitLevel2Koopas ENDP


; ==========================================
; KOOPA-MARIO COLLISION
;  Stomp from above: Koopa -> shell (@)
;   Side/bottom touch with walking Koopa: Mario takes damage
;   Side touch with shell (@): kick shell (state=2, for later movement)
; ==========================================
CheckKoopaCollision PROC
    push eax
    push ebx
    push ecx
    push edx
    push esi

    ; Skip if Mario is invincible
    cmp BYTE PTR marioInvincible, 1
    je noHit

    mov ecx, 0                  ; Koopa index

koopaCollLoop:
    cmp ecx, MAX_KOOPAS
    jge noHit

    cmp BYTE PTR koopaActive[ecx], 0
    je nextKoopa

    mov esi, ecx
    shl esi, 2                  ; esi = index * 4 for DWORD arrays

    ; =======================================
    ; 1) HORIZONTAL PROXIMITY: |dx| <= 2
    ; =======================================
    mov eax, marioX
    sub eax, koopaX[esi]        ; dx = marioX - koopaX
    jge kc_dxPos
    neg eax                     ; abs(dx)
kc_dxPos:
    cmp eax, 2
    jg nextKoopa                ; too far horizontally

    ; =======================================
    ; 2) VERTICAL RELATION
    ;    dy = koopaY - marioY
    ; =======================================
    mov eax, koopaY[esi]
    mov ebx, marioY
    sub eax, ebx                ; dy = koopaY - marioY
    mov edx, eax                ; save dy

    ; -------- STOMP WINDOW --------
    ; Mario above Koopa by 1..4 blocks and falling
    cmp edx, 1
    jl kc_checkSideDamage       ; dy <= 0 -> same or below
    cmp edx, 4
    jg kc_checkSideDamage       ; too high above

    ; must be moving down (velY > 0)
    cmp DWORD PTR marioVelY, 0
    jle kc_checkSideDamage

    ; ===== VALID STOMP =====
    ; If Koopa is walking (state 0) -> become shell (state 1)
    cmp BYTE PTR koopaState[ecx], 0
    jne kc_stompOtherState

    ; Walking -> shell
    mov BYTE PTR koopaState[ecx], 1       ; now drawn as '@'
    call AwardComboPoints

    mov BYTE PTR marioJumping, 1
    mov DWORD PTR marioVelY, -4
    jmp noHit

kc_stompOtherState:
    ; If shell is already moving, stomp it to stop as shell
    cmp BYTE PTR koopaState[ecx], 2
    jne noHit

    mov BYTE PTR koopaState[ecx], 1       ; moving shell -> stopped shell
    add DWORD PTR score, 100
    mov BYTE PTR marioJumping, 1
    mov DWORD PTR marioVelY, -4
    jmp noHit

kc_checkSideDamage:
    ; Only hurt Mario if very close vertically (|marioY - koopaY| <= 1)

    ; First, see if this is a side hit on a stopped shell (state = 1)
    cmp BYTE PTR koopaState[ecx], 1
    jne kc_sideHurtMario

    ; ===== Kick stopped shell -> moving shell =====
    ; Decide direction: if Mario is left of Koopa, shell moves right; else left
    mov eax, marioX
    mov ebx, koopaX[esi]
    cmp eax, ebx
    jl kc_kickRight

    ; Mario on or to the right of Koopa: kick shell left
    mov BYTE PTR koopaDirection[ecx], 0        ; 0 = left
    jmp kc_startShell

kc_kickRight:
    mov BYTE PTR koopaDirection[ecx], 1        ; 1 = right

kc_startShell:
    mov BYTE PTR koopaState[ecx], 2            ; 2 = moving shell
    add DWORD PTR score, 100                   ; optional small bonus
    jmp noHit                                  ; Mario not hurt by the kick

kc_sideHurtMario:
    ; Your original side?damage logic:

    ; marioY - koopaY
    mov eax, marioY
    sub eax, koopaY[esi]       ; marioY - koopaY
    jge kc_yDiffPos
    neg eax                    ; abs diff
kc_yDiffPos:
    cmp eax, 1
    jg nextKoopa               ; vertically separated - no collision

    ; Side/bottom hit - Mario takes damage
    call TakeDamage
    jmp noHit


nextKoopa:
    inc ecx
    jmp koopaCollLoop

noHit:
    pop esi
    pop edx
    pop ecx
    pop ebx
    pop eax
    ret
CheckKoopaCollision ENDP
DrawMushrooms PROC
    push eax
    push ecx
    push edx
    push esi

    ; Color: red on black in level 2, red on sky in level 1
    cmp DWORD PTR currentLevel, 2
    jne mushOver

    mov eax, colorRed + (colorBlack * 16)
    jmp mushClrSet

mushOver:
    mov eax, colorRed + (colorLightBlue * 16)

mushClrSet:
    call SetTextColor

    mov ecx, 0
mushLoop:
    cmp ecx, MAX_MUSHROOMS
    jge mushDone
    cmp BYTE PTR mushActive[ecx], 0
    je nextMush

    mov esi, ecx
    shl esi, 2          ; index * 4 for DWORD arrays

    mov eax, mushX[esi]
    sub eax, cameraX

    cmp eax, 0
    jl nextMush
    cmp eax, SCREEN_WIDTH
    jge nextMush

    mov dl, al
    mov dh, BYTE PTR mushY[esi]
    call Gotoxy

    mov edx, OFFSET mushChar
    call WriteString

nextMush:
    inc ecx
    jmp mushLoop

mushDone:
    pop esi
    pop edx
    pop ecx
    pop eax
    ret
DrawMushrooms ENDP

CheckMushroomCollision PROC
    push eax
    push ecx
    push edx
    push esi

    mov ecx, 0
mushCollLoop:
    cmp ecx, MAX_MUSHROOMS
    jge mushCollDone

    cmp BYTE PTR mushActive[ecx], 0
    je nextMushColl

    mov esi, ecx
    shl esi, 2

    ; Simple tile-based hit: Mario and mushroom on same cell
    mov eax, mushX[esi]
    cmp eax, marioX
    jne nextMushColl

    mov eax, mushY[esi]
    cmp eax, marioY
    jne nextMushColl

    ; ===== PICKED UP =====
    mov BYTE PTR mushActive[ecx], 0
    mov BYTE PTR marioBig, 1        ; Mario is now super

    ; Optional buff: restore HP
    mov DWORD PTR marioHP, 100

nextMushColl:
    inc ecx
    jmp mushCollLoop

mushCollDone:
    pop esi
    pop edx
    pop ecx
    pop eax
    ret
CheckMushroomCollision ENDP
; ======================================
; UpdateKoopas
;  - Moves only state 2 (moving shells)
;  - Stops shell when it hits wall/pipe/edge
;  - Then calls ShellHitEnemies to kill others
; ======================================
UpdateKoopas PROC
    push eax
    push ebx
    push ecx
    push edx
    push esi
    push edi

    mov ecx, 0              ; Koopa index

uk_loop:
    cmp ecx, MAX_KOOPAS
    jge uk_done

    cmp BYTE PTR koopaActive[ecx], 0
    je uk_next

    ; Only move moving shells (state = 2)
    cmp BYTE PTR koopaState[ecx], 2
    jne uk_next

    ; ESI = index * 4 for DWORD arrays
    mov esi, ecx
    shl esi, 2

    ; Save old position
    mov eax, koopaX[esi]
    mov koopaOldX[esi], eax
    mov eax, koopaY[esi]
    mov koopaOldY[esi], eax

    ; Compute tentative new X in EAX
    mov eax, koopaX[esi]
    cmp BYTE PTR koopaDirection[ecx], 0
    jne uk_moveRight        ; 0 = left, 1 = right
    dec eax                 ; move left
    jmp uk_haveNewX
uk_moveRight:
    inc eax                 ; move right
uk_haveNewX:

    ; ---- Bounds check against LEVEL_WIDTH ----
    cmp eax, 2
    jl uk_stopShell
    mov ebx, LEVEL_WIDTH
    sub ebx, 2
    cmp eax, ebx
    jg uk_stopShell

    ; ---- Check pipes as solid walls ----
    push ecx
    push esi
    mov edi, 0
uk_pipeLoop:
    cmp edi, MAX_PIPES
    jge uk_pipeDone
    cmp BYTE PTR pipeActive[edi], 0
    je uk_nextPipe

    mov ebx, pipeX[edi*4]
    cmp eax, ebx
    je uk_hitObstacle       ; hit left side of pipe
    inc ebx
    cmp eax, ebx
    je uk_hitObstacle       ; hit right side
uk_nextPipe:
    inc edi
    jmp uk_pipeLoop

uk_hitObstacle:
    pop esi
    pop ecx
    jmp uk_stopShell

uk_pipeDone:
    pop esi
    pop ecx

    ; ---- Check terrain wall ahead on same surface row ----
    push ecx
    push esi
    mov edi, 0
uk_terrLoop:
    cmp edi, MAX_TERRAIN
    jge uk_terrDone
    cmp BYTE PTR terrainActive[edi], 0
    je uk_nextTerr

    mov ebx, terrainX[edi*4]
    cmp eax, ebx
    jne uk_nextTerr

    ; Shell stands on surface one above terrainY
    mov edx, terrainY[edi*4]
    dec edx                  ; surface row
    mov ebx, koopaY[esi]
    cmp ebx, edx
    jne uk_nextTerr

    ; Wall directly ahead at shell height
    pop esi
    pop ecx
    jmp uk_stopShell

uk_nextTerr:
    inc edi
    jmp uk_terrLoop

uk_terrDone:
    pop esi
    pop ecx

    ; ---- No obstacle: commit new X ----
    mov koopaX[esi], eax

    ; After moving, let shell hit enemies
    push ecx                 ; shell index in ECX
    push esi
    call ShellHitEnemies
    pop esi
    pop ecx
    jmp uk_next

uk_stopShell:
    ; Convert moving shell -> stopped shell
    mov BYTE PTR koopaState[ecx], 1

uk_next:
    inc ecx
    jmp uk_loop

uk_done:
    pop edi
    pop esi
    pop edx
    pop ecx
    pop ebx
    pop eax
    ret
UpdateKoopas ENDP
; ======================================
; ShellHitEnemies
;  Input: ECX = Koopa index of moving shell
;  Effect:
;    - Deactivate Goombas it touches
;    - Deactivate other Koopas it touches
;    - Add score for each hit
; ======================================
ShellHitEnemies PROC
    push eax
    push ebx
    push ecx
    push edx
    push esi
    push edi
    push ebp

    mov ebp, ecx            ; remember shell index

    ; Get shell position in EAX (X), EBX (Y)
    mov esi, ebp
    shl esi, 2
    mov eax, koopaX[esi]
    mov ebx, koopaY[esi]

    ; ---------- Hit Goombas ----------
    mov ecx, 0              ; goomba index

she_goombaLoop:
    cmp ecx, MAX_GOOMBAS
    jge she_koopas

    cmp BYTE PTR goombaActive[ecx], 0
    je she_nextGoomba

    mov edi, ecx
    shl edi, 2

    ; Horizontal distance |goombaX - shellX| <= 1
    mov edx, goombaX[edi]
    sub edx, eax
    jge she_gdxPos
    neg edx
she_gdxPos:
    cmp edx, 1
    jg she_nextGoomba

    ; Vertical distance |goombaY - shellY| <= 1
    mov edx, goombaY[edi]
    sub edx, ebx
    jge she_gdyPos
    neg edx
she_gdyPos:
    cmp edx, 1
    jg she_nextGoomba

    ; Hit! Kill Goomba and score
    mov BYTE PTR goombaActive[ecx], 0
    call AwardComboPoints


she_nextGoomba:
    inc ecx
    jmp she_goombaLoop

    ; ---------- Hit other Koopas ----------
she_koopas:
    mov ecx, 0

she_koopaLoop:
    cmp ecx, MAX_KOOPAS
    jge she_done

    cmp BYTE PTR koopaActive[ecx], 0
    je she_nextKoopa

    ; Don?t hit the shell itself
    cmp ecx, ebp
    je she_nextKoopa

    mov edi, ecx
    shl edi, 2

    ; Horizontal distance |koopaX - shellX| <= 1
    mov edx, koopaX[edi]
    sub edx, eax
    jge she_kdxPos
    neg edx
she_kdxPos:
    cmp edx, 1
    jg she_nextKoopa

    ; Vertical distance |koopaY - shellY| <= 1
    mov edx, koopaY[edi]
    sub edx, ebx
    jge she_kdyPos
    neg edx
she_kdyPos:
    cmp edx, 1
    jg she_nextKoopa

    ; Hit! Defeat that Koopa
    mov BYTE PTR koopaActive[ecx], 0
    call AwardComboPoints


she_nextKoopa:
    inc ecx
    jmp she_koopaLoop

she_done:
    pop ebp
    pop edi
    pop esi
    pop edx
    pop ecx
    pop ebx
    pop eax
    ret
ShellHitEnemies ENDP
; ======================================
; EraseCoinAtIndex
;  Input: ECX = coin index
;  Effect: draws background where this coin was
; ======================================
EraseCoinAtIndex PROC
    push eax
    push edx
    push esi

    mov esi, ecx
    shl esi, 2                 ; index*4 for DWORD arrays

    ; World X -> screen X
    mov eax, coinX[esi]
    sub eax, cameraX
    cmp eax, 0
    jl  eci_done               ; off left of screen
    cmp eax, SCREEN_WIDTH
    jge eci_done               ; off right of screen

    mov dl, al                 ; DL = screen X
    mov dh, BYTE PTR coinY[esi]

    ; Choose background color based on level
    cmp DWORD PTR currentLevel, 2
    jne eci_overworld

    ; Level 2: cave background (black)
    mov eax, colorWhite + (colorBlack * 16)
    jmp eci_setColor

eci_overworld:
    ; Level 1: sky background (light blue)
    mov eax, colorBlack + (colorLightBlue * 16)

eci_setColor:
    call SetTextColor
    call Gotoxy
    mov al, ' '                ; draw a space over the old coin
    call WriteChar

eci_done:
    pop esi
    pop edx
    pop eax
    ret
EraseCoinAtIndex ENDP


; =======================================
; AwardComboPoints
;  - Called every time an enemy is defeated
;  - Uses comboCount/comboTimer to scale score
; =======================================
AwardComboPoints PROC
    push eax
    push ebx

    ; If combo just started or still within window, keep chain
    cmp DWORD PTR comboCount, 0
    jne checkRecent
    ; first kill in a new chain
    mov DWORD PTR comboCount, 1
    jmp givePoints

checkRecent:
    ; if last kill was too long ago, reset chain
    cmp DWORD PTR comboTimer, 60      ; must match Step 4 window
    jg  resetChain
    ; still in combo window: next step in chain
    inc DWORD PTR comboCount
    jmp givePoints

resetChain:
    mov DWORD PTR comboCount, 1

givePoints:
    ; base = 100, multiplied by comboCount
    mov eax, 100
    mov ebx, comboCount
    imul eax, ebx             ; eax = 100 * comboCount
    add DWORD PTR score, eax  ; add to score

    ; reset timer for next link in chain
    mov DWORD PTR comboTimer, 0

    pop ebx
    pop eax
    ret
AwardComboPoints ENDP
EraseOldKoopas PROC
    push eax
    push ebx
    push ecx
    push edx
    push esi

    mov ecx, 0
kEraseLoop:
    cmp ecx, MAX_KOOPAS
    jge kEraseDone

    cmp BYTE PTR koopaActive[ecx], 0
    je kNextErase

    mov esi, ecx
    shl esi, 2

    mov eax, koopaOldX[esi]
    sub eax, oldCameraX

    cmp eax, 0
    jl kNextErase
    cmp eax, SCREEN_WIDTH
    jge kNextErase

    mov dl, al
    mov dh, BYTE PTR koopaOldY[esi]

    ; If standing on ground row, restore ground
    cmp dh, GROUND_LEVEL
    je kRestoreGroundKoopa

    ; ---------- check if was on a platform ----------
    push edi
    mov edi, 0
kCheckKoopaPlat:
    cmp edi, MAX_PLATFORMS
    jge kCheckKoopaTerrain

    mov eax, platformY[edi*4]
    movzx ebx, dh
    cmp eax, ebx
    jne kNextKoopaPlat

    mov eax, platformX[edi*4]
    mov ebx, platformWidth[edi*4]
    add ebx, eax

    movzx eax, dl
    add eax, oldCameraX
    mov ebx, platformX[edi*4]
    cmp eax, ebx
    jl kNextKoopaPlat

    mov ebx, platformX[edi*4]
    add ebx, platformWidth[edi*4]
    cmp eax, ebx
    jge kNextKoopaPlat

    ; Platform color depends on level
    cmp DWORD PTR currentLevel, 2
    jne kEgPlatOver

    ; LEVEL 2: light green on black
    mov eax, colorLightGreen + (colorBlack * 16)
    jmp kEgPlatClrSet

kEgPlatOver:
    ; LEVEL 1: light green on light blue
    mov eax, colorLightGreen + (colorLightBlue * 16)

kEgPlatClrSet:
    call SetTextColor
    call Gotoxy
    mov al, '-'
    call WriteChar

    pop edi
    jmp kNextErase

kNextKoopaPlat:
    inc edi
    jmp kCheckKoopaPlat

    ; ---------- check if was on terrain block ----------
kCheckKoopaTerrain:
    push ebp
    mov ebp, 0
kCheckKoopaTerrainLoop:
    cmp ebp, MAX_TERRAIN
    jge kRestoreSkyKoopa

    cmp BYTE PTR terrainActive[ebp], 0
    je kNextKoopaTerrain

    mov eax, terrainY[ebp*4]
    movzx ebx, dh
    cmp eax, ebx
    jne kNextKoopaTerrain

    movzx eax, dl
    add eax, oldCameraX
    mov ebx, terrainX[ebp*4]
    cmp eax, ebx
    jne kNextKoopaTerrain

    ; Terrain color (overworld: brown on light blue, cave: brown on black)
    cmp DWORD PTR currentLevel, 2
    jne kTerrOver

    mov eax, colorBrown + (colorBlack * 16)
    jmp kTerrClrSet

kTerrOver:
    mov eax, colorBrown + (colorLightBlue * 16)

kTerrClrSet:
    call SetTextColor
    call Gotoxy
    mov al, '#'
    call WriteChar

    pop ebp
    pop edi
    jmp kNextErase

kNextKoopaTerrain:
    inc ebp
    jmp kCheckKoopaTerrainLoop

    ; ---------- otherwise restore sky / cave ----------
kRestoreSkyKoopa:
    pop ebp
    pop edi

    cmp DWORD PTR currentLevel, 2
    jne kSkyOver

    ; LEVEL 2: pure black background
    mov eax, colorWhite + (colorBlack * 16)   ; fg doesn't matter
    jmp kSkySet

kSkyOver:
    ; LEVEL 1: sky (black on light blue)
    mov eax, colorBlack + (colorLightBlue * 16)

kSkySet:
    call SetTextColor
    call Gotoxy
    mov al, ' '
    call WriteChar
    jmp kNextErase

    ; ---------- ground row ----------
kRestoreGroundKoopa:
    mov eax, colorGreen + (colorGreen * 16)
    call SetTextColor
    call Gotoxy
    mov al, '='
    call WriteChar

kNextErase:
    inc ecx
    jmp kEraseLoop

kEraseDone:
    pop esi
    pop edx
    pop ecx
    pop ebx
    pop eax
    ret
EraseOldKoopas ENDP
InitLevel3Layout PROC
    ; Clear all terrain arrays first
    mov ecx, MAX_TERRAIN
    mov esi, 0
clearTerrain3:
    mov BYTE PTR terrainActive[esi], 0
    inc esi
    loop clearTerrain3
    
    ; ===== WALL at X=25 (Y=8 to Y=23, skip opening Y=21-23) =====
    mov esi, 0
    mov ecx, 13              ; Y=8 to Y=20 (13 blocks)
wallLoop:
    mov BYTE PTR terrainActive[esi], 1
    mov DWORD PTR terrainX[esi*4], level3WallX
    mov eax, 8
    add eax, ecx
    dec eax                  ; Y=8 to Y=20
    mov DWORD PTR terrainY[esi*4], eax
    inc esi
    loop wallLoop
    
    ; ===== ENTRANCE GROUND (X=0-20, Y=23) =====
    mov ecx, 21
    mov eax, 0
entranceGround:
    mov BYTE PTR terrainActive[esi], 1
    mov DWORD PTR terrainX[esi*4], eax
    mov DWORD PTR terrainY[esi*4], 23
    inc esi
    inc eax
    loop entranceGround
    
    ; ===== EXIT GROUND (X=60-80, Y=23) =====
    mov ecx, 21
    mov eax, level3RoomEnd
exitGround:
    mov BYTE PTR terrainActive[esi], 1
    mov DWORD PTR terrainX[esi*4], eax
    mov DWORD PTR terrainY[esi*4], 23
    inc esi
    inc eax
    loop exitGround
    
    ; Set platforms in platform arrays (for collision)
    mov DWORD PTR platformX, level3Plat1X
    mov DWORD PTR platformWidth, 9
    mov DWORD PTR platformY, level3Plat1Y

    
    mov DWORD PTR platformX+4, level3Plat2X
    mov DWORD PTR platformWidth+4, 6
    mov DWORD PTR platformY+4, level3Plat2Y

    
    mov DWORD PTR platformX+8, level3Plat3X
    mov DWORD PTR platformWidth+8, 6
    mov DWORD PTR platformY+8, level3Plat3Y

    
    ; Boss & Princess
    mov DWORD PTR level3BowserX, 50
    mov DWORD PTR level3BowserY, level3Plat1Y
    mov BYTE PTR princessActive, 1
    
    ret
InitLevel3Layout ENDP


InitLevel3Goombas PROC
    ; E0: Goomba at (15, 22), moving right
    mov BYTE PTR goombaActive, 1
    mov DWORD PTR goombaX, 15
    mov DWORD PTR goombaY, 22
    mov DWORD PTR goombaOldX, 15
    mov DWORD PTR goombaOldY, 22
    mov BYTE PTR goombaDirection, 1
    
    ; E1: Goomba at (35, 18), moving left
    mov BYTE PTR goombaActive+1, 1
    mov DWORD PTR goombaX+4, 35
    mov DWORD PTR goombaY+4, 18
    mov DWORD PTR goombaOldX+4, 35
    mov DWORD PTR goombaOldY+4, 18
    mov BYTE PTR goombaDirection+1, 0
    
    ; E4: Goomba at (90, 20), moving right
    mov BYTE PTR goombaActive+4, 1
    mov DWORD PTR goombaX+16, 90
    mov DWORD PTR goombaY+16, 20
    mov DWORD PTR goombaOldX+16, 90
    mov DWORD PTR goombaOldY+16, 20
    mov BYTE PTR goombaDirection+4, 1
    
    ; E6: Goomba at (130, 18), moving left
    mov BYTE PTR goombaActive+6, 1
    mov DWORD PTR goombaX+24, 130
    mov DWORD PTR goombaY+24, 18
    mov DWORD PTR goombaOldX+24, 130
    mov DWORD PTR goombaOldY+24, 18
    mov BYTE PTR goombaDirection+6, 0
    
    ; E9: Goomba at (197, 19), moving right
    mov BYTE PTR goombaActive+7, 1
    mov DWORD PTR goombaX+28, 197
    mov DWORD PTR goombaY+28, 19
    mov DWORD PTR goombaOldX+28, 197
    mov DWORD PTR goombaOldY+28, 19
    mov BYTE PTR goombaDirection+7, 1
    
    ret
InitLevel3Goombas ENDP

InitLevel3Koopas PROC
    ; E2: Koopa at (50, 20), moving right
    mov BYTE PTR koopaActive, 1
    mov DWORD PTR koopaX, 50
    mov DWORD PTR koopaY, 20
    mov DWORD PTR koopaOldX, 50
    mov DWORD PTR koopaOldY, 20
    mov BYTE PTR koopaDirection, 1
    mov BYTE PTR koopaState, 0
    
    ; E3: Koopa at (75, 20), moving left
    mov BYTE PTR koopaActive+1, 1
    mov DWORD PTR koopaX+4, 75
    mov DWORD PTR koopaY+4, 20
    mov DWORD PTR koopaOldX+4, 75
    mov DWORD PTR koopaOldY+4, 20
    mov BYTE PTR koopaDirection+1, 0
    mov BYTE PTR koopaState+1, 0
    
    ; E5: Koopa at (110, 20), moving right
    mov BYTE PTR koopaActive+2, 1
    mov DWORD PTR koopaX+8, 110
    mov DWORD PTR koopaY+8, 20
    mov DWORD PTR koopaOldX+8, 110
    mov DWORD PTR koopaOldY+8, 20
    mov BYTE PTR koopaDirection+2, 1
    mov BYTE PTR koopaState+2, 0
    
    ; E7: Koopa at (150, 20), moving right
    mov BYTE PTR koopaActive+3, 1
    mov DWORD PTR koopaX+12, 150
    mov DWORD PTR koopaY+12, 20
    mov DWORD PTR koopaOldX+12, 150
    mov DWORD PTR koopaOldY+12, 20
    mov BYTE PTR koopaDirection+3, 1
    mov BYTE PTR koopaState+3, 0
    
    ; E8: Koopa at (168, 19), moving left
    mov BYTE PTR koopaActive+4, 1
    mov DWORD PTR koopaX+16, 168
    mov DWORD PTR koopaY+16, 19
    mov DWORD PTR koopaOldX+16, 168
    mov DWORD PTR koopaOldY+16, 19
    mov BYTE PTR koopaDirection+4, 0
    mov BYTE PTR koopaState+4, 0
    
    ret
InitLevel3Koopas ENDP

InitLevel3Coins PROC
    ; C0: (8, 19)
    mov BYTE PTR coinActive, 1
    mov DWORD PTR coinX, 8
    mov DWORD PTR coinY, 19
    
    ; C1: (20, 18)
    mov BYTE PTR coinActive+1, 1
    mov DWORD PTR coinX+4, 20
    mov DWORD PTR coinY+4, 18
    
    ; C2: (32, 16)
    mov BYTE PTR coinActive+2, 1
    mov DWORD PTR coinX+8, 32
    mov DWORD PTR coinY+8, 16
    
    ; C3: (55, 15) - Under firebar
    mov BYTE PTR coinActive+3, 1
    mov DWORD PTR coinX+12, 55
    mov DWORD PTR coinY+12, 15
    
    ; C4: (70, 14) - Under firebar
    mov BYTE PTR coinActive+4, 1
    mov DWORD PTR coinX+16, 70
    mov DWORD PTR coinY+16, 14
    
    ; C5: (85, 15) - Under firebar
    mov BYTE PTR coinActive+5, 1
    mov DWORD PTR coinX+20, 85
    mov DWORD PTR coinY+20, 15
    
    ; C6: (98, 16)
    mov BYTE PTR coinActive+6, 1
    mov DWORD PTR coinX+24, 98
    mov DWORD PTR coinY+24, 16
    
    ; C7: (115, 18)
    mov BYTE PTR coinActive+7, 1
    mov DWORD PTR coinX+28, 115
    mov DWORD PTR coinY+28, 18
    
    ; C8: (135, 17)
    mov BYTE PTR coinActive+8, 1
    mov DWORD PTR coinX+32, 135
    mov DWORD PTR coinY+32, 17
    
    ; C9: (155, 19)
    mov BYTE PTR coinActive+9, 1
    mov DWORD PTR coinX+36, 155
    mov DWORD PTR coinY+36, 19
    
    ; C10: (173, 17)
    mov BYTE PTR coinActive+10, 1
    mov DWORD PTR coinX+40, 173
    mov DWORD PTR coinY+40, 17
    
    ; C11: (195, 17)
    mov BYTE PTR coinActive+11, 1
    mov DWORD PTR coinX+44, 195
    mov DWORD PTR coinY+44, 17
    
    ret
InitLevel3Coins ENDP

InitLevel3Firebars PROC
    ; Firebar F0: Center (55, 18), radius 4
    mov BYTE PTR firebarActive, 1
    mov DWORD PTR firebarCenterX, 55
    mov DWORD PTR firebarCenterY, 18
    mov DWORD PTR firebarRadius, 4
    mov DWORD PTR firebarAngle, 0
    
    ; Firebar F1: Center (70, 16), radius 5
    mov BYTE PTR firebarActive+1, 1
    mov DWORD PTR firebarCenterX+4, 70
    mov DWORD PTR firebarCenterY+4, 16
    mov DWORD PTR firebarRadius+4, 5
    mov DWORD PTR firebarAngle+4, 0
    
    ; Firebar F2: Center (85, 18), radius 4
    mov BYTE PTR firebarActive+2, 1
    mov DWORD PTR firebarCenterX+8, 85
    mov DWORD PTR firebarCenterY+8, 18
    mov DWORD PTR firebarRadius+8, 4
    mov DWORD PTR firebarAngle+8, 0
    
    ret
InitLevel3Firebars ENDP

InitLevel3MovingPlatforms PROC
    ; Moving Platform P0: X=110, Base Y=20, Range Y=15-23
    mov BYTE PTR level3PlatformMoving, 1
    mov DWORD PTR platformX, 110
    mov DWORD PTR level3PlatformYBase, 20
    mov DWORD PTR platformY, 20
    mov DWORD PTR platformWidth, 8
    mov DWORD PTR level3PlatformPhase, 0
    
    ; Moving Platform P1: X=130, Base Y=18, Range Y=12-20
    mov BYTE PTR level3PlatformMoving+1, 1
    mov DWORD PTR platformX+4, 130
    mov DWORD PTR level3PlatformYBase+4, 18
    mov DWORD PTR platformY+4, 18
    mov DWORD PTR platformWidth+4, 8
    mov DWORD PTR level3PlatformPhase+4, 4  ; Offset phase
    
    ; Moving Platform P2: X=150, Base Y=20, Range Y=14-22
    mov BYTE PTR level3PlatformMoving+2, 1
    mov DWORD PTR platformX+8, 150
    mov DWORD PTR level3PlatformYBase+8, 20
    mov DWORD PTR platformY+8, 20
    mov DWORD PTR platformWidth+8, 8
    mov DWORD PTR level3PlatformPhase+8, 0  ; Back to original
    
    ret
InitLevel3MovingPlatforms ENDP

InitLevel3Lava PROC
    ; Lava Zone 1: X=176-190, Y=23
    mov BYTE PTR lavaActive, 1
    mov DWORD PTR lavaXStart, 176
    mov DWORD PTR lavaXEnd, 190
    mov DWORD PTR lavaY, 23
    
    ; Lava Zone 2: X=200-250 (Boss arena surround)
    mov BYTE PTR lavaActive+1, 1
    mov DWORD PTR lavaXStart+4, 200
    mov DWORD PTR lavaXEnd+4, 250
    mov DWORD PTR lavaY+4, 23
    
    ret
InitLevel3Lava ENDP

InitLevel3Boss PROC
    ; Initialize Bowser
    mov BYTE PTR bowserActive, 1
    mov DWORD PTR bowserX, 235
    mov DWORD PTR bowserY, 17
    mov DWORD PTR bowserVelY, 0
    mov BYTE PTR bowserState, 0
    mov DWORD PTR bowserStateTimer, 0
    mov BYTE PTR bowserDirection, 0  ; Starts facing left
    mov DWORD PTR bowserHP, 5
    
    ret
InitLevel3Boss ENDP

CheckDamagingFloor PROC
    ; Check if Mario is on damaging floor (X=25-60, Y=23)
    mov eax, marioX
    cmp eax, level3WallX
    jl noDamage
    cmp eax, level3RoomEnd
    jge noDamage
    cmp DWORD PTR marioY, 23
    jne noDamage
    
    ; On damaging floor! Take 5 HP damage
    mov eax, marioHP
    sub eax, 5
    mov marioHP, eax
    cmp eax, 0
    jg damageDone
    
    ; Dead from floor damage
dec BYTE PTR lives          ; lose a life
cmp BYTE PTR lives, 0
jle goToGameOverFromFloor

; If lives remain, fully reinitialize the level
call InitializeGame
jmp damageDone

goToGameOverFromFloor:
call ShowGameOver           ; same proc used in StartGameplay

damageDone:

    mov BYTE PTR marioInvincible, 1
    mov DWORD PTR invincibleTimer, 120  ; 2 seconds flash
    
noDamage:
    ret
CheckDamagingFloor ENDP


UpdateFirebars PROC
    push eax
    push ecx
    push esi
    
    mov esi, 0
firebarUpdateLoop:
    cmp esi, MAX_FIREBARS
    jge firebarUpdateDone
    
    cmp BYTE PTR firebarActive[esi], 0
    je nextFirebarUpdate
    
    ; Rotate angle (0-7 eighths of circle)
    mov eax, firebarAngle[esi*4]
    inc eax
    cmp eax, 8
    jl angleValid
    mov eax, 0
angleValid:
    mov firebarAngle[esi*4], eax
    
nextFirebarUpdate:
    inc esi
    jmp firebarUpdateLoop
    
firebarUpdateDone:
    pop esi
    pop ecx
    pop eax
    ret
UpdateFirebars ENDP

CheckFirebarCollision PROC
    push eax
    push ebx
    push ecx
    push edx
    push esi
    
    mov esi, 0
firebarCheckLoop:
    cmp esi, MAX_FIREBARS
    jge firebarCheckDone
    
    cmp BYTE PTR firebarActive[esi], 0
    je nextFirebarCheck
    
    ; Calculate fireball position
    ; X = centerX + radius * cos(angle * ?/4)
    ; Y = centerY + radius * sin(angle * ?/4)
    ; Simplified: use lookup table
    
    mov eax, firebarAngle[esi*4]
    mov ebx, firebarRadius[esi*4]
    
    ; cos table: 8, 6, 0, -6, -8, -6, 0, 6
    ; sin table: 0, 6, 8, 6, 0, -6, -8, -6
    
    cmp eax, 0
    jne cosTab1
    mov ecx, 8
    jmp sinCalc
cosTab1:
    cmp eax, 1
    jne cosTab2
    mov ecx, 6
    jmp sinCalc
cosTab2:
    cmp eax, 2
    jne cosTab3
    mov ecx, 0
    jmp sinCalc
cosTab3:
    mov ecx, -6
    
sinCalc:
    ; Calculate actual fire position and check collision with Mario
    mov edx, firebarCenterX[esi*4]
    add edx, ecx
    
    mov eax, marioX
    sub eax, edx
    jge firebarCheckX
    neg eax
firebarCheckX:
    cmp eax, 2
    jg nextFirebarCheck
    
    ; Y collision (simplified)
    mov eax, marioY
    cmp eax, 10
    jg nextFirebarCheck
    cmp eax, 22
    jl nextFirebarCheck
    
    ; HIT BY FIREBAR
    call TakeDamage
    
nextFirebarCheck:
    inc esi
    jmp firebarCheckLoop
    
firebarCheckDone:
    pop esi
    pop edx
    pop ecx
    pop ebx
    pop eax
    ret
CheckFirebarCollision ENDP

UpdateMovingPlatforms PROC
    push eax
    push ebx
    push ecx
    push esi
    
    mov esi, 0
movPlatLoop:
    cmp esi, MAX_PLATFORMS
    jge movPlatDone
    
    cmp BYTE PTR level3PlatformMoving[esi], 0
    je nextMovPlat
    
    mov eax, level3PlatformPhase[esi*4]
    mov ebx, level3PlatformYBase[esi*4]
    mov ecx, eax
    
    ; Sine wave motion
    ; phase 0-3: down (Y decreases)
    ; phase 4-7: up (Y increases)
    cmp eax, 4
    jge upPhase
    
    ; DOWN: Y = base - phase
    mov eax, 20
    sub eax, ecx
    mov platformY[esi*4], eax
    jmp nextMovPlat
    
upPhase:
    ; UP: Y = base - (8-phase)
    mov eax, 8
    sub eax, ecx
    neg eax
    add eax, 20
    mov platformY[esi*4], eax
    
nextMovPlat:
    inc esi
    jmp movPlatLoop
    
movPlatDone:
    pop esi
    pop ecx
    pop ebx
    pop eax
    ret
UpdateMovingPlatforms ENDP

UpdateBowser PROC
    ; Boss AI state machine
    push eax
    push ebx
    push edx
    
    cmp BYTE PTR bowserActive, 0
    je bowserSkip
    
    inc DWORD PTR bowserStateTimer
    
    ; Check if near Mario
    mov eax, marioX
    mov ebx, bowserX
    sub eax, ebx
    jge bowserDistPos
    neg eax
bowserDistPos:
    
    ; Every 8 frames, decide action
    cmp DWORD PTR bowserStateTimer, 8
    jl bowserPhysics
    
    mov DWORD PTR bowserStateTimer, 0
    
    ; Distance-based behavior
    cmp eax, 20
    jg bowserApproach
    
    ; Close to Mario - attack
    mov BYTE PTR bowserState, 3  ; Breathe
    
    ; Shoot fireballs
    call BowserShootFireballs
    jmp bowserPhysics
    
bowserApproach:
    mov BYTE PTR bowserState, 0
    
bowserPhysics:
    ; Apply gravity to Bowser
    mov eax, bowserVelY
    inc eax
    mov bowserVelY, eax
    
    mov ebx, bowserY
    add ebx, eax
    mov bowserY, ebx
    
    ; Snap to ground if too low
    cmp DWORD PTR bowserY, 20
    jle bowserSkip
    mov DWORD PTR bowserY, 17
    mov DWORD PTR bowserVelY, 0
    
bowserSkip:
    pop edx
    pop ebx
    pop eax
    ret
UpdateBowser ENDP

BowserShootFireballs PROC
    ; Shoot 3 fireballs from Bowser
    push eax
    push ecx
    push esi
    
    ; Find empty fireball slots
    mov esi, 0
    mov ecx, 0
shootLoop:
    cmp esi, MAX_FIREBALLS
    jge shootDone
    cmp BYTE PTR fireballActive[esi], 0
    jne nextShootSlot
    
    cmp ecx, 3
    jge shootDone
    
    mov BYTE PTR fireballActive[esi], 1
    mov DWORD PTR fireballX[esi*4], 235  ; Bowser X
    mov DWORD PTR fireballY[esi*4], 15   ; Bowser Y - 2
    
    ; Set velocities based on angle
    cmp ecx, 0
    jne shootAngle1
    mov DWORD PTR fireballVelX[esi*4], -1  ; Left
    mov DWORD PTR fireballVelY[esi*4], 1   ; Down
    jmp shootNext
    
shootAngle1:
    cmp ecx, 1
    jne shootAngle2
    mov DWORD PTR fireballVelX[esi*4], 0   ; Straight
    mov DWORD PTR fireballVelY[esi*4], 1   ; Down
    jmp shootNext
    
shootAngle2:
    mov DWORD PTR fireballVelX[esi*4], 1   ; Right
    mov DWORD PTR fireballVelY[esi*4], 1   ; Down
    
shootNext:
    mov BYTE PTR fireballOwner[esi], 1  ; Owner = Bowser
    inc ecx
    
nextShootSlot:
    inc esi
    jmp shootLoop
    
shootDone:
    pop esi
    pop ecx
    pop eax
    ret
BowserShootFireballs ENDP

UpdateFireballs PROC
    push eax
    push ecx
    push esi
    
    mov esi, 0
fireballMoveLoop:
    cmp esi, MAX_FIREBALLS
    jge fireballMoveDone
    
    cmp BYTE PTR fireballActive[esi], 0
    je nextFireballMove
    
    ; Update position
    mov eax, fireballX[esi*4]
    add eax, fireballVelX[esi*4]
    mov fireballX[esi*4], eax
    
    mov eax, fireballY[esi*4]
    add eax, fireballVelY[esi*4]
    mov fireballY[esi*4], eax
    
    ; Check if off-screen
    cmp eax, 0
    jl deactivateFireball
    cmp eax, 25
    jg deactivateFireball
    cmp DWORD PTR fireballX[esi*4], 0
    jl deactivateFireball
    cmp DWORD PTR fireballX[esi*4], LEVEL_WIDTH
    jg deactivateFireball
    
    jmp nextFireballMove
    
deactivateFireball:
    mov BYTE PTR fireballActive[esi], 0
    
nextFireballMove:
    inc esi
    jmp fireballMoveLoop
    
fireballMoveDone:
    pop esi
    pop ecx
    pop eax
    ret
UpdateFireballs ENDP

CheckFireballCollision PROC
    ; Check Mario hit by fireball
    push eax
    push ebx
    push ecx
    push esi
    
    mov esi, 0
fireballCollLoop:
    cmp esi, MAX_FIREBALLS
    jge fireballCollDone
    
    cmp BYTE PTR fireballActive[esi], 0
    je nextFireballColl
    
    cmp BYTE PTR fireballOwner[esi], 1  ; From Bowser?
    jne nextFireballColl
    
    mov eax, marioX
    mov ebx, fireballX[esi*4]
    sub eax, ebx
    jge fireballDx
    neg eax
fireballDx:
    cmp eax, 2
    jg nextFireballColl
    
    mov eax, marioY
    mov ebx, fireballY[esi*4]
    sub eax, ebx
    jge fireballDy
    neg eax
fireballDy:
    cmp eax, 2
    jg nextFireballColl
    
    ; HIT BY FIREBALL
    mov BYTE PTR fireballActive[esi], 0
    call TakeDamage
    
nextFireballColl:
    inc esi
    jmp fireballCollLoop
    
fireballCollDone:
    pop esi
    pop ecx
    pop ebx
    pop eax
    ret
CheckFireballCollision ENDP

CheckBowserCollision PROC
    push eax
    
    ; Mario vs Bowser collision
    mov eax, marioX
    cmp eax, 232
    jl bowserCollDone
    cmp eax, 238
    jg bowserCollDone
    
    ; Contact with Bowser
    call TakeDamage
    
bowserCollDone:
    pop eax
    ret
CheckBowserCollision ENDP

CheckAxeCollision PROC
    push eax
    
    ; Check if Mario reached the axe
    mov eax, marioX
    cmp eax, 238
    jl axeCheckDone
    cmp eax, 242
    jg axeCheckDone
    
    cmp DWORD PTR marioY, 18
    jne axeCheckDone
    
    ; AXE REACHED - Bowser falls!
    mov BYTE PTR bowserActive, 0
    mov BYTE PTR levelComplete, 1
    
axeCheckDone:
    pop eax
    ret
CheckAxeCollision ENDP

DrawLevel3Background PROC
    push eax
    
    ; Castle theme: Dark gray background
    mov eax, colorDarkGray + (colorBlack * 16)
    call SetTextColor
    
    ; Draw simple castle background
    mov dl, 0
    mov dh, 0
    call Gotoxy
    
    pop eax
    ret
DrawLevel3Background ENDP


DrawLevel3Terrain PROC
    ; Castle wall color (dark gray)
    mov eax, colorDarkGray + (colorBlack * 16)
    call SetTextColor
    
    ; Draw wall blocks (already in terrain array)
    call DrawTerrain
    
    ; Draw damaging floor INSIDE fortress (X=25-60, Y=23)
    mov eax, colorRed + (colorBlack * 16)
    call SetTextColor
    mov ecx, level3RoomEnd
    sub ecx, level3WallX
    mov eax, level3WallX
floorLoop:
    sub eax, cameraX
    cmp eax, 0
    jl nextFloor
    cmp eax, SCREEN_WIDTH
    jge nextFloor
    
    mov dl, al
    mov dh, 23
    call Gotoxy
    mov al, '~'
    call WriteChar
    
nextFloor:
    inc eax
    loop floorLoop
    
    ; Draw platforms explicitly (brown)
    mov eax, colorBrown + (colorBlack * 16)
    call SetTextColor
    
    ; Platform 1
    mov eax, level3Plat1X
    sub eax, cameraX
    cmp eax, 0
    jl skipPlat1
    cmp eax, SCREEN_WIDTH
    jge skipPlat1
    mov dl, al
    mov dh, BYTE PTR level3Plat1Y
    call Gotoxy
    mov ecx, 9
plat1Loop:
    mov al, '='
    call WriteChar
    loop plat1Loop
    
skipPlat1:
    ; Platform 2 & 3 (similar pattern)
    ; ... [add similar for plat2/plat3]
    
    ret
DrawLevel3Terrain ENDP




FlagpoleSequence3 PROC
    ; Level complete - Bowser defeated!
    call Clrscr
    mov eax, colorYellow + (colorBlack * 16)
    call SetTextColor
    mov dl, 30
    mov dh, 10
    call Gotoxy
    mov edx, OFFSET level3Title
    call WriteString
    
    mov dl, 25
    mov dh, 15
    call Gotoxy
    mov eax, colorGreen + (colorBlack * 16)
    call SetTextColor
    mov edx, OFFSET bossWarning
    call WriteString
    
    mov dl, 30
    mov dh, 20
    call Gotoxy
    mov eax, colorWhite + (colorBlack * 16)
    call SetTextColor
    mov al, 'P'
    call WriteChar
    mov al, 'R'
    call WriteChar
    mov al, 'I'
    call WriteChar
    mov al, 'N'
    call WriteChar
    mov al, 'C'
    call WriteChar
    mov al, 'E'
    call WriteChar
    mov al, 'S'
    call WriteChar
    mov al, 'S'
    call WriteChar
    mov al, ' '
    call WriteChar
    mov al, 'R'
    call WriteChar
    mov al, 'E'
    call WriteChar
    mov al, 'S'
    call WriteChar
    mov al, 'C'
    call WriteChar
    mov al, 'U'
    call WriteChar
    mov al, 'E'
    call WriteChar
    mov al, 'D'
    call WriteChar
    mov al, '!'
    call WriteChar
    
    call ReadChar
    ret
FlagpoleSequence3 ENDP
DrawBowser PROC
    ; Draw Bowser at his current position
    ; Input: level3BowserX, level3BowserY (world coordinates)
    ; Uses cameraX to convert to screen coordinates
    
    push eax
    push edx
    
    ; Set color to RED
    mov eax, colorRed + (colorBlack * 16)
    call SetTextColor
    
    ; Get screen X = worldX - cameraX
    mov eax, dword ptr level3BowserX
    sub eax, dword ptr cameraX
    
    ; Bounds check: only draw if on screen (0-79)
    cmp eax, 0
    jl bowser_draw_done
    cmp eax, 80
    jge bowser_draw_done
    
    ; Move cursor to (X, Y)
    mov dl, al              ; X coordinate
    mov dh, byte ptr level3BowserY  ; Y coordinate
    call Gotoxy
    
    ; Draw 'K' for Bowser (King)
    mov al, 'K'
    call WriteChar
    
bowser_draw_done:
    pop edx
    pop eax
    ret
DrawBowser ENDP



DrawFireballs PROC
    ; Draw all active fireballs
    ; Iterates through level3FireballActive array and draws each one
    
    push eax
    push ecx
    push edx
    push esi
    
    ; Set color to YELLOW
    mov eax, colorYellow + (colorBlack * 16)
    call SetTextColor
    
    ; Loop through all 10 fireballs
    mov ecx, 0
fb_draw_loop:
    cmp ecx, 10
    jge fb_draw_done
    
    ; Check if this fireball is active
    cmp dword ptr level3FireballActive[ecx*4], 0
    je fb_draw_next
    
    ; Get screen X = worldX - cameraX
    mov eax, dword ptr level3FireballX[ecx*4]
    sub eax, dword ptr cameraX
    
    ; Bounds check
    cmp eax, 0
    jl fb_draw_next
    cmp eax, 80
    jge fb_draw_next
    
    ; Move cursor
    mov dl, al              ; X coordinate
    mov dh, byte ptr level3FireballY[ecx*4]  ; Y coordinate
    call Gotoxy
    
    ; Draw 'o' for fireball
    mov al, 'o'
    call WriteChar
    
fb_draw_next:
    inc ecx
    jmp fb_draw_loop
    
fb_draw_done:
    pop esi
    pop edx
    pop ecx
    pop eax
    ret
DrawFireballs ENDP


DrawFirebars PROC
    ; Draw 3 rotating firebars
    ; Each rotates through 8 angles, drawing at different positions
    
    push eax
    push ecx
    push edx
    push esi
    
    ; Set color to RED
    mov eax, colorRed + (colorBlack * 16)
    call SetTextColor
    
    ; Loop through 3 firebars
    mov ecx, 0
firebar_draw_loop:
    cmp ecx, 3
    jge firebar_draw_done
    
    ; Get center, radius, angle
    mov eax, dword ptr level3FirebarCenterX[ecx*4]
    mov edx, dword ptr level3FirebarRadius[ecx*4]
    mov esi, dword ptr level3FirebarAngle[ecx*4]
    
    ; Calculate position based on 8-direction angle
    ; Simplified: just offset by radius based on angle
    cmp esi, 0
    jne fb_d_1
    add eax, edx        ; Angle 0 = East
    jmp fb_d_draw
    
fb_d_1:
    cmp esi, 1
    jne fb_d_2
    add eax, edx        ; Angle 1 = SE (approximate)
    jmp fb_d_draw
    
fb_d_2:
    cmp esi, 2
    jne fb_d_3
    ; Angle 2 = South (no X change)
    jmp fb_d_draw
    
fb_d_3:
    cmp esi, 3
    jne fb_d_4
    sub eax, edx        ; Angle 3 = SW
    jmp fb_d_draw
    
fb_d_4:
    cmp esi, 4
    jne fb_d_5
    sub eax, edx        ; Angle 4 = West
    jmp fb_d_draw
    
fb_d_5:
    cmp esi, 5
    jne fb_d_6
    sub eax, edx        ; Angle 5 = NW
    jmp fb_d_draw
    
fb_d_6:
    cmp esi, 6
    jne fb_d_7
    ; Angle 6 = North (no X change)
    jmp fb_d_draw
    
fb_d_7:
    add eax, edx        ; Angle 7 = NE
    
fb_d_draw:
    ; Now EAX has X position, calculate screen X
    mov esi, eax
    sub esi, dword ptr cameraX
    
    ; Bounds check
    cmp esi, 0
    jl fb_d_next
    cmp esi, 80
    jge fb_d_next
    
    ; Move cursor
    mov dl, al         ; Screen X
    mov dh, byte ptr level3FirebarCenterY[ecx*4]  ; Center Y
    call Gotoxy
    
    ; Draw '*' for firebar
    mov al, '*'
    call WriteChar
    
fb_d_next:
    inc ecx
    jmp firebar_draw_loop
    
firebar_draw_done:
    pop esi
    pop edx
    pop ecx
    pop eax
    ret
DrawFirebars ENDP



DrawLava PROC
    ; Draw 2 lava zones
    ; Lava1: X 176-190, Y 23
    ; Lava2: X 200-250, Y 23
    
    push eax
    push ecx
    push edx
    push esi
    
    ; Set color to RED/ORANGE (lava color)
    mov eax, colorLavaPit + (colorBlack * 16)
    call SetTextColor
    
    ; Loop through 2 lava zones
    mov ecx, 0
lava_draw_loop:
    cmp ecx, 2
    jge lava_draw_done
    
    ; Get lava zone bounds
    mov eax, dword ptr level3LavaXStart[ecx*4]
    mov edx, dword ptr level3LavaXEnd[ecx*4]
    mov esi, dword ptr level3LavaY[ecx*4]
    
    ; Draw each X position in lava zone
lava_draw_x:
    cmp eax, edx
    jge lava_draw_next
    
    ; Calculate screen X
    mov ebx, eax
    sub ebx, dword ptr cameraX
    
    ; Bounds check
    cmp ebx, 0
    jl lava_draw_inc
    cmp ebx, 80
    jge lava_draw_inc
    
    ; Move cursor to (screenX, Y)
    mov dl, bl
    mov dh, al
    call Gotoxy
    
    ; Draw '~' for lava
    mov al, '~'
    call WriteChar
    
lava_draw_inc:
    inc eax
    jmp lava_draw_x
    
lava_draw_next:
    inc ecx
    jmp lava_draw_loop
    
lava_draw_done:
    pop esi
    pop edx
    pop ecx
    pop eax
    ret
DrawLava ENDP

; Ask player for name, store it in playerName, length in playerNameLen
PROMPT_PLAYER_NAME MACRO
    push edx
    push ecx

    ; print prompt
    call Crlf 
    mov edx, OFFSET namePrompt
    call WriteString

    ; read name string
    mov edx, OFFSET playerName
    mov ecx, MAX_NAME_LEN       ; max chars to read
    call ReadString             ; EAX = chars read [web:168][web:173]
    mov playerNameLen, eax

    pop ecx
    pop edx
ENDM


SAVE_SCORE_RECORD MACRO
    LOCAL afterOpen

    push eax
    push ecx
    push edx

    mov edx, OFFSET scoreFileName
    call CreateOutputFile
    mov scoreFileHandle, eax
    cmp eax, INVALID_HANDLE_VALUE
    je afterOpen

    ; name block
    mov eax, scoreFileHandle
    mov edx, OFFSET playerName
    mov ecx, MAX_NAME_LEN+1
    call WriteToFile

    ; *** write score (use existing score variable) ***
    mov eax, scoreFileHandle
    mov edx, OFFSET score      ; <?? was currentScore
    mov ecx, 4
    call WriteToFile

    ; write level
    mov eax, scoreFileHandle
    mov edx, OFFSET currentLevel
    mov ecx, 4
    call WriteToFile

    mov eax, scoreFileHandle
    call CloseFile

afterOpen:
    pop edx
    pop ecx
    pop eax
ENDM


AskPlayerName PROC
    PROMPT_PLAYER_NAME
    ret
AskPlayerName ENDP

SaveScoreToFile PROC
    SAVE_SCORE_RECORD
    ret
SaveScoreToFile ENDP

ShowHighScores PROC
    push eax
    push ecx
    push edx

    ; try to open scores.dat
    mov edx, OFFSET scoreFileName
    call OpenInputFile           ; EDX = filename, EAX = handle or INVALID
    cmp eax, INVALID_HANDLE_VALUE
    je noFile

    mov scoreFileHandle, eax

    ; --- read name block ---
    mov eax, scoreFileHandle
    mov edx, OFFSET playerName
    mov ecx, MAX_NAME_LEN+1
    call ReadFromFile            ; fills playerName buffer

    ; force zero?termination
    mov BYTE PTR playerName[MAX_NAME_LEN], 0

    ; --- read score ---
    mov eax, scoreFileHandle
    mov edx, OFFSET savedScore
    mov ecx, 4
    call ReadFromFile

    ; --- read level ---
    mov eax, scoreFileHandle
    mov edx, OFFSET savedLevel
    mov ecx, 4
    call ReadFromFile

    ; close file
    mov eax, scoreFileHandle
    call CloseFile

    ; ---- display on screen ----
    call Crlf
    mov edx, OFFSET scoreHeaderMsg
    call WriteString
    call Crlf

    ; Name
    mov edx, OFFSET labelNameMsg
    call WriteString
    mov edx, OFFSET playerName
    call WriteString
    call Crlf

    ; Score
    mov edx, OFFSET labelScoreMsg
    call WriteString
    mov eax, savedScore
    call WriteDec
    call Crlf

    ; Level
    mov edx, OFFSET labelLevelMsg
    call WriteString
    mov eax, savedLevel
    call WriteDec
    call Crlf

    jmp done

noFile:
    ; no scores.dat yet
    call Crlf
    mov edx, OFFSET noScoreMsg
    call WriteString
    call Crlf

done:
    pop edx
    pop ecx
    pop eax
    ret
ShowHighScores ENDP
CheckLPowerupCollision PROC
    push eax
    push ecx
    push edx
    push esi

    mov ecx, 0
LCollLoop:
    cmp ecx, MAX_LPOWERUPS
    jge LCollDone

    cmp BYTE PTR lPowerupActive[ecx], 0
    je LNext

    ; simple tile collision: Mario on same cell
    mov eax, marioX
    cmp eax, lPowerupX[ecx*4]
    jne LNext

    mov eax, marioY
    cmp eax, lPowerupY[ecx*4]
    jne LNext

    ; COLLISION ? give 1 extra life
    inc lives                        ; your existing lives variable
    mov BYTE PTR lPowerupActive[ecx], 0   ; remove L from map

LNext:
    inc ecx
    jmp LCollLoop

LCollDone:
    pop esi
    pop edx
    pop ecx
    pop eax
    ret
CheckLPowerupCollision ENDP

DrawLPowerups PROC
    push eax
    push ecx
    push edx
    push esi

    ; light green on black
    mov eax, colorLightGreen + (colorBlack * 16)
    call SetTextColor

    mov ecx, 0
LDrawLoop:
    cmp ecx, MAX_LPOWERUPS
    jge LDrawDone

    cmp BYTE PTR lPowerupActive[ecx], 0
    je LDrawNext

    ; world X -> screen X
    mov eax, lPowerupX[ecx*4]
    sub eax, cameraX
    cmp eax, 0
    jl LDrawNext
    cmp eax, 80
    jge LDrawNext

    mov dl, al
    mov dh, BYTE PTR lPowerupY[ecx*4]
    call Gotoxy

    mov al, 'L'
    call WriteChar

LDrawNext:
    inc ecx
    jmp LDrawLoop

LDrawDone:
    pop esi
    pop edx
    pop ecx
    pop eax
    ret
DrawLPowerups ENDP
DrawMegaCoin PROC
    push eax
    push ecx
    push edx

    cmp megaCoinActive, 0
    je DMCDone

    ; gold/yellow color
    mov eax, colorYellow + (colorBlack * 16)
    call SetTextColor

    ; center world X -> screen X
    mov eax, megaCoinX
    sub eax, cameraX
    cmp eax, -2
    jl DMCDone
    cmp eax, 82
    jge DMCDone

    ; center coordinates
    mov dl, al                      ; screen X of center
    mov dh, BYTE PTR megaCoinY      ; Y

    ; draw a 3x3 block of 'O' (approx 5x area vs 1 tile)
    ; row -1
    mov al, 'O'
    push dx
    dec dh
    dec dl
    call Gotoxy
    call WriteChar
    inc dl
    call Gotoxy
    call WriteChar
    inc dl
    call Gotoxy
    call WriteChar
    pop dx

    ; row 0
    push dx
    mov dl, dl                      ; same center row
    dec dl
    call Gotoxy
    call WriteChar
    inc dl
    call Gotoxy
    call WriteChar
    inc dl
    call Gotoxy
    call WriteChar
    pop dx

    ; row +1
    push dx
    inc dh
    dec dl
    call Gotoxy
    call WriteChar
    inc dl
    call Gotoxy
    call WriteChar
    inc dl
    call Gotoxy
    call WriteChar
    pop dx

DMCDone:
    pop edx
    pop ecx
    pop eax
    ret
DrawMegaCoin ENDP

CheckMegaCoinCollision PROC
    push eax

    cmp megaCoinActive, 0
    je CMCDone

    ; simple: Mario on same center tile
    mov eax, marioX
    cmp eax, megaCoinX
    jne CMCDone

    mov eax, marioY
    cmp eax, megaCoinY
    jne CMCDone

    ; HIT ? add 10000 score, deactivate
    mov eax, score
    add eax, 10000
    mov score, eax

    mov megaCoinActive, 0

CMCDone:
    pop eax
    ret
CheckMegaCoinCollision ENDP
CheckTurboCollision PROC
    push eax
    push ecx

    mov ecx, 0
CTLoop:
    cmp ecx, MAX_TURBOSTARS
    jge CTDone

    cmp BYTE PTR turboStarActive[ecx], 0
    je CTNext

    mov eax, marioX
    cmp eax, turboStarX[ecx*4]
    jne CTNext

    mov eax, marioY
    cmp eax, turboStarY[ecx*4]
    jne CTNext

    ; collision ? activate turbo
    mov turboStarActive[ecx], 0
    mov turboActive, 1
    mov turboTimer, TURBO_DURATION
    mov speedMultiplier, 450       ; 2.50x speed while turbo

CTNext:
    inc ecx
    jmp CTLoop

CTDone:
    pop ecx
    pop eax
    ret
CheckTurboCollision ENDP
UpdateTurbo PROC
    cmp turboActive, 1
    jne UTDone

    cmp turboTimer, 0
    jle TurboOff

    dec turboTimer
    jmp UTDone

TurboOff:
    mov turboActive, 0
    mov speedMultiplier, 125      ; back to normal +25% speed

UTDone:
    ret
UpdateTurbo ENDP
CheckLavaGeneric PROC
    ; If Mario stands on any active lava zone, apply full death logic
    push eax
    push ebx
    push ecx
    push esi

    mov ecx, 0
CL_Loop:
    cmp ecx, MAX_LAVA_ZONES
    jge CL_Done

    cmp BYTE PTR lavaActive[ecx], 0
    je CL_Next

    mov esi, ecx
    shl esi, 2              ; index * 4 for DWORD arrays

    ; check Y row first
    mov eax, lavaY[esi]
    cmp eax, marioY
    jne CL_Next

    ; check X between start and end (inclusive)
    mov eax, lavaXStart[esi]
    mov ebx, lavaXEnd[esi]
    cmp marioX, eax
    jl CL_Next
    cmp marioX, ebx
    jg CL_Next

    ; --- Mario is on lava: instant death ---
    mov eax, marioHP
    sub eax, 999
    mov marioHP, eax

    dec BYTE PTR lives
    cmp BYTE PTR lives, 0
    jle CL_GameOver

    ; lives remain -> restart level
    call InitializeGame
    jmp CL_Done

CL_GameOver:
    call ShowGameOver
    jmp CL_Done

CL_Next:
    inc ecx
    jmp CL_Loop

CL_Done:
    pop esi
    pop ecx
    pop ebx
    pop eax
    ret
CheckLavaGeneric ENDP
DrawLavaGeneric PROC
    ; Draw all active lava zones using lavaActive / lavaXStart / lavaXEnd / lavaY
    push eax
    push ebx
    push ecx
    push edx
    push esi

    ; red on black (same as colorLavaPit)
    mov eax, colorRed + (colorBlack * 16)
    call SetTextColor

    mov ecx, 0              ; lava index
LavaDrawLoop:
    cmp ecx, MAX_LAVA_ZONES
    jge LavaDrawDone

    cmp BYTE PTR lavaActive[ecx], 0
    je LavaNext

    mov esi, ecx
    shl esi, 2              ; index * 4 for DWORD arrays

    mov eax, lavaXStart[esi]    ; world X start
    mov edx, lavaXEnd[esi]      ; world X end
    mov bl, BYTE PTR lavaY[esi] ; Y row

LavaDrawX:
    cmp eax, edx
    jg LavaNext

    ; convert world X -> screen X = eax - cameraX
    mov ebx, eax
    sub ebx, cameraX
    cmp ebx, 0
    jl LavaIncX
    cmp ebx, SCREEN_WIDTH
    jge LavaIncX

    ; DL = screen X, DH = Y row
    ; DL = screen X, DH = Y row
    mov dl, bl                    ; screen X (0..79)
    mov dh, BYTE PTR lavaY[esi]   ; Y row from lava array

    call Gotoxy
    mov al, '~'
    call WriteChar

LavaIncX:
    inc eax
    jmp LavaDrawX

LavaNext:
    inc ecx
    jmp LavaDrawLoop

LavaDrawDone:
    pop esi
    pop edx
    pop ecx
    pop ebx
    pop eax
    ret
DrawLavaGeneric ENDP



DrawTurboStars PROC
    push eax
    push ecx
    push edx
    push esi

    mov eax, colorBlue + (colorBlack * 16)
    call SetTextColor

    mov ecx, 0
DTLoop:
    cmp ecx, MAX_TURBOSTARS
    jge DTDone

    cmp BYTE PTR turboStarActive[ecx], 0
    je DTNext

    mov eax, turboStarX[ecx*4]
    sub eax, cameraX
    cmp eax, 0
    jl DTNext
    cmp eax, 80
    jge DTNext

    mov dl, al
    mov dh, BYTE PTR turboStarY[ecx*4]
    call Gotoxy

    mov al, '*'
    call WriteChar

DTNext:
    inc ecx
    jmp DTLoop

DTDone:
    pop esi
    pop edx
    pop ecx
    pop eax
    ret
DrawTurboStars ENDP

L2_UpdateBoss PROC
    push eax
    push ebx
    push ecx
    push esi

    cmp DWORD PTR currentLevel, 2
    jne UB_Done
    cmp BYTE PTR L2BossActive, 1
    jne UB_Done

    ; --- MOVEMENT: every 2 frames instead of 4 (faster) ---
    mov eax, frameCounter
    and eax, 1                ; move every other frame
    cmp eax, 0
    jne UB_SkipMove

    ; distance to Mario
    mov eax, L2BossX
    mov ebx, marioX
    sub eax, ebx              ; eax = bossX - marioX

    ; if distance > 2, move toward Mario; else don't move (avoids jitter)
    cmp eax, 2
    jg UB_MoveLeft            ; boss is 3+ tiles right of Mario
    cmp eax, -2
    jl UB_MoveRight           ; boss is 3+ tiles left of Mario
    jmp UB_SkipMove           ; within 2 tiles: don't move

UB_MoveLeft:
    ; check left boundary
    mov eax, L2BossX
    cmp eax, 5                ; don't go below X=5
    jle UB_SkipMove
    dec DWORD PTR L2BossX
    mov BYTE PTR L2BossDirection, 0
    jmp UB_SkipMove

UB_MoveRight:
    ; check right boundary
    mov eax, L2BossX
    cmp eax, LEVEL_WIDTH - 5   ; don't go past X=195
    jge UB_SkipMove
    inc DWORD PTR L2BossX
    mov BYTE PTR L2BossDirection, 1

UB_SkipMove:
    ; --- SHOOTING: every 40 frames ---
    mov eax, frameCounter
    mov ebx, 40
    cdq
    div ebx                   ; EDX = frameCounter % 40
    cmp edx, 0
    jne UB_Done

    ; find free fire slot
    mov ecx, 0
UB_FindSlot:
    cmp ecx, L2_MAX_FIREBALLS   ; use correct constant name
    jge UB_Done
    cmp BYTE PTR L2FireActive[ecx], 0
    je UB_UseSlot
    inc ecx
    jmp UB_FindSlot

UB_UseSlot:
    mov BYTE PTR L2FireActive[ecx], 1
    mov esi, ecx
    shl esi, 2

    mov eax, L2BossX
    mov L2FireX[esi], eax
    mov eax, L2BossY
    mov L2FireY[esi], eax

    ; velocity: toward Mario
    mov eax, L2BossX
    cmp eax, marioX
    jg UB_FireLeft
    mov DWORD PTR L2FireVelX[esi], 1     ; shoot right
    jmp UB_Done

UB_FireLeft:
    mov DWORD PTR L2FireVelX[esi], -1    ; shoot left

UB_Done:
    pop esi
    pop ecx
    pop ebx
    pop eax
    ret
L2_UpdateBoss ENDP

L2_DrawBossFireballs PROC
    push eax
    push ebx
    push ecx
    push edx
    push esi

    mov eax, colorRed + (colorBlack * 16)
    call SetTextColor

    mov ecx, 0
DF_Loop:
    cmp ecx, L2_MAX_FIREBALLS
    jge DF_Done

    cmp BYTE PTR L2FireActive[ecx], 0
    je DF_Next

    mov esi, ecx
    shl esi, 2

    mov eax, L2FireX[esi]
    sub eax, cameraX
    cmp eax, 0
    jl DF_Next
    cmp eax, SCREEN_WIDTH
    jge DF_Next

    mov dl, al
    mov dh, BYTE PTR L2FireY[esi]
    call Gotoxy

    mov al, '/'
    call WriteChar

DF_Next:
    inc ecx
    jmp DF_Loop

DF_Done:
    pop esi
    pop edx
    pop ecx
    pop ebx
    pop eax
    ret
L2_DrawBossFireballs ENDP

L2_UpdateBossFireballs PROC
    push eax
    push ebx
    push ecx
    push edx
    push esi

    ; only run in level 2
    cmp DWORD PTR currentLevel, 2
    jne UF_Done

    mov ecx, 0
UF_Loop:
    cmp ecx, L2_MAX_FIREBALLS
    jge UF_Done

    cmp BYTE PTR L2FireActive[ecx], 0
    je UF_Next

    mov esi, ecx
    shl esi, 2                   ; index * 4 for DWORD arrays

    ; move horizontally: X += velX
    mov eax, L2FireX[esi]
    mov edx, L2FireVelX[esi]
    add eax, edx
    mov L2FireX[esi], eax

    ; deactivate if off the level
    cmp eax, 0
    jl UF_Kill
    cmp eax, LEVEL_WIDTH
    jg UF_Kill

    ; --- collision with Mario ---
    ; |fireX - marioX| <= 1
    mov ebx, eax                 ; ebx = fireX
    mov eax, marioX
    sub eax, ebx                 ; eax = marioX - fireX
    jge UF_absdx
    neg eax
UF_absdx:
    cmp eax, 1
    jg UF_NoHit                  ; too far horizontally

    ; same row
    mov eax, L2FireY[esi]
    cmp eax, marioY
    jne UF_NoHit

    ; hit Mario: damage and kill fireball
    mov eax, marioHP
    sub eax, 20                  ; 20 HP damage per hit
    mov marioHP, eax
    mov BYTE PTR L2FireActive[ecx], 0

UF_NoHit:
    jmp UF_Next

UF_Kill:
    mov BYTE PTR L2FireActive[ecx], 0

UF_Next:
    inc ecx
    jmp UF_Loop

UF_Done:
    pop esi
    pop edx
    pop ecx
    pop ebx
    pop eax
    ret
L2_UpdateBossFireballs ENDP


CheckPrincessCollision PROC
    mov eax, marioX
    cmp eax, princessX
    jne noRescue
    mov eax, marioY
    cmp eax, princessY
    jne noRescue
    
    ; Rescue success!
    mov BYTE PTR levelComplete, 1
    add DWORD PTR score, 5000   ; Bonus points
    
noRescue:
    ret
CheckPrincessCollision ENDP

DrawPrincess PROC
    cmp BYTE PTR princessActive, 0
    je noPrincess
    mov eax, princessX
    sub eax, cameraX
    cmp eax, 0
    jl noPrincess
    cmp eax, SCREEN_WIDTH
    jge noPrincess
    
    mov eax, colorYellow + (colorBlack * 16)
    call SetTextColor
    mov dl, al
    mov dh, BYTE PTR princessY
    call Gotoxy
    mov al, 'q'
    call WriteChar
    
noPrincess:
    ret
DrawPrincess ENDP
L2_DrawBoss PROC
    push eax
    push ebx
    push edx

    cmp BYTE PTR L2BossActive, 1
    jne DB_Done

    mov eax, L2BossX
    sub eax, cameraX
    cmp eax, 0
    jl DB_Done
    cmp eax, SCREEN_WIDTH
    jge DB_Done

    mov dl, al
    mov dh, BYTE PTR L2BossY
    call Gotoxy

    mov eax, colorRed + (colorBlack * 16)
    call SetTextColor

    mov al, 'B'
    call WriteChar

DB_Done:
    pop edx
    pop ebx
    pop eax
    ret
L2_DrawBoss ENDP
L2_CheckBossCollision PROC
    push eax
    push ebx

    ; only in level 2 and if boss alive
    cmp DWORD PTR currentLevel, 2
    jne BC_Done
    cmp BYTE PTR L2BossActive, 1
    jne BC_Done

    ; horizontal distance |marioX - bossX| <= 1
    mov eax, marioX
    mov ebx, L2BossX
    sub eax, ebx
    jge BC_absdx
    neg eax
BC_absdx:
    cmp eax, 1
    jg BC_Done       ; too far horizontally -> no collision

    ; vertical distance |marioY - bossY| <= 1  (same row or 1 tile off)
    mov eax, marioY
    mov ebx, L2BossY
    sub eax, ebx
    jge BC_absdy
    neg eax
BC_absdy:
    cmp eax, 1
    jg BC_Done       ; too far vertically -> no collision

    ; ===== ANY HIT DAMAGES BOSS =====
    dec DWORD PTR L2BossHP
    cmp DWORD PTR L2BossHP, 0
    jg BC_StillAlive

    ; boss dead
    mov BYTE PTR L2BossActive, 2
    mov BYTE PTR L2BossDefeated, 1
    jmp BC_Done

BC_StillAlive:
    ; If Mario is clearly above and falling, treat as stomp: bounce him.
    mov eax, L2BossY
    sub eax, marioY          ; bossY - marioY
    cmp eax, 1
    jl BC_NoBounce
    cmp eax, 3
    jg BC_NoBounce
    cmp DWORD PTR marioVelY, 0
    jle BC_NoBounce

    mov BYTE PTR marioJumping, 1
    mov DWORD PTR marioVelY, -4

BC_NoBounce:
    ; optional: if you still want Mario to take damage on side hits,
    ; keep this call; otherwise comment it out.
    ;call TakeDamage

BC_Done:
    pop ebx
    pop eax
    ret
L2_CheckBossCollision ENDP


ShowPrincessOrRetry PROC
    push eax
    push edx

    call Clrscr

    ; if boss defeated -> princess rescued, else try again
    cmp BYTE PTR L2BossDefeated, 1
    jne spr_retry

    ; princess rescued
    mov eax, colorLightGreen + (colorBlack * 16)
    call SetTextColor
    mov dl, 35
    mov dh, 10
    call Gotoxy
    mov edx, OFFSET princessRescuedMsg
    call WriteString
    jmp spr_common

spr_retry:
    mov eax, colorRed + (colorBlack * 16)
    call SetTextColor
    mov dl, 35
    mov dh, 10
    call Gotoxy
    mov edx, OFFSET tryAgainMsg
    call WriteString

spr_common:
    mov eax, colorWhite + (colorBlack * 16)
    call SetTextColor
    mov dl, 30
    mov dh, 14
    call Gotoxy
    mov edx, OFFSET pressKeyMsg2
    call WriteString

    call ReadChar

    pop edx
    pop eax
    ret
ShowPrincessOrRetry ENDP
PlayBGM PROC uses eax edx, pFile:DWORD
    ; Play WAV asynchronously from filename
    mov edx, pFile
    mov eax, SND_ASYNC OR SND_FILENAME
    push eax
    push 0
    push edx
    call PlaySoundA
    add esp, 12
    ret
PlayBGM ENDP

StopBGM PROC
    ; PlaySoundA(NULL,NULL,0) stops any current sound
    push 0
    push 0
    push 0
    call PlaySoundA
    add esp, 12
    ret
StopBGM ENDP


PlayFlagpoleBGM PROC
    ; stop existing BGM then play flagpole music
    call StopBGM
    INVOKE PlayBGM, ADDR bgm_flagpole
    ret
PlayFlagpoleBGM ENDP
PlayLevelBGM PROC USES eax edx
   push eax
   push edx

    ; choose file by currentLevel
    cmp DWORD PTR currentLevel, 1
    je plb_l1
    cmp DWORD PTR currentLevel, 2
    je plb_l2

    ; default (level 3+): use level1 track
    mov edx, OFFSET bgm_level1
    jmp plb_play

plb_l1:
    mov edx, OFFSET bgm_level1
    jmp plb_play

plb_l2:
    mov edx, OFFSET bgm_level4

plb_play:
    mov eax, SND_ASYNC OR SND_FILENAME
    push eax
    push 0
    push edx
    call PlaySoundA
    add esp, 12
    pop edx
    pop eax
    ret
PlayLevelBGM ENDP


END main


