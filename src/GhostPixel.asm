INCLUDE Irvine32.inc

; ----------------------------------------------------------------------------
; Configuration Constants & CP437 Console Symbols
; ----------------------------------------------------------------------------
MAX_FILE_SIZE   = 399360        ; 390 KiB maximum carrier BMP size
MAX_MESSAGE     = 2000          ; Max ASCII message characters
MAX_PASSPHRASE  = 64            ; Max passphrase length
MAX_PACKED      = 1750          ; CEIL(2000 * 7 / 8)
FRAME_HEADER    = 8             ; "GHPX"(4) + msgLen(2) + checksum(2)
MAX_FRAME       = 1758          ; FRAME_HEADER + MAX_PACKED
SNAPSHOT_COUNT  = 32            ; Pixel bytes saved for DumpMem proof
MAX_JOB_SIZE    = 4096

; CP437 Box Borders & Progress Bar (swap to '+', '-', '|', '#', '-' if needed)
BOX_TL          = 0C9h
BOX_TR          = 0BBh
BOX_BL          = 0C8h
BOX_BR          = 0BCh
BOX_H           = 0CDh
BOX_V           = 0BAh
PROG_FILL       = 0DBh
PROG_EMPTY      = 0B0h

; Irvine32 Theme Colors
CLR_BANNER      = white + (blue * 16)
CLR_BORDER      = cyan + (black * 16)
CLR_TITLE       = yellow + (black * 16)
CLR_KEY         = yellow + (black * 16)
CLR_TEXT        = white + (black * 16)
CLR_MUTED       = lightGray + (black * 16)
CLR_OK          = lightGreen + (black * 16)
CLR_ERR         = lightRed + (black * 16)
CLR_DIM         = gray + (black * 16)

; Lab 05: Packed 54-Byte BMP File + DIB Header Structure
BMPHeader STRUCT 1
    bfType          WORD  ?     ; 00: "BM" = 4D42h
    bfSize          DWORD ?     ; 02: Total BMP file size
    bfReserved1     WORD  ?     ; 06
    bfReserved2     WORD  ?     ; 08
    bfOffBits       DWORD ?     ; 10: Pixel array byte offset
    biSize          DWORD ?     ; 14: DIB header size (>= 40)
    biWidth         SDWORD ?    ; 18: Image width (multiple of 4)
    biHeight        SDWORD ?    ; 22: Image height (negative = top-down)
    biPlanes        WORD  ?     ; 26: Must be 1
    biBitCount      WORD  ?     ; 28: Must be 24
    biCompression   DWORD ?     ; 30: Must be 0 (BI_RGB uncompressed)
    biSizeImage     DWORD ?     ; 34
    biXPelsPerMeter SDWORD ?    ; 38
    biYPelsPerMeter SDWORD ?    ; 42
    biClrUsed       DWORD ?     ; 46
    biClrImportant  DWORD ?     ; 50
BMPHeader ENDS

; Lab 05: Packed Result Record written to "gp_result.bin" for HTML5 Bridge
BatchResult STRUCT 1
    resMagic        DWORD ?                         ; "GPR1" (31525047h)
    resStatus       DWORD ?                         ; 1 = OK, 0 = ERROR
    resOp           DWORD ?                         ; 1, 2, or 3
    resFileBytes    DWORD ?
    resWidth        SDWORD ?
    resHeight       SDWORD ?
    resOffset       DWORD ?
    resPixBytes     DWORD ?
    resCapChars     DWORD ?
    resUseChars     DWORD ?
    resMsgLen       DWORD ?
    resPackedLen    DWORD ?
    resFrameLen     DWORD ?
    resFrameBits    DWORD ?
    resStartPos     DWORD ?
    resStride       DWORD ?
    resPctUsed      DWORD ?
    resSnapAvail    BYTE  ?
    resBefore       BYTE  SNAPSHOT_COUNT DUP(?)
    resAfter        BYTE  SNAPSHOT_COUNT DUP(?)
    resBits         BYTE  SNAPSHOT_COUNT DUP(?)
    resText         BYTE  MAX_MESSAGE + 1 DUP(?)    ; Error msg or recovered text
BatchResult ENDS

.data
    ; Dashboard UI Text
    strTitle        BYTE "  GHOSTPIXEL  |  LSB STEGANOGRAPHY & CRYPTOGRAPHIC VAULT                        ",0
    strSubtitle     BYTE "  x86 MASM / Irvine32  |  24-bit BMP  |  DJB2 + XOR/ROL  |  7-bit Packing      ",0
    strOpsTitle     BYTE " OPERATIONS ",0
    strTelTitle     BYTE " TELEMETRY ",0
    strLogTitle     BYTE " BIT-MANIPULATION LOG ",0
    strHexTitle     BYTE " HEX MEMORY MONITOR ",0

    strOp1          BYTE "[1] Encrypt and Hide",0
    strOp2          BYTE "[2] Extract and Decrypt",0
    strOp3          BYTE "[3] BMP Header Inspector",0
    strOp4          BYTE "[4] Memory Comparison (DumpMem)",0
    strOp5          BYTE "[5] Help / Project Scope",0
    strOp0          BYTE "[0] Exit",0
    strOpNote1      BYTE "Rule: Width % 4 = 0, max 390 KiB",0
    strOpNote2      BYTE "Out : ghostpixel_output.bmp",0

    strTelFile      BYTE "File        : ",0
    strTelSize      BYTE "File size   : ",0
    strTelDim       BYTE "Dimensions  : ",0
    strTelOffset    BYTE "Pixel offset: ",0
    strTelPixels    BYTE "Pixel bytes : ",0
    strTelCapacity  BYTE "Capacity    : ",0
    strTelFrame     BYTE "Msg / frame : ",0
    strTelStride    BYTE "Start/stride: ",0
    strNone         BYTE "(none loaded)",0
    strBytes        BYTE " bytes",0
    strChars        BYTE " chars",0
    strSlash        BYTE " / ",0
    strX            BYTE " x ",0
    strProgress     BYTE "Progress:",0
    strPercent      BYTE "%",0
    strSpace        BYTE " ",0
    strEmpty        BYTE 0
    strMenuPrompt   BYTE "Select an operation [0-5]: ",0
    strNoSnapshot   BYTE "No embed/extract operation yet.",0
    strBeforeShort  BYTE "Before: ",0
    strAfterShort   BYTE "After : ",0
    strBitsShort    BYTE "Bits  : ",0

    strLogReady     BYTE "Ready. Load a 24-bit BMP to begin.",0
    strLogLoaded    BYTE "BMP signature and header validated.",0
    strLogEmbedding BYTE "Embedding encrypted frame bits...",0
    strLogExtract   BYTE "Extracting frame bits...",0
    strLogEmbedded  BYTE "Message hidden successfully.",0
    strLogOutput    BYTE "Saved as ghostpixel_output.bmp",0
    strLogExtracted BYTE "GHPX signature & checksum OK.",0
    strLogRecovered BYTE "Original message recovered.",0

    ; Sub-Screen Headers, Prompts & Report Labels
    strEmbedTitle   BYTE "GHOSTPIXEL - ENCRYPT AND HIDE",0
    strExtractTitle BYTE "GHOSTPIXEL - EXTRACT AND DECRYPT",0
    strInspectTitle BYTE "GHOSTPIXEL - BMP HEADER INSPECTOR",0
    strMemoryTitle  BYTE "GHOSTPIXEL - MEMORY COMPARISON (DUMPMEM)",0
    strHelpTitle    BYTE "GHOSTPIXEL - HELP / PROJECT SCOPE",0
    strSuccessTitle BYTE "GHOSTPIXEL - OPERATION SUCCESS",0
    strErrorTitle   BYTE "GHOSTPIXEL - OPERATION ERROR",0
    strRule         BYTE "======================================================================",0

    strPromptFile   BYTE "Enter BMP filename/path: ",0
    strPromptMsg    BYTE "Enter ASCII message (1-2000 chars), then press Enter:",0
    strPromptPass   BYTE "Enter passphrase (hidden, 1-64 chars): ",0
    strPressKey     BYTE "Press any key to return to the dashboard...",0
    strOutputName   BYTE "ghostpixel_output.bmp",0
    strJobFile      BYTE "gp_job.txt",0
    strResultFile   BYTE "gp_result.bin",0

    strHdrSignature BYTE "Signature              : BM (4D42h)",0
    strHdrFileSize  BYTE "Header file size       : ",0
    strHdrDibSize   BYTE "DIB header size        : ",0
    strHdrWidth     BYTE "Width                  : ",0
    strHdrHeight    BYTE "Height                 : ",0
    strHdrPlanes    BYTE "Colour planes          : ",0
    strHdrBpp       BYTE "Bits per pixel         : ",0
    strHdrCompress  BYTE "Compression (0 = RGB)  : ",0
    strHdrOffset    BYTE "Pixel data offset      : ",0
    strHdrPixelBytes BYTE "Computed pixel bytes   : ",0
    strHdrCapacity  BYTE "Theoretical capacity   : ",0
    strHdrUsable    BYTE "Usable capacity (cap)  : ",0
    strHdrNoPadding BYTE "Width is multiple of 4, so BMP rows have zero padding bytes.",0

    strCapTitle     BYTE "Capacity check (before modifying any pixel):",0
    strCapMessage   BYTE "  Message characters   : ",0
    strCapPacked    BYTE "  Packed bytes (7-bit) : ",0
    strCapNeeded    BYTE "  Frame bytes needed   : ",0
    strCapAvailable BYTE "  Frame bytes available: ",0
    strCapBitsNeed  BYTE "  Pixel bytes needed   : ",0
    strCapBitsAvail BYTE "  Pixel bytes available: ",0

    strDoneEmbed1   BYTE "Message encrypted and hidden in ghostpixel_output.bmp",0
    strDoneEmbed2   BYTE "Original input image remained untouched.",0
    strDoneMsgLen   BYTE "Message characters     : ",0
    strDonePacked   BYTE "Packed bytes           : ",0
    strDoneFrame    BYTE "Encrypted frame bytes  : ",0
    strDoneBits     BYTE "Pixel bytes touched    : ",0
    strDoneUsed     BYTE "Pixel capacity used (%): ",0
    strDoneMaxChange BYTE "Each touched pixel byte changed by at most +/-1.",0
    strDoneDumpHint BYTE "Use option [4] to inspect DumpMem before/after bytes.",0

    strDoneExtract1 BYTE "Recovered Secret Message:",0
    strDoneExtract2 BYTE "GHPX signature, length field, and checksum verified.",0

    strMemBefore    BYTE "First 32 target pixel bytes BEFORE the operation:",0
    strMemAfter     BYTE "First 32 target pixel bytes AFTER the operation:",0
    strMemBits      BYTE "Hidden/extracted bits at those positions:",0
    strMemExplain1  BYTE "Bit masking rule: newByte = (oldByte AND 0FEh) OR hiddenBit.",0
    strMemExplain2  BYTE "Only Bit 0 changes, so pixel delta is at most +/-1.",0
    strMemNone      BYTE "Run Encrypt and Hide or Extract and Decrypt first.",0

    strHexBit       BYTE "Bit       : ",0
    strHexPosition  BYTE "Pixel pos : ",0
    strHexBefore    BYTE "Before    : ",0
    strHexAfter     BYTE "  After: ",0
    strHexHidden    BYTE "Hidden bit: ",0

    strHelpBlock    BYTE "IN SCOPE",0Dh,0Ah
                    BYTE "  - Uncompressed 24-bit BMP, width % 4 = 0, file <= 390 KiB.",0Dh,0Ah
                    BYTE "  - ASCII messages (1-2000 chars), 7-bit packed (12.5% smaller).",0Dh,0Ah
                    BYTE "  - DJB2 passphrase hash, XOR + ROL/ROR stream cipher.",0Dh,0Ah
                    BYTE "  - Coprime stride LSB embedding (no pixel visited twice).",0Dh,0Ah
                    BYTE "  - Pre-write capacity check; output saved to new BMP file.",0Dh,0Ah,0Dh,0Ah
                    BYTE "OUT OF SCOPE (Core MASM Assignment)",0Dh,0Ah
                    BYTE "  - JPEG/PNG formats, AES/RSA, hiding files, native Win32 mouse GUI.",0Dh,0Ah,0Dh,0Ah
                    BYTE "DEMO STEPS",0Dh,0Ah
                    BYTE "  1. Inspect sample.bmp using [3].",0Dh,0Ah
                    BYTE "  2. Hide a secret message using [1] and remember passphrase.",0Dh,0Ah
                    BYTE "  3. Extract ghostpixel_output.bmp using [2].",0Dh,0Ah
                    BYTE "  4. Test wrong passphrase & clean BMP (both must error).",0Dh,0Ah
                    BYTE "  5. Open [4] to prove +/-1 LSB changes via DumpMem.",0Dh,0Ah,0
    strGoodbye      BYTE "GhostPixel closed. All passphrase data wiped from RAM.",0

    ; Error Strings
    errEmptyFilename BYTE "Filename cannot be empty.",0
    errOpenFile      BYTE "Could not open BMP file. Check path.",0
    errReadFile      BYTE "Error reading BMP file from disk.",0
    errFileTooLarge  BYTE "File exceeds 390 KiB project limit.",0
    errFileTooSmall  BYTE "File too small for 54-byte BMP header.",0
    errBadSignature  BYTE "Invalid BMP: 'BM' (4D42h) missing.",0
    errBadFileSize   BYTE "Invalid BMP: header size mismatch.",0
    errBadDibSize    BYTE "Unsupported BMP: DIB header < 40 bytes.",0
    errBadPlanes     BYTE "Unsupported BMP: planes must be 1.",0
    errBadBpp        BYTE "Unsupported BMP: only 24-bit allowed.",0
    errCompressed    BYTE "Unsupported BMP: compressed image.",0
    errBadWidth      BYTE "Unsupported BMP: width not mult of 4.",0
    errBadHeight     BYTE "Unsupported BMP: height cannot be 0.",0
    errBadOffset     BYTE "Invalid BMP: bad pixel data offset.",0
    errPixelData     BYTE "Invalid BMP: truncated pixel data.",0
    errOutputAsInput BYTE "Cannot embed into ghostpixel_output.bmp.",0
    errEmptyMessage  BYTE "Message cannot be empty.",0
    errEmptyPass     BYTE "Passphrase cannot be empty.",0
    errCapacity      BYTE "Message too long for image capacity.",0
    errCreateOutput  BYTE "Could not create ghostpixel_output.bmp.",0
    errWriteOutput   BYTE "Failed writing complete output BMP.",0
    errNoMessage     BYTE "Wrong passphrase or no hidden message.",0
    errBadLength     BYTE "Wrong passphrase or invalid length.",0
    errBadChecksum   BYTE "Checksum failed: wrong passphrase/data.",0
    errBadText       BYTE "Decoded bytes are not printable ASCII.",0
    errStride        BYTE "Cannot derive valid coprime stride.",0
    errBatchOp       BYTE "Invalid operation in gp_job.txt.",0

    ALIGN 4
    ; Lab 07 Tables: [row, col, width, height, titlePtr]
    boxSpecs        DWORD 2, 0, 38, 10, OFFSET strOpsTitle
                    DWORD 2, 40, 40, 10, OFFSET strTelTitle
                    DWORD 12, 0, 38, 6, OFFSET strLogTitle
                    DWORD 12, 40, 40, 6, OFFSET strHexTitle

    menuItems       DWORD OFFSET strOp1, OFFSET strOp2, OFFSET strOp3
                    DWORD OFFSET strOp4, OFFSET strOp5, OFFSET strOp0

    ; Runtime Variables (First 14 DWORDs stay contiguous to match BatchResult!)
    fileHandle      DWORD 0
    fileBytes       DWORD 0
    imageWidth      SDWORD 0
    imageHeight     SDWORD 0
    pixelOffset     DWORD 0
    pixelBytes      DWORD 0
    capacityChars   DWORD 0
    usableChars     DWORD 0
    messageLen      DWORD 0
    packedLen       DWORD 0
    frameLen        DWORD 0
    frameBits       DWORD 0
    startPos        DWORD 0
    strideStep      DWORD 0
    pctUsed         DWORD 0

    hdrFileSize     DWORD 0
    hdrDibSize      DWORD 0
    hdrPlanes       DWORD 0
    hdrBpp          DWORD 0
    hdrCompress     DWORD 0
    absHeight       DWORD 0
    capacityBytes   DWORD 0
    frameChecksum   DWORD 0
    passLen         DWORD 0
    passHash        DWORD 0
    encState        DWORD 0
    encIndex        DWORD 0
    candidateStep   DWORD 0
    currentPos      DWORD 0
    progressPercent DWORD 0
    progressTotalBits DWORD 0
    totalTouchedBits DWORD 0
    bitLoopIndex    DWORD 0
    bitLoopTotal    DWORD 0
    extractOffset   DWORD 0
    extractCount    DWORD 0
    hexIndex        DWORD 0
    hexTotal        DWORD 0
    hexPosition     DWORD 0
    hexBefore       DWORD 0
    hexAfter        DWORD 0
    hexBit          DWORD 0

    errorPtr        DWORD 0
    logPtr1         DWORD OFFSET strLogReady
    logPtr2         DWORD OFFSET strEmpty
    boxRow          BYTE 0
    boxCol          BYTE 0
    boxWidth        BYTE 0
    boxHeight       BYTE 0
    ALIGN 4
    boxTitle        DWORD 0

    fileLoaded      BYTE 0
    snapAvailable   BYTE 0
    hasError        BYTE 0
    batchMode       BYTE 0
    jobOp           BYTE 0
    extraByte       BYTE 0
    ALIGN 4
    jobBytes        DWORD 0

    ; Lab 07 Table-Driven Display Lists: [labelPtr, varPtr, isSigned]
    hdrTable        DWORD OFFSET strHdrFileSize, OFFSET hdrFileSize, 0
                    DWORD OFFSET strHdrDibSize, OFFSET hdrDibSize, 0
                    DWORD OFFSET strHdrWidth, OFFSET imageWidth, 1
                    DWORD OFFSET strHdrHeight, OFFSET imageHeight, 1
                    DWORD OFFSET strHdrPlanes, OFFSET hdrPlanes, 0
                    DWORD OFFSET strHdrBpp, OFFSET hdrBpp, 0
                    DWORD OFFSET strHdrCompress, OFFSET hdrCompress, 0
                    DWORD OFFSET strHdrOffset, OFFSET pixelOffset, 0
                    DWORD OFFSET strHdrPixelBytes, OFFSET pixelBytes, 0
                    DWORD OFFSET strHdrCapacity, OFFSET capacityChars, 0
                    DWORD OFFSET strHdrUsable, OFFSET usableChars, 0

    capTable        DWORD OFFSET strCapMessage, OFFSET messageLen
                    DWORD OFFSET strCapPacked, OFFSET packedLen
                    DWORD OFFSET strCapNeeded, OFFSET frameLen
                    DWORD OFFSET strCapAvailable, OFFSET capacityBytes
                    DWORD OFFSET strCapBitsNeed, OFFSET frameBits
                    DWORD OFFSET strCapBitsAvail, OFFSET pixelBytes

    doneTable       DWORD OFFSET strDoneMsgLen, OFFSET messageLen
                    DWORD OFFSET strDonePacked, OFFSET packedLen
                    DWORD OFFSET strDoneFrame, OFFSET frameLen
                    DWORD OFFSET strDoneBits, OFFSET frameBits
                    DWORD OFFSET strDoneUsed, OFFSET pctUsed

.data?
    imageBuffer     BYTE MAX_FILE_SIZE DUP(?)
    filenameBuffer  BYTE 261 DUP(?)
    messageBuffer   BYTE MAX_MESSAGE + 1 DUP(?)
    packedBuffer    BYTE MAX_PACKED DUP(?)
    frameBuffer     BYTE MAX_FRAME DUP(?)
    passBuffer      BYTE MAX_PASSPHRASE + 1 DUP(?)
    beforeSnap      BYTE SNAPSHOT_COUNT DUP(?)
    afterSnap       BYTE SNAPSHOT_COUNT DUP(?)
    hiddenSnap      BYTE SNAPSHOT_COUNT DUP(?)
    jobBuffer       BYTE MAX_JOB_SIZE DUP(?)
    opTempBuffer    BYTE 16 DUP(?)
    batchRes        BatchResult <>

.code

; ============================================================================
; [Lab 08 / Lab 09] main: Entry point. Checks for gp_job.txt (bridge mode);
; otherwise launches the 4-panel interactive Irvine32 console dashboard.
; ============================================================================
main PROC
    call TryRunBatchJob
    cmp  batchMode,1
    je   ExitProgramNow

MenuLoop:
    call DrawDashboard
MenuKeyLoop:
    call ReadKey
    jz   MenuKeyLoop
    cmp  al,'1'
    je   MenuEmbed
    cmp  al,'2'
    je   MenuExtract
    cmp  al,'3'
    je   MenuInspect
    cmp  al,'4'
    je   MenuMemory
    cmp  al,'5'
    je   MenuHelp
    cmp  al,'0'
    je   MenuExit
    cmp  al,27
    je   MenuExit
    jmp  MenuKeyLoop

MenuEmbed:
    call EmbedOperation
    jmp  MenuLoop
MenuExtract:
    call ExtractOperation
    jmp  MenuLoop
MenuInspect:
    call InspectOperation
    jmp  MenuLoop
MenuMemory:
    call MemoryComparison
    jmp  MenuLoop
MenuHelp:
    call HelpOperation
    jmp  MenuLoop

MenuExit:
    call WipeSecrets
    call Clrscr
    mov  al,CLR_OK
    call SetColor
    mov  edx,OFFSET strGoodbye
    call WriteString
    call Crlf
    mov  al,CLR_MUTED
    call SetColor
ExitProgramNow:
    exit
main ENDP

; ============================================================================
; [Lab 08] CONSOLE UI HELPERS (Gotoxy, SetTextColor, Box & Progress Drawing)
; ============================================================================
SetColor PROC USES eax
    movzx eax,al
    call SetTextColor
    ret
SetColor ENDP

WriteAt PROC USES edx
    call Gotoxy
    mov  edx,esi
    call WriteString
    ret
WriteAt ENDP

GotoRowCol PROC USES eax edx
    mov  eax,esi
    mov  dh,al
    mov  eax,edi
    mov  dl,al
    call Gotoxy
    ret
GotoRowCol ENDP

; [Lab 07] Draws horizontal (BL=0) or vertical (BL=1) line of ECX chars.
DrawLine PROC USES ecx esi edi
LineLoop:
    cmp  ecx,0
    je   LineDone
    call GotoRowCol
    call WriteChar
    cmp  bl,0
    jne  StepVert
    inc  edi
    jmp  LineNext
StepVert:
    inc  esi
LineNext:
    dec  ecx
    jmp  LineLoop
LineDone:
    ret
DrawLine ENDP

; [Lab 08] Renders double-line CP437 box with yellow title from boxSpecs.
DrawBox PROC USES eax ebx ecx edx esi edi
    mov  al,CLR_BORDER
    call SetColor
    movzx esi,boxRow
    movzx edi,boxCol
    movzx ecx,boxWidth
    mov  bl,0
    mov  al,BOX_H
    call DrawLine

    movzx eax,boxHeight
    add  esi,eax
    dec  esi
    mov  al,BOX_H
    call DrawLine

    movzx esi,boxRow
    movzx ecx,boxHeight
    mov  bl,1
    mov  al,BOX_V
    call DrawLine

    movzx eax,boxWidth
    add  edi,eax
    dec  edi
    mov  al,BOX_V
    call DrawLine

    movzx esi,boxRow
    movzx edi,boxCol
    call GotoRowCol
    mov  al,BOX_TL
    call WriteChar
    movzx eax,boxWidth
    add  edi,eax
    dec  edi
    call GotoRowCol
    mov  al,BOX_TR
    call WriteChar
    movzx eax,boxHeight
    add  esi,eax
    dec  esi
    call GotoRowCol
    mov  al,BOX_BR
    call WriteChar
    movzx edi,boxCol
    call GotoRowCol
    mov  al,BOX_BL
    call WriteChar

    mov  al,CLR_TITLE
    call SetColor
    mov  dh,boxRow
    mov  dl,boxCol
    add  dl,2
    mov  esi,boxTitle
    call WriteAt
    ret
DrawBox ENDP

; [Lab 07] Prints max ECX chars from EDX so text never breaks panel borders.
WriteTruncated PROC USES eax ecx esi
    mov  esi,edx
WtLoop:
    cmp  ecx,0
    je   WtDone
    mov  al,[esi]
    cmp  al,0
    je   WtDone
    call WriteChar
    inc  esi
    dec  ecx
    jmp  WtLoop
WtDone:
    ret
WriteTruncated ENDP

; Wraps log string EDX inside 34-char log box across rows 13-14.
PrintWrappedLog PROC USES eax ecx edx esi
    mov  esi,edx
    mov  dh,13
    mov  dl,2
    call Gotoxy
    mov  ecx,34
LogR1:
    mov  al,[esi]
    cmp  al,0
    je   LogWDone
    call WriteChar
    inc  esi
    dec  ecx
    jnz  LogR1
    cmp  BYTE PTR [esi],0
    je   LogWDone
    mov  dh,14
    mov  dl,2
    call Gotoxy
    mov  ecx,34
LogR2:
    mov  al,[esi]
    cmp  al,0
    je   LogWDone
    call WriteChar
    inc  esi
    dec  ecx
    jnz  LogR2
LogWDone:
    ret
PrintWrappedLog ENDP

; [Lab 08] Prints ECX bytes at ESI as hex pairs using WriteHexB.
WriteHexBytes PROC USES eax ebx ecx esi
WhLoop:
    cmp  ecx,0
    je   WhDone
    movzx eax,BYTE PTR [esi]
    mov  ebx,1
    call WriteHexB
    mov  al,' '
    call WriteChar
    inc  esi
    dec  ecx
    jmp  WhLoop
WhDone:
    ret
WriteHexBytes ENDP

; [Lab 08] Prints ECX bit-bytes (0/1) at ESI as ASCII '0'/'1'.
WriteBitBytes PROC USES eax ecx esi
WbLoop:
    cmp  ecx,0
    je   WbDone
    mov  al,[esi]
    add  al,'0'
    call WriteChar
    inc  esi
    dec  ecx
    jmp  WbLoop
WbDone:
    ret
WriteBitBytes ENDP

; [Lab 08] Renders 50-cell solid progress meter at row 20.
DrawProgressBar PROC USES eax ebx ecx edx
    mov  al,CLR_MUTED
    call SetColor
    mov  dh,20
    mov  dl,2
    call Gotoxy
    mov  al,'['
    call WriteChar

    mov  eax,progressPercent
    cmp  eax,100
    jbe  PgOk
    mov  eax,100
PgOk:
    shr  eax,1
    mov  ebx,eax
    xor  ecx,ecx
PgLoop:
    cmp  ecx,50
    jae  PgDone
    cmp  ecx,ebx
    jae  PgEmpty
    mov  al,CLR_OK
    call SetColor
    mov  al,PROG_FILL
    jmp  PgDraw
PgEmpty:
    mov  al,CLR_DIM
    call SetColor
    mov  al,PROG_EMPTY
PgDraw:
    call WriteChar
    inc  ecx
    jmp  PgLoop
PgDone:
    mov  al,CLR_MUTED
    call SetColor
    mov  al,']'
    call WriteChar
    mov  al,' '
    call WriteChar
    mov  al,CLR_TEXT
    call SetColor
    mov  eax,progressPercent
    cmp  eax,100
    jbe  PgTxtOk
    mov  eax,100
PgTxtOk:
    call WriteDec
    mov  edx,OFFSET strPercent
    call WriteString
    mov  edx,OFFSET strSpace
    call WriteString
    ret
DrawProgressBar ENDP

ClearLine PROC USES eax ecx edx
    call Gotoxy
    mov  al,' '
ClLoop:
    cmp  ecx,0
    je   ClDone
    call WriteChar
    dec  ecx
    jmp  ClLoop
ClDone:
    ret
ClearLine ENDP

WriteCleanSigned PROC
    cmp  eax,0
    jl   WcsNeg
    call WriteDec
    ret
WcsNeg:
    call WriteInt
    ret
WriteCleanSigned ENDP

; Prints right-panel label at row DH, fixed column 42, restoring CLR_TEXT.
DrawTelLabel PROC USES eax edx
    mov  dl,42
    call Gotoxy
    mov  al,CLR_MUTED
    call SetColor
    mov  edx,esi
    call WriteString
    mov  al,CLR_TEXT
    call SetColor
    ret
DrawTelLabel ENDP

; [Lab 07] Loops through [labelPtr, varPtr] table of ECX entries.
PrintPairTable PROC USES eax ecx edx esi edi
PptLoop:
    mov  edx,[esi]
    mov  edi,[esi+4]
    mov  eax,[edi]
    call PrintLabelDec
    add  esi,8
    loop PptLoop
    ret
PrintPairTable ENDP

; ============================================================================
; [Lab 08] DrawDashboard: Renders the 4-panel multi-color TUI dashboard.
; ============================================================================
DrawDashboard PROC USES eax ebx ecx edx esi edi
    mov  al,CLR_TEXT
    call SetColor
    call Clrscr

    mov  al,CLR_BANNER
    call SetColor
    mov  dh,0
    mov  dl,0
    mov  esi,OFFSET strTitle
    call WriteAt
    mov  al,CLR_BORDER
    call SetColor
    mov  dh,1
    mov  dl,0
    mov  esi,OFFSET strSubtitle
    call WriteAt

    ; Draw 4 panels via boxSpecs table
    mov  esi,OFFSET boxSpecs
    mov  ecx,4
BoxLoop:
    mov  al,BYTE PTR [esi]
    mov  boxRow,al
    mov  al,BYTE PTR [esi+4]
    mov  boxCol,al
    mov  al,BYTE PTR [esi+8]
    mov  boxWidth,al
    mov  al,BYTE PTR [esi+12]
    mov  boxHeight,al
    mov  eax,[esi+16]
    mov  boxTitle,eax
    call DrawBox
    add  esi,20
    loop BoxLoop

    ; Draw 6 menu items via menuItems table
    mov  esi,OFFSET menuItems
    mov  dh,3
    mov  dl,2
    mov  ecx,6
MenuTextLoop:
    call Gotoxy
    mov  al,CLR_KEY
    call SetColor
    push edx
    mov  edx,[esi]
    push ecx
    mov  ecx,3
    call WriteTruncated
    mov  al,CLR_TEXT
    call SetColor
    add  edx,3
    call WriteString
    pop  ecx
    pop  edx
    inc  dh
    add  esi,4
    loop MenuTextLoop

    mov  al,CLR_DIM
    call SetColor
    mov  dh,9
    mov  esi,OFFSET strOpNote1
    call WriteAt
    mov  dh,10
    mov  esi,OFFSET strOpNote2
    call WriteAt

    ; Telemetry Panel
    mov  dl,42
    mov  dh,3
    mov  esi,OFFSET strTelFile
    call DrawTelLabel
    cmp  fileLoaded,0
    je   DashNoFile
    mov  edx,OFFSET filenameBuffer
    mov  ecx,22
    call WriteTruncated
    jmp  DashFileOk
DashNoFile:
    mov  al,CLR_DIM
    call SetColor
    mov  edx,OFFSET strNone
    call WriteString
DashFileOk:
    mov  dh,4
    mov  esi,OFFSET strTelSize
    call DrawTelLabel
    mov  eax,fileBytes
    call WriteDec
    mov  edx,OFFSET strBytes
    call WriteString

    mov  dh,5
    mov  esi,OFFSET strTelDim
    call DrawTelLabel
    mov  eax,imageWidth
    call WriteCleanSigned
    mov  edx,OFFSET strX
    call WriteString
    mov  eax,imageHeight
    call WriteCleanSigned

    mov  dh,6
    mov  esi,OFFSET strTelOffset
    call DrawTelLabel
    mov  eax,pixelOffset
    call WriteDec

    mov  dh,7
    mov  esi,OFFSET strTelPixels
    call DrawTelLabel
    mov  eax,pixelBytes
    call WriteDec

    mov  dh,8
    mov  esi,OFFSET strTelCapacity
    call DrawTelLabel
    mov  eax,usableChars
    call WriteDec
    mov  edx,OFFSET strChars
    call WriteString

    mov  dh,9
    mov  esi,OFFSET strTelFrame
    call DrawTelLabel
    mov  eax,messageLen
    call WriteDec
    mov  edx,OFFSET strSlash
    call WriteString
    mov  eax,frameLen
    call WriteDec
    mov  edx,OFFSET strBytes
    call WriteString

    mov  dh,10
    mov  esi,OFFSET strTelStride
    call DrawTelLabel
    mov  eax,startPos
    call WriteDec
    mov  edx,OFFSET strSlash
    call WriteString
    mov  eax,strideStep
    call WriteDec

    ; Wrapped Log Box (Zero overflow!)
    cmp  hasError,1
    je   LogErrClr
    cmp  fileLoaded,1
    je   LogOkClr
    mov  al,CLR_MUTED
    jmp  LogSetClr
LogOkClr:
    mov  al,CLR_OK
    jmp  LogSetClr
LogErrClr:
    mov  al,CLR_ERR
LogSetClr:
    call SetColor
    mov  edx,logPtr1
    call PrintWrappedLog

    mov  al,CLR_OK
    call SetColor
    mov  dh,15
    mov  dl,2
    call Gotoxy
    mov  edx,logPtr2
    mov  ecx,34
    call WriteTruncated

    ; Hex Snapshot Monitor
    cmp  snapAvailable,0
    je   DashNoSnap
    mov  dh,13
    mov  dl,42
    mov  esi,OFFSET strBeforeShort
    call DrawTelLabel
    mov  esi,OFFSET beforeSnap
    mov  ecx,8
    call WriteHexBytes
    mov  dh,14
    mov  esi,OFFSET strAfterShort
    call DrawTelLabel
    mov  al,CLR_OK
    call SetColor
    mov  esi,OFFSET afterSnap
    mov  ecx,8
    call WriteHexBytes
    mov  dh,15
    mov  esi,OFFSET strBitsShort
    call DrawTelLabel
    mov  al,CLR_TITLE
    call SetColor
    mov  esi,OFFSET hiddenSnap
    mov  ecx,16
    call WriteBitBytes
    jmp  DashSnapOk
DashNoSnap:
    mov  al,CLR_DIM
    call SetColor
    mov  dh,13
    mov  dl,42
    mov  esi,OFFSET strNoSnapshot
    call WriteAt
DashSnapOk:
    mov  al,CLR_MUTED
    call SetColor
    mov  dh,19
    mov  dl,2
    mov  esi,OFFSET strProgress
    call WriteAt
    call DrawProgressBar

    mov  al,CLR_KEY
    call SetColor
    mov  dh,22
    mov  dl,2
    mov  esi,OFFSET strMenuPrompt
    call WriteAt
    mov  al,CLR_TEXT
    call SetColor
    ret
DrawDashboard ENDP

UpdateHexMonitor PROC USES eax ebx ecx edx esi
    mov  dh,13
    mov  dl,42
    mov  ecx,36
ClrHexLoop:
    call ClearLine
    inc  dh
    cmp  dh,17
    jb   ClrHexLoop

    mov  dl,42
    mov  dh,13
    mov  esi,OFFSET strHexBit
    call DrawTelLabel
    mov  eax,hexIndex
    call WriteDec
    mov  edx,OFFSET strSlash
    call WriteString
    mov  eax,hexTotal
    call WriteDec

    mov  dh,14
    mov  esi,OFFSET strHexPosition
    call DrawTelLabel
    mov  eax,hexPosition
    call WriteDec

    mov  dh,15
    mov  esi,OFFSET strHexBefore
    call DrawTelLabel
    mov  eax,hexBefore
    mov  ebx,1
    call WriteHexB
    mov  edx,OFFSET strHexAfter
    call WriteString
    mov  eax,hexAfter
    mov  ebx,1
    call WriteHexB

    mov  dh,16
    mov  esi,OFFSET strHexHidden
    call DrawTelLabel
    mov  al,CLR_OK
    call SetColor
    mov  eax,hexBit
    call WriteDec
    ret
UpdateHexMonitor ENDP

FormHeader PROC USES edx
    push eax
    push edx
    mov  al,CLR_TEXT
    call SetColor
    call Clrscr
    pop  edx
    pop  eax
    call SetColor
    call WriteString
    call Crlf
    mov  al,CLR_BORDER
    call SetColor
    mov  edx,OFFSET strRule
    call WriteString
    call Crlf
    call Crlf
    mov  al,CLR_TEXT
    call SetColor
    ret
FormHeader ENDP

PauseScreen PROC USES eax edx
    call Crlf
    mov  al,CLR_KEY
    call SetColor
    mov  edx,OFFSET strPressKey
    call WriteString
    mov  al,CLR_TEXT
    call SetColor
    call ReadChar
    ret
PauseScreen ENDP

PrintLabelDec PROC
    push eax
    mov  al,CLR_MUTED
    call SetColor
    call WriteString
    mov  al,CLR_TEXT
    call SetColor
    pop  eax
    call WriteDec
    call Crlf
    ret
PrintLabelDec ENDP

PrintLabelSigned PROC
    push eax
    mov  al,CLR_MUTED
    call SetColor
    call WriteString
    mov  al,CLR_TEXT
    call SetColor
    pop  eax
    call WriteCleanSigned
    call Crlf
    ret
PrintLabelSigned ENDP

SetError PROC
    mov  errorPtr,edx
    mov  hasError,1
    stc
    ret
SetError ENDP

ShowOperationError PROC USES eax edx
    mov  al,CLR_ERR
    mov  edx,OFFSET strErrorTitle
    call FormHeader
    cmp  errorPtr,0
    je   ErrDone
    mov  edx,errorPtr
    mov  logPtr1,edx
    mov  logPtr2,OFFSET strEmpty
    mov  al,CLR_ERR
    call SetColor
    call WriteString
    call Crlf
ErrDone:
    call PauseScreen
    ret
ShowOperationError ENDP

; ============================================================================
; [Lab 07 & Lab 09] MEMORY RESET & KEY WIPING UTILITIES
; ============================================================================
ZeroBuffer PROC USES eax ecx edi
    xor  eax,eax
    cld
    rep  stosb
    ret
ZeroBuffer ENDP

ResetSnapshot PROC USES ecx edi
    mov  snapAvailable,0
    mov  edi,OFFSET beforeSnap
    mov  ecx,SNAPSHOT_COUNT
    call ZeroBuffer
    mov  edi,OFFSET afterSnap
    mov  ecx,SNAPSHOT_COUNT
    call ZeroBuffer
    mov  edi,OFFSET hiddenSnap
    mov  ecx,SNAPSHOT_COUNT
    call ZeroBuffer
    ret
ResetSnapshot ENDP

ResetFileState PROC USES eax
    mov  fileLoaded,0
    mov  hasError,0
    xor  eax,eax
    mov  fileBytes,eax
    mov  imageWidth,eax
    mov  imageHeight,eax
    mov  pixelOffset,eax
    mov  pixelBytes,eax
    mov  capacityBytes,eax
    mov  capacityChars,eax
    mov  usableChars,eax
    mov  frameLen,eax
    mov  startPos,eax
    mov  strideStep,eax
    mov  progressPercent,eax
    cmp  batchMode,1
    je   SkipMsgReset
    mov  messageLen,eax
SkipMsgReset:
    call ResetSnapshot
    ret
ResetFileState ENDP

WipeSecrets PROC USES ecx edi
    mov  edi,OFFSET passBuffer
    mov  ecx,MAX_PASSPHRASE + 1
    call ZeroBuffer
    mov  passLen,0
    mov  passHash,0
    mov  encState,0
    ret
WipeSecrets ENDP

; ============================================================================
; [Lab 05 & Lab 08] BMP LOADING, STRUCT VALIDATION & FILE SAVE
; ============================================================================
PromptAndLoadBMP PROC USES eax ecx edx
    mov  edx,OFFSET strPromptFile
    call WriteString
    mov  edx,OFFSET filenameBuffer
    mov  ecx,260
    call ReadString
    cmp  eax,0
    jne  PalLoad
    mov  edx,OFFSET errEmptyFilename
    call SetError
    ret
PalLoad:
    call LoadBMPFile
    ret
PromptAndLoadBMP ENDP

CheckOutputName PROC USES eax ebx esi edi
    mov  esi,OFFSET filenameBuffer
    mov  edi,OFFSET strOutputName
ChkLoop:
    movzx eax,BYTE PTR [esi]
    movzx ebx,BYTE PTR [edi]
    cmp  eax,'A'
    jb   ChkB
    cmp  eax,'Z'
    ja   ChkB
    add  eax,32
ChkB:
    cmp  ebx,'A'
    jb   ChkCmp
    cmp  ebx,'Z'
    ja   ChkCmp
    add  ebx,32
ChkCmp:
    cmp  eax,ebx
    jne  ChkDiff
    cmp  eax,0
    je   ChkSame
    inc  esi
    inc  edi
    jmp  ChkLoop
ChkDiff:
    clc
    ret
ChkSame:
    mov  edx,OFFSET errOutputAsInput
    call SetError
    ret
CheckOutputName ENDP

LoadBMPFile PROC USES eax ecx edx
    call ResetFileState
    mov  edx,OFFSET filenameBuffer
    call OpenInputFile
    cmp  eax,INVALID_HANDLE_VALUE
    jne  LoadOpenOk
    mov  edx,OFFSET errOpenFile
    call SetError
    ret
LoadOpenOk:
    mov  fileHandle,eax
    mov  ecx,MAX_FILE_SIZE
    mov  edx,OFFSET imageBuffer
    call ReadFromFile
    jc   LoadReadErr
    mov  fileBytes,eax
    cmp  eax,MAX_FILE_SIZE
    jne  LoadCloseVal

    mov  eax,fileHandle
    mov  ecx,1
    mov  edx,OFFSET extraByte
    call ReadFromFile
    jc   LoadReadErr
    cmp  eax,0
    je   LoadCloseVal
    mov  eax,fileHandle
    call CloseFile
    mov  edx,OFFSET errFileTooLarge
    call SetError
    ret

LoadReadErr:
    mov  eax,fileHandle
    call CloseFile
    mov  edx,OFFSET errReadFile
    call SetError
    ret

LoadCloseVal:
    mov  eax,fileHandle
    call CloseFile
    call ValidateBMP
    ret
LoadBMPFile ENDP

; [Lab 05] Validates 54-byte BMPHeader STRUCT fields and computes capacity.
ValidateBMP PROC USES eax ebx ecx edx esi
    cmp  fileBytes,54
    jae  ValSizeOk
    mov  edx,OFFSET errFileTooSmall
    jmp  ValFail
ValSizeOk:
    mov  esi,OFFSET imageBuffer
    cmp  (BMPHeader PTR [esi]).bfType,4D42h
    je   ValSigOk
    mov  edx,OFFSET errBadSignature
    jmp  ValFail
ValSigOk:
    mov  eax,(BMPHeader PTR [esi]).bfSize
    mov  hdrFileSize,eax
    cmp  eax,fileBytes
    je   ValFSizeOk
    mov  edx,OFFSET errBadFileSize
    jmp  ValFail
ValFSizeOk:
    mov  eax,(BMPHeader PTR [esi]).biSize
    mov  hdrDibSize,eax
    cmp  eax,40
    jae  ValDibOk
    mov  edx,OFFSET errBadDibSize
    jmp  ValFail
ValDibOk:
    movzx eax,(BMPHeader PTR [esi]).biPlanes
    mov  hdrPlanes,eax
    cmp  eax,1
    je   ValPlanesOk
    mov  edx,OFFSET errBadPlanes
    jmp  ValFail
ValPlanesOk:
    movzx eax,(BMPHeader PTR [esi]).biBitCount
    mov  hdrBpp,eax
    cmp  eax,24
    je   ValBppOk
    mov  edx,OFFSET errBadBpp
    jmp  ValFail
ValBppOk:
    mov  eax,(BMPHeader PTR [esi]).biCompression
    mov  hdrCompress,eax
    cmp  eax,0
    je   ValCompOk
    mov  edx,OFFSET errCompressed
    jmp  ValFail
ValCompOk:
    mov  eax,(BMPHeader PTR [esi]).biWidth
    cmp  eax,0
    jle  ValBadW
    test eax,3                  ; Lab 09 TEST: width must be multiple of 4
    jnz  ValBadW
    mov  imageWidth,eax
    jmp  ValWidthOk
ValBadW:
    mov  edx,OFFSET errBadWidth
    jmp  ValFail
ValWidthOk:
    mov  eax,(BMPHeader PTR [esi]).biHeight
    cmp  eax,0
    jne  ValHNonZero
    mov  edx,OFFSET errBadHeight
    jmp  ValFail
ValHNonZero:
    mov  imageHeight,eax
    cmp  eax,0
    jg   ValHPos
    neg  eax
ValHPos:
    mov  absHeight,eax

    mov  eax,(BMPHeader PTR [esi]).bfOffBits
    cmp  eax,54
    jb   ValBadOff
    cmp  eax,fileBytes
    jae  ValBadOff
    mov  pixelOffset,eax
    jmp  ValOffOk
ValBadOff:
    mov  edx,OFFSET errBadOffset
    jmp  ValFail
ValOffOk:
    mov  eax,fileBytes
    sub  eax,pixelOffset
    xor  edx,edx
    mov  ecx,3
    div  ecx
    cmp  imageWidth,eax
    ja   ValPixOv
    xor  edx,edx
    div  imageWidth
    cmp  absHeight,eax
    ja   ValPixOv

    mov  eax,imageWidth
    mul  absHeight
    mov  ecx,3
    mul  ecx
    mov  pixelBytes,eax
    mov  eax,pixelOffset
    add  eax,pixelBytes
    cmp  eax,fileBytes
    jbe  ValPixOk
ValPixOv:
    mov  edx,OFFSET errPixelData
    jmp  ValFail
ValPixOk:
    mov  eax,pixelBytes
    shr  eax,3
    mov  capacityBytes,eax
    cmp  eax,FRAME_HEADER
    ja   ValCapPos
    mov  capacityChars,0
    jmp  ValCapClamp
ValCapPos:
    sub  eax,FRAME_HEADER
    shl  eax,3
    xor  edx,edx
    mov  ecx,7
    div  ecx
    mov  capacityChars,eax
ValCapClamp:
    cmp  eax,MAX_MESSAGE
    jbe  ValCapOk
    mov  eax,MAX_MESSAGE
ValCapOk:
    mov  usableChars,eax
    mov  fileLoaded,1
    mov  hasError,0
    mov  logPtr1,OFFSET strLogLoaded
    mov  logPtr2,OFFSET strEmpty
    clc
    ret
ValFail:
    call SetError
    ret
ValidateBMP ENDP

DisplayBMPHeader PROC USES eax ecx edx esi edi
    mov  al,CLR_OK
    call SetColor
    mov  edx,OFFSET strHdrSignature
    call WriteString
    call Crlf

    mov  esi,OFFSET hdrTable
    mov  ecx,11
HdrLoop:
    mov  edx,[esi]
    mov  edi,[esi+4]
    mov  eax,[edi]
    cmp  DWORD PTR [esi+8],1
    je   HdrSigned
    call PrintLabelDec
    jmp  HdrNext
HdrSigned:
    call PrintLabelSigned
HdrNext:
    add  esi,12
    loop HdrLoop

    mov  al,CLR_DIM
    call SetColor
    mov  edx,OFFSET strHdrNoPadding
    call WriteString
    call Crlf
    call Crlf
    mov  al,CLR_TEXT
    call SetColor
    ret
DisplayBMPHeader ENDP

SaveOutputFile PROC USES eax ecx edx
    mov  edx,OFFSET strOutputName
    call CreateOutputFile
    cmp  eax,INVALID_HANDLE_VALUE
    jne  SaveOk
    mov  edx,OFFSET errCreateOutput
    call SetError
    ret
SaveOk:
    mov  fileHandle,eax
    mov  ecx,fileBytes
    mov  edx,OFFSET imageBuffer
    call WriteToFile
    jc   SaveErr
    cmp  eax,fileBytes
    jne  SaveErr
    mov  eax,fileHandle
    call CloseFile
    clc
    ret
SaveErr:
    mov  eax,fileHandle
    call CloseFile
    mov  edx,OFFSET errWriteOutput
    call SetError
    ret
SaveOutputFile ENDP

; ============================================================================
; [Lab 08 & Lab 09] UNIFIED ASCII INPUT & DJB2 PASSPHRASE HASH
; ReadAsciiInput: EDI=buffer, ECX=maxLen, BL=maskChar (0=echo, '*'=mask)
; ============================================================================
ReadAsciiInput PROC USES ebx ecx edx esi edi
    mov  esi,ecx
    xor  edx,edx
InLoop:
    call ReadChar
    cmp  al,13
    je   InDone
    cmp  al,10
    je   InDone
    cmp  al,8
    je   InBackspace
    cmp  al,9
    jne  InCheck
    cmp  bl,0
    jne  InLoop
    mov  al,' '
InCheck:
    cmp  al,32
    jb   InLoop
    cmp  al,126
    ja   InLoop
    cmp  edx,esi
    jae  InLoop
    mov  [edi+edx],al
    inc  edx
    cmp  bl,0
    je   InEcho
    mov  al,bl
InEcho:
    call WriteChar
    jmp  InLoop
InBackspace:
    cmp  edx,0
    je   InLoop
    dec  edx
    mov  al,8
    call WriteChar
    mov  al,' '
    call WriteChar
    mov  al,8
    call WriteChar
    jmp  InLoop
InDone:
    call Crlf
    mov  BYTE PTR [edi+edx],0
    mov  eax,edx
    ret
ReadAsciiInput ENDP

ValidateMessageText PROC USES eax edx esi
    mov  esi,OFFSET messageBuffer
ValMsgLoop:
    mov  al,[esi]
    cmp  al,0
    je   ValMsgOk
    cmp  al,9
    jne  ValMsgRange
    mov  BYTE PTR [esi],' '
    jmp  ValMsgNext
ValMsgRange:
    cmp  al,32
    jb   ValMsgBad
    cmp  al,126
    ja   ValMsgBad
ValMsgNext:
    inc  esi
    jmp  ValMsgLoop
ValMsgOk:
    clc
    ret
ValMsgBad:
    mov  edx,OFFSET errBadText
    call SetError
    ret
ValidateMessageText ENDP

; [Lab 09] DJB2 hash: hash = (hash << 5) + hash + char (hash*33 + c), then wipe.
HashPassphraseAndWipe PROC USES eax ebx ecx edx esi edi
    mov  eax,5381
    mov  esi,OFFSET passBuffer
HashLoop:
    movzx edx,BYTE PTR [esi]
    cmp  edx,0
    je   HashDone
    mov  ebx,eax
    shl  eax,5
    add  eax,ebx
    add  eax,edx
    inc  esi
    jmp  HashLoop
HashDone:
    mov  passHash,eax
    mov  edi,OFFSET passBuffer
    mov  ecx,MAX_PASSPHRASE + 1
    call ZeroBuffer
    mov  passLen,0
    ret
HashPassphraseAndWipe ENDP

; ============================================================================
; [Lab 07 & Lab 09] 7-BIT PACKING, CHECKSUM, XOR+ROL CIPHER & COPRIME STRIDE
; ============================================================================
ComputeFrameLengths PROC USES eax ecx edx
    mov  eax,messageLen
    mov  ecx,7
    mul  ecx
    add  eax,7
    shr  eax,3
    mov  packedLen,eax
    add  eax,FRAME_HEADER
    mov  frameLen,eax
    shl  eax,3
    mov  frameBits,eax
    ret
ComputeFrameLengths ENDP

; [Lab 09] Bit-packs 7-bit ASCII chars tightly (8 chars -> 7 bytes, 12.5% smaller).
PackMessage PROC USES eax ebx ecx edx esi edi
    mov  esi,OFFSET messageBuffer
    mov  edi,OFFSET packedBuffer
    xor  ebx,ebx
    xor  ecx,ecx
    mov  edx,messageLen
PackLoop:
    cmp  edx,0
    je   PackFlush
    movzx eax,BYTE PTR [esi]
    shl  eax,cl
    or   ebx,eax
    add  ecx,7
PackEmit:
    cmp  ecx,8
    jb   PackNext
    mov  [edi],bl
    inc  edi
    shr  ebx,8
    sub  ecx,8
    jmp  PackEmit
PackNext:
    inc  esi
    dec  edx
    jmp  PackLoop
PackFlush:
    cmp  ecx,0
    je   PackDone
    mov  [edi],bl
PackDone:
    ret
PackMessage ENDP

UnpackMessage PROC USES eax ebx ecx edx esi edi
    mov  esi,OFFSET packedBuffer
    mov  edi,OFFSET messageBuffer
    xor  ebx,ebx
    xor  ecx,ecx
    xor  edx,edx
UnpackLoop:
    cmp  edx,messageLen
    jae  UnpackDone
UnpackFill:
    cmp  ecx,7
    jae  UnpackExtract
    movzx eax,BYTE PTR [esi]
    shl  eax,cl
    or   ebx,eax
    inc  esi
    add  ecx,8
    jmp  UnpackFill
UnpackExtract:
    mov  eax,ebx
    and  eax,7Fh
    cmp  eax,32
    jb   UnpackBad
    cmp  eax,126
    ja   UnpackBad
    mov  [edi],al
    inc  edi
    shr  ebx,7
    sub  ecx,7
    inc  edx
    jmp  UnpackLoop
UnpackBad:
    mov  edx,OFFSET errBadText
    call SetError
    ret
UnpackDone:
    mov  BYTE PTR [edi],0
    clc
    ret
UnpackMessage ENDP

; Fletcher-16 checksum mod 255 over ESI (ECX bytes) -> EAX.
ChecksumData PROC USES ebx ecx edx esi
    xor  ebx,ebx
    xor  edx,edx
ChkLoop:
    cmp  ecx,0
    je   ChkDone
    movzx eax,BYTE PTR [esi]
    add  ebx,eax
    cmp  ebx,255
    jb   Chk1
    sub  ebx,255
Chk1:
    add  edx,ebx
    cmp  edx,255
    jb   Chk2
    sub  edx,255
Chk2:
    inc  esi
    dec  ecx
    jmp  ChkLoop
ChkDone:
    mov  eax,edx
    shl  eax,8
    or   eax,ebx
    ret
ChecksumData ENDP

; Prepends 8-byte header ("GHPX", messageLen, checksum) before packed data.
BuildFrame PROC USES eax ecx esi edi
    mov  edi,OFFSET frameBuffer
    mov  BYTE PTR [edi],'G'
    mov  BYTE PTR [edi+1],'H'
    mov  BYTE PTR [edi+2],'P'
    mov  BYTE PTR [edi+3],'X'
    mov  eax,messageLen
    mov  WORD PTR [edi+4],ax
    mov  eax,frameChecksum
    mov  WORD PTR [edi+6],ax
    mov  esi,OFFSET packedBuffer
    add  edi,FRAME_HEADER
    mov  ecx,packedLen
    cld
    rep  movsb
    ret
BuildFrame ENDP

ResetCrypto PROC USES eax
    mov  eax,passHash
    xor  eax,9E3779B9h
    cmp  eax,0
    jne  RstOk
    mov  eax,0A5A5A5A5h
RstOk:
    mov  encState,eax
    mov  encIndex,0
    ret
ResetCrypto ENDP

NextKeyByte PROC USES ecx edx
    mov  eax,encState
    mov  ecx,1664525
    mul  ecx
    add  eax,1013904223
    mov  encState,eax
    shr  eax,24
    ret
NextKeyByte ENDP

; [Lab 09] Encrypts ECX bytes at ESI: cipher = ROL(plain XOR key, (idx MOD 7)+1)
EncryptBytes PROC USES eax ebx ecx edx esi edi
    mov  edi,ecx
EncLoop:
    cmp  edi,0
    je   EncDone
    movzx ebx,BYTE PTR [esi]
    call NextKeyByte
    xor  bl,al
    mov  eax,encIndex
    xor  edx,edx
    mov  ecx,7
    div  ecx
    mov  ecx,edx
    inc  ecx
    rol  bl,cl
    mov  [esi],bl
    inc  esi
    inc  encIndex
    dec  edi
    jmp  EncLoop
EncDone:
    ret
EncryptBytes ENDP

; [Lab 09] Inverse cipher: undo ROL with ROR, then undo XOR.
DecryptBytes PROC USES eax ebx ecx edx esi edi
    mov  edi,ecx
DecLoop:
    cmp  edi,0
    je   DecDone
    movzx ebx,BYTE PTR [esi]
    mov  eax,encIndex
    xor  edx,edx
    mov  ecx,7
    div  ecx
    mov  ecx,edx
    inc  ecx
    ror  bl,cl
    call NextKeyByte
    xor  bl,al
    mov  [esi],bl
    inc  esi
    inc  encIndex
    dec  edi
    jmp  DecLoop
DecDone:
    ret
DecryptBytes ENDP

GreatestCommonDivisor PROC USES ebx edx
GcdLoop:
    cmp  ebx,0
    je   GcdDone
    xor  edx,edx
    div  ebx
    mov  eax,ebx
    mov  ebx,edx
    jmp  GcdLoop
GcdDone:
    ret
GreatestCommonDivisor ENDP

; Derives passphrase-based start & coprime stride (GCD(stride, pixelBytes) = 1).
DeriveStrideAndStart PROC USES eax ebx ecx edx
    cmp  pixelBytes,1
    ja   DerOk
    mov  edx,OFFSET errStride
    call SetError
    ret
DerOk:
    mov  eax,passHash
    xor  edx,edx
    div  pixelBytes
    mov  startPos,edx

    mov  eax,passHash
    shr  eax,16
    mov  ecx,pixelBytes
    dec  ecx
    xor  edx,edx
    div  ecx
    inc  edx
    mov  candidateStep,edx
DerLoop:
    mov  eax,candidateStep
    mov  ebx,pixelBytes
    call GreatestCommonDivisor
    cmp  eax,1
    je   DerFound
    inc  candidateStep
    mov  eax,candidateStep
    cmp  eax,pixelBytes
    jb   DerLoop
    mov  candidateStep,1
    jmp  DerLoop
DerFound:
    mov  eax,candidateStep
    mov  strideStep,eax
    mov  eax,startPos
    mov  currentPos,eax
    clc
    ret
DeriveStrideAndStart ENDP

AdvancePosition PROC USES eax
    mov  eax,currentPos
    add  eax,strideStep
    cmp  eax,pixelBytes
    jb   AdvDone
    sub  eax,pixelBytes
AdvDone:
    mov  currentPos,eax
    ret
AdvancePosition ENDP

; Shared Snapshot + Progress Updater for both Embed & Extract loops.
RecordBitProgress PROC USES eax ebx ecx edx edi
    cmp  totalTouchedBits,SNAPSHOT_COUNT
    jae  SnapSkip
    mov  edi,OFFSET beforeSnap
    add  edi,totalTouchedBits
    mov  eax,hexBefore
    mov  [edi],al
    mov  edi,OFFSET afterSnap
    add  edi,totalTouchedBits
    mov  eax,hexAfter
    mov  [edi],al
    mov  edi,OFFSET hiddenSnap
    add  edi,totalTouchedBits
    mov  eax,hexBit
    mov  [edi],al
SnapSkip:
    call AdvancePosition
    inc  bitLoopIndex
    inc  totalTouchedBits

    cmp  batchMode,1
    je   SkipLiveUI
    cmp  progressTotalBits,0
    je   SkipLiveUI
    mov  eax,totalTouchedBits
    mov  ecx,100
    mul  ecx
    xor  edx,edx
    div  progressTotalBits
    cmp  eax,100
    jbe  PctOk
    mov  eax,100
PctOk:
    mov  progressPercent,eax
    mov  eax,totalTouchedBits
    and  eax,127
    cmp  eax,0
    je   DoDraw
    mov  eax,bitLoopIndex
    cmp  eax,bitLoopTotal
    jne  SkipLiveUI
DoDraw:
    call DrawProgressBar
    call UpdateHexMonitor
SkipLiveUI:
    ret
RecordBitProgress ENDP

; ============================================================================
; [Lab 09] LSB EMBEDDING & EXTRACTION KERNELS (AND 0FEh / OR / TEST 1)
; ============================================================================
EmbedFrameBits PROC USES eax ebx ecx edx esi
    call ResetSnapshot
    mov  snapAvailable,1
    mov  progressPercent,0
    mov  eax,frameBits
    mov  progressTotalBits,eax
    mov  bitLoopTotal,eax
    mov  totalTouchedBits,0
    mov  bitLoopIndex,0
    cmp  batchMode,1
    je   EmbLoop
    call DrawProgressBar
EmbLoop:
    mov  eax,bitLoopIndex
    cmp  eax,frameBits
    jae  EmbDone
    mov  eax,bitLoopIndex
    shr  eax,3
    mov  esi,OFFSET frameBuffer
    add  esi,eax
    movzx ebx,BYTE PTR [esi]
    mov  ecx,bitLoopIndex
    and  ecx,7
    shr  ebx,cl
    and  ebx,1

    mov  esi,OFFSET imageBuffer
    add  esi,pixelOffset
    add  esi,currentPos
    movzx eax,BYTE PTR [esi]
    mov  hexBefore,eax
    mov  edx,eax
    and  edx,0FEh               ; Clear Bit 0
    or   edx,ebx                ; Inject cipher bit
    mov  [esi],dl
    mov  hexAfter,edx
    mov  hexBit,ebx
    mov  eax,currentPos
    mov  hexPosition,eax
    mov  eax,bitLoopIndex
    inc  eax
    mov  hexIndex,eax
    mov  eax,frameBits
    mov  hexTotal,eax
    call RecordBitProgress
    jmp  EmbLoop
EmbDone:
    mov  progressPercent,100
    cmp  batchMode,1
    je   EmbRet
    call DrawProgressBar
    call UpdateHexMonitor
EmbRet:
    ret
EmbedFrameBits ENDP

ExtractBits PROC USES eax ebx ecx edx esi edi
    mov  eax,extractCount
    shl  eax,3
    mov  bitLoopTotal,eax
    mov  bitLoopIndex,0
ExtLoop:
    mov  eax,bitLoopIndex
    cmp  eax,bitLoopTotal
    jae  ExtDone
    mov  eax,bitLoopIndex
    shr  eax,3
    mov  edi,OFFSET frameBuffer
    add  edi,extractOffset
    add  edi,eax
    mov  eax,bitLoopIndex
    and  eax,7
    cmp  eax,0
    jne  ExtReady
    mov  BYTE PTR [edi],0
ExtReady:
    mov  esi,OFFSET imageBuffer
    add  esi,pixelOffset
    add  esi,currentPos
    movzx eax,BYTE PTR [esi]
    mov  hexBefore,eax
    mov  hexAfter,eax
    xor  ebx,ebx
    test al,1                   ; Lab 09: TEST Bit 0
    jz   ExtZero
    mov  bl,1
    mov  ecx,bitLoopIndex
    and  ecx,7
    mov  edx,1
    shl  edx,cl
    or   BYTE PTR [edi],dl
ExtZero:
    mov  hexBit,ebx
    mov  eax,currentPos
    mov  hexPosition,eax
    mov  eax,totalTouchedBits
    inc  eax
    mov  hexIndex,eax
    mov  eax,progressTotalBits
    mov  hexTotal,eax
    call RecordBitProgress
    jmp  ExtLoop
ExtDone:
    ret
ExtractBits ENDP

; ============================================================================
; SHARED CORE PIPELINES (Console Mode & HTML5 Bridge Mode share identical code)
; ============================================================================
RunEmbedCore PROC USES eax ecx edx esi
    call ComputeFrameLengths
    cmp  batchMode,1
    je   SkipCapPrint
    mov  edx,OFFSET strCapTitle
    call WriteString
    call Crlf
    mov  esi,OFFSET capTable
    mov  ecx,6
    call PrintPairTable
    call Crlf
SkipCapPrint:
    mov  eax,frameLen
    cmp  eax,capacityBytes
    jbe  CapOk
    mov  edx,OFFSET errCapacity
    call SetError
    ret
CapOk:
    call HashPassphraseAndWipe
    call PackMessage
    mov  esi,OFFSET packedBuffer
    mov  ecx,packedLen
    call ChecksumData
    mov  frameChecksum,eax
    call BuildFrame
    call ResetCrypto
    mov  esi,OFFSET frameBuffer
    mov  ecx,frameLen
    call EncryptBytes
    call DeriveStrideAndStart
    jc   EmbCoreFail
    mov  logPtr1,OFFSET strLogEmbedding
    mov  logPtr2,OFFSET strEmpty
    cmp  batchMode,1
    je   EmbRun
    call DrawDashboard
EmbRun:
    call EmbedFrameBits
    call SaveOutputFile
    jc   EmbCoreFail
    mov  eax,frameBits
    mov  ecx,100
    mul  ecx
    xor  edx,edx
    div  pixelBytes
    mov  pctUsed,eax
    call WipeSecrets
    mov  logPtr1,OFFSET strLogEmbedded
    mov  logPtr2,OFFSET strLogOutput
    mov  progressPercent,100
    clc
    ret
EmbCoreFail:
    call WipeSecrets
    stc
    ret
RunEmbedCore ENDP

RunExtractCore PROC USES eax ecx edx esi edi
    call HashPassphraseAndWipe
    call DeriveStrideAndStart
    jc   ExtFail
    call ResetCrypto
    call ResetSnapshot
    mov  snapAvailable,1
    mov  progressPercent,0
    mov  progressTotalBits,64
    mov  totalTouchedBits,0
    mov  logPtr1,OFFSET strLogExtract
    mov  logPtr2,OFFSET strEmpty
    cmp  batchMode,1
    je   ExtHdr
    call DrawDashboard
ExtHdr:
    mov  extractOffset,0
    mov  extractCount,FRAME_HEADER
    call ExtractBits
    mov  esi,OFFSET frameBuffer
    mov  ecx,FRAME_HEADER
    call DecryptBytes

    cmp  BYTE PTR frameBuffer[0],'G'
    jne  ExtErrSig
    cmp  BYTE PTR frameBuffer[1],'H'
    jne  ExtErrSig
    cmp  BYTE PTR frameBuffer[2],'P'
    jne  ExtErrSig
    cmp  BYTE PTR frameBuffer[3],'X'
    jne  ExtErrSig

    movzx eax,WORD PTR frameBuffer[4]
    cmp  eax,1
    jb   ExtErrLen
    cmp  eax,MAX_MESSAGE
    ja   ExtErrLen
    mov  messageLen,eax
    movzx eax,WORD PTR frameBuffer[6]
    mov  frameChecksum,eax
    call ComputeFrameLengths
    mov  eax,frameLen
    cmp  eax,capacityBytes
    ja   ExtErrLen

    mov  eax,frameBits
    mov  progressTotalBits,eax
    mov  extractOffset,FRAME_HEADER
    mov  eax,packedLen
    mov  extractCount,eax
    call ExtractBits
    mov  esi,OFFSET frameBuffer
    add  esi,FRAME_HEADER
    mov  ecx,packedLen
    call DecryptBytes

    mov  esi,OFFSET frameBuffer
    add  esi,FRAME_HEADER
    mov  ecx,packedLen
    call ChecksumData
    cmp  eax,frameChecksum
    jne  ExtErrChk

    mov  esi,OFFSET frameBuffer
    add  esi,FRAME_HEADER
    mov  edi,OFFSET packedBuffer
    mov  ecx,packedLen
    cld
    rep  movsb
    call UnpackMessage
    jc   ExtFail

    mov  eax,frameBits
    mov  ecx,100
    mul  ecx
    xor  edx,edx
    div  pixelBytes
    mov  pctUsed,eax
    call WipeSecrets
    mov  logPtr1,OFFSET strLogExtracted
    mov  logPtr2,OFFSET strLogRecovered
    mov  progressPercent,100
    clc
    ret
ExtErrSig:
    mov  edx,OFFSET errNoMessage
    call SetError
    jmp  ExtFail
ExtErrLen:
    mov  edx,OFFSET errBadLength
    call SetError
    jmp  ExtFail
ExtErrChk:
    mov  edx,OFFSET errBadChecksum
    call SetError
ExtFail:
    call WipeSecrets
    stc
    ret
RunExtractCore ENDP

; ============================================================================
; INTERACTIVE MENU HANDLERS
; ============================================================================
EmbedOperation PROC USES eax ebx ecx edx esi edi
    mov  al,CLR_BORDER
    mov  edx,OFFSET strEmbedTitle
    call FormHeader
    call PromptAndLoadBMP
    jc   OpFail1
    call CheckOutputName
    jc   OpFail1
    call DisplayBMPHeader

    mov  edx,OFFSET strPromptMsg
    call WriteString
    call Crlf
    mov  edi,OFFSET messageBuffer
    mov  ecx,MAX_MESSAGE
    mov  bl,0
    call ReadAsciiInput
    mov  messageLen,eax
    cmp  eax,0
    jne  GotMsg
    mov  edx,OFFSET errEmptyMessage
    call SetError
    jmp  OpFail1
GotMsg:
    mov  edx,OFFSET strPromptPass
    call WriteString
    mov  edi,OFFSET passBuffer
    mov  ecx,MAX_PASSPHRASE
    mov  bl,'*'
    call ReadAsciiInput
    mov  passLen,eax
    cmp  eax,0
    jne  GotPass1
    mov  edx,OFFSET errEmptyPass
    call SetError
    jmp  OpFail1
GotPass1:
    call RunEmbedCore
    jc   OpFail1

    mov  al,CLR_OK
    mov  edx,OFFSET strSuccessTitle
    call FormHeader
    mov  edx,OFFSET strDoneEmbed1
    call WriteString
    call Crlf
    mov  edx,OFFSET strDoneEmbed2
    call WriteString
    call Crlf
    call Crlf
    mov  esi,OFFSET doneTable
    mov  ecx,5
    call PrintPairTable
    call Crlf
    mov  edx,OFFSET strDoneMaxChange
    call WriteString
    call Crlf
    mov  edx,OFFSET strDoneDumpHint
    call WriteString
    call Crlf
    call PauseScreen
    ret
OpFail1:
    call WipeSecrets
    call ShowOperationError
    ret
EmbedOperation ENDP

ExtractOperation PROC USES eax ebx ecx edx edi
    mov  al,CLR_BORDER
    mov  edx,OFFSET strExtractTitle
    call FormHeader
    call PromptAndLoadBMP
    jc   OpFail2
    call DisplayBMPHeader

    mov  edx,OFFSET strPromptPass
    call WriteString
    mov  edi,OFFSET passBuffer
    mov  ecx,MAX_PASSPHRASE
    mov  bl,'*'
    call ReadAsciiInput
    mov  passLen,eax
    cmp  eax,0
    jne  GotPass2
    mov  edx,OFFSET errEmptyPass
    call SetError
    jmp  OpFail2
GotPass2:
    call RunExtractCore
    jc   OpFail2

    mov  al,CLR_OK
    mov  edx,OFFSET strSuccessTitle
    call FormHeader
    mov  edx,OFFSET strDoneExtract1
    call WriteString
    call Crlf
    call Crlf
    mov  al,CLR_TEXT
    call SetColor
    mov  edx,OFFSET messageBuffer
    call WriteString
    call Crlf
    call Crlf
    mov  eax,messageLen
    mov  edx,OFFSET strDoneMsgLen
    call PrintLabelDec
    mov  al,CLR_OK
    call SetColor
    mov  edx,OFFSET strDoneExtract2
    call WriteString
    call Crlf
    call PauseScreen
    ret
OpFail2:
    call WipeSecrets
    call ShowOperationError
    ret
ExtractOperation ENDP

InspectOperation PROC USES eax edx
    mov  al,CLR_BORDER
    mov  edx,OFFSET strInspectTitle
    call FormHeader
    call PromptAndLoadBMP
    jc   InsFail
    call DisplayBMPHeader
    call PauseScreen
    ret
InsFail:
    call ShowOperationError
    ret
InspectOperation ENDP

MemoryComparison PROC USES eax ebx ecx edx esi
    mov  al,CLR_BORDER
    mov  edx,OFFSET strMemoryTitle
    call FormHeader
    cmp  snapAvailable,0
    jne  MemAvail
    mov  al,CLR_ERR
    call SetColor
    mov  edx,OFFSET strMemNone
    call WriteString
    call Crlf
    call PauseScreen
    ret
MemAvail:
    mov  al,CLR_TITLE
    call SetColor
    mov  edx,OFFSET strMemBefore
    call WriteString
    call Crlf
    mov  al,CLR_MUTED
    call SetColor
    mov  esi,OFFSET beforeSnap
    mov  ecx,SNAPSHOT_COUNT
    mov  ebx,1
    call DumpMem
    call Crlf

    mov  al,CLR_TITLE
    call SetColor
    mov  edx,OFFSET strMemAfter
    call WriteString
    call Crlf
    mov  al,CLR_OK
    call SetColor
    mov  esi,OFFSET afterSnap
    mov  ecx,SNAPSHOT_COUNT
    mov  ebx,1
    call DumpMem
    call Crlf

    mov  al,CLR_TITLE
    call SetColor
    mov  edx,OFFSET strMemBits
    call WriteString
    call Crlf
    mov  al,CLR_TEXT
    call SetColor
    mov  esi,OFFSET hiddenSnap
    mov  ecx,SNAPSHOT_COUNT
    call WriteBitBytes
    call Crlf
    call Crlf
    mov  al,CLR_MUTED
    call SetColor
    mov  edx,OFFSET strMemExplain1
    call WriteString
    call Crlf
    mov  edx,OFFSET strMemExplain2
    call WriteString
    call Crlf
    call PauseScreen
    ret
MemoryComparison ENDP

HelpOperation PROC USES eax edx
    mov  al,CLR_BORDER
    mov  edx,OFFSET strHelpTitle
    call FormHeader
    mov  edx,OFFSET strHelpBlock
    call WriteString
    call PauseScreen
    ret
HelpOperation ENDP

; ============================================================================
; [Lab 05 & Lab 08] HTML5 BRIDGE MODE (BatchResult STRUCT via Irvine32 File I/O)
; ============================================================================
ParseJobLine PROC USES ecx edx edi
    xor  edx,edx
PjlLoop:
    mov  al,[esi]
    cmp  al,0
    je   PjlDone
    inc  esi
    cmp  al,10
    je   PjlDone
    cmp  al,13
    je   PjlLoop
    cmp  edx,ecx
    jae  PjlLoop
    mov  [edi+edx],al
    inc  edx
    jmp  PjlLoop
PjlDone:
    mov  BYTE PTR [edi+edx],0
    mov  eax,edx
    ret
ParseJobLine ENDP

; Populates BatchResult STRUCT in RAM and writes "gp_result.bin" via WriteToFile.
WriteBatchResult PROC USES eax ebx ecx edx esi edi
    mov  edi,OFFSET batchRes
    mov  ecx,SIZEOF BatchResult
    call ZeroBuffer

    mov  ebx,OFFSET batchRes
    mov  (BatchResult PTR [ebx]).resMagic,31525047h     ; "GPR1"
    movzx eax,jobOp
    sub  eax,'0'
    mov  (BatchResult PTR [ebx]).resOp,eax

    cmp  hasError,1
    je   WbrError

    mov  (BatchResult PTR [ebx]).resStatus,1
    cld
    ; Copy all 14 contiguous telemetry DWORDs (fileBytes..pctUsed) in one block!
    mov  esi,OFFSET fileBytes
    mov  edi,ebx
    add  edi,BatchResult.resFileBytes
    mov  ecx,14
    rep  movsd

    mov  al,snapAvailable
    mov  (BatchResult PTR [ebx]).resSnapAvail,al

    ; Copy all 3 contiguous 32-byte snapshot arrays (96 bytes total)!
    mov  esi,OFFSET beforeSnap
    mov  edi,ebx
    add  edi,BatchResult.resBefore
    mov  ecx,SNAPSHOT_COUNT * 3
    rep  movsb

    cmp  jobOp,'2'
    jne  WbrFlush
    mov  esi,OFFSET messageBuffer
    mov  edi,ebx
    add  edi,BatchResult.resText
    mov  ecx,messageLen
    cmp  ecx,MAX_MESSAGE
    jbe  WbrCopyMsg
    mov  ecx,MAX_MESSAGE
WbrCopyMsg:
    rep  movsb
    jmp  WbrFlush

WbrError:
    mov  (BatchResult PTR [ebx]).resStatus,0
    mov  esi,errorPtr
    cmp  esi,0
    jne  WbrErrPtrOk
    mov  esi,OFFSET errBatchOp
WbrErrPtrOk:
    mov  edi,ebx
    add  edi,BatchResult.resText
    mov  ecx,MAX_MESSAGE
WbrErrCopy:
    mov  al,[esi]
    mov  [edi],al
    cmp  al,0
    je   WbrFlush
    inc  esi
    inc  edi
    loop WbrErrCopy

WbrFlush:
    mov  edx,OFFSET strResultFile
    call CreateOutputFile
    cmp  eax,INVALID_HANDLE_VALUE
    je   WbrDone
    mov  fileHandle,eax
    mov  ecx,SIZEOF BatchResult
    mov  edx,OFFSET batchRes
    call WriteToFile
    mov  eax,fileHandle
    call CloseFile
WbrDone:
    ret
WriteBatchResult ENDP

TryRunBatchJob PROC USES eax ebx ecx edx esi edi
    mov  batchMode,0
    mov  edx,OFFSET strJobFile
    call OpenInputFile
    cmp  eax,INVALID_HANDLE_VALUE
    je   NoJobFound

    mov  fileHandle,eax
    mov  ecx,MAX_JOB_SIZE - 1
    mov  edx,OFFSET jobBuffer
    call ReadFromFile
    jc   JobReadErr
    mov  jobBytes,eax
    mov  BYTE PTR jobBuffer[eax],0
    mov  eax,fileHandle
    call CloseFile

    mov  batchMode,1
    mov  esi,OFFSET jobBuffer
    mov  edi,OFFSET opTempBuffer
    mov  ecx,8
    call ParseJobLine
    mov  al,BYTE PTR [opTempBuffer]
    mov  jobOp,al

    mov  edi,OFFSET filenameBuffer
    mov  ecx,260
    call ParseJobLine

    mov  edi,OFFSET passBuffer
    mov  ecx,MAX_PASSPHRASE
    call ParseJobLine
    mov  passLen,eax

    mov  edi,OFFSET messageBuffer
    mov  ecx,MAX_MESSAGE
    call ParseJobLine
    mov  messageLen,eax

    cmp  BYTE PTR filenameBuffer[0],0
    jne  JobHasFile
    mov  edx,OFFSET errEmptyFilename
    call SetError
    jmp  JobFail
JobHasFile:
    cmp  jobOp,'1'
    je   JobEmbed
    cmp  jobOp,'2'
    je   JobExtract
    cmp  jobOp,'3'
    je   JobInspect
    mov  edx,OFFSET errBatchOp
    call SetError
    jmp  JobFail

JobEmbed:
    call CheckOutputName
    jc   JobFail
    call LoadBMPFile
    jc   JobFail
    cmp  messageLen,0
    jne  JobMsgOk
    mov  edx,OFFSET errEmptyMessage
    call SetError
    jmp  JobFail
JobMsgOk:
    call ValidateMessageText
    jc   JobFail
    cmp  passLen,0
    jne  JobPass1Ok
    mov  edx,OFFSET errEmptyPass
    call SetError
    jmp  JobFail
JobPass1Ok:
    call RunEmbedCore
    jc   JobFail
    call WriteBatchResult
    ret

JobExtract:
    call LoadBMPFile
    jc   JobFail
    cmp  passLen,0
    jne  JobPass2Ok
    mov  edx,OFFSET errEmptyPass
    call SetError
    jmp  JobFail
JobPass2Ok:
    call RunExtractCore
    jc   JobFail
    call WriteBatchResult
    ret

JobInspect:
    call LoadBMPFile
    jc   JobFail
    call WriteBatchResult
    ret

JobReadErr:
    mov  eax,fileHandle
    call CloseFile
    mov  batchMode,1
    mov  edx,OFFSET errReadFile
    call SetError
JobFail:
    call WipeSecrets
    call WriteBatchResult
NoJobFound:
    ret
TryRunBatchJob ENDP

END main
