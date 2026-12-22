EWRITE   AMODE 31                                                       00010000
EWRITE   RMODE ANY                                                      00020000
EWRITE   CSECT                                                          00030000
         SAVE  (14,12),,EWRITE---&SYSDATE-&SYSTIME--CHRISTIAN-KULOVITS  00040000
         LR    10,15                   LOAD FIRST BASE REGISTER         00050000
         USING EWRITE,10                                                00060000
         LA    15,LSA                                                   00070000
         ST    15,8(13)                SAVE IN HSA                      00080000
         ST    13,4(15)                SAVE IN LSA                      00090000
         LR    13,15                                                    00100000
         LR    11,1                                                     00101002
*        USING CPPL,11                                                  00120002
         L     2,0(,11)                GET A(CBUF)                      00130002
         LH    3,0(,2)                 GET L'CBUF                       00141202
         LR    6,3                                                      00141302
         SLL   6,1                     L'CBUF * 2                       00141402
         STORAGE OBTAIN,LENGTH=(6)                                      00141602
         LR    5,1                     A(NEW BUFFER)                    00141802
         LA    12,4(,1)                SKIP OVER LL,ZZ                  00141902
         LA    2,11(,2)                SKIP OVER LL,OFF,'EWRITE '       00142202
         SH    3,=H'11'                                                 00142302
*                                                                       00142501
SCN010   DS    0H                                                       00142600
         CLI   0(2),C'+'               PROTECTED                        00142802
         BE    SCN110                                                   00142901
         CLI   0(2),C'%'               PROTECTED,HIGH                   00143002
         BE    SCN120                                                   00143100
         CLI   0(2),C'õ'               UNPROTECTED                      00143202
         BE    SCN130                                                   00143300
         CLI   0(2),C'_'               UNPROTECTED,HIGH                 00143402
         BE    SCN140                                                   00143500
         MVC   0(1,12),0(2)            MOVE ONE BYTE                    00143602
         LA    2,1(,2)                 INCREASE BUFFER ADDRESS          00143702
         LA    12,1(,12)                                                00143802
         BCT   3,SCN010                                                 00143902
         B     SCN999                                                   00144003
SCN110   DS    0H                                                       00144100
         CLC   0(1,2),1(2)             ++ ?                             00144202
         BE    SCN200                  YES ...                          00144302
         MVI   1(12),X'60'             PROTECTED                        00144402
         B     SCN190                                                   00144502
SCN120   DS    0H                                                       00144602
         CLC   0(1,2),1(2)             %% ?                             00144702
         BE    SCN200                  YES ...                          00144802
         MVI   1(12),X'E8'             PROTECTED, HIGH                  00144902
         B     SCN190                                                   00145002
SCN130   DS    0H                                                       00145102
         CLC   0(1,2),1(2)             õõ ?                             00145202
         BE    SCN200                  YES ...                          00145302
         MVI   1(12),X'40'             UNPROTECTED                      00145402
         B     SCN190                                                   00145502
SCN140   DS    0H                                                       00145602
         CLC   0(1,2),1(2)             __ ?                             00145702
         BE    SCN200                  YES ...                          00145802
         MVI   1(12),X'C8'             UNPROTECTED, HIGH                00145902
SCN190   DS    0H                                                       00146002
         MVI   0(12),X'1D'             INSERT BUFFER CONTROL ORDER      00146102
         LA    2,1(,2)                                                  00146202
         LA    12,2(,12)                                                00146302
         BCT   3,SCN010                                                 00146402
         B     SCN999                                                   00146502
SCN200   DS    0H                                                       00146601
         MVC   0(1,12),0(2)            MOVE %% AS %                     00146702
         LA    2,2(,2)                  ...                             00146802
         LA    12,1(,12)                ...                             00146902
         BCTR  3,0                                                      00147002
         LTR   3,3                                                      00147103
         BZ    SCN999                                                   00147203
         BCT   3,SCN010                                                 00147302
SCN999   DS    0H                                                       00147402
         MVI   0(12),X'15'             INSERT NL                        00147504
         LA    12,1(,12)                                                00147604
         SR    12,5                    GET LENGTH OF NEW BUFFER         00147702
         SLL   12,16                   00LL --> LL00                    00147802
         ST    12,0(,5)                SET LLZZ                         00147902
*                                                                       00148000
         L     3,4(,11)                GET A(UPT)                       00148102
         L     4,12(,11)               GET A(ECT)                       00149002
         XC    ECB,ECB                                                  00150000
         PUTLINE OUTPUT=((5),TERM,SINGLE,DATA),                        X00160002
               TERMPUT=(ASIS),                                         X00170000
               PARM=PTPB,                                              X00180000
               UPT=(3),                                                X00190000
               ECT=(4),                                                X00200002
               ECB=ECB,                                                X00210000
               MF=(E,PIOPL)                                             00220000
*                                                                       00230000
         STORAGE RELEASE,LENGTH=(6),ADDR=(5)                            00230102
*                                                                       00231002
         L     13,4(13)                GET A(HSA)                       00240000
         RETURN (14,12),T,RC=(15)      RETURN TO CALLER                 00250000
*                                                                       00260000
         EJECT                                                          00270000
*                                                                       00280000
LSA      DS    18F                                                      00290000
ECB      DS    A                                                        00300000
*                                                                       00350000
PTPB     PUTLINE MF=L                                                   00360000
PIOPL    DS    4F                                                       00370000
         END   EWRITE                                                   00380000
