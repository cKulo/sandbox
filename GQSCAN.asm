         PRINT ON,GEN                                                   00010000
GQSCAN   TITLE '*** GQSCAN    EXTRACT INFORMATION FROM GRS QUEUE ***'   00020000
GQSCAN   AMODE 31                                                       00030000
GQSCAN   RMODE ANY                                                      00040000
GQSCAN   CSECT                                                          00050000
         SAVE  (14,12),,GQSCAN----&SYSDATE-&SYSTIME--CHRISTIAN-KULOVITS 00060000
         LR    10,15                   ESTABLISH ADDRESSABILITY         00080000
         USING GQSCAN,10                                                00090000
         LA    15,LSA                  ADDRESS OF LSA                   00100000
         ST    15,8(13)                CHAIN TO HSA                     00110000
         ST    13,4(15)                CHAIN TO LSA                     00120000
         LR    13,15                   SET NEW SA                       00130000
*                                                                       00140000
         ST    1,CPPLP                 SAVE ADDRESS OF CPPL             00150000
*                                                                       00160000
INITMTPL DS    0H                      INIT IKJEFF02 PARMLIST           00170000
         LA    15,MTCSECTP             ADDRESS OF MESSAGE DESCRIPTOR    00180000
*        USING MTDSECTD,15                                              00190000
         ST    15,MTPLPTR                                               00200000
         ST    1,MTCPPLP               A(CPPL)                          00210000
*                                                                       00220000
         L     15,=V(GQSCANMT)         ADDRESS OF MESSAGE TABLE         00230000
         ST    15,MTCSECTP                                              00240000
         OI    MTSW1,MTPUTLSW          ISSUE MESSAGE AS PUTLINE         00250000
*        OI    MTSW1,MTWTPSW           ISSUE ERROR MSG AS WTP           00260000
         OI    MTSW2,MTFMT             REQUEST EXTENDED FORMAT OF PARML 00270000
*                                                                       00280000
INITGF   DS    0H                      INIT GNRLFAIL PARMLIST           00290000
         ST    1,GFCPPLP               A(CPPL)                          00300000
*        OI    GFBITS,GFWTPSW          ISSUE ERROR MSG AS WTP           00310000
*                                                                       00320000
INITPPL  DS    0H                      INIT IKJPARS PARMLIST            00330000
         LM    1,4,0(1)                                                 00340000
         ST    1,PPLCBUF               A(COMMAND BUFFER)                00350000
         ST    2,PPLUPT                A(USER PROFILE TABLE)            00360000
         ST    4,PPLECT                A(ENVIRONMENT CONTROL TABLE)     00370000
*                                                                       00380000
         LA    15,255                                                   00390000
         SLL   15,24                                                    00400000
         ST    15,ANS                  PRESET ANS WITH X'FF000000'      00410000
*                                                                       00420000
         CALLTSSR EP=IKJPARS,MF=(E,PPL)                                 00430000
*                                                                       00440000
         LTR   15,15                                                    00450000
         BNZ   BADPARS                                                  00460000
         L     9,ANS                                                    00470000
         USING IKJPARMD,9                                               00480000
         LA    8,GQSMFL                                                 00490000
         USING GQPARML,8                                                00500000
*                                                                       00510000
QSN000   DS    0H                                                       00520000
         MVI   QNM,C' '                                                 00530000
         MVC   QNM+1(L'QNM-1),QNM      CLEAR QNM                        00540000
*                                                                       00550000
         CLC   REQUEST,=H'1'           RESOURCE KEYWORD PRESENT ?       00560000
         BE    RES000                  YES ...                          00570000
         CLC   REQUEST,=H'2'           SYSTEM KEYWORD PRESENT ?         00580000
         BE    SNM000                  YES ...                          00590000
         CLC   REQUEST,=H'3'           RESERVE KEYWORD PRESENT ?        00600000
         BE    RSV000                  YES ...                          00610000
*                                                                       00620000
RES000   DS    0H                                                       00630000
         TM    QNAME+6,X'80'           PARAMETER IS PRESENT ?           00640000
         BO    QNM100                  YES ...                          00650000
         MVC   QNM,=CL8'SYSDSN'        SET DEFAULT QNAME                00660000
         LA    2,QNM                                                    00670000
         ST    2,GQPQNAME              SET QNAME ADDRESS                00680000
         XC    GQPQNMLN,GQPQNMLN                                        00690000
         B     RNM000                                                   00700000
QNM100   DS    0H                                                       00710000
         L     14,QNAME                A(QNAME PARM)                    00720000
         LH    15,QNAME+4              L'QNAME PARM                     00730000
         BCTR  15,0                                                     00740000
         EX    15,QNM100I              SET QNAME                        00750000
         LA    2,QNM                                                    00760000
         ST    2,GQPQNAME              SET QNAME ADDRESS                00770000
         B     QNM200                                                   00780000
QNM100I  MVC   QNM(0),0(14)            MOVE PARM                        00790000
QNM200   DS    0H                                                       00800000
         TM    QNAMEL+6,X'80'          PARAMETER IS PRESENT ?           00810000
         BNO   QNM999                  NO ...                           00820000
         L     14,QNAMEL               A(LENGTH OF QNAME)               00830000
         L     0,0(,14)                GET LENGTH SPECIFIED             00840000
         STCM  0,B'0001',GQPQNMLN      SET QNAME LENGTH                 00850000
         OI    GQPFLGSB,GQPVQNL        QNAME LENGTH SPECIFIED           00860000
         CH    0,=H'8'                                                  00870000
         BNL   RNM000                                                   00880000
         LA    0,QNM                                                    00890000
         ST    0,GQPRNAME              CLEAR ADDRESS OF RNAME           00900000
         MVI   GQPRNMLN,0              SET LENGTH                       00910000
         OI    GQPFLGSB,GQPVGEN        GENERIC RNAME                    00920000
         B     RNM999                  IGNORE RNAME PARM                00930000
QNM999   DS    0H                                                       00940000
*                                                                       00950000
RNM000   DS    0H                                                       00960000
         TM    RNAME+6,X'80'           RNAME PARAMETER IS PRESENT ?     00970000
         BO    RNM100                  YES ...                          00980000
*                                                                       00990000
         XC    GQPRNAME,GQPRNAME       CLEAR ADDRESS OF RNAME           01000000
         MVI   GQPRNMLN,0              SET DEFAULT LENGTH               01010000
         OI    GQPFLGSB,GQPVGEN        GENERIC RNAME                    01020000
         B     RNM999                                                   01030000
RNM100   DS    0H                                                       01040000
         L     14,RNAME                A(RNAME PARM)                    01050000
         ST    14,GQPRNAME                                              01060000
         LH    15,RNAME+4              L'RNAME PARM                     01070000
         STCM  15,B'0001',GQPRNMLN     SET RNAME LENGTH                 01080000
RNM200   DS    0H                                                       01090000
         TM    RNAMEL+6,X'80'          PARAMETER IS PRESENT ?           01100000
         BNO   RNM999                  NO ...                           01110000
         L     14,RNAMEL                                                01120000
         L     0,0(,14)                GET LENGTH SPECIFIED             01130000
         CR    0,15                    EXCPLICIT LENGTH > L'RNAME ?     01140000
         BNH   RNM210                  NO ...                           01150000
         LR    0,15                    RELOAD LENGTH                    01160000
RNM210   DS    0H                                                       01170000
         STCM  0,B'0001',GQPRNMLN      SET RNAME LENGTH                 01180000
RNM999   DS    0H                                                       01190000
*                                                                       01200000
MAT000   DS    0H                                                       01210000
         CLC   MATCH,=H'1'             GENERIC PARAMETER PRESENT ?      01220000
         BNE   SCP000                  NO ...                           01230000
         OI    GQPFLGSB,GQPVGEN        SET GENERIC RNAME                01240000
         B     SCP000                                                   01250000
*                                                                       01260000
SNM000   DS    0H                                                       01270000
         TM    SYSNM+6,X'80'           PARAMETER IS PRESENT ?           01280000
         BO    SNM100                  YES ...                          01290000
         LA    0,0                                                      01300000
         ST    0,GQPSYSNM                                               01310000
         B     JOB000                                                   01320000
SNM100I  MVC   SNM(0),0(14)            MOVE PARM                        01330000
SNM100   DS    0H                                                       01340000
         MVI   SNM,C' '                                                 01350000
         MVC   SNM+1(L'SNM-1),SNM      CLEAR SNM                        01360000
         L     14,SYSNM                A(SNAME PARM)                    01370000
         LH    15,SYSNM+4              L'SNAME PARM                     01380000
         LTR   15,15                   L'SYSNAME = 0 ?                  01390000
         BZ    SNM110                  YES ...                          01400000
         BCTR  15,0                                                     01410000
         EX    15,SNM100I              SET SNAME                        01420000
SNM110   DS    0H                                                       01430000
         LA    2,SNM                                                    01440000
         ST    2,GQPSYSNM              SET SYSNAME ADDRESS              01450000
*                                                                       01460000
JOB000   DS    0H                                                       01470000
         CLC   JOBID,=H'1'             ASID PARAMETER PRESENT ?         01480000
         BE    JOB100                  YES ...                          01490000
         CLC   JOBID,=H'2'             JOBNAME PARAMETER PRESENT ?      01500000
         BE    JOB200                  YES ...                          01510000
         B     SCP000                                                   01520000
*                                                                       01530000
JOB100   DS    0H                                                       01540000
         SR    0,0                     PRESET ASID                      01550000
         TM    ASID+6,X'80'            ASID PARAMETER IS PRESENT ?      01560000
         BNO   JOB110                  NO ...                           01570000
         L     14,ASID                                                  01580000
         L     0,0(,14)                GET ASID SPECIFIED               01590000
JOB110   DS    0H                                                       01600000
         ST    0,GQPASID               SET SNAME LENGTH                 01610000
         OI    GQPFLGSB,GQPVSYS                                         01620000
         B     SCP000                                                   01630000
*                                                                       01640000
JOB200I  MVC   OWNER(0),0(14)          MOVE PARM                        01650000
JOB200   DS    0H                                                       01660000
         TM    JOBNM+6,X'80'           JOBNAME PARAMETER IS PRESENT ?   01670000
         BNO   SCP000                  NO ...                           01680000
JOB210   DS    0H                                                       01690000
         MVI   OWNER,C' '                                               01700000
         MVC   OWNER+1(L'OWNER-1),OWNER   CLEAR OWNER                   01710000
         L     14,JOBNM                A(JOBNAME PARM)                  01720000
         LH    15,JOBNM+4              L'JOBNAME PARM                   01730000
         LTR   15,15                   L'JOBNAME = 0 ?                  01740000
         BZ    JOB290                  YES ...                          01750000
         BCTR  15,0                                                     01760000
         EX    15,JOB200I              SET OWNER                        01770000
         LA    1,1                                                      01780000
         L     2,16                    A(CVT)                           01790000
         USING CVT,2                                                    01800000
         L     2,CVTASVT                                                01810000
         USING ASVT,2                                                   01820000
         L     3,ASVTMAXU              MAXIMUM NUMBER OF ADRESS SPACES  01830000
JOB240   DS    0H                                                       01840000
         TM    ASVTENTY,ASVTAVAL       ASID AVAILABLE ?                 01850000
         BO    JOB258                  YES ...                          01860000
         L     1,ASVTENTY              A(ASCB)                          01870000
         USING ASCB,1                                                   01880000
         L     15,ASCBJBNI             A(JOBNAME) FOR INITIATED PROGS   01890000
         LTR   15,15                                                    01900000
         BNZ   JOB250                                                   01910000
         L     15,ASCBJBNS             A(JOBNAME) FOR STC               01920000
         LTR   15,15                                                    01930000
         BZ    JOB258                                                   01940000
JOB250   DS    0H                                                       01950000
         LH    0,ASCBASID              GET ASID OF ASCB                 01960000
         CLC   OWNER,0(15)                                              01970000
         BE    JOB291                                                   01980000
JOB258   DS    0H                                                       01990000
         LA    2,4(,2)                 A(NEXT ASVT ENTRY)               02000000
         BCT   3,JOB240                                                 02010000
*                                                                       02020000
         LA    14,OWNER                A(GQSCAN RETURN CODE)            02030000
         ST    14,MTADDR+I1                                             02040000
         LA    0,8                                                      02050000
         ST    0,MTLEN+I1              SET LENGTH OF MSG INSERT         02060000
         MVC   MTMSGID,=C'NJOB'                                         02070000
         CALLTSSR EP=IKJEFF02,MF=(E,MTPARML)                            02080000
         B     RC12                                                     02090000
         DROP  1,2                                                      02100000
JOB290   DS    0H                                                       02110000
         SR    0,0                     PRESET ASID                      02120000
JOB291   DS    0H                                                       02130000
         ST    0,GQPASID               SET SNAME LENGTH                 02140000
         OI    GQPFLGSB,GQPVSYS                                         02150000
         B     SCP000                                                   02160000
*                                                                       02170000
RSV000   DS    0H                                                       02180000
         OI    GQPFLGSA,GQPRSVY        RESERVE=YES                      02190000
*                                                                       02200000
SCP000   DS    0H                                                       02210000
         CLC   SCOPEV,=H'1'            SCOPE=ALL ?                      02220000
         BE    SCP100                  YES ...                          02230000
         CLC   SCOPEV,=H'2'            SCOPE=STEP ?                     02240000
         BE    SCP200                  YES ...                          02250000
         CLC   SCOPEV,=H'3'            SCOPE=SYSTEM ?                   02260000
         BE    SCP300                  YES ...                          02270000
         CLC   SCOPEV,=H'4'            SCOPE=SYSTEMS ?                  02280000
         BE    SCP400                  YES ...                          02290000
         CLC   SCOPEV,=H'5'            SCOPE=LOCAL ?                    02300000
         BE    SCP500                  YES ...                          02310000
         CLC   SCOPEV,=H'6'            SCOPE=GLOBAL ?                   02320000
         BE    SCP600                  YES ...                          02330000
SCP100   DS    0H                                                       02340000
         OI    GQPFLGSA,GQPSTEP+GQPSYS+GQPSYSS                          02350000
         B     REQ000                                                   02360000
SCP200   DS    0H                                                       02370000
         OI    GQPFLGSA,GQPSTEP                                         02380000
         B     REQ000                                                   02390000
SCP300   DS    0H                                                       02400000
         OI    GQPFLGSA,GQPSYS                                          02410000
         B     REQ000                                                   02420000
SCP400   DS    0H                                                       02430000
         OI    GQPFLGSA,GQPSYSS                                         02440000
         B     REQ000                                                   02450000
SCP500   DS    0H                                                       02460000
         OI    GQPFLGSA,GQPLOCAL                                        02470000
         B     REQ000                                                   02480000
SCP600   DS    0H                                                       02490000
         OI    GQPFLGSA,GQPGLOBL                                        02500000
*                                                                       02510000
REQ000   DS    0H                                                       02520000
         CLC   REQCNT,=H'1'            REQCNT PARAMETER PRESENT ?       02530000
         BNE   WAIT000                 NO ...                           02540000
         L     14,REQCNTV                                               02550000
         L     0,0(,14)                GET REQCNT SPECIFIED             02560000
         ST    0,GQPREQCT              SET REQCNT                       02570000
         OI    GQPFLGSB,GQPVREQ                                         02580000
         B     SCAN000                                                  02590000
*                                                                       02600000
WAIT000  DS    0H                                                       02610000
         CLC   WAITCT,=H'1'            WAITCT PARAMETER PRESENT ?       02620000
         BNE   OWN000                  NO ...                           02630000
         L     14,WAITCTV                                               02640000
         L     0,0(,14)                GET WAITCT SPECIFIED             02650000
         ST    0,GQPWAITC              SET WAITCT                       02660000
         OI    GQPFLGSB,GQPVWAIT                                        02670000
*                                                                       02680000
OWN000   DS    0H                                                       02690000
         CLC   OWNCNT,=H'1'            OWNCNT PARAMETER PRESENT ?       02700000
         BNE   SCAN000                 NO ...                           02710000
         L     14,OWNCNTV                                               02720000
         L     0,0(,14)                GET OWNCNT SPECIFIED             02730000
         ST    0,GQPOWNCT              SET OWNCNT                       02740000
         OI    GQPFLGSB,GQPVOWN                                         02750000
*                                                                       02760000
SCAN000  DS    0H                                                       02770000
         GETMAIN RU,BNDRY=PAGE,LOC=ANY,LV=GQSAREAL                      02780000
         ST    1,GQSAREA               SAVE ADDRESS OF STORAGE          02790000
*                                                                       02800000
SCAN010  DS    0H                                                       02810000
         L     2,GQSAREA               RELOAD ADDRESS OF GQSAREA        02820000
*                                                                       02830000
         GQSCAN AREA=((2),GQSAREAL),   ISSUE GQSCAN REQUEST            X02840000
               MF=(E,GQSMFL)                                            02850000
*                                                                       02860000
*        R0 ..... H(L'FIXED PORTION OF RIB),H(L'RIBE)                   02870000
*        R1 ..... NUMBER OF RIBS IN AREA                                02880000
*        R15 .... RETURN CODE                                           02890000
*                                                                       02900000
         STH   15,GQSRC                                                 02910000
         CH    15,=H'4'                NO RESOURCE MATCHED THE REQUEST? 02920000
         BE    SCAN004                 YES ...                          02930000
         CH    15,=H'12'               QUEUE SCAN ERROR ?               02940000
         BE    SCAN012                 YES ...                          02950000
         CH    15,=H'16'               INVALID SYSNAME SPECIFIED ?      02960000
         BE    SCAN016                 YES ...                          02970000
         CH    15,=H'24'               UNEXPECTED RETURN CODE ?         02980000
         BH    SCAN0XX                 YES ...                          02990000
         B     SCAN100                                                  03000000
SCAN004  DS    0H                      NO RESOURCE MATCHED THE REQUEST  03010000
         MVC   MTMSGID,=C'RC04'                                         03020000
         B     SCAN099                                                  03030000
SCAN012  DS    0H                      QUEUE SCAN ERROR                 03040000
         MVC   MTMSGID,=C'RC12'                                         03050000
         B     SCAN099                                                  03060000
SCAN016  DS    0H                      INVALID SYSNAME SPECIFIED        03070000
         MVC   MTMSGID,=C'RC16'                                         03080000
         B     SCAN099                                                  03090000
SCAN020  DS    0H                      TOO MANY OUTSTANDING REQUESTS    03100000
         MVC   MTMSGID,=C'RC20'                                         03110000
         B     SCAN099                                                  03120000
SCAN0XX  DS    0H                      BAD RETURN CODE FROM GQSCAN      03130000
         LA    14,GQSRC                A(GQSCAN RETURN CODE)            03140000
         ST    14,MTADDR+I1                                             03150000
         LA    0,2                                                      03160000
         ST    0,MTLEN+I1              SET LENGTH OF MSG INSERT         03170000
         MVI   MTLEN+I1,X'80'          CONVERT TO PRINTABLE             03180000
         MVC   MTMSGID,=C'RCXX'                                         03190000
SCAN099  DS    0H                      ISSUE ERROR MESSAGE              03200000
         CALLTSSR EP=IKJEFF02,MF=(E,MTPARML)                            03210000
         B     RC12                                                     03220000
*                                                                       03230000
SCAN100  DS    0H                      SEND INFORMATION MESSAGE         03240000
         LR    2,0                                                      03250000
         SRL   2,16                    LENGTH OF FIXED PORTION OF RIB   03260000
         LR    3,0                                                      03270000
         SLL   3,16                                                     03280000
         SRL   3,16                    LENGTH OF RIBE                   03290000
         LR    4,1                     RELOAD NUMBER OF RIBS            03300000
         L     5,GQSAREA               A(FIRST RIB)                     03310000
         USING RIB,5                                                    03320000
         MVC   MTMSGID,=C'HDR1'        SET MSG IDENTIFIER               03330000
         CALLTSSR EP=IKJEFF02,MF=(E,MTPARML)                            03340000
         MVC   MTMSGID,=C'HDR2'        SET MSG IDENTIFIER               03350000
         CALLTSSR EP=IKJEFF02,MF=(E,MTPARML)                            03360000
         MVC   MTMSGID,=C'HDR3'        SET MSG IDENTIFIER               03370000
         CALLTSSR EP=IKJEFF02,MF=(E,MTPARML)                            03380000
SCAN110  DS    0H                      DISPLAY RIB INFORMATION          03390000
         LA    6,0(2,5)                A(RIBVAR)                        03400000
         USING RIBVAR,6                                                 03410000
         MVC   QNM,RIBQNAME            MAJOR NAME                       03420000
         MVI   RNM,C' '                                                 03430000
         MVC   RNM+1(L'RNM-1),RNM      CLEAR RNM                        03440000
         SR    15,15                                                    03450000
         ICM   15,B'0001',RIBRNMLN     LENGTH OF MINOR NAME             03460000
         LTR   14,15                                                    03470000
         BZ    SCAN112                                                  03480000
         BCTR  15,0                                                     03490000
         EX    15,MVCRNAME             MINOR NAME                       03500000
         B     SCAN112                                                  03510000
MVCRNAME MVC   RNM(0),RIBRNAME                                          03520000
SCAN112  DS    0H                      DISPLAY RIB INFORMATION          03530000
         LA    0,MRIB                                                   03540000
         ST    0,MTADDR+I1             SET INSERT ADDRESS               03550000
         LA    0,MRIBFL(,14)                                            03560000
         ST    0,MTLEN+I1              SET LENGTH OF MSG INSERT         03570000
         MVC   MTMSGID,=C'RIB '        SET MSG IDENTIFIER               03580000
         CALLTSSR EP=IKJEFF02,MF=(E,MTPARML)                            03590000
*                                                                       03600000
SCAN114  DS    0H                                                       03610000
         TM    RIBSCOPE,RIBSTEP                                         03620000
         BNO   SCAN114R                                                 03630000
         MVC   RSCOPE,=CL8'STEP'                                        03640000
         B     SCAN116                                                  03650000
SCAN114R DS    0H                                                       03660000
         TM    RIBSCOPE,RIBSYS                                          03670000
         BNO   SCAN114S                                                 03680000
         MVC   RSCOPE,=CL8'SYSTEM'                                      03690000
         B     SCAN116                                                  03700000
SCAN114S DS    0H                                                       03710000
         TM    RIBSCOPE,RIBSYSS                                         03720000
         BNO   SCAN114S                                                 03730000
         MVC   RSCOPE,=CL8'SYSTEMS'                                     03740000
*                                                                       03750000
SCAN116  DS    0H                                                       03760000
         L     0,RIBNTO                                                 03770000
         CVD   0,D                     CONVERT TO DECIMAL               03780000
         OI    D+7,X'0F'                                                03790000
         MVC   EDFLD,PATTERN                                            03800000
         ED    EDFLD,D+5                                                03810000
         MVC   TSKOWN,EDFLD+1                                           03820000
*                                                                       03830000
         L     0,RIBNTWE                                                03840000
         CVD   0,D                     CONVERT TO DECIMAL               03850000
         OI    D+7,X'0F'                                                03860000
         MVC   EDFLD,PATTERN                                            03870000
         ED    EDFLD,D+5                                                03880000
         MVC   TSKWTE,EDFLD+1                                           03890000
*                                                                       03900000
         L     0,RIBNTWS                                                03910000
         CVD   0,D                     CONVERT TO DECIMAL               03920000
         OI    D+7,X'0F'                                                03930000
         MVC   EDFLD,PATTERN                                            03940000
         ED    EDFLD,D+5                                                03950000
         MVC   TSKWTS,EDFLD+1                                           03960000
*                                                                       03970000
         LA    0,MRIBS                                                  03980000
         ST    0,MTADDR+I1             SET INSERT ADDRESS               03990000
         LA    0,MRIBSL                                                 04000000
         ST    0,MTLEN+I1              SET LENGTH OF MSG INSERT         04010000
         MVC   MTMSGID,=C'RIBS'        SET MSG IDENTIFIER               04020000
         CALLTSSR EP=IKJEFF02,MF=(E,MTPARML)                            04030000
*                                                                       04040000
         L     8,RIBNRIBE              NUMBER OF RIBE'S IN AREA         04050000
         LTR   8,8                     IS THERE ANY RIBE IN AREA ?      04060000
         BZ    SCAN200                 NO ...                           04070000
         LH    15,RIBVLEN              LENGTH OF VARIABLE SECTION       04080000
         LA    7,0(15,6)               A(FIRST RIBE)                    04090000
         USING RIBE,7                                                   04100000
SCAN120  DS    0H                      DISPLAY RIBE INFORMATION         04110000
         MVC   OWNER,RIBEJBNM          JOBNAME OF REQUESTOR             04120000
*                                                                       04130000
         LH    0,RIBEASID                                               04140000
         CVD   0,D                     CONVERT TO DECIMAL               04150000
         OI    D+7,X'0F'                                                04160000
         MVC   EDFLD,PATTERN                                            04170000
         ED    EDFLD,D+5                                                04180000
         MVC   OWNASID,EDFLD+2                                          04190000
*        UNPK  OWNASID(4),D+5(3)                                        04200000
*                                                                       04210000
         MVC   SNM,RIBESYSN            SYSTEM NAME OF REQUESTOR         04220000
*                                                                       04230000
         MVI   REQ,C'S'                SHARED                           04240000
         TM    RIBERFLG,RIBETYPE       REQUEST IS SHARED ?              04250000
         BO    SCAN124S                YES ...                          04260000
         MVI   REQ,C'E'                EXCLUSIVE                        04270000
SCAN124S DS    0H                                                       04280000
*                                                                       04290000
         MVI   REQ+1,C'O'              IS OWNER                         04300000
         TM    RIBESFLG,RIBESTAT       OWNS RESOURCE ?                  04310000
         BO    SCAN125                 YES ...                          04320000
         MVI   REQ+1,C'W'              WAITS FOR RESOURCE               04330000
SCAN125  DS    0H                                                       04340000
         MVC   VOLSER,=CL6'******'     DUMMY VOLSER                     04350000
         MVC   UNIT,=CL3'***'          DUMMY UNIT ADDRESS               04360000
         L     15,RIBEUCB              A(UCB) IF RESERVE REQUEST        04370000
         LTR   15,15                   UCB AVAILABLE ?                  04380000
         BZ    SCAN126                 NO ...                           04390000
         USING UCB,15                                                   04400000
         MVC   VOLSER,UCBVOLI          GET VOLSER                       04410000
         MVC   UNIT,UCBNAME            GET UNIT NAME                    04420000
         DROP  15                                                       04430000
*                                                                       04440000
SCAN126  DS    0H                                                       04450000
         LA    14,FLAGS                                                 04460000
         TM    RIBERFLG,RIBERESV       RESERVE REQUEST ?                04470000
         BNO   SCAN126R                NO ...                           04480000
         MVC   0(5,14),=C'RSV, '                                        04490000
         LA    14,5(,14)                                                04500000
SCAN126R DS    0H                                                       04510000
         TM    RIBERFLG,RIBERESC       RESERVE REQUEST CONVERTED ?      04520000
         BNO   SCAN126C                NO ...                           04530000
         MVC   0(6,14),=C'CONV, '                                       04540000
         LA    14,6(,14)                                                04550000
SCAN126C DS    0H                                                       04560000
         TM    RIBERFLG,RIBEMC         MUST COMPLETE REQUEST ?          04570000
         BNO   SCAN126M                NO ...                           04580000
         MVC   0(5,14),=C'SMC, '                                        04590000
         LA    14,5(,14)                                                04600000
SCAN126M DS    0H                                                       04610000
         TM    RIBERFLG,RIBEAUTH       AUTHORIZED CALLER ?              04620000
         BNO   SCAN126A                NO ...                           04630000
         MVC   0(6,14),=C'AUTH, '                                       04640000
         LA    14,6(,14)                                                04650000
SCAN126A DS    0H                                                       04660000
         TM    RIBERFLG,RIBETCBF       TCB ABENDING ?                   04670000
         BNO   SCAN126T                NO ...                           04680000
         MVC   0(7,14),=C'ABEND, '                                      04690000
         LA    14,7(,14)                                                04700000
SCAN126T DS    0H                                                       04710000
         LA    0,FLAGS                                                  04720000
         SR    14,0                    GET LENGTH                       04730000
         BZ    SCAN126Z                IF NOT ZERO                      04740000
         SH    14,=H'2'                REMOVE TRAILING COMMA            04750000
SCAN126Z DS    0H                                                       04760000
         LA    0,MRIBE                                                  04770000
         ST    0,MTADDR+I1                                              04780000
         LA    0,MRIBEFL(,14)                                           04790000
         ST    0,MTLEN+I1              SET LENGTH OF MSG INSERT         04800000
*                                                                       04810000
         MVC   MTMSGID,=C'RIBE'        SET MSG IDENTIFIER               04820000
         CALLTSSR EP=IKJEFF02,MF=(E,MTPARML)                            04830000
*                                                                       04840000
         LA    7,0(3,7)                GET A(NEXT RIBE)                 04850000
         BCT   8,SCAN120               PROCESS NEXT RIBE                04860000
*                                                                       04870000
SCAN199  DS    0H                                                       04880000
         LR    5,7                     RELOAD A(RIB)                    04890000
         BCT   4,SCAN110                                                04900000
*                                                                       04910000
SCAN200  DS    0H                                                       04920000
         CLC   GQSRC,=H'0'             SCAN PROCESSING IS COMPLETE ?    04930000
         BE    RC00                    YES ...                          04940000
         CLC   GQSRC,=H'8'             AREA WAS FILLED ?                04950000
         BE    SCAN010                 YES ...                          04960000
         CLC   GQSRC,=H'20'            TOO MANY OUTSTANDING REQUESTS ?  04970000
         BE    SCAN020                 YES ...                          04980000
         B     SCAN0XX                                                  04990000
         SPACE 3                                                        05000000
BADPARS  DS    0H                                                       05010000
         ST    15,GFRCODE              SAVE ERROR RETURN CODE           05020000
         MVC   GFCALLID,=AL2(GFPARSE)  SET CALLERS ID                   05030001
         XC    ECB,ECB                 CLEAR ECB                        05040000
         LA    15,ECB                                                   05050000
         ST    15,GFECBP               STORE ADDRESS OF ECB             05060000
         LINK  EP=IKJEFF19,PARAM=GFPARMS                                05070000
*                                                                       05080000
RC12     DS    0H                                                       05090000
         LA    3,12                                                     05100000
         B     RET000                                                   05110000
RC00     DS    0H                                                       05120000
         LA    3,0                                                      05130000
*                                                                       05140000
RET000   DS    0H                                                       05150000
         IKJRLSA ANS       RELEASE VIRTUAL STORAGE ALLOCATED BY IKJPARS 05160000
         L     2,GQSAREA                                                05170000
         LTR   2,2                                                      05180000
         BZ    RETURN                                                   05190000
         FREEMAIN RU,LV=GQSAREAL,A=GQSAREA                              05200000
*                                                                       05210000
RETURN   DS    0H                                                       05220000
         LR    15,3                    RELOAD RETURN CODE               05230000
         L     13,4(13)                GET A(HSA)                       05240000
         RETURN (14,12),T,RC=(15)                                       05250000
         EJECT                                                          05260000
*---------------------------------------------------------------------* 05270000
*        VALIDITY CHECKING ROUTINES                                     05280000
*---------------------------------------------------------------------* 05290000
VCKQNML  DS    0H                                                       05300000
         SAVE  (14,12),,GQSCAN-VCKQNML                                  05310000
         BALR  10,0                                                     05320000
         USING *,10                                                     05330000
         LM    8,9,0(1)                GET A(PDE), A(USER WORKAREA)     05340000
         USING PDE,8                                                    05350000
         L     3,PDEADDR                                                05360000
         L     3,0(3)                  GET VALUE                        05370000
         C     3,=F'0'                 VALUE < 0 ?                      05380000
         BL    VCKRC04                 YES ...                          05390000
         C     3,=F'8'                 VALUE > 8 ?                      05400000
         BH    VCKRC04                 YES ...                          05410000
         B     VCKRC00                                                  05420000
         DROP  8,10                                                     05430000
         SPACE 5                                                        05440000
VCKRC00  DS    0H                                                       05450000
*        THE PARAMETER IS VALID. NO ADITIONAL PROCESSING IS             05460000
*        PERFORMED ON THIS PARAMETER BY THE PARSE SERVICE ROUTINE.      05470000
*                                                                       05480000
         BALR  10,0                                                     05490000
         USING *,10                                                     05500000
         LA    15,0                                                     05510000
         B     VCKR                                                     05520000
         SPACE 3                                                        05530000
VCKRC04  DS    0H                                                       05540000
*        THE PARAMETER IS INVALID. THE PARSE SERVICE ROUTINE WRITES     05550000
*        AN ERROR MESSAGE AND PROMPT FOR A VALID PARAMETER.             05560000
*                                                                       05570000
         BALR  10,0                                                     05580000
         USING *,10                                                     05590000
         LA    15,4                                                     05600000
         B     VCKR                                                     05610000
         SPACE 3                                                        05620000
VCKRC08  DS    0H                                                       05630000
*        THE PARAMETER IS INVALID. THE VALIDITY CHECKING ROUTINE        05640000
*        HAS ISSUED AN ERROR MESSAGE; PARS PROMPTS FOR A VALID          05650000
*        PARAMETER.                                                     05660000
*                                                                       05670000
         BALR  10,0                                                     05680000
         USING *,10                                                     05690000
         LA    15,8                                                     05700000
         B     VCKR                                                     05710000
         SPACE 3                                                        05720000
VCKRC12  DS    0H                                                       05730000
*        THE PARAMETER IS INVALID; SYNTAX CHECKING CANNOT CONTINUE.     05740000
*        THE PARSE SERVICE ROUTINE STOPS ALL FURTHER SYNTAX CHECKING    05750000
*        AND RETURNS TO THE CALLING ROUTINE.                            05760000
*                                                                       05770000
         BALR  10,0                                                     05780000
         USING *,10                                                     05790000
         LA    15,12                                                    05800000
         SPACE 3                                                        05810000
VCKR     DS    0H                                                       05820000
         RETURN (14,12),T,RC=(15)      RETURN TO IKJPARS                05830000
         DROP  10                                                       05840000
*                                                                       05850000
         EJECT                                                          05860000
*---------------------------------------------------------------------* 05870000
*        DECLARATIONS                                                   05880000
*---------------------------------------------------------------------* 05890000
LSA      DC    18A(0)                                                   05900000
*                                                                       05910000
GQSAREA  DC    A(0)                    GQSCAN RETURN AREA               05920000
GQSAREAL EQU   1024*32                 LENGTH OF GQSCAN RETURN AREA     05930000
GQSID    DC    A(0)                    TOKEN FOR GQSCAN REQUESTS        05940000
GQSRC    DC    H'0'                    RETURN CODE FROM GQSCAN          05950000
*                                                                       05960000
GQSMFL   GQSCAN TOKEN=GQSID,                                           X05970000
               MF=L                                                     05980000
*                                                                       05990000
CPPLP    DS    A                       A(CPPL)                          06000000
*                                                                       06010000
D        DS    D                                                        06020000
PATTERN  DC    X'402020202120'                                          06030000
EDFLD    DS    CL6                                                      06040000
*                                                                       06050000
MRIB     DS    0A                                                       06060000
QNM      DS    CL8                                                      06070000
         DC    C' '                                                     06080000
MRIBFL   EQU   *-MRIB                                                   06090000
RNM      DS    CL256                                                    06100000
*                                                                       06110000
MRIBS    DS    0A                                                       06120000
RSCOPE   DS    CL8                     SCOPE OF RESOURCE                06130000
         DC    C'      '                                                06140000
TSKOWN   DS    CL5                     NUMBER OF RESOURCE OWNERS        06150000
         DC    C' '                                                     06160000
TSKWTE   DS    CL5                     NUMBER OF EXCL WAITERS           06170000
         DC    C' '                                                     06180000
TSKWTS   DS    CL5                     NUMBER OF SHARED WAITERS         06190000
MRIBSL   EQU   *-MRIBS                                                  06200000
*                                                                       06210000
MRIBE    DS    0A                                                       06220000
OWNER    DS    CL8                     RESOURCE OWNER                   06230000
         DC    C' '                                                     06240000
OWNASID  DS    CL4                     ASID OF RESOURCE OWNER           06250000
         DC    C'  '                                                    06260000
SNM      DS    CL8                     SYSTEM NAME                      06270000
         DC    C' '                                                     06280000
REQ      DS    CL2                     REQUEST TYPE                     06290000
         DC    C'  '                                                    06300000
VOLSER   DS    CL6                     VOLSER                           06310000
         DC    C' '                                                     06320000
UNIT     DS    CL3                     UNIT ADDRESS                     06330000
         DC    C' '                                                     06340000
MRIBEFL  EQU   *-MRIBE                                                  06350000
FLAGS    DS    CL30                    FLAGS                            06360000
*                                                                       06370000
PPL      DS    0A                                                       06380000
PPLUPT   DC    A(0)                                                     06390000
PPLECT   DC    A(0)                                                     06400000
PPLECB   DC    A(ECB)                                                   06410000
PPLPCL   DC    A(PPLGQS)                                                06420000
PPLANS   DC    A(ANS)                                                   06430000
PPLCBUF  DC    A(0)                                                     06440000
PPLUWA   DC    A(0)                                                     06450000
*                                                                       06460000
ECB      DC    F'0'                                                     06470000
ANS      DC    F'0'                                                     06480000
*                                                                       06490000
         IKJEFFGF GFDSECT=NO           GNRLFAIL PARMLIST                06500000
*                                                                       06510000
         IKJEFFMT MTDSECT=NO,MTFORMAT=NEW,MTNINST=8                     06520000
I1       EQU   0                                                        06530000
I2       EQU   I1+8                                                     06540000
I3       EQU   I2+8                                                     06550000
I4       EQU   I3+8                                                     06560000
I5       EQU   I4+8                                                     06570000
I6       EQU   I5+8                                                     06580000
I7       EQU   I6+8                                                     06590000
I8       EQU   I7+8                                                     06600000
*                                                                       06610000
*                                                                       06620000
         LTORG                                                          06630000
         EJECT                                                          06640000
*---------------------------------------------------------------------* 06650000
*        COMMAND SYNTAX                                                 06660000
*---------------------------------------------------------------------* 06670000
*                                                                       06680000
*        GQSCAN ENQUEUE(QNAME(..,..)   RNAME(..,.. GENERIC/SPECIFIC))   06690000
*               SYSTEM(NAME(..) ASID(..)/JOBNAME(..))                   06700000
*               RESERVE                                                 06710000
*                                                                       06720000
*               SCOPE(ALL/STEP/SYSTEM/SYSTEMS/LOCAL/GLOBAL)             06730000
*               REQLIM(..../MAX)                                        06740000
*               REQUESTORCOUNT(...)                                     06750000
*               OWNERCOUNT(...)                                         06760000
*               WAITERCOUNT(...)                                        06770000
*                                                                       06780000
*                                                                       06790000
         EJECT                                                          06800000
*---------------------------------------------------------------------* 06810000
*        IKJPARS PARAMETER LIST                                         06820000
*---------------------------------------------------------------------* 06830000
PPLGQS   IKJPARM                                                        06840000
REQUEST  IKJKEYWD                                                       06850000
         IKJNAME 'ENQUEUE',SUBFLD=RSRCESF                               06860000
         IKJNAME 'SYSTEM',SUBFLD=SYSTEMSF,ALIAS='SYSNAME'               06870000
         IKJNAME 'RESERVE',ALIAS='RSV'                                  06880000
*                                                                       06890000
SCOPE    IKJKEYWD DEFAULT='SCOPE'                                       06900000
         IKJNAME 'SCOPE',SUBFLD=SCOPESF                                 06910000
*                                                                       06920000
REQCNT   IKJKEYWD                                                       06930000
         IKJNAME 'REQUESTORCOUNT',SUBFLD=REQCNTSF,                     X06940000
               ALIAS=('REQCT','REQCNT','REQCOUNT','REQUESTCOUNT')       06950000
*                                                                       06960000
OWNCNT   IKJKEYWD                                                       06970000
         IKJNAME 'OWNERCOUNT',SUBFLD=OWNCNTSF,                         X06980000
               ALIAS=('OWNCT','OWNCNT','OWNERCT','OWNERCNT')            06990000
*                                                                       07000000
WAITCT   IKJKEYWD                                                       07010000
         IKJNAME 'WAITERCOUNT',SUBFLD=WAITCTSF,                        X07020000
               ALIAS=('WAITCT','WAITCNT','WAITCOUNT')                   07030000
*                                                                       07040000
*                                                                       07050000
RSRCESF  IKJSUBF                                                        07060000
QNAMEKWD IKJKEYWD                                                       07070000
         IKJNAME 'QNAME',SUBFLD=QNAMESF,ALIAS='MAJOR'                   07080000
RNAMEKWD IKJKEYWD                                                       07090000
         IKJNAME 'RNAME',SUBFLD=RNAMESF,ALIAS='MINOR'                   07100000
QNAMESF  IKJSUBF                                                        07110000
QNAME    IKJIDENT 'MAJOR NAME OF REQUESTED RESOURCE',UPPERCASE,        X07120000
               HEX,MAXLNTH=8,DEFAULT='SYSDSN'                           07130000
QNAMEL   IKJIDENT 'LENGTH OF THE MAJOR NAME THAT MUST MATCH',          X07140000
               INTEG,VALIDCK=VCKQNML                                    07150000
RNAMESF  IKJSUBF                                                        07160000
RNAME    IKJIDENT 'MINOR NAME OF REQUESTED RESOURCE',UPPERCASE,        X07170000
               PROMPT='MINOR NAME OF REQUESTED RESOURCE',              X07180000
               HEX,MAXLNTH=255                                          07190000
RNAMEL   IKJIDENT 'LENGTH OF THE MINOR NAME THAT MUST MATCH',          X07200000
               INTEG                                                    07210000
MATCH    IKJKEYWD DEFAULT='SPECIFIC'                                    07220000
         IKJNAME 'GENERIC'                                              07230000
         IKJNAME 'SPECIFIC'                                             07240000
*                                                                       07250000
*                                                                       07260000
SYSTEMSF IKJSUBF                                                        07270000
NAME     IKJKEYWD                                                       07280000
         IKJNAME 'NAME',SUBFLD=SYSNMSF,ALIAS='SYSNAME'                  07290000
JOBID    IKJKEYWD                                                       07300000
         IKJNAME 'ASID',SUBFLD=ASIDSF                                   07310000
         IKJNAME 'JOBNAME',SUBFLD=JOBNMSF,                             X07320000
               ALIAS=('STCNAME','TSNAME','USERID')                      07330000
SYSNMSF  IKJSUBF                                                        07340000
SYSNM    IKJIDENT 'SYSTEM NAME',UPPERCASE,                             X07350000
               CHAR,MAXLNTH=8,FIRST=ALPHA,OTHER=ANY                     07360000
ASIDSF   IKJSUBF                                                        07370000
ASID     IKJIDENT 'ASID VALUE',INTEG                                    07380000
JOBNMSF  IKJSUBF                                                        07390000
JOBNM    IKJPOSIT JOBNAME,PROMPT='JOB NAME',                           X07400000
               UPPERCASE                                                07410000
*                                                                       07420000
*                                                                       07430000
*                                                                       07440000
SCOPESF  IKJSUBF                                                        07450000
SCOPEV   IKJKEYWD DEFAULT='ALL'                                         07460000
         IKJNAME 'ALL'                                                  07470000
         IKJNAME 'STEP'                                                 07480000
         IKJNAME 'SYSTEM'                                               07490000
         IKJNAME 'SYSTEMS',ALIAS=('SYSS','SS')                          07500000
         IKJNAME 'LOCAL'                                                07510000
         IKJNAME 'GLOBAL'                                               07520000
*                                                                       07530000
REQCNTSF IKJSUBF                                                        07540000
REQCNTV  IKJIDENT 'REQUESTOR COUNT VALUE',INTEG,DEFAULT='32767'         07550000
*                                                                       07560000
WAITCTSF IKJSUBF                                                        07570000
WAITCTV  IKJIDENT 'WAITER COUNT VALUE',INTEG,DEFAULT='1'                07580000
*                                                                       07590000
OWNCNTSF IKJSUBF                                                        07600000
OWNCNTV  IKJIDENT 'OWNER COUNT VALUE',INTEG                             07610000
*                                                                       07620000
         IKJENDP                                                        07630000
         EJECT                                                          07640000
*---------------------------------------------------------------------* 07650000
*        DSECTS                                                         07660000
*---------------------------------------------------------------------* 07670000
*                                                                       07680000
         IKJUPT                                                         07690000
         IKJECT                                                         07700000
         SPACE 3                                                        07710000
GQPARML  DSECT          PARAMETER LIST TO ISGQSCAN MAPPED AS FOLLOWS  * 07720000
GQPAREA  DS    A                       ADDRESS OF USER SPECIFIED AREA   07730000
GQPAREAL DS    F                       SIZE OF USER SPECIFIED AREA      07740000
GQPQNAME DS    A                       QNAME (MAJOR NAME) ADDRESS       07750000
GQPRNAME DS    A                       RNAME (MINOR NAME) ADDRESS       07760000
GQPSYSNM DS    A                       SYSNAME ADDRESS                  07770000
GQPASID  DS    F                       ASID VALUE                       07780000
GQPREQCT DS    F                       REQUEST COUNT                    07790000
GQPOWNCT DS    F                       OWNER COUNT                      07800000
GQPWAITC DS    F                       WAIT COUNT                       07810000
GQPTOKEN DS    A                       TOKEN ADDRESS                    07820000
GQPREQLM DS    F                       REQUEST LIMIT                    07830000
GQPFLGSA DS    X                       RESERVE/QUIT/SCOPE FLAGS         07840000
GQPSTEP  EQU   X'80'                   SCOPE=STEP                       07850000
GQPSYS   EQU   X'40'                   SCOPE=SYSTEM                     07860000
GQPSYSS  EQU   X'20'                   SCOPE=SYSTEMS                    07870000
GQPLOCAL EQU   X'10'                   SCOPE=LOCAL                      07880000
GQPGLOBL EQU   X'08'                   SCOPE=GLOBAL                     07890000
GQPRSVN  EQU   X'04'                   RESERVE=NO                       07900000
GQPRSVY  EQU   X'02'                   RESERVE=YES                      07910000
GQPQUIT  EQU   X'01'                   QUIT=YES                         07920000
GQPFLGSB DS    X                       VARIABLE SPECIFIED FLAGS         07930000
GQPVSYS  EQU   X'80'                   SYSNAME SPECIFIED                07940000
GQPVREQ  EQU   X'40'                   REQCNT SPECIFIED                 07950000
GQPVOWN  EQU   X'20'                   OWNCNT SPECIFIED                 07960000
GQPVWAIT EQU   X'10'                   WAITCNT SPECIFIED                07970000
GQPVTOKN EQU   X'08'                   TOKEN SPECIFIED                  07980000
GQPVGEN  EQU   X'04'                   GENERIC RNAME                    07990000
GQPVQNL  EQU   X'02'                   QNAME LENGTH SPECIFIED           08000000
GQPRNMLN DS    X                       RNAME LENGTH                     08010000
GQPQNMLN DS    X                       QNAME LENGTH                     08020000
*                                                                       08030000
PDE      DSECT   FOR OPERANDS DESCRIBED BY IKJIDENT                     08040000
PDEADDR  DS    A                       A(POSITIONAL PARAMETER)          08050000
PDELEN   DS    H                       L'PARAMETER                      08060000
PDEFLAG  DS    X                       FLAG                             08070000
PRESENT  EQU   X'80'                   THE PARAMETER IS PRESENT         08080000
PDERSVD  DS    X                       RESERVED                         08090000
PDECHAIN DS    A                       LIST CHAIN                       08100000
         ORG   PDECHAIN                                                 08110000
PDERNGA  DS    A                       A(POSITIONAL PARAMETER)          08120000
PDERNGL  DS    H                       L'PARAMETER                      08130000
PDERNGF  DS    X                       FLAG                             08140000
         DS    X                       RESERVED                         08150000
         ORG                                                            08160000
*                                                                       08170000
         CVT   DSECT=YES                                                08180000
         ISGRIB                        RESOURCE INFORMATION BLOCK       08190000
         IHAASVT                                                        08200000
         IHAASCB                                                        08210000
         IHAPSA                                                         08220000
         IHASVT                                                         08230000
UCB      DSECT                                                          08240000
         IEFUCBOB LIST=NO                                               08250000
*                                                                       08260000
         TITLE '*** GQSCANM    MESSAGE TABLE CSECT ***'                 08270000
*---------------------------------------------------------------------* 08280000
*        MESSAGE TABLE                                                  08290000
*---------------------------------------------------------------------* 08300000
         SPACE 3                                                        08310000
GQSCANMT CSECT                                                          08320000
         PRINT ON,NOGEN                                                 08330000
*                                                                       08340000
 IKJTSMSG ('GQS023I   Queue scan processing is complete'),             X08350000
               COMP                                                     08360000
*                                                                       08370000
 IKJTSMSG ('GQS024E   Queue scan processing is terminated'),           X08380000
               TERM                                                     08390000
*                                                                       08400000
 IKJTSMSG ('GQS025I   No resources matched your request'),             X08410000
               RC04,COMP                                                08420000
*                                                                       08430000
 IKJTSMSG ('GQS026E   Global resource serialization queue scan encounteX08440000
               red an abnormal situation while processing'),           X08450000
               RC12,TERM                                                08460000
*                                                                       08470000
 IKJTSMSG ('GQS027E   An invalid SYSNAME was specified as input to queuX08480000
               e scan'),                                               X08490000
               RC16,TERM                                                08500000
*                                                                       08510000
 IKJTSMSG ('GQS028E   Too many outstanding ENQ or RESERVE and GQSCAN reX08520000
               quests'),                                               X08530000
               RC20,TERM                                                08540000
*                                                                       08550000
 IKJTSMSG ('GQS029E   Unexpected return code from GRS queue scan servicX08560000
               e routine,   r15=''',,''''),                            X08570000
               RCXX,TERM                                                08580000
*                                                                       08590000
 IKJTSMSG ('GQS030E   Job ',,' not found on system'),                  X08600000
               NJOB,TERM                                                08610000
*                                                                       08620000
 IKJTSMSG ('GQS011I  Major    Minor            Tsk   Tsk   Tsk'),      X08630000
               HDR1                                                     08640000
*                                                                       08650000
 IKJTSMSG ('GQS012I            Scope           Own   Wte   Wts'),      X08660000
               HDR2                                                     08670000
*                                                                       08680000
 IKJTSMSG ('GQS013I             Jobname  Asid  System   Req Volume Dev X08690000
               Request Options'),HDR3                                   08700000
*                                                                       08710000
 IKJTSMSG ('GQS001I  ',),                                              X08720000
               RIB                                                      08730000
*                                                                       08740000
 IKJTSMSG ('GQS002I            ',),                                    X08750000
               RIBS                                                     08760000
*                                                                       08770000
 IKJTSMSG ('GQS003I             ',),                                   X08780000
               RIBE                                                     08790000
*                                                                       08800000
*                                                                       08810000
         END   GQSCAN                                                   08820000
