         PRINT ON,GEN                                                   00010001
UCBSCAN  TITLE '*** UCBSCAN    EXTRACT INFORMATION FROM UCB CHAIN ***'  00020001
UCBSCAN  AMODE 31                                                       00030001
UCBSCAN  RMODE ANY                                                      00040001
UCBSCAN  CSECT                                                          00050001
         SAVE  (14,12),,UCBSCAN---&SYSDATE-&SYSTIME--CHRISTIAN-KULOVITS 00060001
         LR    10,15                   ESTABLISH ADDRESSABILITY         00080001
         USING UCBSCAN,10                                               00090001
         LA    15,LSA                  ADDRESS OF LSA                   00100001
         ST    15,8(13)                CHAIN TO HSA                     00110001
         ST    13,4(15)                CHAIN TO LSA                     00120001
         LR    13,15                   SET NEW SA                       00130001
*                                                                       00140001
         ST    1,CPPLP                 SAVE ADDRESS OF CPPL             00150001
*                                                                       00160001
INITMTPL DS    0H                      INIT IKJEFF02 PARMLIST           00170001
         LA    15,MTCSECTP             ADDRESS OF MESSAGE DESCRIPTOR    00180001
*        USING MTDSECTD,15                                              00190001
         ST    15,MTPLPTR                                               00200001
         ST    1,MTCPPLP               A(CPPL)                          00210001
*                                                                       00220001
         L     15,=V(UCBSCANM)         ADDRESS OF MESSAGE TABLE         00230001
         ST    15,MTCSECTP                                              00240001
         OI    MTSW1,MTPUTLSW          ISSUE MESSAGE AS PUTLINE         00250001
*        OI    MTSW1,MTWTPSW           ISSUE ERROR MSG AS WTP           00260001
         OI    MTSW2,MTFMT             REQUEST EXTENDED FORMAT OF PARML 00270001
*                                                                       00280001
INITGF   DS    0H                      INIT GNRLFAIL PARMLIST           00290001
         ST    1,GFCPPLP               A(CPPL)                          00300001
*        OI    GFBITS,GFWTPSW          ISSUE ERROR MSG AS WTP           00310001
*                                                                       00320001
INITPPL  DS    0H                      INIT IKJPARS PARMLIST            00330001
         LM    1,4,0(1)                                                 00340001
         ST    1,PPLCBUF               A(COMMAND BUFFER)                00350001
         ST    2,PPLUPT                A(USER PROFILE TABLE)            00360001
         ST    4,PPLECT                A(ENVIRONMENT CONTROL TABLE)     00370001
*                                                                       00380001
         LA    15,255                                                   00390001
         SLL   15,24                                                    00400001
         ST    15,ANS                  PRESET ANS WITH X'FF000000'      00410001
*                                                                       00420001
         CALLTSSR EP=IKJPARS,MF=(E,PPL)                                 00430001
*                                                                       00440001
         LTR   15,15                                                    00450001
         BNZ   BADPARS                                                  00460001
         L     9,ANS                                                    00470001
         USING IKJPARMD,9                                               00480001
*                                                                       00510001
         LA    0,0                                                      00511026
         STH   0,DEVNH1                SET DEVICE NUMBER TO 0000        00512026
*                                                                       00513026
         CLC   REQ,=H'1'               VOLUME(....) ?                   00520021
         BE    VOL000                  YES ...                          00530021
*                                                                       00531021
UNI000   DS    0H                                                       00540021
         OI    FLAG1,FLG1NVOL          NO VOLUME SPECIFIED              00541026
         TM    UNINM+6,X'80'           PARAMETER IS PRESENT ?           00550021
         BO    UNI100                  YES ...                          00551021
UNI010   DS    0H                                                       00552021
         B     SCAN000                                                  00554023
*                                                                       00555021
UNI100   DS    0H                                                       00556021
         MVI   DEVN,C' '                                                00557022
         MVC   DEVN+1(L'DEVN-1),DEVN                                    00558022
         L     14,UNINM                A(UNIT PARM)                     00559021
         LH    15,UNINM+4              L'UNIT PARM                      00559121
         LTR   15,15                   L'UNIT = 0 ?                     00559221
         BZ    UNI010                  YES ...                          00559321
         BCTR  15,0                                                     00559421
         MVC   DEVN(1),0(14)                                            00559522
         EX    15,*-6                  SET UNIT ADDRESS                 00559630
         ICM   0,B'1111',DEVN                                           00559730
         LA    14,3                                                     00559930
         SR    14,15                                                    00560030
         LTR   14,14                                                    00560130
         BZ    UNI110                                                   00560233
UNI101   DS    0H                                                       00560333
         SRL   0,8                                                      00560433
         BCT   14,UNI101                                                00560533
         STCM  0,B'1111',DEVN                                           00560632
UNI110   DS    0H                                                       00560733
         TR    DEVN,C2X                'FuFuFuFu'                       00560830
         PACK  DEVNC3,DEVN             '0uuuuF'                         00560930
         MVO   DEVNH1(3),DEVNC3        'uuuuFC'                         00561038
         B     SCAN000                                                  00570023
*                                                                       00580021
VOL000   DS    0H                                                       01270003
         TM    VOLNM+6,X'80'           PARAMETER IS PRESENT ?           01280003
         BO    VOL100                  YES ...                          01290003
VOL010   DS    0H                                                       01291003
         OI    FLAG1,FLG1NVOL                                           01292009
         B     SCAN000                                                  01330009
*                                                                       01331009
VOL100   DS    0H                                                       01340003
         MVI   VOLSER,C' '                                              01350009
         MVC   VOLSER+1(L'VOLSER-1),VOLSER                              01360009
         L     14,VOLNM                A(VOLSER PARM)                   01370003
         LH    15,VOLNM+4              L'VOLSER PARM                    01380003
         LTR   15,15                   L'VOLSER = 0 ?                   01390003
         BZ    VOL010                  YES ...                          01400003
         BCTR  15,0                                                     01410001
         MVC   VOLSER(1),0(14)                                          01411003
         EX    15,*-6                  SET SNAME                        01420003
         B     SCAN010                                                  01421010
*                                                                       01430003
SCAN000  DS    0H                                                       02770001
         TM    FLAG1,FLG1NVOL          VOLUME SPECIFIED ?               02771026
         BNO   SCAN010                 YES ...                          02772026
         UCBSCAN COPY,                 ISSUE UCBSCAN REQUEST           X02780009
               WORKAREA=WK,                                            X02790009
               UCBAREA=UA,                                             X02791009
               DEVCLASS=DASD,                                          X02793009
               DEVN=DEVNH1,                                            X02793126
               DEVNCHAR=DEVN,                                          X02793226
               DYNAMIC=YES,                                            X02793325
               RANGE=ALL,                                              X02793426
               RETCODE=RC,                                             X02794009
               RSNCODE=RS                                               02795009
         B     SCAN010A                                                 02795109
*                                                                       02796009
SCAN010  DS    0H                                                       02810001
         UCBSCAN COPY,                 ISSUE UCBSCAN REQUEST           X02840002
               WORKAREA=WK,                                            X02850002
               UCBAREA=UA,                                             X02851002
               VOLSER=VOLSER,                                          X02852002
               DEVCLASS=DASD,                                          X02853002
               DYNAMIC=YES,                                            X02853125
               RANGE=ALL,                                              X02853226
               RETCODE=RC,                                             X02854002
               RSNCODE=RS                                               02855002
*                                                                       02860001
SCAN010A DS    0H                                                       02870009
         CH    15,=H'0'                                                 02920009
         BE    SCAN100                                                  02930009
         CH    15,=H'4'                SCAN HAS COMPLETED ?             02931009
         BE    SCAN004                 YES ...                          02932009
         B     SCAN0XX                                                  02990009
SCAN004  DS    0H                                                       03010001
         MVC   MTMSGID,=C'COMP'                                         03020010
         CALLTSSR EP=IKJEFF02,MF=(E,MTPARML)                            03030024
         B     RC00                                                     03040024
SCAN0XX  DS    0H                                                       03130001
         LA    14,RC                   A(UCBSCAN RETURN CODE)           03140001
         ST    14,MTADDR+I1                                             03150001
         LA    0,2                                                      03160001
         ST    0,MTLEN+I1              SET LENGTH OF MSG INSERT         03170001
         MVI   MTLEN+I1,X'80'          CONVERT TO PRINTABLE             03180001
         MVC   MTMSGID,=C'RCXX'                                         03190001
SCAN099  DS    0H                      ISSUE ERROR MESSAGE              03200001
         CALLTSSR EP=IKJEFF02,MF=(E,MTPARML)                            03210001
         B     RC12                                                     03220024
*                                                                       03230001
SCAN100  DS    0H                      SEND INFORMATION MESSAGE         03240001
         TM    FLAG1,FLG1HDR                                            03250009
         BO    SCAN110                                                  03260009
         OI    FLAG1,FLG1HDR                                            03270009
         MVC   MTMSGID,=C'HDR1'        SET MSG IDENTIFIER               03330001
         CALLTSSR EP=IKJEFF02,MF=(E,MTPARML)                            03340001
*                                                                       03350017
SCAN110  DS    0H                      DISPLAY INFORMATION              03390002
         MVI   INFO,C' '                                                03390106
         MVC   INFO+1(INFOL-1),INFO                                     03390217
*                                                                       03390306
         LA    2,UA                                                     03391002
         USING UCB,2                                                    03400002
*        MVC   UNIT,UCBNAME            GET UNIT NAME                    03420039
         UCBDEVN DEVN=UNIT                                              03420139
         CLI   UCBUNTYP,X'0E'          3380 ?                           03420216
         BNE   SCAN110A                                                 03420315
         MVC   TYPE,=C'3380'                                            03420415
         B     SCAN110C                                                 03420515
SCAN110A DS    0H                                                       03420615
         CLI   UCBUNTYP,X'0F'          3390 ?                           03420716
         BNE   SCAN110B                                                 03420815
         MVC   TYPE,=C'3390'                                            03420915
         B     SCAN110C                                                 03421015
SCAN110B DS    0H                                                       03421115
         MVC   TYPE,=C'----'                                            03421215
SCAN110C DS    0H                                                       03421315
*                                                                       03421412
         TM    UCBSTAT,UCBONLI         DEVICE IS ONLINE ?               03421512
         BO    SCAN110N                                                 03422012
         CLC   DEVSTAT,=H'1'           ALL ?                            03422112
         BE    SCAN110F                YES ...                          03422212
         CLC   DEVSTAT,=H'3'           OFFLINE ?                        03422312
         BE    SCAN110F                YES ...                          03422412
         B     SCAN000                 SKIP UCB                         03422512
SCAN110F DS    0H                                                       03422612
         MVC   STATE(7),=C'OFFLINE'                                     03422712
         B     SCAN190                                                  03422812
*                                                                       03422912
SCAN110N DS    0H                                                       03423012
         CLC   DEVSTAT,=H'3'           OFFLINE ?                        03424012
         BE    SCAN000                 YES ... IGNORE UCB               03425012
         MVC   VOL,UCBVOLI             GET VOLSER                       03430012
*                                                                       03440002
         SR    0,0                                                      03770002
         ICM   0,B'0001',UCBDMCT                                        03770102
         N     0,=X'0000007F'                                           03770206
         CVD   0,D                     CONVERT TO DECIMAL               03780001
         OI    D+7,X'0F'                                                03790001
         MVC   EDFLD,PATTERN                                            03800001
         ED    EDFLD,D+5                                                03810001
         MVC   DCBS,EDFLD+1                                             03820002
*                                                                       03830001
         LH    0,UCBUSER                                                03832002
         CVD   0,D                     CONVERT TO DECIMAL               03834002
         OI    D+7,X'0F'                                                03835002
         MVC   EDFLD,PATTERN                                            03836002
         ED    EDFLD,D+5                                                03837002
         MVC   USER,EDFLD+1                                             03838002
*                                                                       03838124
         MVC   SMS,=C'No'                                               03838224
         TM    UCBFL5,UCBSMS           SMS MANAGED ?                    03838324
         BNO   SCAN113A                                                 03838424
         MVC   SMS,=C'Yes'                                              03838624
*                                                                       03839202
SCAN113A DS    0H                                                       03839324
         TM    UCBSTAB,UCBBPRV                                          03839402
         BNO   SCAN113B                                                 03839502
         MVC   STATE(4),=C'PRIV'                                        03839606
         B     SCAN113Z                                                 03839702
SCAN113B DS    0H                                                       03839802
         TM    UCBSTAB,UCBBPUB                                          03839902
         BNO   SCAN113C                                                 03840002
         MVC   STATE(4),=C'PUB '                                        03840106
         B     SCAN113Z                                                 03840202
SCAN113C DS    0H                                                       03840302
         TM    UCBSTAB,UCBBSTR                                          03841011
         BNO   SCAN113Z                                                 03842002
         MVC   STATE(4),=C'STRG'                                        03843006
SCAN113Z DS    0H                                                       03845002
         MVI   STATE+4,C'/'                                             03845106
         TM    UCBSTAB,UCBBSVL                                          03846014
         BNO   SCAN114B                                                 03847006
         MVC   STATE+5(5),=C'REMOV'                                     03848008
         B     SCAN114Z                                                 03848106
SCAN114B DS    0H                                                       03848206
         MVI   STATE+4,C'/'                                             03848306
         TM    UCBSTAT,UCBPRES                                          03848414
         BNO   SCAN114Z                                                 03848506
         MVC   STATE+5(5),=C'RSDNT'                                     03848708
SCAN114Z DS    0H                                                       03849006
*                                                                       03850002
SCAN190  DS    0H                                                       03860012
         LA    0,INFO                                                   03980002
         ST    0,MTADDR+I1             SET INSERT ADDRESS               03990001
         LA    0,INFOL                                                  04000002
         ST    0,MTLEN+I1              SET LENGTH OF MSG INSERT         04010001
         MVC   MTMSGID,=C'INFO'        SET MSG IDENTIFIER               04020002
         CALLTSSR EP=IKJEFF02,MF=(E,MTPARML)                            04030001
         B     SCAN000                 RESUME SCAN WITH NEXT UCB ?      04950019
*                                                                       05000009
BADPARS  DS    0H                                                       05010001
         ST    15,GFRCODE              SAVE ERROR RETURN CODE           05020001
         MVC   GFCALLID,=AL2(GFPARSE)  SET CALLERS ID                   05030018
         XC    ECB,ECB                 CLEAR ECB                        05040001
         LA    15,ECB                                                   05050001
         ST    15,GFECBP               STORE ADDRESS OF ECB             05060001
         LINK  EP=IKJEFF19,PARAM=GFPARMS                                05070001
*                                                                       05080001
RC12     DS    0H                                                       05090001
         LA    3,12                                                     05100001
         B     RET000                                                   05110001
RC00     DS    0H                                                       05120001
         LA    3,0                                                      05130001
*                                                                       05140001
RET000   DS    0H                                                       05150001
         IKJRLSA ANS       RELEASE VIRTUAL STORAGE ALLOCATED BY IKJPARS 05160001
*                                                                       05210001
RETURN   DS    0H                                                       05220001
         LR    15,3                    RELOAD RETURN CODE               05230001
         L     13,4(13)                GET A(HSA)                       05240001
         RETURN (14,12),T,RC=(15)                                       05250001
         EJECT                                                          05260001
*---------------------------------------------------------------------* 05870001
*        DECLARATIONS                                                   05880001
*---------------------------------------------------------------------* 05890001
LSA      DC    18A(0)                                                   05900001
*                                                                       05910001
VOLSER   DS    CL6                     VOLSER                           05910121
DEVN     DS    CL4                     DEVICE NUMBER   'FuFuFuFu'       05910228
DEVNH1   DS    H                       DEVICE NUMBER   'uuuuF0'         05910338
         DS    X                                                        05910438
DEVNC3   DS    CL3                     DEVICE NUMBER   '0uuuuF'         05910528
*                                                                       05911021
WK       DS    CL100                                                    05920002
UA       DS    CL48                                                     05930002
RC       DS    F                                                        05950002
RS       DS    F                                                        05960002
*                                                                       05990001
FLAG1    DC    X'00'                                                    05990109
FLG1HDR  EQU   X'80'                                                    05990209
FLG1NVOL EQU   X'40'                                                    05990309
*                                                                       05991009
CPPLP    DS    A                       A(CPPL)                          06000001
*                                                                       06010001
D        DS    D                                                        06020001
PATTERN  DC    X'402020202120'                                          06030001
EDFLD    DS    CL6                                                      06040001
*                                                                       06050001
INFO     DS    0C                                                       06060002
UNIT     DS    CL4                                                      06110239
         DC    C'   '                                                   06110305
TYPE     DS    CL4                                                      06110415
         DC    C'  '                                                    06110515
VOL      DS    CL6                                                      06110802
         DC    C'  '                                                    06110902
STATE    DS    CL10                                                     06111206
         DC    C'  '                                                    06111302
DCBS     DS    CL5                                                      06111406
         DC    C'  '                                                    06111506
USER     DS    CL5                                                      06111606
         DC    C'  '                                                    06111724
SMS      DS    CL3                                                      06111824
INFOL    EQU   *-INFO                                                   06111902
*                                                                       06112002
PPL      DS    0A                                                       06380001
PPLUPT   DC    A(0)                                                     06390001
PPLECT   DC    A(0)                                                     06400001
PPLECB   DC    A(ECB)                                                   06410001
PPLPCL   DC    A(PPLUCS)                                                06420002
PPLANS   DC    A(ANS)                                                   06430001
PPLCBUF  DC    A(0)                                                     06440001
PPLUWA   DC    A(0)                                                     06450001
*                                                                       06460001
ECB      DC    F'0'                                                     06470001
ANS      DC    F'0'                                                     06480001
*                                                                       06490001
C2X      DS    0A                                                       06490228
         DC    193X'00'                                                 06490438
         DC    X'FAFBFCFDFEFF'                                          06490528
         DC    41X'00'                                                  06490638
         DC    X'F0F1F2F3F4F5F6F7F8F9'                                  06490728
*                                                                       06491028
         IKJEFFGF GFDSECT=NO           GNRLFAIL PARMLIST                06500001
*                                                                       06510001
         IKJEFFMT MTDSECT=NO,MTFORMAT=NEW,MTNINST=8                     06520001
I1       EQU   0                                                        06530001
I2       EQU   I1+8                                                     06540001
I3       EQU   I2+8                                                     06550001
I4       EQU   I3+8                                                     06560001
I5       EQU   I4+8                                                     06570001
I6       EQU   I5+8                                                     06580001
I7       EQU   I6+8                                                     06590001
I8       EQU   I7+8                                                     06600001
*                                                                       06610001
*                                                                       06620001
         LTORG                                                          06630001
         EJECT                                                          06640001
*---------------------------------------------------------------------* 06810001
*        IKJPARS PARAMETER LIST                                         06820001
*---------------------------------------------------------------------* 06830001
PPLUCS   IKJPARM                                                        06840002
*                                                                       07260001
REQ      IKJKEYWD DEFAULT='UNIT'                                        07280021
         IKJNAME 'VOLSER',SUBFLD=VOLSF,                                X07290002
               ALIAS=('VOLUME','SERIAL','NAME')                         07291002
         IKJNAME 'UNIT',SUBFLD=UNISF                                    07291121
DEVSTAT  IKJKEYWD DEFAULT='ONLINE'                                      07292013
         IKJNAME 'ALL'                                                  07293013
         IKJNAME 'ONLINE'                                               07294013
         IKJNAME 'OFFLINE'                                              07295013
*                                                                       07296013
VOLSF    IKJSUBF                                                        07340002
VOLNM    IKJIDENT 'VOLUME SERIAL',UPPERCASE,                           X07350002
               CHAR,MAXLNTH=6,FIRST=ANY,OTHER=ANY                       07360002
UNISF    IKJSUBF                                                        07360121
UNINM    IKJIDENT 'UNIT ADDRESS',HEX,MAXLNTH=4,DEFAULT='0000'           07360321
*                                                                       07361012
         IKJENDP                                                        07630001
         EJECT                                                          07640001
*---------------------------------------------------------------------* 07650001
*        DSECTS                                                         07660001
*---------------------------------------------------------------------* 07670001
*                                                                       07680001
         IKJUPT                                                         07690001
         IKJECT                                                         07700001
PDE      DSECT   FOR OPERANDS DESCRIBED BY IKJIDENT                     08040001
PDEADDR  DS    A                       A(POSITIONAL PARAMETER)          08050001
PDELEN   DS    H                       L'PARAMETER                      08060001
PDEFLAG  DS    X                       FLAG                             08070001
PRESENT  EQU   X'80'                   THE PARAMETER IS PRESENT         08080001
PDERSVD  DS    X                       RESERVED                         08090001
PDECHAIN DS    A                       LIST CHAIN                       08100001
         ORG   PDECHAIN                                                 08110001
PDERNGA  DS    A                       A(POSITIONAL PARAMETER)          08120001
PDERNGL  DS    H                       L'PARAMETER                      08130001
PDERNGF  DS    X                       FLAG                             08140001
         DS    X                       RESERVED                         08150001
         ORG                                                            08160001
*                                                                       08170001
         CVT   DSECT=YES                                                08180003
UCB      DSECT                                                          08240001
         IEFUCBOB LIST=YES,DEVCLAS=DA                                   08250012
*                                                                       08260001
         TITLE '*** UCBSCANM    MESSAGE TABLE CSECT ***'                08270002
*---------------------------------------------------------------------* 08280001
*        MESSAGE TABLE                                                  08290001
*---------------------------------------------------------------------* 08300001
         SPACE 3                                                        08310001
UCBSCANM CSECT                                                          08320001
         PRINT ON,NOGEN                                                 08330001
*                                                                       08340001
 IKJTSMSG ('UCS023I   UCB scan processing is complete'),               X08350002
               COMP                                                     08360001
*                                                                       08370001
 IKJTSMSG ('UCS024E   UCB scan processing is terminated'),             X08380002
               TERM                                                     08390001
*                                                                       08400001
 IKJTSMSG ('UCS029E   Unexpected return code from UCB scan service routX08560002
               ine,   r15=''',,''''),                                  X08570002
               RCXX,TERM                                                08580001
*                                                                       08590001
 IKJTSMSG ('USC011I    Unit  Type  Volser  State        DCBs  Users  SMX08641024
               S'),HDR1                                                 08642024
*                                                                       08650001
 IKJTSMSG ('UCS001I    ',),                                            X08720008
               INFO                                                     08730002
*                                                                       08810001
         END   UCBSCAN                                                  08820001
