EXECSQL  TITLE 'EXECSQL     DATABASE 2 DYNAMIC SQL EXECUTOR'            00010000
EXECSQL  AMODE 31                                                       00020000
EXECSQL  RMODE ANY                                                      00030000
EXECSQL  CSECT                                                          00040000
         SAVE  (14,12),,EXECSQL---&SYSDATE-&SYSTIME--CHRISTIAN-KULOVITS 00050000
         LR    10,15                   LOAD FIRST BASE REGISTER         00070000
         LA    11,4095(,10)                                             00080000
         LA    11,1(,11)                                                00090000
         USING EXECSQL,10,11                                            00100000
         LA    15,LSA                                                   00110000
         ST    15,8(13)                SAVE IN HSA                      00120000
         ST    13,4(15)                SAVE IN LSA                      00130000
         LR    13,15                                                    00140000
*                                                                       00150000
         USING CPPL,1                                                   00160000
*                                                                       00170000
INITMTPL DS    0H                      INIT IKJEFF02 PARMLIST           00180000
         LA    15,MTCSECTP             ADDRESS OF MESSAGE DESCRIPTOR    00190000
         ST    15,MTPLPTR                                               00200000
         ST    1,MTCPPLP               SAVE A(CPPL)                     00210000
*                                                                       00220000
         L     15,=V(EXECSQLM)         ADDRESS OF MESSAGE TABLE         00230000
         ST    15,MTCSECTP                                              00240000
         OI    MTSW1,MTPUTLSW          ISSUE MESSAGE AS PUTLINE         00250000
*        OI    MTSW1,MTWTPSW           ISSUE ERROR MSG AS WTP           00260000
         OI    MTSW2,MTEXTRCN          REQUEST AN EXTRACT AND A MESSAGE 00270000
         LA    0,EXTRBF                A(EXTRACT BUFFER)                00280000
         ST    0,MTEXTRBF                                               00290000
         LA    0,L'EXTRBF              L' EXTRACT BUFFER                00300000
         STCM  0,B'0001',MTEXTRLN                                       00310000
         LA    0,EXTRB2                A(EXTRACT BUFFER)                00320000
         ST    0,MTEXTRB2                                               00330000
         LA    0,L'EXTRB2              L' EXTRACT BUFFER                00340000
         STCM  0,B'0001',MTEXTRL2                                       00350000
         OI    MTSW2,MTFMT             REQUEST EXTENDED FORMAT OF PARML 00360000
*                                                                       00370000
INITGF   DS    0H                      INIT GNRLFAIL PARMLIST           00380000
         ST    1,GFCPPLP                                                00390000
*                                                                       00400000
INITPPL  DS    0H                      INIT IKJPARS PARMLIST            00410000
         LM    2,5,0(1)                                                 00420000
         ST    2,PPLCBUF               A(COMMAND BUFFER)                00430000
         ST    3,PPLUPT                A(USER PROFILE TABLE)            00440000
         ST    5,PPLECT                A(ENVIRONMENT CONTROL TABLE)     00450000
*                                                                       00460000
INITIOPL DS    0H                      INIT I/O PARMLIST                00470000
         LA    14,PIOPL                                                 00480000
         USING IOPL,14                                                  00490000
         ST    3,IOPLUPT               A(USER PROFILE TABLE)            00500000
         ST    5,IOPLECT               A(ENVIRONMENT CONTROL TABLE)     00510000
         LA    0,TSECB                                                  00520000
         ST    0,IOPLECB               A(ECB)                           00530000
         DROP  1,14                                                     00540000
*                                                                       00550000
         XC    CT441,CT441                                              00560000
         L     15,16                   A(CVT)                           00570000
         L     15,CVTTVT-CVT(,15)      A(TSVT)                          00580000
         L     15,TSVTVACC-TSVT(,15)   A(IKJCT441)                      00590000
         ST    15,CT441                                                 00600000
*                                                                       00610000
         LA    15,255                                                   00620000
         SLL   15,24                                                    00630000
         ST    15,ANS                  PRESET ANS WITH X'FF000000'      00640000
*                                                                       00650000
         CALLTSSR EP=IKJPARS,MF=(E,PPL)                                 00660000
*                                                                       00670000
         LTR   15,15                                                    00680000
         BNZ   BADPARS                                                  00690000
         L     9,ANS                                                    00700000
         USING IKJPARMD,9                                               00710005
*                                                                       00720000
SQL100   DS    0H                                                       00730000
         TM    SQLOP+6,X'80'           PARAMETER IS PRESENT ?           00740000
         BNO   SQL110                  NO ...                           00750000
*                                                                       00760000
         L     15,CT441                                                 00770000
         LTR   15,15                                                    00780000
         BZ    SQL105                                                   00790000
*                                                                       00800000
         LA    14,VSTMT                                                 00810000
         ST    14,NAMEPTR                                               00820000
         LA    14,L'VSTMT                                               00830000
         ST    14,NAMELEN                                               00840000
         L     14,SQLOP                                                 00850000
         ST    14,VALUEPTR                                              00860000
         LH    14,SQLOP+4              GET LENGTH OF SQLSTMT            00870000
         ST    14,VALUELEN                                              00880000
         L     15,CT441                                                 00890000
         CALL  (15),(ECODE,NAMEPTR,NAMELEN,VALUEPTR,VALUELEN,TOKEN),VL  00900000
SQL105   DS    0H                                                       00910000
         LH    15,SQLOP+4              GET LENGTH                       00920000
         LTR   15,15                   LENGTH OF SQL STMNT = 0 ?        00930000
         BNZ   SQL120                  NO ...                           00940000
SQL110   DS    0H                                                       00950000
         OI    FLAG,VERSSNM            SET FLAG                         00960000
         B     SQL990                                                   00961000
SQL120   DS    0H                                                       00962000
         L     1,MTCPPLP                                                00963000
         USING CPPL,1                                                   00964000
         L     1,CPPLECT                                                00965000
         USING ECT,1                                                    00966000
         CLC   =C'EXECSQL ',ECTPCMD                                     00967000
         BE    SQL990                                                   00968000
         L     3,SQLOP                 GET ADDRESS OF SQL STATEMENT     00968100
         LH    2,SQLOP+4               GET LENGTH                       00968200
SQL122   DS    0H                                                       00968300
         CLI   0(3),C' '                                                00968400
         BH    SQL124                                                   00968500
         LA    3,1(,3)                                                  00968600
         BCT   2,SQL122                                                 00968700
         B     SQL110                  BRANCH IF SQL STMT IS BLANK      00968800
SQL124   DS    0H                                                       00968900
         LR    4,3                     BEGIN OF SQL STATEMENT           00969000
SQL125   DS    0H                                                       00969100
         CLI   0(3),C' '                                                00969200
         BNH   SQL126                                                   00969300
         LA    3,1(,3)                                                  00969400
         BCT   2,SQL125                                                 00969500
SQL126   DS    0H                                                       00969600
         S     3,SQLOP                                                  00969700
         LPR   3,3                                                      00969800
         BCTR  3,0                                                      00969900
         SLL   3,24                                                     00970000
         SRL   3,24                                                     00970100
         LA    14,SQLVERB                                               00970200
         LR    15,4                                                     00970300
         EX    3,MVC                                                    00970400
         LA    15,1(,3)                                                 00970500
SQL128   DS    0H                                                       00970600
         OI    0(14),X'C0'             CAPS ON                          00970700
         LA    14,1(,14)                                                00970800
         BCT   15,SQL128                                                00970900
*                                                                       00971000
         CLC   =C'EXECDDL ',ECTPCMD                                     00971100
         BE    SQL200                                                   00971200
         CLC   =C'EXECDML ',ECTPCMD                                     00971300
         BE    SQL300                                                   00971400
         B     SQL990                                                   00971500
         DROP  1                                                        00971600
*                                                                       00971700
SQL200   DS    0H                      PERMIT ONLY SQL DDL STATEMENTS   00971800
         LA    15,L'SQLDDL                                              00971900
         CR    15,3                                                     00972000
         BNH   SQL290                                                   00972100
         LA    14,SQLVERB                                               00972200
         LA    15,SQLDDL                                                00972300
         LA    2,SQLDDL#                                                00972400
SQL210   DS    0H                                                       00972500
         EX    3,CLC                   VALID SQL STATEMENT ?            00972600
         BE    SQL990                  YES ...                          00972700
         LA    15,L'SQLDDL(,15)        GET NEXT ENTRY                   00972800
         BCT   2,SQL210                                                 00972900
SQL290   DS    0H                                                       00973000
         LA    0,SQLVERB                                                00973100
         ST    0,MTADDR+I1                                              00973200
         LA    0,1(,3)                                                  00973300
         ST    0,MTLEN+I1                                               00973400
         MVC   MTMSGID,=C'NDDL'                                         00973500
         CALLTSSR EP=IKJEFF02,MF=(E,MTPARML)                            00973600
         B     RC20                                                     00973700
*                                                                       00973800
SQL300   DS    0H                      PERMIT ONLY SQL DML STATEMENTS   00973900
         LA    15,L'SQLDML                                              00974000
         CR    15,3                                                     00974100
         BNH   SQL390                                                   00974200
         LA    14,SQLVERB                                               00974300
         LA    15,SQLDML                                                00974400
         LA    2,SQLDML#                                                00974500
SQL310   DS    0H                                                       00974600
         EX    3,CLC                   VALID SQL STATEMENT ?            00974700
         BE    SQL990                  YES ...                          00974800
         LA    15,L'SQLDML(,15)        GET NEXT ENTRY                   00974900
         BCT   2,SQL310                                                 00975000
SQL390   DS    0H                                                       00975100
         LA    0,SQLVERB                                                00975200
         ST    0,MTADDR+I1                                              00975300
         LA    0,1(,3)                                                  00975400
         ST    0,MTLEN+I1                                               00975500
         MVC   MTMSGID,=C'NDML'                                         00975600
         CALLTSSR EP=IKJEFF02,MF=(E,MTPARML)                            00975700
         B     RC20                                                     00975800
*                                                                       00975900
SQL990   DS    0H                                                       00976000
*                                                                       00980000
PLN100   DS    0H                                                       00990000
         L     1,MTCPPLP                                                00991000
         USING CPPL,1                                                   00992000
         L     1,CPPLECT                                                00993000
         USING ECT,1                                                    00994000
         MVC   PLAN,ECTPCMD            SET DEFAULT PLAN NAME            00995000
         DROP  1                                                        00996000
         TM    PLANOP+6,X'80'          PARAMETER IS PRESENT ?           01010000
         BNO   PLN190                  NO ...                           01020000
         L     14,PLANOP               GET PLAN NAME                    01030000
         LH    15,PLANOP+4             GET LENGTH                       01040000
         LTR   15,15                   LENGTH IS ZERO ?                 01050000
         BZ    PLN190                  YES ...                          01060000
         MVI   PLAN,C' '                                                01070000
         MVC   PLAN+1(L'PLAN-1),PLAN   CLEAR FIELD                      01080000
         BCTR  15,0                                                     01090000
         EX    15,PLNMVC               MOVE PLAN NAME                   01100000
         B     PLN190                                                   01110000
PLNMVC   MVC   PLAN(0),0(14)                                            01120000
PLN190   DS    0H                                                       01130000
*                                                                       01140000
SNM100   DS    0H                                                       01150000
         TM    SSNMOP+6,X'80'          PARAMETER IS PRESENT ?           01170000
         BNO   SNM110                  NO ...                           01180000
         L     14,SSNMOP               GET SUBSYSTEM NAME               01190000
         LH    15,SSNMOP+4             GET LENGTH                       01200000
         LTR   15,15                   LENGTH IS ZERO ?                 01210000
         BZ    SNM190                  YES ...                          01220000
         MVI   SSNM,C' '                                                01230000
         MVC   SSNM+1(L'SSNM-1),SSNM   CLEAR FIELD                      01240000
         BCTR  15,0                                                     01250000
         MVC   SSNM(0),0(14)                                            01251000
         EX    15,*-6                  MOVE SUBSYSTEM NAME              01260000
         B     SNM190                                                   01270000
SNM110   DS    0H                                                       01280100
         LOAD  EP=DSNHDECP,ERRET=SNM112                                 01281000
         LR    1,0                                                      01282000
         USING DECP,1                                                   01282100
         MVC   SSNM,DECPSSID                                            01282200
         DROP  1                                                        01282300
         DELETE EP=DSNHDECP                                             01282400
         B     SNM190                                                   01282500
SNM112   DS    0H                                                       01282600
         MVC   SSNM,=CL4'DSN'          SET DEFAULT SUBSYSTEM NAME       01283000
SNM190   DS    0H                                                       01290000
*                                                                       01300000
LIM100   DS    0H                                                       01310000
         CLC   LIMITKWD,=H'1'          LIMIT(...) ?                     01320000
         BE    LIM200                                                   01330000
LIM110   DS    0H                                                       01340000
         LA    0,0                     NOLIMIT                          01350000
         BCTR  0,0                     -1                               01360000
         ST    0,LIMIT                                                  01370000
         B     LIM290                                                   01380000
LIM200   DS    0H                                                       01390000
         TM    LIMITOP+6,X'80'         PARAMETER IS PRESENT ?           01400000
         BNO   LIM110                  NO ...                           01410000
         L     14,LIMITOP              GET A(VALUE)                     01420000
         MVC   LIMIT,0(14)             GET VALUE                        01430000
LIM290   DS    0H                                                       01440000
*                                                                       01450000
LIN100   DS    0H                                                       01460000
         CLC   LINESKWD,=H'1'          LINES(...) ?                     01470000
         BE    LIN200                                                   01480000
LIN110   DS    0H                                                       01490000
         LA    0,0                     SET DEFAULT LINES PARAMETER      01500000
         ST    0,LINESP                                                 01510000
         B     LIN290                                                   01520000
LIN200   DS    0H                                                       01530000
         TM    LINESOP+6,X'80'         PARAMETER IS PRESENT ?           01540000
         BNO   LIN110                  NO ...                           01550000
         L     14,LINESOP              GET A(VALUE)                     01560000
         MVC   LINESP,0(14)            GET VALUE                        01570000
LIN290   DS    0H                                                       01580000
*                                                                       01590000
MGL100   DS    0H                                                       01600000
         CLC   MSGLKWD,=H'1'           MSGLENGTH(...) ?                 01610000
         BE    MGL200                                                   01620000
MGL110   DS    0H                                                       01630000
         LA    0,121                   SET DEFAULT MESSAGE LENGTH       01640000
         ST    0,LRECL                                                  01650000
         B     MGL290                                                   01660000
MGL200   DS    0H                                                       01670000
         TM    MSGLOP+6,X'80'          PARAMETER IS PRESENT ?           01680000
         BNO   MGL110                  NO ...                           01690000
         L     14,MSGLOP               GET A(VALUE)                     01700000
         MVC   LRECL,0(14)             GET VALUE                        01710000
MGL290   DS    0H                                                       01720000
*                                                                       01730000
HAE100   DS    0H                                                       01731000
         CLC   HDRKWD,=H'1'            HEADER LINE REQUESTED ?          01732000
         BNE   HAE290                  NO ...                           01733000
         OI    FLAG,HDRLINE                                             01734000
HAE290   DS    0H                                                       01739500
*                                                                       01739600
         XC    LIALI,LIALI                                              01740000
         XC    LIHLI,LIHLI                                              01750000
*                                                                       01760000
LOADDSN  DS    0H                      LOAD THE CAF SERVICE MODULES     01770000
         LOAD  EP=DSNALI,ERRET=NODSN                                    01780000
         ST    0,LIALI                                                  01790000
         LOAD  EP=DSNHLI2,ERRET=NODSN                                   01800000
         ST    0,LIHLI                                                  01810000
*                                                                       01820000
         L     15,LIALI                                                 01830000
         CALL  (15),(CONNECT,SSNM,TECB,SECB,RIBPTR),VL                  01840000
         LTR   15,15                                                    01841001
         BZ    CONNECTD                                                 01842001
         CH    15,=H'4'                                                 01850001
         BH    CAFERROR                                                 01850101
         C     0,=X'00C10823'          Level mismatch, but compatible?  01851001
         BNE   CAFERROR                no ...                           01862001
CONNECTD DS    0H                                                       01863000
         MVC   CAFSTAT,CONNECT                                          01870000
*                                                                       01880000
         TM    FLAG,VERSSNM            VERIFY SSNM ONLY ?               01890000
         BNO   OPENDSN                                                  01900000
         L     1,RIBPTR                                                 01900100
         USING RIB,1                                                    01900200
         LA    0,RIBECODE                                               01901000
         ST    0,MTADDR+I1                                              01902000
         LA    0,4                                                      01903000
         ST    0,MTLEN+I1                                               01904000
         LA    0,RIBPCODE                                               01905000
         ST    0,MTADDR+I2                                              01905100
         LA    0,3                                                      01905200
         ST    0,MTLEN+I2                                               01905300
         LA    0,RIBFCODE                                               01905400
         ST    0,MTADDR+I3                                              01905500
         LA    0,2                                                      01905600
         ST    0,MTLEN+I3                                               01905700
         LA    0,RIBREL                                                 01905800
         ST    0,MTADDR+I4                                              01905900
         LA    0,RIBREL+1                                               01906000
         ST    0,MTADDR+I5                                              01906100
         LA    0,RIBREL+2                                               01906200
         ST    0,MTADDR+I6                                              01906300
         LA    0,1                                                      01906400
         ST    0,MTLEN+I4                                               01906500
         ST    0,MTLEN+I5                                               01906600
         ST    0,MTLEN+I6                                               01906700
         LA    0,SSNM                                                   01906800
         ST    0,MTADDR+I7                                              01906900
         LA    0,4                                                      01907000
         ST    0,MTLEN+I7                                               01907100
         MVC   MTMSGID,=C'VSSN'                                         01907200
         DROP  1                                                        01907300
         CALLTSSR EP=IKJEFF02,MF=(E,MTPARML)                            01907400
         B     RC00                                                     01908000
*                                                                       01910000
OPENDSN  DS    0H                                                       01911000
         L     15,LIALI                                                 01920000
         CALL  (15),(OPEN,SSNM,PLAN),VL                                 01930000
         LTR   15,15                                                    01940000
         BNZ   CAFERROR                                                 01950000
*                                                                       01960000
         L     4,SQLOP                 A(SQL STATEMENT)                 01970000
         LH    3,SQLOP+4               GET LENGTH OF SQL STATEMENT      01980000
         LA    2,2(,3)                 RESERVE SPACE FOR LENGTH FIELD   01990000
         A     2,SQLDSIZ               GET LENGTH                       02000000
         GETMAIN RU,LV=(2),LOC=ANY,SP=0  ALLOC STORAGE FOR SQLDSECT     02010000
         STM   1,2,ASQLDSC                                              02020000
         LR    9,1                     RELOAD BASE FOR SQLDSECT         02030000
         LR    0,1                     A(FIRST OPERAND)                 02040000
         LR    1,2                     L'FIRST OPERAND                  02050000
         SR    14,14                                                    02060000
         SR    15,15                                                    02070000
         MVCL  0,14                    CLEAR SQLDSECT                   02080000
         USING SQLDSECT,9                                               02090000
*                                                                       02100000
         LR    2,9                                                      02110000
         A     2,SQLDSIZ               GET A(SQL STATEMENT AREA)        02120000
         USING SQLSTMT,2                                                02130000
         STH   3,SQL                                                    02140000
         LA    0,SQL+2                 A(FIRST OPERAND)                 02150000
         LR    1,3                     L'FIRST OPERAND                  02160000
         LR    14,4                    A(SECOND OPERAND)                02170000
         LR    15,1                                                     02180000
         MVCL  0,14                    MOVE SQL STATEMENT               02190000
*                                                                       02200000
    EXEC SQL   WHENEVER SQLWARNING CONTINUE                             02210000
    EXEC SQL   WHENEVER SQLERROR GOTO SQE100                            02220000
    EXEC SQL   WHENEVER NOT FOUND GOTO CLS100                           02230000
*                                                                       02240000
    EXEC SQL   DECLARE C1 CURSOR FOR S1                                 02250000
*                                                                       02260000
         LA    8,ZSQLDA                LOAD A(SQLDA WITH SQLN=0)        02270000
         USING SQLDA,8                                                  02280000
         MVC   SQLDAID,=CL8'SQLDA'     SET EYE CATCHER                  02290000
         LA    0,16                                                     02300000
         ST    0,SQLDABC               SET LENGTH OF SQLDA              02310000
         LA    0,0                                                      02320000
         STH   0,SQLN                  SET NUMBER OF OCC. OF SQLVAR     02330000
         STH   0,SQLD                  SET NUMBER OF COLUMNS            02340000
*                                                                       02350000
    EXEC SQL   PREPARE S1 INTO :SQLDA FROM :SQL                         02360000
*                                                                       02370000
         DROP  2                       RELEASE ADDRESSABILITY OF SQL    02380000
         LH    3,SQLD                  NUMBER OF HOST VARIABLES         02390000
         LTR   2,3                     NON-SELECT SQL ?                 02400000
         BZ    EXC100                  YES ...                          02410000
         MH    2,=H'44'                LENGTH OF SQLDA = SQLN*44+16     02420000
         AH    2,=H'16'                                                 02430000
*                                                                       02440000
         GETMAIN RU,LV=(2),LOC=ANY,SP=0  ALLOC STORAGE FOR SQLDA        02450000
         STM   1,2,ASQLDA                                               02460000
         LR    8,1                     RELOAD BASE FOR SQLDA            02470000
         LR    0,1                     A(FIRST OPERAND)                 02480000
         LR    1,2                     L'FIRST OPERAND                  02490000
         SR    14,14                                                    02500000
         SR    15,15                                                    02510000
         MVCL  0,14                    CLEAR SQLDA                      02520000
*                                                                       02530000
         MVC   SQLDAID,=CL8'SQLDA'     SET EYE CATCHER                  02540000
         ST    2,SQLDABC               SET LENGTH OF SQLDA              02550000
         STH   3,SQLN                  SET NUMBER OF OCC. OF SQLVAR     02560000
         LA    0,0                                                      02570000
         STH   0,SQLD                  SET NUMBER OF COLUMNS            02580000
*                                                                       02590000
    EXEC SQL   DESCRIBE S1 INTO :SQLDA                                  02600000
*                                                                       02610000
         LA    7,SQLVAR                                                 02620000
         USING SQLVARN,7                                                02630000
         LA    2,2+2+10  LL,OFF,SQLROW OFFSET FOR COLUMN FIELDS         02640000
         LA    4,0                     OFFSET FOR NULL INDICATOR        02650000
*                                                                       02660000
CKT100   DS    0H                                                       02670000
         CLC   SQLNAME,=H'0'                                            02671000
         BNE   CKT110                                                   02672000
         LH    15,SQLN                 GET NUMBER OF OCC. OF SQLVAR     02672100
         SR    15,3                                                     02672300
         LA    15,1(,15)                                                02672400
         CVD   15,D                                                     02672500
         OI    D+7,X'0F'                                                02672600
         MVC   ZONED,LTRIM                                              02672700
         LA    1,ZONED+15                                               02672800
         EDMK  ZONED,D                                                  02672900
         LR    15,1                                                     02673000
         LA    0,ZONED+15                                               02673100
         SR    1,0                                                      02673200
         LPR   1,1                                                      02673300
         MVI   SQLNAME+2,C'#'                                           02673400
         LA    14,SQLNAME+3                                             02673500
         EX    1,MVC                   MOVE NUMBER OF COLUMNS           02673600
         LA    1,2(,1)                                                  02673700
         STH   1,SQLNAME                                                02673800
CKT110   DS    0H                                                       02674000
         LH    0,SQLTYPE               GET DATA TYPE OF COLUMN          02680000
         LR    1,0                                                      02690000
         SRL   1,1                                                      02700000
         SLL   1,1                     REMOVE ODD IF NULLABLE           02710000
         SLL   0,31                    0 IF NO NULL INDICATOR IS REQ.   02720000
         LTR   0,0                     COLUMN REQUIRES NULL INDICATOR   02730000
         BZ    CKT200                  NO ...                           02740000
         ST    4,SQLIND                SET OFFSET FOR INDICATOR         02750000
         LA    4,2(4)                                                   02760000
*                                                                       02770000
CKT200   DS    0H                      VERIFY DATA TYPES                02780000
         CH    1,VTDATE                                                 02790000
         BE    CKT400                                                   02800000
         CH    1,VTTIME                                                 02810000
         BE    CKT400                                                   02820000
         CH    1,VTTSTMP                                                02830000
         BE    CKT400                                                   02840000
         CH    1,VTVCHAR                                                02850000
         BE    CKT400                                                   02860000
         CH    1,VTCHAR                                                 02870000
         BE    CKT400                                                   02880000
         CH    1,VTLCHAR                                                02890000
         BE    CKT400                                                   02900000
*        CH    1,VTVGRAPH                                               02910000
*        BE    CKT400                                                   02920000
*        CH    1,VTLGRAPH                                               02930000
*        BE    CKT400                                                   02940000
         CH    1,VTFLOAT                                                02950000
         BE    CKT400                                                   02960000
         CH    1,VTDEC                                                  02970000
         BE    CKT300                                                   02980000
         CH    1,VTINT                                                  02990000
         BE    CKT400                                                   03000000
         CH    1,VTSINT                                                 03010000
         BE    CKT400                                                   03020000
*                                                                       03030000
         LA    0,SQLTYPE                                                03040000
         ST    0,MTADDR+I1                                              03050000
         LA    0,2                                                      03060000
         ST    0,MTLEN+I1                                               03070000
         OI    MTLEN+I1,X'80'          CONVERT TO PRINTABLE             03080000
         MVC   MTMSGID,=C'SQLT'        UNSUPORTED DATA TYPE             03090000
         CALLTSSR EP=IKJEFF02,MF=(E,MTPARML)                            03100000
         B     RC12                                                     03110000
*                                                                       03120000
CKT300   DS    0H                      PROCESS DECIMALS COLUMN TYPES    03130000
         ST    2,SQLDATA               SET OFFSET                       03140000
         SR    14,14                                                    03150000
         ICM   14,B'0001',SQLPRCSN     GET PRECISION                    03160000
         LA    14,2(,14)               2*LENGTH=PRECISION+2             03170000
         SRL   14,1                    LENGTH=2*LENGTH/2                03180000
         TM    FLAG,HDRLINE            HEADER LINE REQUESTED ?          03181000
         BNO   CKT310                  NO ...                           03182000
         CH    14,SQLNAME                                               03190000
         BNL   CKT310                                                   03200000
         LH    14,SQLNAME                                               03210000
CKT310   DS    0H                                                       03220000
         LA    2,1(14,2)                                                03230000
         B     CKT900                                                   03240000
*                                                                       03250000
CKT400   DS    0H                      PROCESS THE OTHER COLUMN TYPES   03260000
         ST    2,SQLDATA               SET OFFSET                       03270000
         TM    FLAG,HDRLINE            HEADER LINE REQUESTED ?          03271000
         BNO   CKT407                  NO ...                           03272000
         CLC   SQLLEN,SQLNAME                                           03280000
         BNL   CKT407                                                   03290000
         AH    2,SQLNAME                                                03300000
         B     CKT408                                                   03310000
CKT407   DS    0H                                                       03320000
         AH    2,SQLLEN                                                 03330000
CKT408   DS    0H                                                       03340000
         CH    1,VTVCHAR               TYPE = VARCHAR ?                 03350000
         BE    CKT410                  YES ...                          03360000
         CH    1,VTLCHAR               TYPE = LONG VARCHAR ?            03370000
         BNE   CKT420                  NO ...                           03380000
CKT410   DS    0H                                                       03390000
         LA    2,2(,2)                 FREE SPACE FOR LENGTH FIELD      03400000
CKT420   DS    0H                                                       03410000
         LA    2,1(,2)                 FREE SPACE BETWEEN COLUMNS       03420000
*                                                                       03430000
CKT900   DS    0H                                                       03440000
         LA    7,44(,7)                POINT TO NEXT SQLVAR             03450000
         BCT   3,CKT100                IF EXISTS                        03460000
         LR    5,2                     OFFSET TO FIRST NULL INDICATOR   03470000
         AR    2,4                     GET REQUIRED LENGTH              03480000
*                                                                       03490000
         GETMAIN RU,LV=(2),LOC=ANY,SP=0  ALLOC STORAGE FOR PUTLINE      03500000
         STM   1,2,APUTLN                                               03510000
         STH   5,0(,1)                 SET LENGTH FOR PUTLINE           03520000
         XC    2(2,1),2(1)             CLEAR OFFSET FOR PUTLINE         03530000
         LA    4,0(5,1)                GET ADDRESS OF FIRST INDICATOR   03540000
         LR    5,1                     GET ADDRESS OF FIRST FIELD       03550000
*                                                                       03560000
         LA    7,SQLVAR                GET A(FIRST SQLVAR)              03570000
         LH    3,SQLN                  GET NUMBER OF OCC. OF SQLVAR     03580000
ASS100   DS    0H                      ASSIGN STORAGE TO SQLVAR         03590000
         L     0,SQLDATA               GET OFFSET                       03600000
         AR    0,5                     ESTABLISH ADDRESS FOR DATA       03610000
         ST    0,SQLDATA                                                03620000
         LH    0,SQLTYPE               GET DATA TYPE OF COLUMN          03630000
         SLL   0,31                    0 IF NO NULL INDICATOR IS REQ.   03640000
         LTR   0,0                     NOT NULL ?                       03650000
         BZ    ASS110                  YES ...                          03660000
         L     0,SQLIND                GET OFFSET                       03670000
         AR    0,4                     ESTABLISH ADDRESS FOR INDICATOR  03680000
         ST    0,SQLIND                                                 03690000
ASS110   DS    0H                      ASSIGN STORAGE TO SQLVAR         03700000
         LA    7,44(,7)                POINT TO NEXT SQLVAR             03710000
         BCT   3,ASS100                                                 03720000
*                                                                       03721000
VAR100   DS    0H                      PREPARE CLIST VARIABLES          03721100
         L     15,CT441                                                 03722000
         LTR   15,15                                                    03723000
         BZ    VAR999                                                   03724000
*                                                                       03725000
         LH    2,SQLN                  GET NUMBER OF OCC. OF SQLVAR     03726000
         MH    2,=H'31'                PLACE FOR COLUMN NAMES           03727000
         AH    2,=H'6'                 PLACE FOR COLUMN COUNT           03728000
         GETMAIN RU,LV=(2),LOC=ANY,SP=0  ALLOC STORAGE FOR CLIST VARS   03729000
         STM   1,2,ACLIST                                               03729100
*                                                                       03729200
         LA    7,SQLVAR                GET A(FIRST SQLVAR)              03729300
         LH    3,SQLN                  GET NUMBER OF OCC. OF SQLVAR     03729400
         LR    14,1                                                     03729500
*                                                                       03729600
         CVD   3,D                                                      03729700
         OI    D+7,X'0F'                                                03729800
         MVC   ZONED,LTRIM                                              03729900
         LA    1,ZONED+15                                               03730000
         EDMK  ZONED,D                                                  03730100
         LR    15,1                                                     03730200
         LA    0,ZONED+15                                               03730300
         SR    1,0                                                      03730400
         LPR   1,1                                                      03730500
         EX    1,MVC                   MOVE NUMBER OF COLUMNS           03730600
         LA    14,1(1,14)                                               03730700
         MVI   0(14),C' '                                               03730800
         LA    14,1(,14)                                                03730900
*                                                                       03731000
VAR200   DS    0H                      PREPARE CLIST VAR SQLCOLS        03731100
         LA    15,SQLNAME+2                                             03731200
         LH    1,SQLNAME                                                03731300
         BCTR  1,0                                                      03731400
         EX    1,MVC                                                    03731500
         LA    14,1(1,14)                                               03731600
         MVI   0(14),C' '                                               03731700
         LA    14,1(,14)                                                03731800
VAR210   DS    0H                                                       03731900
         LA    7,44(,7)                POINT TO NEXT SQLVAR             03732000
         BCT   3,VAR200                                                 03732100
         BCTR  14,0                                                     03732200
         S     14,ACLIST                                                03732300
*                                                                       03732400
         LA    0,VCOLS                 SQLCOLS                          03732500
         ST    0,NAMEPTR                                                03732600
         LA    0,L'VCOLS                                                03732700
         ST    0,NAMELEN                                                03732800
         L     15,ACLIST               GET A(PUTLINE BUFFER)            03732900
         ST    15,VALUEPTR                                              03733000
         ST    14,VALUELEN                                              03733100
         L     15,CT441                                                 03733200
         CALL  (15),(ECODE,NAMEPTR,NAMELEN,VALUEPTR,VALUELEN,TOKEN),VL  03733300
*                                                                       03733400
         LA    7,SQLVAR                GET A(2ND SQLVAR)                03733500
         LH    3,SQLN                  GET NUMBER OF OCC. OF SQLVAR     03733600
         L     4,ACLIST                                                 03733700
         L     5,APUTLN                                                 03733800
         LA    5,3(,5)                                                  03733900
VAR300   DS    0H                      BUILT SQLCOLS                    03734000
         L     1,SQLDATA                                                03734100
         SR    1,5                                                      03734200
         CVD   1,D                                                      03734300
         OI    D+7,X'0F'                                                03734400
         MVC   ZONED,LTRIM                                              03734500
         LA    1,ZONED+15                                               03734600
         EDMK  ZONED,D                                                  03734700
         LR    14,4                                                     03734800
         LR    15,1                                                     03734900
         LA    0,ZONED+15                                               03735000
         SR    1,0                                                      03735100
         LPR   1,1                                                      03735200
         EX    1,MVC                                                    03735300
*                                                                       03735400
         LA    4,1(1,4)                                                 03735500
         MVI   0(4),C':'                                                03735600
         LA    4,1(,4)                                                  03735700
*                                                                       03735800
         LH    1,SQLTYPE               GET DATA TYPE OF COLUMN          03735900
         SRL   1,1                                                      03736000
         SLL   1,1                     REMOVE ODD IF NULLABLE           03736100
*                                                                       03736200
         LH    15,SQLLEN                                                03736300
         CH    1,VTDEC                                                  03736400
         BE    VAR310                                                   03736500
         CH    1,VTVCHAR                                                03736600
         BE    VAR320                                                   03736700
         CH    1,VTLCHAR                                                03736800
         BE    VAR320                                                   03736900
         B     VAR330                                                   03737000
*                                                                       03737100
VAR310   DS    0H                      PROCESS DECIMALS COLUMN TYPES    03737200
         SR    15,15                                                    03737300
         IC    15,SQLPRCSN             GET PRECISION                    03737400
         LA    15,2(,15)               2*LENGTH=PRECISION+2             03737500
         SRL   15,1                    LENGTH=2*LENGTH/2                03737600
         B     VAR330                                                   03737700
*                                                                       03737800
VAR320   DS    0H                      PROCESS VARCHAR COLUMN TYPES     03737900
         LA    15,2(,15)                                                03738000
*                                                                       03738100
VAR330   DS    0H                                                       03738200
         BCTR  15,0                                                     03738300
         L     1,SQLDATA                                                03738400
         SR    1,5                                                      03738500
         AR    1,15                                                     03738600
         CVD   1,D                                                      03738700
         OI    D+7,X'0F'                                                03738800
         MVC   ZONED,LTRIM                                              03738900
         LA    1,ZONED+15                                               03739000
         EDMK  ZONED,D                                                  03739100
         LR    14,4                                                     03739200
         LR    15,1                                                     03739300
         LA    0,ZONED+15                                               03739400
         SR    1,0                                                      03739500
         LPR   1,1                                                      03739600
         EX    1,MVC                                                    03739700
*                                                                       03739800
         LA    4,1(1,4)                                                 03739900
         MVI   0(4),C' '                                                03740000
         LA    4,1(,4)                                                  03740100
*                                                                       03740200
         LA    7,44(,7)                POINT TO NEXT SQLVAR             03740300
         BCT   3,VAR300                                                 03740400
         BCTR  4,0                                                      03740500
*                                                                       03740600
         LA    0,VSUBSTR               SQLSUBSTR                        03740700
         ST    0,NAMEPTR                                                03740800
         LA    0,L'VSUBSTR                                              03740900
         ST    0,NAMELEN                                                03741000
         L     15,ACLIST                                                03741100
         ST    15,VALUEPTR                                              03741200
         SR    4,15                                                     03741300
         ST    4,VALUELEN                                               03741400
         L     15,CT441                                                 03741500
         CALL  (15),(ECODE,NAMEPTR,NAMELEN,VALUEPTR,VALUELEN,TOKEN),VL  03741600
*                                                                       03741700
         LM    2,3,ACLIST                                               03741800
         FREEMAIN RU,LV=(3),A=(2),SP=0    RELEASE STORAGE               03741900
VAR999   DS    0H                                                       03742000
*                                                                       03742100
    EXEC SQL   OPEN C1                                                  03743000
*                                                                       03750000
HDR000   DS    0H                                                       03760000
         TM    FLAG,HDRLINE            HEADER LINE REQUESTED ?          03761000
         BNO   HDR999                  NO ...                           03762000
         L     0,LINES                 GET CURRENT LINE NUMBER          03770000
         LTR   0,0                     IS ZERO ?                        03780000
         BNZ   HDR002                  NO ...                           03790000
         LA    1,1                                                      03800000
         ST    1,LINES                 STORE NEW LINE COUNTER           03810000
         B     HDR010                  WRITE HEADER                     03820000
HDR002   DS    0H                                                       03830000
         L     2,LINESP                LINES PER PAGE                   03840000
         LTR   2,2                     IS ZERO ?                        03850000
         BZ    HDR999                  YES ... SKIP HEADER LINE         03860000
         SRDA  0,32                                                     03870000
         DR    0,2                                                      03880000
         LR    1,0                     RELOAD REMAINDER                 03890000
         LA    1,1(,1)                                                  03900000
         ST    1,LINES                 STORE NEW LINE COUNTER           03910000
         LTR   0,0                     REMAINDER IS ZERO ?              03920000
         BNZ   HDR999                  NO ... SKIP HEADER LINE          03930000
*                                                                       03940000
HDR010   DS    0H                                                       03950000
         L     1,APUTLN                GET A(PUTLINE BUFFER)            03960000
         MVC   4(10,1),=CL10'SQLHDR'   SET IDENTIFIER                   03970000
         LA    0,2+2+10(,1)                                             03980000
         LH    1,0(,1)                 GET L' PUTLINE BUFFER            03990000
         SH    1,=AL2(2+2+10)                                           04000000
         SR    14,14                                                    04010000
         IC    15,=C' '                                                 04020000
         SLL   15,24                   X'40000000'                      04030000
         MVCL  0,14                    BLANK BUFFER                     04040000
*                                                                       04050000
         LA    7,SQLVAR                GET A(FIRST SQLVAR)              04060000
         LH    3,SQLN                  GET NUMBER OF OCC. OF SQLVAR     04070000
HDR100   DS    0H                      PREPARE HEADER LINE              04080000
         L     14,SQLDATA                                               04090000
         LA    15,SQLNAME+2                                             04100000
         LH    1,SQLNAME                                                04110000
         LTR   1,1                                                      04120000
         BZ    HDR110                                                   04130000
         BCTR  1,0                                                      04140000
         EX    1,MVC                                                    04150000
HDR110   DS    0H                                                       04160000
         LA    7,44(,7)                POINT TO NEXT SQLVAR             04170000
         BCT   3,HDR100                                                 04180000
*                                                                       04190000
         L     2,APUTLN                GET A(PUTLINE BUFFER)            04200000
         XC    TSECB,TSECB                                              04210000
         PUTLINE OUTPUT=((2),TERM,SINGLE,DATA),                        X04220000
               PARM=PTPB,                                              X04230000
               MF=(E,PIOPL)                                             04240000
*                                                                       05655000
HDR999   DS    0H                                                       05660000
*                                                                       05670000
FTC100   DS    0H                      RETRIEVE NEXT ROW                05680000
         L     1,APUTLN                GET A(PUTLINE BUFFER)            05690000
         MVC   4(10,1),=CL10'SQLROW'   SET IDENTIFIER                   05700000
         LA    0,2+2+10(,1)                                             05710000
         LH    1,0(,1)                 GET L' PUTLINE BUFFER            05720000
         SH    1,=AL2(2+2+10)                                           05730000
         SR    14,14                                                    05740000
         IC    15,=C' '                                                 05750000
         SLL   15,24                   X'40000000'                      05760000
         MVCL  0,14                    BLANK BUFFER                     05770000
*                                                                       05780000
    EXEC SQL   FETCH C1 USING DESCRIPTOR :SQLDA                         05790007
*                                                                       05800000
         L     0,ROWS                  INCREMENT NUMBER OF FETCHES      05800100
         AH    0,=H'1'                                                  05800200
         ST    0,ROWS                                                   05800300
*                                                                       05801000
         LA    7,SQLVAR                GET A(FIRST SQLVAR)              05810000
         LH    3,SQLN                  GET NUMBER OF OCC. OF SQLVAR     05820000
NUL100   DS    0H                      SET NULLS VALUES TO -            05830000
         LH    1,SQLTYPE               GET DATA TYPE OF COLUMN          05840000
         SRL   1,1                                                      05850000
         SLL   1,1                     REMOVE ODD IF NULLABLE           05860000
         CH    1,VTVCHAR               TYPE = VCHAR ?                   05870000
         BE    VCH100                  YES ...                          05880000
         CH    1,VTLCHAR               TYPE = LONG VARCHAR ?            05890000
         BNE   NUL110                  NO ...                           05900000
VCH100   DS    0H                                                       05910000
         L     1,SQLDATA                                                05920000
         MVC   0(2,1),=CL2' '          SET LENGTH FIELD TO ZERO         05930000
NUL110   DS    0H                                                       05940000
         L     1,SQLIND                GET A(NULL INDICATOR)            05950000
         LTR   1,1                     IS ADDRESS=0 ?                   05960000
         BZ    NUL190                  YES ...                          05970000
         LH    1,0(,1)                 GET NULL INDICATOR               05980000
         LTR   1,1                     IS NULL INDICATOR ON ?           05990000
         BZ    NUL190                  NO ...                           06000000
         L     2,SQLDATA               GET ADDRESS OF VALUE             06010000
         LH    1,SQLLEN                GET LENGTH                       06020000
         CLC   SQLTYPE,VNDEC           DECIMAL WITH NULLS ALLOWED ?     06030000
         BNE   NUL120                  NO ...                           06040000
         SR    14,14                                                    06050000
         SR    15,15                                                    06060000
         ICM   14,B'0001',SQLPRCSN     GET PRECISION                    06070000
         ICM   15,B'0001',SQLSCALE     GET SCALE                        06080000
         LA    1,2(14,15)              2*LENGTH=PRECISION+SCALE+2       06090000
         SRL   1,1                     LENGTH=2*LENGTH/2                06100000
NUL120   DS    0H                      SET NULL VALUES TO -             06110000
         LA    0,256                                                    06120000
         CR    1,0                     LENGTH OF COLUMN > 256 ?         06130000
         BH    NUL130                  YES ...                          06140000
         BCTR  1,0                     EXECUTABLE LENGTH OF FIELD       06150000
         LTR   1,1                     LENGTH = 1 ?                     06160000
         BZ    NUL122                  YES ...                          06170000
         MVI   0(2),C' '                                                06180000
         EX    1,CLEAR                                                  06190000
NUL122   DS    0H                                                       06200000
         MVI   0(2),C'-'               SET NULL INDICATOR FOR OUTPUT    06210000
         B     NUL190                                                   06220000
CLEAR    MVC   1(0,2),0(2)                                              06230000
NUL130   DS    0H                                                       06240000
         LR    0,2                     A(FIRST OPERAND)                 06250000
         SR    14,14                   A(SECOND OPERAND)                06260000
         LA    15,64                   X'00000040'                      06270000
         SLL   15,24                   X'40000000'                      06280000
         MVCL  0,14                                                     06290000
         MVI   0(2),C'-'               SET NULL INDICATOR FOR OUTPUT    06300000
NUL190   DS    0H                      ASSIGN STORAGE TO SQLVAR         06310000
         LA    7,44(,7)                POINT TO NEXT SQLVAR             06320000
         BCT   3,NUL100                                                 06330000
*                                                                       06340000
         L     2,APUTLN                GET A(PUTLINE BUFFER)            06350000
         XC    TSECB,TSECB                                              06360000
         PUTLINE OUTPUT=((2),TERM,SINGLE,DATA),                        X06370000
               PARM=PTPB,                                              X06380000
               MF=(E,PIOPL)                                             06390000
*                                                                       06400000
FTC200   DS    0H                      CHECK ROW LIMIT                  06410000
         L     0,LIMIT                                                  06420000
         LTR   0,0                     NOLIMIT ?                        06430000
*        BM    FTC100                  YES ...                          06440000
         BM    HDR000                  YES ...                          06450000
         BCTR  0,0                     CURRENT ROWS - 1                 06460000
         ST    0,LIMIT                 AND SAVE                         06470000
         LTR   0,0                     CURRENT ROWS = 0 ?               06480000
*        BNZ   FTC100                  NO ...                           06490000
         BNZ   HDR000                  NO ...                           06500000
         DROP  7                       RELEASE SQLVARN                  06510000
*                                                                       06520000
CLS100   DS    0H                                                       06530000
*                                                                       06540000
    EXEC SQL   CLOSE C1                                                 06550000
*                                                                       06560000
         B     CLS120                                                   06560100
*        L     0,ROWS                                                   06561000
**       LTR   0,0                     ANY ROWS FETCHED ?               06562000
***      BNZ   CLS120                  YES ...                          06563000
****     LA    0,100                   SET SQLCODE = +100               06564000
*****    ST    0,SQLCODE                                                06565000
******   B     CLS120                                                   06570000
*                                                                       06580000
EXC100   DS    0H                      EXECUTE NON-SELECT STATEMENTS    06590000
*                                                                       06600000
    EXEC SQL   WHENEVER NOT FOUND CONTINUE                              06610000
    EXEC SQL   EXECUTE S1                                               06620000
*                                                                       06630000
SQE100   DS    0H                                                       06640000
         LOAD  EP=DSNTIAR,ERRET=CLS120                                  06650000
         LR    3,0                                                      06660000
*                                                                       06670000
         L     2,LRECL                                                  06680000
         SLL   2,3                     *8  (8 RECORDS)                  06690000
         LA    2,2(,2)                 ADD LENGTH FOR DSNTIAR           06700000
         GETMAIN RU,LV=(2),LOC=ANY,SP=0  ALLOC STORAGE FOR DSNTIAR      06710000
         LR    4,1                     A(MESSAGE BUFFER)                06720000
         STH   2,0(,4)                 SET LENGTH OF MESSAGE BUFFER     06730000
*                                                                       06740000
         LR    15,3                                                     06750000
         CALL  (15),(SQLCA,(4),LRECL),VL                                06760000
*                                                                       06770000
         DELETE EP=DSNTIAR                                              06780000
*                                                                       06790000
         LA    3,8                     GET NUMBER OF BUFFERS            06800000
         L     5,LRECL                 L' MESSAGE BUFFER                06810000
         LA    6,2(,4)                 A(FIRST MESSAGE BUFFER)          06820000
*                                                                       06830000
SQE110   DS    0H                                                       06840000
         ST    6,MTADDR+I1                                              06850000
         L     14,LRECL                                                 06860000
         ST    14,MTLEN+I1                                              06870000
         MVC   MTMSGID,=C'SQLC'                                         06880000
         CALLTSSR EP=IKJEFF02,MF=(E,MTPARML)                            06890000
*                                                                       06900000
         L     15,CT441                                                 06910000
         LTR   15,15                                                    06920000
         BZ    SQE112                                                   06930000
*                                                                       06940000
         LA    14,VTIAR1                                                06950000
         ST    14,NAMEPTR                                               06960000
         LA    14,9                                                     06970000
         SR    14,3                                                     06980000
         CVD   14,D                                                     06990000
         OI    D+7,X'0F'                                                07000000
         UNPK  VTIAR1+7(1),D+7(1)                                       07010000
         LA    14,L'VTIAR1                                              07020000
         ST    14,NAMELEN                                               07030000
         ST    6,VALUEPTR                                               07040000
         L     14,LRECL                                                 07050000
         ST    14,VALUELEN                                              07060000
         L     15,CT441                                                 07070000
         CALL  (15),(ECODE,NAMEPTR,NAMELEN,VALUEPTR,VALUELEN,TOKEN),VL  07080000
*                                                                       07090000
SQE112   DS    0H                                                       07100000
         LA    6,0(5,6)                POINT TO NEXT MESSAGE            07110000
         CLC   0(60,6),60(6)                                            07120000
         BE    SQE120                                                   07130000
         BCT   3,SQE110                                                 07140000
*                                                                       07150000
SQE120   DS    0H                                                       07160000
         FREEMAIN RU,LV=(2),A=(4),SP=0                                  07170000
*                                                                       07180000
CLS120   DS    0H                                                       07190000
         L     15,CT441                                                 07200000
         LTR   15,15                                                    07210000
         BZ    CLS200                                                   07220000
*                                                                       07230000
         LA    0,VROWS                 SQLROWS                          07240000
         ST    0,NAMEPTR                                                07250000
         LA    0,L'VROWS                                                07260000
         ST    0,NAMELEN                                                07270000
         L     1,ROWS                                                   07280000
         BAL   14,CONVERT                                               07290000
         ST    15,VALUEPTR                                              07300000
         ST    0,VALUELEN                                               07310000
         L     15,CT441                                                 07320000
         CALL  (15),(ECODE,NAMEPTR,NAMELEN,VALUEPTR,VALUELEN,TOKEN),VL  07330000
*                                                                       07331000
         LA    0,VCODE                 SQLCODE                          07332000
         ST    0,NAMEPTR                                                07333000
         LA    0,L'VCODE                                                07334000
         ST    0,NAMELEN                                                07335000
         L     1,SQLCODE                                                07335100
         BAL   14,CONVERT                                               07337000
         ST    15,VALUEPTR                                              07338000
         ST    0,VALUELEN                                               07339000
         L     15,CT441                                                 07339100
         CALL  (15),(ECODE,NAMEPTR,NAMELEN,VALUEPTR,VALUELEN,TOKEN),VL  07339200
*                                                                       07340000
         LA    0,VERRML                SQLERRML                         07350000
         ST    0,NAMEPTR                                                07360000
         LA    0,L'VERRML                                               07370000
         ST    0,NAMELEN                                                07380000
         LH    1,SQLERRM                                                07390000
         BAL   14,CONVERT                                               07400000
         ST    15,VALUEPTR                                              07410000
         ST    0,VALUELEN                                               07420000
         L     15,CT441                                                 07430000
         CALL  (15),(ECODE,NAMEPTR,NAMELEN,VALUEPTR,VALUELEN,TOKEN),VL  07440000
*                                                                       07450000
         LA    0,VERRMC                SQLERRMC                         07460000
         ST    0,NAMEPTR                                                07470000
         LA    0,L'VERRMC                                               07480000
         ST    0,NAMELEN                                                07490000
         LA    0,SQLERRM+2                                              07500000
         ST    0,VALUEPTR                                               07510000
         LH    0,SQLERRM                                                07520000
         ST    0,VALUELEN                                               07530000
         L     15,CT441                                                 07540000
         CALL  (15),(ECODE,NAMEPTR,NAMELEN,VALUEPTR,VALUELEN,TOKEN),VL  07550000
*                                                                       07560000
         LA    0,VERRP                 SQLERRP                          07570000
         ST    0,NAMEPTR                                                07580000
         LA    0,L'VERRP                                                07590000
         ST    0,NAMELEN                                                07600000
         LA    0,SQLERRP                                                07610000
         ST    0,VALUEPTR                                               07620000
         LA    0,8                                                      07630000
         ST    0,VALUELEN                                               07640000
         L     15,CT441                                                 07650000
         CALL  (15),(ECODE,NAMEPTR,NAMELEN,VALUEPTR,VALUELEN,TOKEN),VL  07660000
*                                                                       07670000
         LA    3,1                                                      07680000
         LA    4,SQLERRD                                                07690000
         LA    0,VERRD1                SQLERRDx                         07700000
         ST    0,NAMEPTR                                                07710000
         LA    0,L'VERRD1                                               07720000
         ST    0,NAMELEN                                                07730000
CLS130   DS    0H                                                       07740000
         CVD   3,D                                                      07750000
         OI    D+7,X'0F'                                                07760000
         UNPK  VERRD1+7(1),D+7(1)                                       07770000
         L     1,0(,4)                                                  07780000
         BAL   14,CONVERT                                               07790000
         ST    15,VALUEPTR                                              07800000
         ST    0,VALUELEN                                               07810000
         L     15,CT441                                                 07820000
         CALL  (15),(ECODE,NAMEPTR,NAMELEN,VALUEPTR,VALUELEN,TOKEN),VL  07830000
         LA    3,1(,3)                                                  07840000
         LA    4,4(,4)                                                  07850000
         CH    3,=H'6'                                                  07860000
         BNH   CLS130                                                   07870000
*                                                                       07880000
         LA    3,0                                                      07890000
         LA    4,SQLWARN0                                               07900000
         LA    0,SQLWARN0              SQLWARN0                         07910000
         ST    0,NAMEPTR                                                07920000
         LA    0,L'SQLWARN0                                             07930000
         ST    0,NAMELEN                                                07940000
CLS140   DS    0H                                                       07950000
         CVD   3,D                                                      07960000
         OI    D+7,X'0F'                                                07970000
         UNPK  SQLWARN0+7(1),D+7(1)                                     07980000
         L     1,0(,4)                                                  07990000
         LA    0,0(,4)                                                  08000000
         ST    0,VALUEPTR                                               08010000
         LA    0,1                                                      08020000
         ST    0,VALUELEN                                               08030000
         L     15,CT441                                                 08040000
         CALL  (15),(ECODE,NAMEPTR,NAMELEN,VALUEPTR,VALUELEN,TOKEN),VL  08050000
         LA    3,1(,3)                                                  08060000
         LA    4,1(,4)                                                  08070000
         CH    3,=H'7'                                                  08080000
         BNH   CLS140                                                   08090000
*                                                                       08100000
CLS200   DS    0H                                                       08110000
         L     15,LIALI                                                 08120000
         CALL  (15),(CLOSE,SYNC),VL    CLOSE DB2 THREAD                 08130000
         LTR   15,15                                                    08140000
         BNZ   CAFERROR                                                 08150000
*                                                                       08160000
         L     15,LIALI                                                 08170000
         CALL  (15),(DISCONN),VL       DISCONNECT FROM DB2 SUBSYSTEM    08180000
         LTR   15,15                                                    08190000
         BNZ   CAFERROR                                                 08200000
*                                                                       08210000
         L     0,LIMIT                                                  08220000
         LTR   0,0                                                      08230000
         BZ    RC04                                                     08240000
*                                                                       08250000
RC00     DS    0H                      GOOD RETURN                      08260000
         LA    5,0                                                      08270000
         B     FRM100                                                   08280000
RC04     DS    0H                      FETCH TERMINATED AT LIMIT        08290000
         LA    5,4                                                      08300000
         B     FRM100                                                   08310000
RC08     DS    0H                      CONNECT CAF ERROR                08320000
         LA    5,8                                                      08330000
         B     FRM100                                                   08340000
RC12     DS    0H                      CAF ERROR                        08350000
         LA    5,12                                                     08360000
         B     FRM100                                                   08370000
RC16     DS    0H                      CAF CODE NOT AVAILABLE           08380000
         LA    5,16                                                     08390000
         B     FRM100                                                   08400000
RC20     DS    0H                      BAD RETURN                       08410000
         LA    5,20                                                     08420000
*                                                                       08430000
FRM100   DS    0H                                                       08440000
         LM    2,3,ASQLDSC                                              08450000
         LTR   2,2                                                      08460000
         BZ    FRM110                                                   08470000
         FREEMAIN RU,LV=(3),A=(2),SP=0   RELEASE DB2 PRECOMP STORAGE    08480000
*                                                                       08490000
FRM110   DS    0H                                                       08500000
         LM    2,3,ASQLDA                                               08510000
         LTR   2,2                                                      08520000
         BZ    FRM120                                                   08530000
         FREEMAIN RU,LV=(3),A=(2),SP=0    RELEASE DYNAMIC SQLDA         08540000
*                                                                       08550000
FRM120   DS    0H                                                       08560000
         LM    2,3,APUTLN                                               08570000
         LTR   2,2                                                      08580000
         BZ    FRM130                                                   08590000
         FREEMAIN RU,LV=(3),A=(2),SP=0    RELEASE PUTLINE BUFFER        08600000
*                                                                       08610000
FRM130   DS    0H                                                       08620000
         IKJRLSA ANS       RELEASE VIRTUAL STORAGE ALLOCATED BY IKJPARS 08630000
*                                                                       08640000
DELALI   DS    0H                                                       08650000
         L     0,LIALI                                                  08660000
         LTR   0,0                                                      08670000
         BZ    DELHLI                                                   08680000
         DELETE EP=DSNALI              DELETE DSNALI                    08690000
*                                                                       08700000
DELHLI   DS    0H                                                       08710000
         L     0,LIHLI                                                  08720000
         LTR   0,0                                                      08730000
         BZ    SETRC                                                    08740000
         DELETE EP=DSNHLI2             DELETE DSNHLI                    08750000
*                                                                       08760000
SETRC    DS    0H                                                       08770000
         LR    15,5                    RESTORE RETURN CODE              08780000
*                                                                       08790000
         L     13,4(13)                GET A(HSA)                       08800000
         RETURN (14,12),T,RC=(15)      RETURN TO CALLER                 08810000
*                                                                       08820000
         EJECT                                                          08830000
*---------------------------------------------------------------------* 08840000
*        EXCEPTIONAL CONDITIONS                                         08850000
*---------------------------------------------------------------------* 08860000
BADPARS  DS    0H                                                       08870000
         ST    15,GFRCODE              SAVE ERROR RETURN CODE           08880000
         MVC   GFCALLID,=AL2(GFPARSE)  SET CALLERS ID                   08890000
         XC    ECB,ECB                 CLEAR ECB                        08900000
         LA    15,ECB                                                   08910000
         ST    15,GFECBP               STORE ADDRESS OF ECB             08920000
         LINK  EP=IKJEFF19,PARAM=GFPARMS                                08930000
         B     RC20                                                     08940000
*                                                                       08950000
NODSN    DS    0H                                                       08960000
         MVC   MTMSGID,=C'NCAF'        SET MSG IDENTIFIER               08970000
         CALLTSSR EP=IKJEFF02,MF=(E,MTPARML)                            08980000
         L     15,CT441                                                 08990000
         LTR   15,15                                                    09000000
         BZ    RC16                                                     09010000
*                                                                       09020000
         LA    0,ZERRSM                ZERRSM                           09030000
         ST    0,NAMEPTR                                                09040000
         LA    0,L'ZERRSM                                               09050000
         ST    0,NAMELEN                                                09060000
         LA    0,=C'CAF Error'                                          09070000
         ST    0,VALUEPTR                                               09080000
         LA    0,9                                                      09090000
         ST    0,VALUELEN                                               09100000
         L     15,CT441                                                 09110000
         CALL  (15),(ECODE,NAMEPTR,NAMELEN,VALUEPTR,VALUELEN,TOKEN),VL  09120000
*                                                                       09130000
         LA    0,ZERRLM                ZERRLM                           09140000
         ST    0,NAMEPTR                                                09150000
         LA    0,L'ZERRLM                                               09160000
         ST    0,NAMELEN                                                09170000
         LA    0,EXTRBF+14                                              09180000
         ST    0,VALUEPTR                                               09190000
         LH    0,EXTRBF                                                 09200000
         SH    0,=H'14'                                                 09210000
         ST    0,VALUELEN                                               09220000
         L     15,CT441                                                 09230000
         CALL  (15),(ECODE,NAMEPTR,NAMELEN,VALUEPTR,VALUELEN,TOKEN),VL  09240000
*                                                                       09250000
         B     RC16                                                     09260000
*                                                                       09270000
CAFERROR DS    0H                                                       09280000
         ST    15,CAFRET                                                09290000
         ST    0,CAFREAS                                                09300000
         L     1,0(1)                  GET FIRST ADDR OF PARMLIST       09310000
         ST    1,MTADDR+I1                                              09320000
         LA    0,12                                                     09330000
         ST    0,MTLEN+I1                                               09340000
         LA    0,CAFRET                                                 09350000
         ST    0,MTADDR+I2                                              09360000
         LA    1,4                                                      09370000
         ST    1,MTLEN+I2                                               09380000
         OI    MTLEN+I2,X'80'          CONVERT TO PRINTABLE             09390000
         LA    0,CAFREAS                                                09400000
         ST    0,MTADDR+I3                                              09410000
         ST    1,MTLEN+I3                                               09420000
         OI    MTLEN+I3,X'80'          CONVERT TO PRINTABLE             09430000
         MVC   MTMSGID,=C'BCAF'                                         09440000
         CALLTSSR EP=IKJEFF02,MF=(E,MTPARML)                            09450000
*                                                                       09460000
         L     15,CT441                                                 09470000
         LTR   15,15                                                    09480000
         BZ    CAF010                                                   09490000
*                                                                       09500000
         LA    0,ZERRSM                ZERRSM                           09510000
         ST    0,NAMEPTR                                                09520000
         LA    0,L'ZERRSM                                               09530000
         ST    0,NAMELEN                                                09540000
         LA    0,=C'CAF Error'                                          09550000
         ST    0,VALUEPTR                                               09560000
         LA    0,9                                                      09570000
         ST    0,VALUELEN                                               09580000
         L     15,CT441                                                 09590000
         CALL  (15),(ECODE,NAMEPTR,NAMELEN,VALUEPTR,VALUELEN,TOKEN),VL  09600000
*                                                                       09610000
         LA    0,ZERRLM                ZERRLM                           09620000
         ST    0,NAMEPTR                                                09630000
         LA    0,L'ZERRLM                                               09640000
         ST    0,NAMELEN                                                09650000
         LA    0,EXTRBF+14                                              09660000
         ST    0,VALUEPTR                                               09670000
         LH    0,EXTRBF                                                 09680000
         SH    0,=H'14'                                                 09690000
         ST    0,VALUELEN                                               09700000
         L     15,CT441                                                 09710000
         CALL  (15),(ECODE,NAMEPTR,NAMELEN,VALUEPTR,VALUELEN,TOKEN),VL  09720000
*                                                                       09730000
CAF010   DS    0H                                                       09740000
         CLC   CAFSTAT,CONNECT                                          09750000
         BNE   RC08                                                     09760000
         L     15,LIALI                                                 09770000
         CALL  (15),(DISCONN),VL                                        09780000
         B     RC12                                                     09790000
*                                                                       09800000
         SPACE 5                                                        09810000
CONVERT  DS    0H                                                       09820000
         CVD   1,D                                                      09830000
         MVC   ZONED,LTRIM                                              09840000
         LA    1,ZONED+15                                               09850000
         EDMK  ZONED,D                                                  09860000
         BNM   CNV010                                                   09870000
         BCTR  1,0                                                      09880000
         MVI   0(1),C'-'                                                09890000
CNV010   DS    0H                                                       09900000
         LR    15,1                                                     09910000
         LA    0,ZONED+16                                               09920000
         SR    0,15                                                     09930000
         BR    14                                                       09940000
*                                                                       09950000
         EJECT                                                          09960000
*                                                                       09970000
*---------------------------------------------------------------------* 09980000
*              DECLARATIONS                                             09990000
*---------------------------------------------------------------------* 10000000
*                                                                       10010000
LSA      DS    18A                                                      10020000
D        DS    D                                                        10030000
*                                                                       10040000
FLAG     DC    X'00'                                                    10050000
VERSSNM  EQU   X'80'                   VERIFY SSNM ONLY                 10060000
HDRLINE  EQU   X'40'                   HEADER LINE REQUESTED ?          10061000
*                                                                       10070000
MVC      MVC   0(1,14),0(15)                                            10080000
CLC      CLC   0(1,14),0(15)                                            10081000
*                                                                       10090000
ASQLDSC  DS    2A                      ADDRESS & LENGTH OF SQLDSECT     10100000
ASQLDA   DS    2A                      ADDRESS & LENGTH OF SQLDA        10110000
APUTLN   DS    2A                      ADDRESS & LENGTH OF PUTLINE      10120000
ACLIST   DS    2A                      ADDRESS & LENGTH OF CLIST VAR    10121000
*                                                                       10130000
MFL      CALL  ,(,,,,,,,,,,,,,,,),MF=L                                  10140000
*                                                                       10150000
TSECB    DS    A                       TSO ECB                          10160000
SECB     DS    A                       DB2 START ECB                    10170000
TECB     DS    A                       DB2 TERMINATION ECB              10180000
SSNM     DC    C'DSN '                 DB2 SUBSYSTEM NAME               10190000
PLAN     DC    CL8' '                  APPLICATION PLAN NAME            10200000
SYNC     DC    C'SYNC'                 TERMINATION OPTION               10210000
RIBPTR   DS    A                       A(RIB)                           10220000
*                                                                       10230000
LINESP   DC    F'0'                    LINES PER PAGE                   10240000
LINES    DC    F'0'                                                     10250000
LIMIT    DS    F                       OUTPUT LIMIT                     10260000
ROWS     DC    F'0'                    NUMBER OF FETCHED ROWS           10261000
LRECL    DC    F'121'                  LRECL FOR DSNTIAR LINES          10270000
*                                                                       10280000
VSTMT    DC    C'SQLSTMT'                                               10290000
VROWS    DC    C'SQLROWS'                                               10300000
VCODE    DC    C'SQLCODE'                                               10301000
VERRML   DC    C'SQLERRML'                                              10310000
VERRMC   DC    C'SQLERRMC'                                              10320000
VERRP    DC    C'SQLERRP'                                               10330000
VERRD1   DC    C'SQLERRD1'                                              10340000
VWARN0   DC    C'SQLWARN0'                                              10350000
*                                                                       10360000
VTIAR1   DC    C'SQLTIAR1'                                              10370000
*                                                                       10380000
VCOLS    DC    C'SQLCOLUMNS'                                            10390000
VSUBSTR  DC    C'SQLSUBSTR'                                             10400000
*                                                                       10410000
ZERRSM   DC    C'ZERRSM'                                                10420000
ZERRLM   DC    C'ZERRLM'                                                10430000
         DS    0H                                                       10440000
EXTRBF   DS    CL128                                                    10450000
         DS    0H                                                       10460000
EXTRB2   DS    CL128                                                    10470000
*                                                                       10480000
ZONED    DS    CL16                                                     10490000
LTRIM    DC    XL16'40202020202020202020202020202120'                   10500000
*                                                                       10510000
CT441    DC    A(0)                                                     10520000
ECODE    DC    A(TSVEUPDT)             ENTRY CODE FOR SETTING VALUES    10530000
NAMELEN  DC    F'0'                                                     10540000
NAMEPTR  DC    A(0)                                                     10550000
VALUELEN DC    F'0'                                                     10560000
VALUEPTR DC    A(0)                                                     10570000
TOKEN    DC    F'0'                                                     10580000
*                                                                       10590000
LIALI    DS    A                                                        10600000
         ENTRY LIHLI                                                    10610000
LIHLI    DS    A                                                        10620000
*                                                                       10630000
CONNECT  DC    CL12'CONNECT'                                            10640000
OPEN     DC    CL12'OPEN'                                               10650000
CLOSE    DC    CL12'CLOSE'                                              10660000
DISCONN  DC    CL12'DISCONNECT'                                         10670000
*                                                                       10680000
CAFSTAT  DS    CL12                                                     10690000
CAFRET   DS    F                                                        10700000
CAFREAS  DS    F                                                        10710000
*                                                                       10720000
VTDATE   DC    H'384'                                                   10730000
VTTIME   DC    H'388'                                                   10740000
VTTSTMP  DC    H'392'                                                   10750000
VTVCHAR  DC    H'448'                                                   10760000
VTCHAR   DC    H'452'                                                   10770000
VTLCHAR  DC    H'456'                                                   10780000
VTVGRAPH DC    H'464'                                                   10790000
VTGRAPH  DC    H'468'                                                   10800000
VTLGRAPH DC    H'472'                                                   10810000
VTFLOAT  DC    H'480'                                                   10820000
VTDEC    DC    H'484'                                                   10830000
VTINT    DC    H'496'                                                   10840000
VTSINT   DC    H'500'                                                   10850000
*                                                                       10860000
VNDEC    DC    H'485'                                                   10870000
*                                                                       10870100
SQLVERB  DS    CL256                                                    10871000
*                                                                       10871100
SQLDDL   DS    0CL8                                                     10871200
         DC    CL8'ALTER'                                               10872000
         DC    CL8'COMMENT'                                             10873000
         DC    CL8'CREATE'                                              10874000
         DC    CL8'DROP'                                                10875000
         DC    CL8'GRANT'                                               10876000
         DC    CL8'LABEL'                                               10877000
         DC    CL8'REVOKE'                                              10878000
SQLDDL#  EQU   (*-SQLDDL)/8                                             10879000
*                                                                       10879100
SQLDML   DS    0CL8                                                     10879200
         DC    CL8'COMMIT'                                              10879300
         DC    CL8'DELETE'                                              10879400
         DC    CL8'EXPLAIN'                                             10879500
         DC    CL8'INSERT'                                              10879600
         DC    CL8'LOCK'                                                10879700
         DC    CL8'ROLLBACK'                                            10879800
         DC    CL8'SELECT'                                              10879900
         DC    CL8'SET'                                                 10880000
         DC    CL8'UPDATE'                                              10880100
SQLDML#  EQU   (*-SQLDML)/8                                             10880200
*                                                                       10881000
PTPB     PUTLINE MF=L                                                   10890000
PIOPL    DS    4F                                                       10900000
CRSPL    DS    6F                                                       10910000
CRSOA    DS    2F                                                       10920000
NOSYNTAX DC    X'80000000'                                              10930000
*                                                                       10940000
OLD      DC    F'1'                                                     10950000
OLDSEGM  DC    A(0)                                                     10960000
*                                                                       10970000
PPL      DS    0A                                                       10980000
PPLUPT   DC    A(0)                                                     10990000
PPLECT   DC    A(0)                                                     11000000
PPLECB   DC    A(ECB)                                                   11010000
PPLPCL   DC    A(PPLSQL)                                                11020000
PPLANS   DC    A(ANS)                                                   11030000
PPLCBUF  DC    A(0)                                                     11040000
PPLUWA   DC    A(0)                                                     11050000
*                                                                       11060000
ECB      DC    F'0'                                                     11070000
ANS      DC    F'0'                                                     11080000
*                                                                       11090000
         IKJEFFGF GFDSECT=NO           GNRLFAIL PARMLIST                11100000
*                                                                       11110000
         IKJEFFMT MTDSECT=NO,MTFORMAT=NEW,MTNINST=8                     11120000
I1       EQU   0                                                        11130000
I2       EQU   I1+8                                                     11140000
I3       EQU   I2+8                                                     11150000
I4       EQU   I3+8                                                     11160000
I5       EQU   I4+8                                                     11170000
I6       EQU   I5+8                                                     11180000
I7       EQU   I6+8                                                     11190000
I8       EQU   I7+8                                                     11200000
*                                                                       11210000
    EXEC SQL   INCLUDE SQLCA                                            11220000
    EXEC SQL   INCLUDE SQLDA                                            11230000
*                                                                       11240000
ZSQLDA   DS    0H                                                       11250000
         ORG   *+(SQLVAR-SQLDA)                                         11260000
*                                                                       11270000
         LTORG                                                          11280000
         EJECT                                                          11290000
*---------------------------------------------------------------------* 11300000
*        COMMAND SYNTAX                                                 11310000
*---------------------------------------------------------------------* 11320000
*                                                                       11330000
*        EXECSQL '..........................'                           11340000
*                SYSTEM(....)                                           11350000
*                PLAN(....)                                             11360000
*                LIMIT(....) / NOLIMIT                                  11370000
*                LINES(....)                                            11380000
*                MSGLENGTH(....)                                        11390000
*                                                                       11400000
*                                                                       11410000
         SPACE 5                                                        11420000
*---------------------------------------------------------------------* 11430000
*        IKJPARS PARAMETER LIST                                         11440000
*---------------------------------------------------------------------* 11450000
PPLSQL   IKJPARM                                                        11460005
DELIM    IKJPOSIT DELIMITER                                             11471006
SQLOP    IKJPOSIT STRING,SQSTRING,ASIS,PROMPT='DYNAMIC SQL STATEMENT'   11472006
PLANKWD  IKJKEYWD                                                       11480000
         IKJNAME 'PLAN',SUBFLD=PLANSF                                   11490000
SSNMKWD  IKJKEYWD                                                       11500000
         IKJNAME 'SYSTEM',SUBFLD=SSNMSF,ALIAS=('SSNM','SSID')           11510000
LIMITKWD IKJKEYWD DEFAULT='NOLIMIT'                                     11520000
         IKJNAME 'LIMIT',SUBFLD=LIMITSF,ALIAS=('ROWS','MAXROWS')        11530000
         IKJNAME 'NOLIMIT',ALIAS=('UNLIMITED','ALL')                    11540000
LINESKWD IKJKEYWD DEFAULT='LINES'                                       11550000
         IKJNAME 'LINES',SUBFLD=LINESSF                                 11560000
MSGLKWD  IKJKEYWD DEFAULT='MSGLENGTH'                                   11570000
         IKJNAME 'MSGLENGTH',SUBFLD=MSGLSF                              11580000
HDRKWD   IKJKEYWD DEFAULT='HEADER'                                      11581000
         IKJNAME 'HEADER',ALIAS=('HDR')                                 11582000
         IKJNAME 'NOHEADER',ALIAS=('NOHDR','NHEADER','NHDR')            11583000
PLANSF   IKJSUBF                                                        11590000
PLANOP   IKJIDENT 'PLAN NAME',UPPERCASE,                               X11600000
               FIRST=ALPHA,OTHER=ALPHANUM,MAXLNTH=8,                   X11610000
               PROMPT='PLAN NAME'                                       11620000
SSNMSF   IKJSUBF                                                        11630000
SSNMOP   IKJIDENT 'DB2 SUBSYSTEM NAME',UPPERCASE,                      X11640000
               FIRST=ALPHA,OTHER=ALPHANUM,MAXLNTH=4,                   X11650000
               PROMPT='DB2 SUBSYSTEM NAME'                              11660000
LIMITSF  IKJSUBF                                                        11670000
LIMITOP  IKJIDENT 'SQL RESULT ROW LIMIT',INTEG,                        X11680000
               PROMPT='SQL ROW LIMIT'                                   11690000
LINESSF  IKJSUBF                                                        11700000
LINESOP  IKJIDENT 'NUMBER OF LINES PER PAGES',INTEG,DEFAULT='0'         11710000
MSGLSF   IKJSUBF                                                        11720000
MSGLOP   IKJIDENT 'LENGTH OF ERROR MESSAGES',INTEG,DEFAULT='121',      X11730000
               VALIDCK=VCKMSGL                                          11740000
         IKJENDP                                                        11750000
         EJECT                                                          11762000
*---------------------------------------------------------------------* 11770000
*        VALIDITY CHECKING ROUTINES                                     11780000
*---------------------------------------------------------------------* 11790000
VCKMSGL  DS    0H                                                       11800000
         SAVE  (14,12),,EXECSQL-VCKMSGL                                 11810000
         BALR  10,0                                                     11820000
         USING *,10                                                     11830000
         LM    8,9,0(1)                GET A(PDE), A(USER WORKAREA)     11840000
         USING PDE,8                                                    11850000
         L     3,PDEADDR                                                11860000
         L     3,0(3)                  GET VALUE                        11870000
         C     3,=F'72'                VALUE < 72 ?                     11880000
         BL    VCKRC04                 YES ...                          11890000
         C     3,=F'240'               VALUE > 240 ?                    11900000
         BH    VCKRC04                 YES ...                          11910000
         B     VCKRC00                                                  11920000
         DROP  8,10                                                     11930000
         SPACE 5                                                        11940000
VCKRC00  DS    0H                                                       11950000
*        THE PARAMETER IS VALID. NO ADITIONAL PROCESSING IS             11960000
*        PERFORMED ON THIS PARAMETER BY THE PARSE SERVICE ROUTINE.      11970000
*                                                                       11980000
         BALR  10,0                                                     11990000
         USING *,10                                                     12000000
         LA    15,0                                                     12010000
         B     VCKR                                                     12020000
         SPACE 3                                                        12030000
VCKRC04  DS    0H                                                       12040000
*        THE PARAMETER IS INVALID. THE PARSE SERVICE ROUTINE WRITES     12050000
*        AN ERROR MESSAGE AND PROMPT FOR A VALID PARAMETER.             12060000
*                                                                       12070000
         BALR  10,0                                                     12080000
         USING *,10                                                     12090000
         LA    15,4                                                     12100000
         B     VCKR                                                     12110000
         SPACE 3                                                        12120000
VCKRC08  DS    0H                                                       12130000
*        THE PARAMETER IS INVALID. THE VALIDITY CHECKING ROUTINE        12140000
*        HAS ISSUED AN ERROR MESSAGE; PARS PROMPTS FOR A VALID          12150000
*        PARAMETER.                                                     12160000
*                                                                       12170000
         BALR  10,0                                                     12180000
         USING *,10                                                     12190000
         LA    15,8                                                     12200000
         B     VCKR                                                     12210000
         SPACE 3                                                        12220000
VCKRC12  DS    0H                                                       12230000
*        THE PARAMETER IS INVALID; SYNTAX CHECKING CANNOT CONTINUE.     12240000
*        THE PARSE SERVICE ROUTINE STOPS ALL FURTHER SYNTAX CHECKING    12250000
*        AND RETURNS TO THE CALLING ROUTINE.                            12260000
*                                                                       12270000
         BALR  10,0                                                     12280000
         USING *,10                                                     12290000
         LA    15,12                                                    12300000
         SPACE 3                                                        12310000
VCKR     DS    0H                                                       12320000
         RETURN (14,12),T,RC=(15)      RETURN TO IKJPARS                12330000
         DROP  10                                                       12340000
*                                                                       12350000
         LTORG                                                          12360000
*                                                                       12370000
         SPACE 5                                                        12380000
*---------------------------------------------------------------------* 12390000
*        IKJEFF02 MESSAGE TABLE                                         12400000
*---------------------------------------------------------------------* 12410000
EXECSQLM CSECT                                                          12420000
         PUSH  PRINT                                                    12430000
         PRINT ON,NOGEN                                                 12440000
*                                                                       12450000
 IKJTSMSG ('SQLCAF    Error loading CAF Routine'),                     X12460000
               NCAF                                                     12470000
*                                                                       12480000
 IKJTSMSG ('SQLCAF    CAF Error - Function = ',,'  Return Code = ',,', X12490000
                 Reason Code = ',),                                    X12500000
               BCAF                                                     12510000
*                                                                       12520000
 IKJTSMSG ('SQLSSN    ',,'-',,' ',,'   DATABASE 2  Version ',,'.',,    X12530000
               '.',,' connected, subsystem id=',),                     X12531000
               VSSN                                                     12540000
*                                                                       12550000
 IKJTSMSG ('SQLDDL    ',,' is not a supported SQL DDL statement'),     X12550100
               NDDL                                                     12550200
*                                                                       12550300
 IKJTSMSG ('SQLDML    ',,' is not a supported SQL DML statement'),     X12551000
               NDML                                                     12551100
*                                                                       12551200
 IKJTSMSG ('SQLBAD    Used data type is not supported, type = ',),     X12552000
               SQLT                                                     12553000
*                                                                       12554000
 IKJTSMSG ('SQLCA    ',),                                              X12560000
               SQLC                                                     12570000
*                                                                       12580000
         POP   PRINT                                                    12590000
         EJECT                                                          12600000
*---------------------------------------------------------------------* 12610000
*        DSECTS                                                         12620000
*---------------------------------------------------------------------* 12630000
         DSNDRIB                       DB2 RELEASE INFORMATION BLOCK    12640000
         DSNDDECP                                                       12650000
         DSNXRDI                                                        12660000
*                                                                       12670000
PDE      DSECT   FOR OPERANDS DESCRIBED BY IKJIDENT                     12680000
PDEADDR  DS    A                       A(POSITIONAL PARAMETER)          12690000
PDELEN   DS    H                       L'PARAMETER                      12700000
PDEFLAG  DS    X                       FLAG                             12710000
PRESENT  EQU   X'80'                   THE PARAMETER IS PRESENT         12720000
PDERSVD  DS    X                       RESERVED                         12730000
PDECHAIN DS    A                       LIST CHAIN                       12740000
         ORG   PDECHAIN                                                 12750000
PDERNGA  DS    A                       A(POSITIONAL PARAMETER)          12760000
PDERNGL  DS    H                       L'PARAMETER                      12770000
PDERNGF  DS    X                       FLAG                             12780000
         DS    X                       RESERVED                         12790000
         ORG                                                            12800000
*                                                                       12810000
SQLSTMT  DSECT                                                          12820000
SQL      DS    H,CL1                                                    12830000
*                                                                       12840000
         CVT   DSECT=YES                                                12850000
         IKJTSVT                                                        12860000
         IKJECT                                                         12870000
         IKJIOPL                                                        12880000
         IKJCPPL                                                        12890000
*                                                                       12900000
         TITLE 'INTERCEPT CALLS GENERATED BY THE DB2 PRECOMPILER'       12910000
*---------------------------------------------------------------------* 12920000
*        INTERCEPT CALLS GENERATED BY THE DB2 PRECOMPILER               12930000
*---------------------------------------------------------------------* 12940000
DSNHLI   CSECT                                                          12950000
         SAVE  (14,12)                                                  12960000
         BALR  10,0                    ESTABLISH ADRESSABILITY          12970000
         USING *,10                                                     12980000
*                                                                       12990000
         LA    15,HLISA                CHAIN STANDARD SAVE AREAS        13000000
         ST    13,4(15)                                                 13010000
         ST    15,8(13)                                                 13020000
         LR    13,15                                                    13030000
*                                                                       13040000
         L     15,=V(LIHLI)            GET A(EP(LOADED CAF CODE))       13050000
         L     15,0(15)                                                 13060000
         BALR  14,15                   PERFORM CALL                     13070000
*                                                                       13080000
         L     13,4(13)                RESTORE A(CALLERS SAVE AREA)     13090000
         L     14,12(13)               RESTORE RETURN ADDRESS           13100000
         RETURN (1,12)                 PRESERVE RETURN & REASON CODE    13110000
*                                                                       13120000
HLISA    DS    18A                                                      13130000
         LTORG                                                          13140000
*                                                                       13150000
*                                                                       13160000
EXECSQL  CSECT                                                          13170000
         END   EXECSQL                                                  13180000
