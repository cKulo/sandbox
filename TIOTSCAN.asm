         PRINT ON,GEN                                                   00010000
TIOTSCAN TITLE '*** TIOTSCAN    SCAN TASK INPUT OUTPUT TABLE ***'       00020001
TIOTSCAN AMODE 31                                                       00030000
TIOTSCAN RMODE ANY                                                      00040000
TIOTSCAN CSECT                                                          00050000
         SAVE  (14,12),,TIOTSCAN--&SYSDATE-&SYSTIME--CHRISTIAN-KULOVITS 00060000
         LR    10,15                   ESTABLISH ADDRESSABILITY         00070000
         USING TIOTSCAN,10                                              00080000
         LA    15,LSA                  ADDRESS OF LSA                   00090000
         ST    15,8(13)                CHAIN TO HSA                     00100000
         ST    13,4(15)                CHAIN TO LSA                     00110000
         LR    13,15                   SET NEW SA                       00120000
*                                                                       00130000
         ST    1,CPPLP                 SAVE ADDRESS OF CPPL             00140000
*                                                                       00150000
INITMTPL DS    0H                      INIT IKJEFF02 PARMLIST           00160000
         LA    15,MTCSECTP             ADDRESS OF MESSAGE DESCRIPTOR    00170000
*        USING MTDSECTD,15                                              00180000
         ST    15,MTPLPTR                                               00190000
         ST    1,MTCPPLP               A(CPPL)                          00200000
*                                                                       00210000
         L     15,=V(TSCANM)           ADDRESS OF MESSAGE TABLE         00220000
         ST    15,MTCSECTP                                              00230000
         OI    MTSW1,MTPUTLSW          ISSUE MESSAGE AS PUTLINE         00240000
*        OI    MTSW1,MTWTPSW           ISSUE ERROR MSG AS WTP           00250000
         OI    MTSW2,MTFMT             REQUEST EXTENDED FORMAT OF PARML 00260000
*                                                                       00270000
INITGF   DS    0H                      INIT GNRLFAIL PARMLIST           00280000
         ST    1,GFCPPLP               A(CPPL)                          00290000
*        OI    GFBITS,GFWTPSW          ISSUE ERROR MSG AS WTP           00300000
*                                                                       00310000
INITPPL  DS    0H                      INIT IKJPARS PARMLIST            00320000
         LM    1,4,0(1)                                                 00330000
         ST    1,PPLCBUF               A(COMMAND BUFFER)                00340000
         ST    2,PPLUPT                A(USER PROFILE TABLE)            00350000
         ST    4,PPLECT                A(ENVIRONMENT CONTROL TABLE)     00360000
*                                                                       00370000
         XC    FLAG,FLAG               CLEAR FLAG                       00370112
*                                                                       00371012
         LA    15,255                                                   00380000
         SLL   15,24                                                    00390000
         ST    15,ANS                  PRESET ANS WITH X'FF000000'      00400000
*                                                                       00410000
         CALLTSSR EP=IKJPARS,MF=(E,PPL)                                 00420000
*                                                                       00430000
         LTR   15,15                                                    00440000
         BNZ   BADPARS                                                  00450000
         L     9,ANS                                                    00460000
         USING IKJPARMD,9                                               00470000
*                                                                       00480000
DDN000   DS    0H                                                       00550009
         MVI   DDNAME,C' '                                              00551011
         MVC   DDNAME+1(L'DDNAME-1),DDNAME                              00552011
         CLC   DDNKWD,=H'1'            DDNAME KEYWORD PRESENT ?         00560009
         BNE   DSN000                  NO ...                           00570011
*                                                                       00620009
         TM    DDNOP+6,X'80'           PARAMETER IS PRESENT ?           00640009
         BNO   DSN000                  NO ...                           00650011
         L     14,DDNOP                A(DDNAME PARM)                   00730009
         LH    15,DDNOP+4              L'DDNAME PARM                    00731009
         BCTR  15,0                                                     00740009
         MVC   DDNAME(1),0(14)                                          00741009
         EX    15,*-6                                                   00742009
*                                                                       00750009
DSN000   DS    0H                                                       00760009
         MVI   DSNAME,C' '                                              00760211
         MVC   DSNAME+1(L'DSNAME-1),DSNAME                              00760311
         CLC   DSNKWD,=H'1'            DSNAME KEYWORD PRESENT ?         00760411
         BNE   VOL000                  NO ...                           00760511
*                                                                       00760611
         TM    DSNOP+6,X'80'           DSNAME PARAMETER IS PRESENT ?    00760811
         BNO   VOL000                  NO ...                           00760911
         L     14,DSNOP                A(DSNAME PARM)                   00761011
         LH    15,DSNOP+4              L'DSNAME PARM                    00761111
         BCTR  15,0                                                     00761211
         MVC   DSNAME(1),0(14)                                          00761311
         EX    15,*-6                                                   00761411
*                                                                       00761709
VOL000   DS    0H                                                       00761811
         MVI   VOLSER,C' '                                              00762011
         MVC   VOLSER+1(L'VOLSER-1),VOLSER                              00762111
         CLC   VOLKWD,=H'1'            VOLSER KEYWORD PRESENT ?         00762211
         BNE   TIO000                  NO ...                           00762311
*                                                                       00762411
         TM    VOLOP+6,X'80'           VOLSER PARAMETER IS PRESENT ?    00762611
         BNO   TIO000                  NO ...                           00762711
         L     14,VOLOP                A(VOLSER PARM)                   00762811
         LH    15,VOLOP+4              L'VOLSER PARM                    00762911
         BCTR  15,0                                                     00763011
         MVC   VOLSER(1),0(14)                                          00763111
         EX    15,*-6                                                   00763211
*                                                                       00763311
TIO000   DS    0H                                                       00764009
         L     1,PSATOLD-PSA(0)                                         00780004
         L     2,TCBTIO-TCB(1)                                          00790004
         USING TIOT1,2                                                  00800004
TIO100   DS    0H                                                       00810004
         CLI   TIOELNGH,X'00'          NO MORE ENTRIES IN TIOT ?        00820004
         BE    TIO999                  YES ...                          00830004
         TM    TIOESTTA,TIOSLTYP       FREED TIOT ENTRY ?               00840004
         BO    TIO900                  YES ...                          00850004
         CLI   TIOEDDNM,C' '                                            00900009
         BE    TIO110                                                   00900109
         MVC   CCTDDN,TIOEDDNM                                          00900209
         OI    FLAG,DD1CCT                                              00900317
TIO110   DS    0H                                                       00900717
         CLI   DDNAME,C' '                                              00900809
         BE    TIO120                                                   00900909
         CLC   CCTDDN,DDNAME                                            00901009
         BNE   TIO900                                                   00901109
TIO120   DS    0H                                                       00901209
         MVC   PTDDN,TIOEDDNM                                           00902009
*                                                                       00910004
         SR    1,1                                                      00920004
         ICM   1,B'0111',TIOEJFCB      A(JFCB)                          00930004
         USING JFCB,1                                                   00940004
         MVC   PTDSN,JFCBDSNM          COPY DSNAME                      00960119
         TM    TIOELINK,TIOTTERM       DEVICE IS A TERMINAL             00960419
         BNO   TIO202                  NO ...                           00960519
         MVI   PTDSN,C' '                                               00960619
         MVC   PTDSN+1(L'PTDSN-1),PTDSN                                 00960719
         MVC   PTDSN(8),=C'TERMFILE'                                    00960821
TIO202   DS    0H                                                       00960919
         CLI   DSNAME,C' '                                              00961020
         BE    TIO300                                                   00962020
         CLC   DSNAME,PTDSN                                             00970019
         BNE   TIO900                                                   00980011
*                                                                       00991011
TIO300   DS    0H                                                       00992019
         CLI   VOLSER,C' '                                              01000011
         BE    TIO320                                                   01010011
         CLC   VOLSER,JFCBVOLS                                          01020011
         BNE   TIO900                                                   01030011
TIO320   DS    0H                                                       01041011
         MVC   PTVOL,JFCBVOLS                                           01050007
         DROP  1                                                        01051009
*                                                                       01060008
         OI    FLAG,SETRC0             SET ANY ALLOCATIONS FOUND        01060117
         TM    FLAG,DD1CCT             FIRST LINE OF CONCATENATION ?    01060217
         BNO   TIO400                  NO ...                           01060317
         NI    FLAG,255-DD1CCT         RESET FLAG                       01060417
         MVC   PTDDN,CCTDDN            MOVE DDNAME                      01060517
*                                                                       01061014
TIO400   DS    0H                                                       01062014
         LA    0,PTLINE                                                 01070008
         ST    0,MTADDR+I1                                              01080008
         LA    0,PTLNG                                                  01090007
         ST    0,MTLEN+I1                                               01100007
         MVC   MTMSGID,=C'TIOT'                                         01120004
         CALLTSSR EP=IKJEFF02,MF=(E,MTPARML)                            01130004
*                                                                       01140004
TIO900   DS    0H                                                       01150004
         SR    1,1                                                      01160004
         IC    1,TIOELNGH                                               01170004
         LA    2,0(1,2)                                                 01180004
         B     TIO100                                                   01190004
TIO999   DS    0H                                                       01200004
*                                                                       01210004
         TM    FLAG,SETRC0                                              01211012
         BO    RC00                                                     01212012
         B     RC04                                                     01213012
*                                                                       01230000
BADPARS  DS    0H                                                       01240000
         ST    15,GFRCODE              SAVE ERROR RETURN CODE           01250000
*        MVC   GFCALLID,=AL2(GFPARSE)  SET CALLERS ID                   01260000
         XC    ECB,ECB                 CLEAR ECB                        01270000
         LA    15,ECB                                                   01280000
         ST    15,GFECBP               STORE ADDRESS OF ECB             01290000
         LINK  EP=IKJEFF19,PARAM=GFPARMS                                01300000
*                                                                       01310000
RC12     DS    0H                                                       01320000
         LA    3,12                                                     01330000
         B     RET000                                                   01340000
RC04     DS    0H                                                       01380000
         LA    3,4                                                      01390000
         B     RET000                                                   01400000
RC00     DS    0H                                                       01410000
         LA    3,0                                                      01420000
*                                                                       01430000
RET000   DS    0H                                                       01440000
         IKJRLSA ANS       RELEASE VIRTUAL STORAGE ALLOCATED BY IKJPARS 01450000
*                                                                       01460000
         LR    15,3                                                     01470000
*                                                                       01480000
RETURN   DS    0H                                                       01490000
         L     13,4(13)                GET A(HSA)                       01500000
         RETURN (14,12),T,RC=(15)                                       01510000
*                                                                       01520000
         EJECT                                                          01690000
*---------------------------------------------------------------------* 01700000
*        DECLARATIONS                                                   01710000
*---------------------------------------------------------------------* 01720000
LSA      DC    18A(0)                                                   01730000
*                                                                       01740000
CPPLP    DS    A                       A(CPPL)                          01750000
*                                                                       01780000
FLAG     DC    X'00'                                                    01781012
SETRC0   EQU   X'80'                                                    01782012
DD1CCT   EQU   X'40'                                                    01783017
*                                                                       01790012
PTLINE   DS    0C                                                       01820007
PTDDN    DS    CL8                                                      01830007
         DC    C'  '                                                    01840007
PTDSN    DS    CL44                                                     01850007
         DC    C'  '                                                    01860007
PTVOL    DS    CL30                                                     01870007
PTLNG    EQU   *-PTLINE                                                 01880007
*                                                                       01890007
CCTDDN   DS    CL8                                                      01900009
*                                                                       01901009
DDNAME   DS    CL8                                                      01902009
DSNAME   DS    CL44                                                     01910009
VOLSER   DS    CL6                                                      01920009
*                                                                       01930009
PPL      DS    0A                                                       02050000
PPLUPT   DC    A(0)                                                     02060000
PPLECT   DC    A(0)                                                     02070000
PPLECB   DC    A(ECB)                                                   02080000
PPLPCL   DC    A(TIOTPPL)                                               02090000
PPLANS   DC    A(ANS)                                                   02100000
PPLCBUF  DC    A(0)                                                     02110000
PPLUWA   DC    A(0)                                                     02120000
*                                                                       02130000
ECB      DC    F'0'                                                     02140000
ANS      DC    F'0'                                                     02150000
*                                                                       02160000
         IKJEFFGF GFDSECT=NO           GNRLFAIL PARMLIST                02170000
*                                                                       02180000
         IKJEFFMT MTDSECT=NO,MTFORMAT=NEW,MTNINST=4                     02190012
I1       EQU   0                                                        02200000
I2       EQU   I1+8                                                     02210000
I3       EQU   I2+8                                                     02220000
I4       EQU   I3+8                                                     02230000
*                                                                       02290000
         LTORG                                                          02300000
         EJECT                                                          02310000
*---------------------------------------------------------------------* 02320000
*        COMMAND SYNTAX                                                 02330000
*---------------------------------------------------------------------* 02340000
*                                                                       02350000
*        TIOTSCAN                                                       02360003
*                   DDNAME(........)                                    02370003
*                   DSNAME(..........)                                  02380003
*                   VOLSER(..........)                                  02390009
*                                                                       02400000
*---------------------------------------------------------------------* 02410000
         EJECT                                                          02420000
*---------------------------------------------------------------------* 02430000
*        IKJPARS PARAMETER LIST                                         02440000
*---------------------------------------------------------------------* 02450000
TIOTPPL  IKJPARM                                                        02460000
*                                                                       02470000
DDNKWD   IKJKEYWD                                                       02480009
         IKJNAME 'DDNAME',ALIAS=('FILE'),SUBFLD=DDNSF                   02490009
DSNKWD   IKJKEYWD                                                       02500009
         IKJNAME 'DSNAME',ALIAS=('DATASET'),SUBFLD=DSNSF                02510009
VOLKWD   IKJKEYWD                                                       02520009
         IKJNAME 'VOLUME',ALIAS=('VOLSER'),SUBFLD=VOLSF                 02530009
*                                                                       02540009
DDNSF    IKJSUBF                                                        02550009
DDNOP    IKJPOSIT DSNAME,DDNAM,PROMPT='DDNAME'                          02560010
*                                                                       02570009
DSNSF    IKJSUBF                                                        02580009
DSNOP    IKJPOSIT DSNAME,USID,PROMPT='DATA SET NAME'                    02590009
*                                                                       02600009
VOLSF    IKJSUBF                                                        02610009
VOLOP    IKJIDENT 'VOLUME SERIAL',UPPERCASE,                           X02620009
               FIRST=ALPHANUM,OTHER=ALPHANUM,MAXLNTH=6,                X02630009
               PROMPT='VOLUME SERIAL'                                   02640009
*                                                                       02650000
         IKJENDP                                                        02660000
         EJECT                                                          02670000
*---------------------------------------------------------------------* 02680000
*        DSECTS                                                         02690000
*---------------------------------------------------------------------* 02700000
*                                                                       02710000
*                                                                       02720000
         CVT   DSECT=YES                                                02730000
         IKJCPPL                                                        02750000
         IHAPSA                                                         02770004
         IKJTCB                                                         02780004
         IEFTIOT1                                                       02790005
JFCB     DSECT                                                          02800004
         ORG   *+16                                                     02810005
         IEFJFCBN                                                       02820004
*                                                                       02830000
         TITLE '*** TSCANM    Message Table Csect ***'                  02840000
*---------------------------------------------------------------------* 02850000
*        MESSAGE TABLE                                                  02860000
*---------------------------------------------------------------------* 02870000
         SPACE 3                                                        02880000
TSCANM   CSECT                                                          02890000
         PRINT ON,NOGEN                                                 02910000
         IKJTSMSG (' ',),TIOT                                           03090018
*                                                                       03160000
         END   TIOTSCAN                                                 03180000
