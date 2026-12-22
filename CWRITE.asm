CWRITE   AMODE 31                                                       00010000
CWRITE   RMODE ANY                                                      00020000
CWRITE   CSECT                                                          00030000
         SAVE  (14,12),,CWRITE---&SYSDATE-&SYSTIME--CHRISTIAN-KULOVITS  00040000
         LR    10,15                   LOAD FIRST BASE REGISTER         00050000
         USING CWRITE,10                                                00060000
         LR    11,1                    A(STANDARD TSO/E PARMLIST)       00060100
         STORAGE OBTAIN,LENGTH=CORELEN                                  00061005
         ST    1,8(13)                 SAVE IN HSA                      00062000
         ST    13,4(1)                 SAVE IN LSA                      00063000
         LR    13,1                                                     00064000
         USING CORE,13                                                  00064100
*                                                                       00065000
         L     2,0(,11)                GET A(CBUF)                      00130003
         LH    3,0(,2)                 GET L'CBUF                       00140003
         LR    6,3                                                      00141000
         SLL   6,1                     L'STATEMENT * 2                  00141100
         STORAGE OBTAIN,LENGTH=(6),LOC=BELOW                            00141208
         LR    5,1                     A(NEW BUFFER)                    00141300
         LA    12,4(,5)                SKIP OVER LL,ZZ                  00141402
         LA    2,4(,2)                 SKIP OVER LL,OFF                 00141504
         SH    3,=H'4'                                                  00141606
         LA    2,7(,2)                 SKIP OVER 'CWRITE '              00141700
         SH    3,=H'7'                                                  00141800
*                                                                       00141900
SCN010   DS    0H                                                       00142000
         CLI   0(2),C'+'               PLUS, PROTECTED                  00142100
         BE    SCN110                                                   00142200
         CLI   0(2),C'%'               PERCENT, PROTECTED,HIGH          00143000
         BE    SCN120                                                   00143100
         CLI   0(2),C'õ'               DOLLAR, UNPROTECTED              00143200
         BE    SCN130                                                   00143300
         CLI   0(2),C'_'               UNDERSCORE, UNPROTECTED,HIGH     00143400
         BE    SCN140                                                   00143500
         MVC   0(1,12),0(2)            MOVE ONE BYTE                    00143600
         LA    2,1(,2)                 INCREASE BUFFER ADDRESS          00143700
         LA    12,1(,12)                                                00143800
         BCT   3,SCN010                                                 00143900
         B     SCN999                                                   00144000
SCN110   DS    0H                                                       00144100
         CLC   0(1,2),1(2)             ++ ?                             00144200
         BE    SCN200                  YES ...                          00144300
         MVI   1(12),X'60'             PROTECTED                        00144400
         B     SCN190                                                   00144500
SCN120   DS    0H                                                       00144600
         CLC   0(1,2),1(2)             %% ?                             00144700
         BE    SCN200                  YES ...                          00144800
         MVI   1(12),X'E8'             PROTECTED, HIGH                  00144900
         B     SCN190                                                   00145000
SCN130   DS    0H                                                       00145100
         CLC   0(1,2),1(2)             õõ ?                             00145200
         BE    SCN200                  YES ...                          00145300
         MVI   1(12),X'40'             UNPROTECTED                      00145400
         B     SCN190                                                   00145500
SCN140   DS    0H                                                       00145600
         CLC   0(1,2),1(2)             __ ?                             00145700
         BE    SCN200                  YES ...                          00145800
         MVI   1(12),X'C8'             UNPROTECTED, HIGH                00145900
SCN190   DS    0H                                                       00146000
         MVI   0(12),X'1D'             INSERT BUFFER CONTROL ORDER      00146100
         LA    2,1(,2)                                                  00146200
         LA    12,2(,12)                                                00146300
         BCT   3,SCN010                                                 00146400
         B     SCN999                                                   00146500
SCN200   DS    0H                                                       00146600
         MVC   0(1,12),0(2)            MOVE %% AS %                     00146700
         LA    2,2(,2)                  ...                             00146800
         LA    12,1(,12)                ...                             00146900
         BCTR  3,0                                                      00147000
         LTR   3,3                                                      00147100
         BZ    SCN999                                                   00147200
         BCT   3,SCN010                                                 00147300
SCN999   DS    0H                                                       00147400
         MVI   0(12),X'15'             INSERT NL                        00147500
         LA    12,1(,12)                                                00147600
         SR    12,5                    GET LENGTH OF NEW BUFFER         00147700
         SLL   12,16                   00LL --> LL00                    00147800
         ST    12,0(,5)                SET LLZZ                         00147900
*                                                                       00148000
         AGO   .TPUT                                                    00148107
         L     3,8(,11)                GET A(UPT)                       00148203
         L     4,12(,11)               GET A(ECT)                       00148403
         XC    ECB,ECB                                                  00148500
         PUTLINE OUTPUT=((5),TERM,SINGLE,DATA),                        X00148600
               TERMPUT=(ASIS),                                         X00148700
               PARM=PTPB,                                              X00148800
               UPT=(3),                                                X00148900
               ECT=(4),                                                X00149000
               ECB=ECB,                                                X00149100
               MF=(E,PIOPL)                                             00149200
*                                                                       00150000
.TPUT    ANOP                                                           00150107
         LA    1,4(,5)                                                  00150207
         LH    0,0(,5)                                                  00150307
         SH    0,=H'4'                                                  00150407
*        ICM   1,B'1000',=X'01'                                         00150507
*        SR    15,15                                                    00150607
         TPUT  (1),(0),ASIS                                             00150707
*                                                                       00151007
         STORAGE RELEASE,LENGTH=(6),ADDR=(5)                            00160000
*                                                                       00170000
         LR    2,13                    GET A(LSA)                       00191000
         L     13,4(,13)               GET A(HSA)                       00192000
         STORAGE RELEASE,LENGTH=CORELEN,ADDR=(2)                        00193000
         RETURN (14,12),T,RC=0         RETURN TO CALLER                 00195000
*                                                                       00200000
CORE     DSECT                                                          00230000
LSA      DS    18F                                                      00231000
ECB      DS    A                                                        00240000
PTPB     PUTLINE MF=L                                                   00260000
PIOPL    DS    4F                                                       00270000
CORELEN  EQU   *-CORE                                                   00273000
         END   CWRITE                                                   00280000
