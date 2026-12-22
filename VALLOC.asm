         PRINT ON,GEN                                                   00010001
VALLOC   TITLE '//volser DD unit=SYSALLDA,VOL=SER=volser,DISP=OLD'      00020001
VALLOC   AMODE 31                                                       00030001
VALLOC   RMODE ANY                                                      00040001
VALLOC   CSECT                                                          00050001
         SAVE  (14,12),,VALLOC----&SYSDATE-&SYSTIME--CHRISTIAN-KULOVITS 00060001
         LR    10,15                   ESTABLISH ADDRESSABILITY         00070001
         USING VALLOC,10                                                00080001
         LA    15,LSA                  ADDRESS OF LSA                   00090001
         ST    15,8(13)                CHAIN TO HSA                     00100001
         ST    13,4(15)                CHAIN TO LSA                     00110001
         LR    13,15                   SET NEW SA                       00120001
*                                                                       00130001
         ST    1,CPPLP                 SAVE ADDRESS OF CPPL             00140001
*                                                                       00150001
INITGF   DS    0H                      INIT GNRLFAIL PARMLIST           00280001
         ST    1,GFCPPLP               A(CPPL)                          00290001
*        OI    GFBITS,GFWTPSW          ISSUE ERROR MSG AS WTP           00300001
*                                                                       00310001
INITPPL  DS    0H                      INIT IKJPARS PARMLIST            00320001
         LM    1,4,0(1)                                                 00330001
         ST    1,PPLCBUF               A(COMMAND BUFFER)                00340001
         ST    2,PPLUPT                A(USER PROFILE TABLE)            00350001
         ST    4,PPLECT                A(ENVIRONMENT CONTROL TABLE)     00360001
*                                                                       00370001
         LA    15,255                                                   00380001
         SLL   15,24                                                    00390001
         ST    15,ANS                  PRESET ANS WITH X'FF000000'      00400001
*                                                                       00410001
         CALLTSSR EP=IKJPARS,MF=(E,PPL)                                 00420001
*                                                                       00430001
         LTR   15,15                                                    00440001
         BNZ   BADPARS                                                  00450001
         L     9,ANS                                                    00460001
         USING IKJPARMD,9                                               00470001
*                                                                       00480001
         TM    VOL+6,X'80'             PARAMETER IS PRESENT ?           00490001
         BO    VOL100                  YES ...                          00500001
         B     RC12                                                     00510001
VOL100   DS    0H                                                       00520001
         L     14,VOL                  A(VOL PARM)                      00530001
         LH    15,VOL+4                L'VOL PARM                       00540001
         STH   15,DDNAMEL                                               00550002
         BCTR  15,0                                                     00560001
         MVC   VOLSER(6),=C'      '                                     00570002
         MVC   VOLSER(0),0(14)                                          00571002
         EX    15,*-6                  SET VOL                          00580001
         MVC   DDNAME(6),VOLSER                                         00581002
*                                                                       00590001
         LA    1,S99RBPTR                                               00620001
         DYNALLOC                                                       00630001
         LTR   15,15                                                    00660001
         BZ    RC00                                                     00670001
*                                                                       00680001
         ST    15,S99RC                                                 00680101
         LA    1,DAIRFAIL                                               00680201
         LINK  EP=IKJEFF18                                              00680301
*                                                                       00681001
         B     RC12                                                     00780001
*                                                                       00790001
         SPACE 3                                                        00800001
BADPARS  DS    0H                                                       00810001
         ST    15,GFRCODE              SAVE ERROR RETURN CODE           00820001
         MVC   GFCALLID,=AL2(GFPARSE)  SET CALLERS ID                   00830001
         XC    ECB,ECB                 CLEAR ECB                        00840001
         LA    15,ECB                                                   00850001
         ST    15,GFECBP               STORE ADDRESS OF ECB             00860001
         LINK  EP=IKJEFF19,PARAM=GFPARMS                                00870001
*                                                                       00880001
RC12     DS    0H                                                       00890001
         LA    3,12                                                     00900001
         B     RET000                                                   00910001
RC00     DS    0H                                                       00920001
         LA    3,0                                                      00930001
*                                                                       00940001
RET000   DS    0H                                                       00950001
         IKJRLSA ANS       RELEASE VIRTUAL STORAGE ALLOCATED BY IKJPARS 00960001
*                                                                       00970001
RETURN   DS    0H                                                       00980001
         LR    15,3                    RELOAD RETURN CODE               00990001
         L     13,4(13)                GET A(HSA)                       01000001
         RETURN (14,12),T,RC=(15)                                       01010001
         EJECT                                                          01020001
*---------------------------------------------------------------------* 01030001
*        DECLARATIONS                                                   01040001
*---------------------------------------------------------------------* 01050001
LSA      DC    18A(0)                                                   01060001
*                                                                       01070001
CPPLP    DS    A                       A(CPPL)                          01080001
*                                                                       01090001
*                                                                       01140001
PPL      DS    0A                                                       01150001
PPLUPT   DC    A(0)                                                     01160001
PPLECT   DC    A(0)                                                     01170001
PPLECB   DC    A(ECB)                                                   01180001
PPLPCL   DC    A(PCL)                                                   01190001
PPLANS   DC    A(ANS)                                                   01200001
PPLCBUF  DC    A(0)                                                     01210001
PPLUWA   DC    A(0)                                                     01220001
*                                                                       01230001
ECB      DC    F'0'                                                     01240001
ANS      DC    F'0'                                                     01250001
*                                                                       01260001
*                                                                       01260601
S99RBPTR DC    A(X'80000000'+S99RB)                                     01260701
*                                                                       01260801
S99RC    DS    F                       RETURN CODE FROM SVC99           01260901
S99RB    DS    0F                                                       01261001
         DC    AL1(20)                                                  01261101
         DC    X'01'                                                    01261201
         DC    X'6000'                                                  01261301
S99ERROR DS    H                                                        01261401
S99INFO  DS    H                                                        01261501
         DC    A(TXTPP)                                                 01261601
         DC    A(0)                                                     01261701
         DC    F'0'                                                     01261801
*                                                                       01261901
TXTPP    DS    0A                                                       01262001
         DC    A(DALDDNAM)                                              01262102
         DC    A(DALSTATS)                                              01262202
         DC    A(DALVLSER)                                              01262301
         DC    A(DALUNIT)                                               01262401
         DC    A(X'80000000'+DALCLOSE)                                  01262501
*                                                                       01262601
DALDDNAM DS    0H                                                       01262702
         DC    X'0001'                                                  01262802
         DC    X'0001'                                                  01262901
DDNAMEL  DC    X'0008'                                                  01263002
DDNAME   DS    CL8                                                      01263102
*                                                                       01263201
DALSTATS DS    0H                                                       01263302
         DC    X'0004'                                                  01263402
         DC    X'0001'                                                  01263502
         DC    X'0001'                                                  01263602
         DC    X'08'                   DISP=SHR                         01263702
*                                                                       01263802
DALVLSER DS    0H                                                       01263901
         DC    X'0010'                                                  01264001
         DC    X'0001'                                                  01264101
         DC    X'0006'                                                  01264201
VOLSER   DS    CL6                                                      01264301
*                                                                       01264401
DALUNIT  DS    0H                                                       01264501
         DC    X'0015'                                                  01264601
         DC    X'0001'                                                  01264701
         DC    X'0008'                                                  01264801
         DC    C'SYSALLDA'                                              01264901
*                                                                       01265001
DALCLOSE DS    0H                                                       01265101
         DC    X'001C'                                                  01265201
         DC    X'0000'                                                  01265301
*                                                                       01265401
DAIRFAIL DS    0A                                                       01265501
         DC    A(S99RB)                                                 01265601
         DC    A(S99RC)                                                 01265701
         DC    A(0)                                                     01265801
         DC    A(DAIRFLG)                                               01265901
         DC    A(0)                                                     01266001
         DC    A(0)                                                     01266101
DAIRFLG  DC    X'80'                   ISSUE WTP                        01266201
         DC    X'32'                   SVC 99                           01266301
*                                                                       01267001
         IKJEFFGF GFDSECT=NO           GNRLFAIL PARMLIST                01270001
*                                                                       01280001
         LTORG                                                          01400001
         EJECT                                                          01410001
*---------------------------------------------------------------------* 01420001
*        COMMAND SYNTAX                                                 01430001
*---------------------------------------------------------------------* 01440001
*                                                                       01450001
*        VALLOC VOLUME(........)                                        01460001
*                                                                       01480001
*                                                                       01490001
         EJECT                                                          01500001
*---------------------------------------------------------------------* 01510001
*        IKJPARS PARAMETER LIST                                         01520001
*---------------------------------------------------------------------* 01530001
PCL      IKJPARM                                                        01540001
VOLKWD   IKJKEYWD                                                       01550001
         IKJNAME 'VOLSER',SUBFLD=VOLSF,ALIAS=('VOLUME','SERIAL')        01560001
VOLSF    IKJSUBF                                                        01600001
VOL      IKJIDENT 'VOLUME SERIAL',UPPERCASE,                           X01610001
               CHAR,MAXLNTH=6,FIRST=ANY,OTHER=ANY                       01620001
         IKJENDP                                                        01630001
         EJECT                                                          01640001
*---------------------------------------------------------------------* 01650001
*        DSECTS                                                         01660001
*---------------------------------------------------------------------* 01670001
*                                                                       01680001
         CVT   DSECT=YES                                                01690001
         IKJUPT                                                         01700001
         IKJECT                                                         01710001
         SPACE 3                                                        01720001
*                                                                       01730001
PDE      DSECT   FOR OPERANDS DESCRIBED BY IKJIDENT                     01740001
PDEADDR  DS    A                       A(POSITIONAL PARAMETER)          01750001
PDELEN   DS    H                       L'PARAMETER                      01760001
PDEFLAG  DS    X                       FLAG                             01770001
PRESENT  EQU   X'80'                   THE PARAMETER IS PRESENT         01780001
PDERSVD  DS    X                       RESERVED                         01790001
PDECHAIN DS    A                       LIST CHAIN                       01800001
         ORG   PDECHAIN                                                 01810001
PDERNGA  DS    A                       A(POSITIONAL PARAMETER)          01820001
PDERNGL  DS    H                       L'PARAMETER                      01830001
PDERNGF  DS    X                       FLAG                             01840001
         DS    X                       RESERVED                         01850001
         ORG                                                            01860001
*                                                                       01870001
         END   VALLOC                                                   02070001
