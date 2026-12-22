VSBROWSE TITLE 'VSBROWSE    BROWSE A VSAM DATASET'                      00010000
VSBROWSE AMODE 31                                                       00020002
VSBROWSE RMODE ANY                                                      00030002
VSBROWSE CSECT                                                          00040000
         SAVE  (14,12),,VSBROWSE--&SYSDATE-&SYSTIME--CHRISTIAN-KULOVITS 00050000
         LR    11,15                   LOAD FIRST BASE REGISTER         00060000
         USING VSBROWSE,11                                              00070000
         LA    15,LSA                                                   00080000
         ST    15,8(13)                SAVE IN HSA                      00090000
         ST    13,4(15)                SAVE IN LSA                      00100000
         LR    13,15                                                    00110000
*                                                                       00120000
         LA    2,BRRLSA                                                 00130000
         ST    2,DLGDATA                                                00140000
*                                                                       00150000
         L     0,ISPWXTRN              GET A(ISPF INTERFACE ROUTINE)    00160000
         LTR   0,0                     RESOLVED DURING LINK EDITOR ?    00170000
         BNZ   SKIPLOAD                YES ...                          00180000
         LOAD  EP=ISPLINK              LOAD INTERFACE ROUTINE           00190000
SKIPLOAD DS    0H                                                       00200000
         ST    0,ISPLINKA                                               00210000
*                                                                       00220000
         L     15,ISPLINKA                                              00230000
         CALL  (15),(VDEFINE,VNMSG,MSG,CHAR,MSGL),VL,MF=(E,MFL)         00240000
*                                                                       00250000
         L     15,ISPLINKA                                              00260000
         CALL  (15),(VDEFINE,VNRCODES,REQCODES,HEX,RCL),VL,MF=(E,MFL)   00270000
*                                                                       00280000
         L     15,ISPLINKA                                              00290000
         CALL  (15),(VCOPY,VDEFDSN,DSNL,DSNA),VL,MF=(E,MFL)             00300000
         CH    15,=H'8'                VARIABLE FOUND ?                 00310000
         BNL   RC08                    NO ...                           00320000
*                                                                       00330000
         L     1,DSNL                  GET LENGTH OF DSN                00340000
         STH   1,TU02+4                SET LENGTH IN TEXT UNIT          00350000
         L     15,DSNA                 GET A(DSN)                       00360000
         BCTR  1,0                                                      00370000
         EX    1,MOVEDSN               MOVE DSN INTO TEXT UNIT          00380000
*                                                                       00390000
         MVC   TU55+6(8),=CL8' '                                        00400000
*                                                                       00410000
         LA    1,DYNRBPTR                                               00420000
         SVC   99                      PERFORM DYNALLOC                 00430000
*                                                                       00440000
         LTR   15,15                   ALLOCATION ERROR ?               00450000
         BZ    ACB100                  NO ...                           00460000
         STM   15,0,REQCODES                                            00470000
         MVC   MSG,ERROR010                                             00480000
         B     RC12                                                     00490000
*                                                                       00500000
ACB100   DS    0H                                                       00510000
*                                                                       00510100
         STORAGE OBTAIN,LENGTH=4096,BNDRY=PAGE                          00510202
         ST    1,MAPPTR                                                 00510301
         LA    0,X'0D'                                                  00510411
         SVC   214                                                      00510510
         DIV   IDENTIFY,DDNAME=TU55+5,TYPE=DA,ID=LDSID                  00511003
         DIV   ACCESS,ID=LDSID,MODE=READ                                00512000
         LA    0,X'04'                                                  00513010
         SVC   214                                                      00514010
*                                                                       01390000
         L     15,ISPLINKA                                              01400000
         CALL  (15),(CONTROL,ERRORS,RETURN),VL,MF=(E,MFL)               01410000
*                                                                       01420000
         L     15,ISPLINKA                                              01430000
         CALL  (15),(BRIF,TU02+6,RECFMU,LRECL,READRTN,0,DLGDATA),VL,   X01440000
               MF=(E,MFL)                                               01450000
*                                                                       01460000
CLS100   DS    0H                                                       01470000
         LR    5,15                                                     01480000
         L     15,ISPLINKA                                              01490000
         CALL  (15),(CONTROL,ERRORS,CANCEL),VL,MF=(E,MFL)               01500000
*                                                                       01510000
         LA    0,X'0D'                                                  01511011
         SVC   214                                                      01512010
         DIV   UNACCESS,ID=LDSID                                        01512100
         DIV   UNIDENTIFY,ID=LDSID                                      01513000
         LA    0,X'04'                                                  01514010
         SVC   214                                                      01515010
*                                                                       01530000
         LA    1,DYNRB                                                  01540000
         USING S99RB,1                                                  01550000
         MVI   S99VERB,S99VRBUN        REQUEST = UNALLOCATION           01560000
         DROP  1                                                        01570000
         OI    DYNTU1,X'80'            USE TU02 ONLY                    01580000
         LA    1,DYNRBPTR                                               01590000
         SVC   99                      FREE DATASET                     01600000
         LR    15,5                                                     01610000
         B     RCXX                                                     01620000
*                                                                       01840000
FRD210   DS    0H                                                       01880000
         LA    1,DYNRB                                                  01890000
         USING S99RB,1                                                  01900000
         MVI   S99VERB,S99VRBUN        REQUEST = UNALLOCATION           01910000
         DROP  1                                                        01920000
         OI    DYNTU1,X'80'            USE TU02 ONLY                    01930000
         LA    1,DYNRBPTR                                               01940000
         SVC   99                      FREE DATASET                     01950000
         B     RC08                                                     01960000
*                                                                       01970000
RC00     DS    0H                                                       01980000
         LA    15,0                                                     01990000
         B     RCXX                                                     02000000
RC04     DS    0H                                                       02010000
         LA    15,4                                                     02020000
         B     RCXX                                                     02030000
RC08     DS    0H                                                       02040000
         LA    15,8                                                     02050000
         B     RCXX                                                     02060000
RC12     DS    0H                                                       02070000
         LA    15,12                                                    02080000
         B     RCXX                                                     02090000
RC16     DS    0H                                                       02100000
         LA    15,16                                                    02110000
         B     RCXX                                                     02120000
RC20     DS    0H                                                       02130000
         LA    15,20                                                    02140000
*                                                                       02150000
RCXX     DS    0H                                                       02160000
         LR    5,15                    SAVE RETURN CODE                 02170000
*                                                                       02180000
         L     15,ISPLINKA                                              02181000
         CALL  (15),(VPUT,VNMSG),VL,MF=(E,MFL)                          02182000
         L     15,ISPLINKA                                              02182100
         CALL  (15),(VPUT,VNRCODES),VL,MF=(E,MFL)                       02182200
*                                                                       02182300
         L     0,ISPWXTRN              GET A(ISPF INTERFACE ROUTINE)    02182400
         LTR   0,0                     RESOLVED DURING LINK EDITOR ?    02182500
         BNZ   SKIPDEL                 YES ...                          02182600
         DELETE EP=ISPLINK             DELETE INTERFACE ROUTINE         02182700
SKIPDEL  DS    0H                                                       02182800
         STORAGE RELEASE,LENGTH=4096,ADDR=MAPPTR                        02182902
         LR    15,5                    RELOAD RETURN CODE               02183000
         L     13,4(13)                                                 02183100
         RETURN (14,12),T,RC=(15)                                       02184000
*                                                                       02185000
*                                                                       02186000
LSA      DS    18F                                                      02187000
*                                                                       02188000
ISPWXTRN DC    A(ISPLINK)                                               02189000
ISPLINKA DC    A(0)                                                     02190000
         WXTRN ISPLINK                                                  02200000
*                                                                       02210000
CONTROL  DC    CL8'CONTROL'                                             02220000
ERRORS   DC    CL8'ERRORS'                                              02230000
CANCEL   DC    CL8'CANCEL'                                              02240000
RETURN   DC    CL8'RETURN'                                              02250000
VDEFINE  DC    CL8'VDEFINE'                                             02260000
VPUT     DC    CL8'VPUT'                                                02270000
VCOPY    DC    CL8'VCOPY'                                               02280000
DISPLAY  DC    CL8'DISPLAY'                                             02290000
BRIF     DC    CL8'BRIF'                                                02300000
*                                                                       02310000
VNMSG    DC    C'(MSG)'                                                 02320000
VNRCODES DC    C'(RETCODE RSNCODE)'                                     02330000
VDEFDSN  DC    C'(CLUSTER)'                                             02340000
*                                                                       02350000
HEX      DC    CL8'HEX'                                                 02360000
CHAR     DC    CL8'CHAR'                                                02370000
*                                                                       02380000
PANEL    DC    CL8'VSBROWSE'                                            02390000
*                                                                       02400000
RECFMU   DC    CL2'U'                                                   02410000
*                                                                       02420000
READRTN  DC    A(BRREAD)                                                02430000
*                                                                       02440000
DYNRBPTR DC    A(DYNRB+X'80000000')                                     02450000
*                                                                       02460000
DYNRB    DS    0A                      SVC99 REQUEST BLOCK              02470000
         DC    AL1(20)                 LENGTH OF RB                     02480000
         DC    AL1(S99VRBAL)                                            02490000
         DC    H'0'                    FLAG1                            02500000
         DC    H'0'                    S99ERROR                         02510000
         DC    H'0'                    S99INFO                          02520000
         DC    A(DYNTUPL)              A(TEXT UNIT POINTER LIST)        02530000
         DC    F'0'                    RESERVED                         02540000
         DC    F'0'                    FLAG2                            02550000
*                                                                       02560000
DYNTUPL  DS    0F                      TEXT UNIT POINTER LIST           02570000
DYNTU1   DC    A(TU02)                                                  02580000
         DC    A(TU04)                                                  02590000
         DC    A(TU55+X'80000000')                                      02600000
*                                                                       02610000
TU02     DC    X'0002',AL2(1),AL2(0),CL54' '       DSN=...              02620000
TU04     DC    AL2(DALSTATS),AL2(1),AL2(1),X'08'   DISP=SHR             02630000
TU55     DC    X'0055',AL2(1),AL2(8),CL8' '        RETRIEVE DDNAME      02640000
*                                                                       02650000
MOVEDSN  MVC   TU02+6(0),0(15)                                          02660000
*                                                                       02670000
         EJECT                                                          02680000
BRREAD   DS    0H                                                       02690000
         SAVE  (14,12),,*                                               02700000
         LR    11,15                                                    02710000
         USING BRREAD,11                                                02720000
*                                                                       02730000
         LM    3,6,0(1)                                                 02740000
*                                      R3 = A(AREA) TO RETURN           02750000
*                                      R4 = A(LENGTH) TO RETURN         02760000
*                                      R5 = A(RECNO) REQUESTED RECORD # 02770000
*                                      R6 = A(BRRLSA)                   02780000
         LR    1,13                                                     02790000
         L     13,0(,6)                                                 02800000
         ST    13,8(,1)                SAVEAREA CHAINING                02810000
         ST    1,4(,13)                SAVEAREA CHAINING                02820000
*                                                                       02830000
         L     7,0(5)                  7:REQUESTED RECORD NUMBER        02870000
         BCTR  7,0                                                      02871001
         ST    7,OFFSET                                                 02872004
*                                                                       02920101
         LA    0,X'0D'                                                  02920211
         SVC   214                                                      02920310
         TM    DIVFLG,DIVMAP                                            02920507
         BNO   MAP                                                      02920607
UNMAP    DIV   UNMAP,ID=LDSID,AREA=MAPPTR                               02922006
         NI    DIVFLG,X'FF'-DIVMAP                                      02922107
MAP      DIV   MAP,ID=LDSID,AREA=MAPPTR,OFFSET=OFFSET,SPAN=SPAN         02923006
         OI    DIVFLG,DIVMAP                                            02924007
         LA    0,X'04'                                                  02924110
         SVC   214                                                      02924210
*                                                                       02930000
         LA    15,0                                                     03530000
         L     1,MAPPTR                                                 03560001
         ST    1,0(3)                  RETURN AREAADDR                  03570000
         L     1,LRECL                                                  03590001
         ST    1,0(4)                  RETURN RECLEN                    03600000
*                                                                       03850000
         L     13,4(13)                                                 03870000
         RETURN (14,12),T,RC=(15)                                       03880000
*                                                                       03890000
BRRLSA   DS    18F                     SAVE AREA FOR READ ROUTINE       03900000
DIVFLG   DC    X'00'                                                    03900107
DIVMAP   EQU   X'80'                                                    03900207
OFFSET   DS    F                                                        03901004
SPAN     DC    F'1'                                                     03902004
*                                                                       03910000
         LTORG                                                          04030000
*                                                                       04040000
MAPPTR   DS    A                                                        04040102
LDSID    DS    CL8                                                      04040202
*                                                                       04040302
ERROR010 DC    CL26'CLUSTER ALLOCATION ERROR'                           04040402
ERROR020 DC    CL26'ACB GENCB ERROR'                                    04040502
ERROR030 DC    CL26'ACB OPEN ERROR'                                     04040602
ERROR050 DC    CL26'ACB SHOWCB ERROR'                                   04040702
ERROR100 DC    CL26'ACB TESTCB ERROR'                                   04040802
ERROR040 DC    CL26'RPL GENCB ERROR'                                    04040902
ERROR060 DC    CL26'RPL MODCB ERROR'                                    04041002
ERROR080 DC    CL26'RPL SHOWCB ERROR'                                   04041102
ERROR070 DC    CL26'GET ERROR'                                          04041202
ERROR090 DC    CL26'POINT ERROR'                                        04041302
*                                                                       04041402
*                                                                       04042002
MSG      DS    CL26                                                     04050000
MSGL     DC    A(L'MSG)                                                 04060000
*                                                                       04070000
REQCODES DS    0F                                                       04080000
RETCODE  DS    F                       RETCODE                          04090000
RSNCODE  DS    F                       RSNCODE                          04100000
RCL      DC    A(L'REQCODES)                                            04110000
*                                                                       04120000
DSNA     DS    A                       POINTER TO DATASET NAME          04130000
DSNL     DS    F                                                        04140000
*                                                                       04150000
LRECL    DC    F'4096'                                                  04160001
RECLEN   DS    F                                                        04170000
RKP      DS    F                                                        04180000
*                                                                       04220000
RELRECNO DC    F'0'                                                     04260000
SW       DC    X'00'                                                    04270000
SWBWD    EQU   X'80'                   READ BACKWARD IN PROGRESS        04280000
*                                                                       04290000
VSAMPL   DS    0D                                                       04300000
         DS    100X                                                     04310000
*                                                                       04320000
MFL      CALL  ,(,,,,,,,,,,),MF=L                                       04330000
*                                                                       04340000
DLGDATA  DS    A                                                        04350000
*                                                                       04360000
*                                                                       04410000
         IEFZB4D0                                                       04420000
         IEFZB4D2                                                       04430000
*                                                                       04460000
         END                                                            04470000
