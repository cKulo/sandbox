VSBROWSE TITLE 'VSBROWSE    BROWSE A VSAM DATASET'                      00010000
VSBROWSE AMODE 24 31                                                    00020000
VSBROWSE RMODE 24 ANY                                                   00030000
VSBROWSE CSECT                                                          00040000
         SAVE  (14,12),,VSBROWSE--&SYSDATE-&SYSTIME--CHRISTIAN-KULOVITS 00050009
         LR    11,15                   LOAD FIRST BASE REGISTER         00070000
         USING VSBROWSE,11                                              00080000
         LA    15,LSA                                                   00090000
         ST    15,8(13)                SAVE IN HSA                      00100000
         ST    13,4(15)                SAVE IN LSA                      00110000
         LR    13,15                                                    00120000
*                                                                       00130000
         LA    2,BRRLSA                                                 00140000
         ST    2,DLGDATA                                                00150000
*                                                                       00170000
         L     0,ISPWXTRN              GET A(ISPF INTERFACE ROUTINE)    00180000
         LTR   0,0                     RESOLVED DURING LINK EDITOR ?    00190000
         BNZ   SKIPLOAD                YES ...                          00200000
         LOAD  EP=ISPLINK              LOAD INTERFACE ROUTINE           00210000
SKIPLOAD DS    0H                                                       00211000
         ST    0,ISPLINKA                                               00220000
*                                                                       00240000
         L     15,ISPLINKA                                              00250000
         CALL  (15),(VDEFINE,VNMSG,MSG,CHAR,MSGL),VL,MF=(E,MFL)         00260006
*                                                                       00270000
         L     15,ISPLINKA                                              00280000
         CALL  (15),(VDEFINE,VNRCODES,REQCODES,HEX,RCL),VL,MF=(E,MFL)   00290000
*                                                                       00300000
         L     15,ISPLINKA                                              00370000
         CALL  (15),(VCOPY,VDEFDSN,DSNL,DSNA),VL,MF=(E,MFL)             00380000
         CH    15,=H'8'                VARIABLE FOUND ?                 00381000
         BNL   RC08                    NO ...                           00382006
*                                                                       00390000
         L     1,DSNL                  GET LENGTH OF DSN                00400000
         STH   1,TU02+4                SET LENGTH IN TEXT UNIT          00410000
         L     15,DSNA                 GET A(DSN)                       00420000
         BCTR  1,0                                                      00430000
         EX    1,MOVEDSN               MOVE DSN INTO TEXT UNIT          00440000
*                                                                       00450000
         MVC   TU55+6(8),=CL8' '                                        00460000
*                                                                       00470000
         LA    1,DYNRBPTR                                               00480000
         SVC   99                      PERFORM DYNALLOC                 00490000
*                                                                       00500000
         LTR   15,15                   ALLOCATION ERROR ?               00510006
         BZ    ACB100                  NO ...                           00520006
         STM   15,0,REQCODES                                            00540006
         MVC   MSG,ERROR010                                             00550006
         B     RC12                                                     00570006
*                                                                       00580006
ACB100   DS    0H                      BUILD VSAM ACB                   00600006
         GENCB BLK=ACB,                                                X00610000
               BUFND=16,BUFNI=4,DDNAME=(*,TU55+6),                     X00620000
               MF=(G,VSAMPL,VSAMPL01)                                   00630000
         LTR   15,15                                                    00640000
         BZ    ACB110                                                   00650006
         MVC   MSG,ERROR020                                             00650206
         B     FRD200                                                   00650406
*                                                                       00650506
ACB110   DS    0H                                                       00651006
         ST    1,ACBADDR                                                00660000
         LR    10,1                                                     00670000
         USING IFGACB,10                                                00680000
         OPEN  ((10)),MF=(E,OPENLIST)                                   00690000
         LTR   15,15                   OPEN IS OK ?                     00700006
         BZ    RPL100                  YES ...                          00710006
*                                                                       00711006
         CLI   ACBERFLG,X'A0'                                           00720000
         BNE   VSB3100                                                  00730000
         B     CLS100                                                   00750006
*                                                                       00760000
RPL100   DS    0H                      BUILD VSAM RPL                   00770006
         LA    2,VSBAREA                                                00780000
         GENCB BLK=RPL,AM=VSAM,                                        X00790000
               ACB=(10),                                               X00800000
               AREA=(S,VSBAREAA),AREALEN=L'VSBAREAA,                   X00810000
               OPTCD=(KGE,LOC),                                        X00820000
               MF=(G,VSAMPL,VSAMPL02)                                   00830000
         LTR   15,15                                                    00840000
         BZ    RPL110                                                   00850006
         MVC   MSG,ERROR040            RPL GENCB ERROR                  00852006
         B     CLS200                                                   00853006
*                                                                       00853106
RPL110   DS    0H                                                       00854006
         ST    1,RPLADDR                                                00860000
         LR    9,1                                                      00870000
         USING IFGRPL,9                                                 00880000
*                                                                       00890000
         TESTCB ACB=(10),ERET=VSB3200,ATRB=(ESDS),                     X00900000
               MF=(G,VSAMPL,VSAMPL03)                                   00910000
         BE    RPLESDS                                                  00920006
*                                                                       00930000
         TESTCB ACB=(10),ERET=VSB3200,ATRB=(KSDS),                     X00940000
               MF=(G,VSAMPL,VSAMPL04)                                   00950000
         BE    RPLKSDS                                                  00960006
*                                                                       00970000
         TESTCB ACB=(10),ERET=VSB3200,ATRB=(RRDS),                     X00980000
               MF=(G,VSAMPL,VSAMPL05)                                   00990000
         BE    RPLRRDS                                                  01000006
*                                                                       01010000
RPLESDS  DS    0H                                                       01020006
         LA    2,RPLDDDD                                                01030000
         MODCB RPL=(9),OPTCD=(ADR),ARG=(2),                            X01040000
               MF=(G,VSAMPL,VSAMPL06)                                   01050000
         LTR   15,15                                                    01060000
         BNZ   VSB3250                                                  01070000
         B     SCB100                                                   01080006
*                                                                       01090000
RPLKSDS  DS    0H                                                       01100006
         LA    2,RKP                                                    01110000
         SHOWCB ACB=(10),AREA=(2),LENGTH=4,FIELDS=(RKP),               X01120000
               MF=(G,VSAMPL,VSAMPL07)                                   01130000
         LTR   15,15                                                    01140000
         BNZ   VSB3300                                                  01150000
*                                                                       01151006
         LA    2,VSBAREA                                                01160000
         ST    2,VSBAREAA                                               01170000
         A     2,RKP                                                    01180000
         MODCB RPL=(9),ARG=(2),OPTCD=(MVE),                            X01190000
               AREA=(S,VSBAREA),AREALEN=VSBAREAL,                      X01200000
               MF=(G,VSAMPL,VSAMPL08)                                   01210000
         LTR   15,15                                                    01220000
         BNZ   VSB3250                                                  01230000
         B     SCB100                                                   01240006
*                                                                       01250000
RPLRRDS  DS    0H                                                       01260006
         LA    2,VSBARG                                                 01270006
         MODCB RPL=(9),ARG=(2),                                        X01280000
               MF=(G,VSAMPL,VSAMPL09)                                   01290000
         LTR   15,15                                                    01300000
         BNZ   VSB3250                                                  01310000
*                                                                       01320000
SCB100   DS    0H                                                       01330006
         LA    2,LRECL                                                  01340000
         SHOWCB ACB=(10),AREA=(2),LENGTH=4,FIELDS=(LRECL),             X01350000
               MF=(G,VSAMPL,VSAMPL10)                                   01360000
         LTR   15,15                                                    01370000
         BNZ   VSB3300                                                  01380000
*                                                                       01390000
         L     15,ISPLINKA                                              01400000
         CALL  (15),(CONTROL,ERRORS,RETURN),VL,MF=(E,MFL)               01410000
*                                                                       01420000
         L     15,ISPLINKA                                              01430000
         CALL  (15),(BRIF,TU02+6,RECFMU,LRECL,READRTN,0,DLGDATA),VL,   X01440000
               MF=(E,MFL)                                               01450000
*                                                                       01470308
CLS100   DS    0H                                                       01580006
         LR    5,15                                                     01581008
         L     15,ISPLINKA                                              01590000
         CALL  (15),(CONTROL,ERRORS,CANCEL),VL,MF=(E,MFL)               01600000
*                                                                       01610000
         CLOSE ((10)),MF=(E,CLOSLIST)                                   01620000
*                                                                       01630000
         LA    1,DYNRB                                                  01640000
         USING S99RB,1                                                  01650000
         MVI   S99VERB,S99VRBUN        REQUEST = UNALLOCATION           01660000
         DROP  1                                                        01670000
         OI    DYNTU1,X'80'            USE TU02 ONLY                    01680000
         LA    1,DYNRBPTR                                               01690000
         SVC   99                      FREE DATASET                     01700000
         LR    15,5                                                     01701008
         B     RCXX                                                     01710008
*                                                                       01720000
*        SET ERROR MESSAGES                                             01721000
*                                                                       01722000
VSB3100  DS    0H                      ACB OPEN ERROR                   01800000
         LA    0,0                                                      01810000
         IC    0,ACBERFLG                                               01820000
         MVC   MSG,ERROR030                                             01830006
         B     FRD200                                                   01840006
VSB3200  DS    0H                      ACB TESTCB ERROR                 01880000
         MVC   MSG,ERROR100                                             01890006
         B     CLS200                                                   01900006
VSB3250  DS    0H                      RPL MODCB ERROR                  01910000
         MVC   MSG,ERROR060                                             01920006
         B     CLS200                                                   01930006
VSB3300  DS    0H                      ACB SHOWCB ERROR                 01940000
         MVC   MSG,ERROR050                                             01950006
*                                                                       01960000
CLS200   DS    0H                      CLOSE ACB AFTER AN ERROR         01970006
         STM   15,0,REQCODES                                            01980000
         CLOSE ((10)),MF=(E,CLOSLIST)                                   01990000
         B     FRD210                                                   02000006
*                                                                       02010000
FRD200   DS    0H                                                       02020006
         STM   15,0,REQCODES                                            02030000
*                                                                       02040000
FRD210   DS    0H                                                       02050006
         LA    1,DYNRB                                                  02060000
         USING S99RB,1                                                  02070000
         MVI   S99VERB,S99VRBUN        REQUEST = UNALLOCATION           02080000
         DROP  1                                                        02090000
         OI    DYNTU1,X'80'            USE TU02 ONLY                    02100000
         LA    1,DYNRBPTR                                               02110000
         SVC   99                      FREE DATASET                     02120000
         B     RC08                                                     02121006
*                                                                       02130000
RC00     DS    0H                                                       02180006
         LA    15,0                                                     02180106
         B     RCXX                                                     02180206
RC04     DS    0H                                                       02180406
         LA    15,4                                                     02180506
         B     RCXX                                                     02180606
RC08     DS    0H                                                       02180806
         LA    15,8                                                     02180906
         B     RCXX                                                     02181006
RC12     DS    0H                                                       02181206
         LA    15,12                                                    02181306
         B     RCXX                                                     02181406
RC16     DS    0H                                                       02181506
         LA    15,16                                                    02181606
         B     RCXX                                                     02181706
RC20     DS    0H                                                       02181806
         LA    15,20                                                    02181906
*                                                                       02182106
RCXX     DS    0H                                                       02182306
         LR    5,15                    SAVE RETURN CODE                 02182406
*                                                                       02182503
         L     15,ISPLINKA                                              02182607
         CALL  (15),(VPUT,VNMSG),VL,MF=(E,MFL)                          02182707
         L     15,ISPLINKA                                              02182807
         CALL  (15),(VPUT,VNRCODES),VL,MF=(E,MFL)                       02182907
*                                                                       02183003
         L     0,ISPWXTRN              GET A(ISPF INTERFACE ROUTINE)    02183100
         LTR   0,0                     RESOLVED DURING LINK EDITOR ?    02183200
         BNZ   SKIPDEL                 YES ...                          02183300
         DELETE EP=ISPLINK             DELETE INTERFACE ROUTINE         02184000
SKIPDEL  DS    0H                                                       02185000
         LR    15,5                    RELOAD RETURN CODE               02186000
         L     13,4(13)                                                 02190000
         RETURN (14,12),T,RC=(15)                                       02200000
*                                                                       02210000
*                                                                       02220000
LSA      DS    18F                                                      02230000
*                                                                       02240000
ISPWXTRN DC    A(ISPLINK)                                               02250000
ISPLINKA DC    A(0)                                                     02251000
         WXTRN ISPLINK                                                  02260000
*                                                                       02270000
CONTROL  DC    CL8'CONTROL'                                             02280000
ERRORS   DC    CL8'ERRORS'                                              02290000
CANCEL   DC    CL8'CANCEL'                                              02300000
RETURN   DC    CL8'RETURN'                                              02310000
VDEFINE  DC    CL8'VDEFINE'                                             02320000
VPUT     DC    CL8'VPUT'                                                02330004
VCOPY    DC    CL8'VCOPY'                                               02331004
DISPLAY  DC    CL8'DISPLAY'                                             02340000
BRIF     DC    CL8'BRIF'                                                02350000
*                                                                       02360000
VNMSG    DC    C'(MSG)'                                                 02370006
VNRCODES DC    C'(RETCODE RSNCODE)'                                     02380000
VDEFDSN  DC    C'(CLUSTER)'                                             02390000
*                                                                       02400000
HEX      DC    CL8'HEX'                                                 02410000
CHAR     DC    CL8'CHAR'                                                02420000
*                                                                       02430000
PANEL    DC    CL8'VSBROWSE'                                            02440000
*                                                                       02450000
RECFMU   DC    CL2'U'                                                   02460000
*                                                                       02470000
READRTN  DC    A(BRREAD)                                                02480000
*                                                                       02490000
DYNRBPTR DC    A(DYNRB+X'80000000')                                     02500000
*                                                                       02510000
DYNRB    DS    0A                      SVC99 REQUEST BLOCK              02520000
         DC    AL1(20)                 LENGTH OF RB                     02530000
         DC    AL1(S99VRBAL)                                            02540000
         DC    H'0'                    FLAG1                            02550000
         DC    H'0'                    S99ERROR                         02560000
         DC    H'0'                    S99INFO                          02570000
         DC    A(DYNTUPL)              A(TEXT UNIT POINTER LIST)        02580000
         DC    F'0'                    RESERVED                         02590000
         DC    F'0'                    FLAG2                            02600000
*                                                                       02610000
DYNTUPL  DS    0F                      TEXT UNIT POINTER LIST           02620000
DYNTU1   DC    A(TU02)                                                  02630000
         DC    A(TU04)                                                  02640000
         DC    A(TU55+X'80000000')                                      02650000
*                                                                       02660000
TU02     DC    X'0002',AL2(1),AL2(0),CL54' '       DSN=...              02670000
TU04     DC    AL2(DALSTATS),AL2(1),AL2(1),X'08'   DISP=SHR             02680000
TU55     DC    X'0055',AL2(1),AL2(8),CL8' '        RETRIEVE DDNAME      02690002
*                                                                       02700000
MOVEDSN  MVC   TU02+6(0),0(15)                                          02710000
*                                                                       02720000
         EJECT                                                          02730000
BRREAD   DS    0H                                                       02740000
         SAVE  (14,12),,*                                               02750000
         LR    11,15                                                    02760000
         USING BRREAD,11                                                02770002
*                                                                       02780000
         LM    3,6,0(1)                                                 02790000
*                                      R3 = A(AREA) TO RETURN           02800000
*                                      R4 = A(LENGTH) TO RETURN         02810000
*                                      R5 = A(RECNO) REQUESTED RECORD # 02820000
*                                      R6 = A(BRRLSA)                   02830000
         LR    1,13                                                     02840000
         L     13,0(,6)                                                 02850000
         ST    13,8(,1)                SAVEAREA CHAINING                02860000
         ST    1,4(,13)                SAVEAREA CHAINING                02870000
*                                                                       02880000
         LM    9,10,CBADDRS1                                            02890000
         USING IFGRPL,9                                                 02900000
         USING IFGACB,10                                                02910000
         L     7,0(5)                  7:REQUESTED RECORD NUMBER        02920000
         L     8,RELRECNO                                               02930000
         CLR   7,8                                                      02940000
         BL    BRR0050                 LOWER RECORD REQUESTED           02950000
         BH    BRR1050                 HIGHER RECORD REQUESTED          02960000
         B     BRR2200                 SAME RECORD REQUESTED            02970000
*                                                                       02980000
BRR0050  DS    0H                      READ BACK                        02990000
         TM    SW,SWBWD                                                 03000000
         BO    BRR0100                                                  03010000
         OI    SW,SWBWD                                                 03020000
         MODCB RPL=(9),OPTCD=(BWD),MF=(G,VSAMPL,VSAMPL11)               03030000
         LTR   15,15                                                    03040000
         BNZ   BRR3000                                                  03050000
         POINT RPL=(9)                                                  03060000
         LTR   15,15                                                    03070000
         BNZ   BRR3050                                                  03080000
         GET   RPL=(9)                                                  03090000
         LTR   15,15                                                    03100000
         BNZ   BRR3100                                                  03110000
BRR0100  DS    0H                                                       03120000
         GET   RPL=(9)                                                  03130000
         LTR   15,15                                                    03140000
         BNZ   BRR3100                                                  03150000
         BCTR  8,0                     DECREMENT RECORD NUMBER          03160000
         CLR   7,8                                                      03170000
         BL    BRR0100                 STILL REQUESTED A LOWER RECNO    03180000
         B     BRR2160                                                  03190000
BRR1050  DS    0H                      READ FORWARD                     03200000
         TM    SW,SWBWD                                                 03210000
         BZ    BRR1100                                                  03220000
         NI    SW,X'FF'-SWBWD                                           03230000
         MODCB RPL=(9),OPTCD=(FWD),MF=(G,VSAMPL,VSAMPL12)               03240000
         LTR   15,15                                                    03250000
         BNZ   BRR3000                                                  03260000
         POINT RPL=(9)                                                  03270000
         LTR   15,15                                                    03280000
         BNZ   BRR3050                                                  03290000
         GET   RPL=(9)                                                  03300000
         LTR   15,15                                                    03310000
         BNZ   BRR3100                                                  03320000
BRR1100  DS    0H                                                       03330000
         GET   RPL=(9)                                                  03340000
         LTR   15,15                                                    03350000
         BNZ   GETERR1                                                  03360000
         LA    8,1(8)                  INCREMENT RECORD COUNT           03370000
         CLR   7,8                                                      03380000
         BH    BRR1100                 STILL REQUESTED A HIGHER RECNO   03390000
         B     BRR2160                                                  03400000
GETERR1  DS    0H                      TEST FOR EOF CONDITION           03410000
         CLI   RPLRTNCD,8                                               03420000
         BNE   BRR3100                                                  03430000
         CLI   RPLERRCD,4                                               03440000
         BNE   BRR3100                                                  03450000
         ST    8,RELRECNO              EOF:SAVE LAST RECNO              03460000
         ST    8,0(5)                  RETURN LAST RECNO                03470000
         LA    15,8                                                     03480000
         B     BRR2250                                                  03490000
BRR2160  DS    0H                                                       03500000
         ST    8,RELRECNO                                               03510000
         LA    2,RECLEN                                                 03520000
         SHOWCB RPL=(9),AREA=(2),LENGTH=4,FIELDS=(RECLEN),             X03530000
               MF=(G,VSAMPL,VSAMPL13)                                   03540000
         LTR   15,15                                                    03550000
         BNZ   BRR3150                                                  03560000
BRR2200  DS    0H                                                       03570000
         LA    15,0                                                     03580000
BRR2250  DS    0H                                                       03590000
         LA    1,VSBAREA                                                03600000
         L     1,VSBAREAA                                               03610000
         ST    1,0(3)                  RETURN AREAADDR                  03620000
         L     1,RECLEN                                                 03630000
*        LA    1,L'VSBAREA0(1)                                          03640000
         ST    1,0(4)                  RETURN RECLEN                    03650000
         B     BRR0020                                                  03660000
BRR3000  DS    0H                      RPL MODCB ERROR                  03670000
         MVC   MSG,ERROR060                                             03680006
         B     BRR7000                                                  03690000
*                                                                       03700000
BRR3050  DS    0H                      POINT ERROR                      03710000
         LA    0,0                                                      03720000
         IC    0,RPLERRCD                                               03730000
         MVC   MSG,ERROR090                                             03740006
         B     BRR7000                                                  03750000
*                                                                       03760000
BRR3100  DS    0H                      GET ERROR                        03770000
         LA    0,0                                                      03780000
         IC    0,RPLERRCD                                               03790000
         MVC   MSG,ERROR070                                             03800006
         B     BRR7000                                                  03810000
*                                                                       03820000
BRR3150  DS    0H                      RPL SHOWCB ERROR                 03830000
         MVC   MSG,ERROR080                                             03840006
*                                                                       03850000
BRR7000  DS    0H                                                       03860000
         STM   15,0,REQCODES                                            03890000
         LA    15,20                                                    03900000
         B     BRR0020                                                  03910000
*                                                                       03920000
BRR0020  DS    0H                                                       03930000
         L     13,4(13)                                                 03940000
         RETURN (14,12),T,RC=(15)                                       03960000
*                                                                       03970000
BRRLSA   DS    18F                     SAVE AREA FOR READ ROUTINE       03980000
*                                                                       03990000
ERROR010 DC    CL26'Cluster allocation error'                           04001001
ERROR020 DC    CL26'ACB GENCB error'                                    04002001
ERROR030 DC    CL26'ACB OPEN error'                                     04003001
ERROR050 DC    CL26'ACB SHOWCB error'                                   04003108
ERROR100 DC    CL26'ACB TESTCB error'                                   04003208
ERROR040 DC    CL26'RPL GENCB error'                                    04004001
ERROR060 DC    CL26'RPL MODCB error'                                    04006001
ERROR080 DC    CL26'RPL SHOWCB error'                                   04006108
ERROR070 DC    CL26'GET error'                                          04007001
ERROR090 DC    CL26'POINT error'                                        04009001
*                                                                       04020000
         LTORG                                                          04030000
*                                                                       04040000
MSG      DS    CL26                                                     04120006
MSGL     DC    A(L'MSG)                                                 04130006
*                                                                       04140000
REQCODES DS    0F                                                       04150006
RETCODE  DS    F                       RETCODE                          04160000
RSNCODE  DS    F                       RSNCODE                          04170000
RCL      DC    A(L'REQCODES)                                            04180000
*                                                                       04190000
DSNA     DS    A                       POINTER TO DATASET NAME          04200000
DSNL     DS    F                                                        04210000
*                                                                       04220000
LRECL    DS    F                                                        04230000
RECLEN   DS    F                                                        04240000
RKP      DS    F                                                        04250000
CBADDRS1 DS    0A                                                       04260000
RPLADDR  DS    A                                                        04270000
ACBADDR  DS    A                                                        04280000
*                                                                       04290000
OPENLIST OPEN  (,),MF=L                                                 04330000
CLOSLIST CLOSE (,),MF=L                                                 04340000
*                                                                       04350000
RELRECNO DC    F'0'                                                     04360000
SW       DC    X'00'                                                    04370000
SWBWD    EQU   X'80'                   READ BACKWARD IN PROGRESS        04380000
*                                                                       04390000
VSAMPL   DS    0D                                                       04400000
         DS    100X                                                     04410000
*                                                                       04420000
MFL      CALL  ,(,,,,,,,,,,),MF=L                                       04430000
*                                                                       04440000
DLGDATA  DS    A                                                        04450000
*                                                                       04460000
VSBARG   DS    F                                                        04470000
VSBAREAA DS    A                       INPUT AREA POINTER               04480000
VSBAREA  DS    32760X                  KSDS:OPTCD=MVE,INPUT AREA        04490000
VSBAREAL EQU   *-VSBAREA                                                04500000
*                                                                       04510000
         IEFZB4D0                                                       04511001
         IEFZB4D2                                                       04512001
         IFGACB AM=VSAM                                                 04513001
         IFGRPL AM=VSAM                                                 04514001
*                                                                       04515001
         END                                                            04520000
