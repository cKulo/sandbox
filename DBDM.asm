DBDM     CSECT                                                          00010000
         USING  DBDM,R11,R12                                            00020000
         SAVE  (14,12),,DBDM.&SYSDATE..&SYSTIME.OEPTV.KULOVITS          00030000
         PRINT NOGEN                                                    00040000
         LR    R11,R15                                                  00050000
         LA    R12,4095(R11)                                            00060000
         LA    R12,1(R12)                                               00070000
         LA    R15,SAVEAREA                                             00080000
         ST    R13,4(R15)                                               00090000
         ST    R15,8(R13)                                               00100000
         LR    R13,R15                                                  00110000
         OPEN  (CNTRL,,DBDLIB,,SYSPRINT,(OUTPUT),REPORT,(OUTPUT))       00120000
*                                                                       00130000
READ     MVC   LINES,=H'99'            SET LINE-COUNTER FOR PAGE EJECT  00140000
         MVI   HAEDRFLG,X'00'          SET TITLE-FLAG                   00150000
         MVI   EBER,X'40'                                               00160000
         MVC   EBER+1(79),EBER                                          00170000
         GET   CNTRL,EBER                                               00180000
         TRT   EBER,TRTTAB                                              00190000
         CLC   0(10,R1),=C'BUILD DBD='                                  00200000
         BE    DBD                                                      00210000
         CLC   0(10,R1),=C'BUILD PSB='                                  00220000
         BNE   WEDRNOCH                                                 00230000
         B     PSB                                                      00240000
*                                                                       00250000
DBD      BC    0,READ                                                   00260000
DBDMOVE  BAL   R4,BLANKOUT                                              00270000
         MVC   MEMBER,0(R3)                                             00280000
         CLC   MEMBER,=C'ALL     '                                      00290000
         BE    DBDALL                                                   00300000
         BAL   R4,BLDL                                                  00310000
         BAL   R4,LOAD                                                  00320000
         BAL   R4,SAVEPTR                                               00330000
         BAL   R4,INITITLE                                              00340000
         BAL   R4,DSDESC1                                               00350000
         BAL   R4,DELETE                                                00360000
         B     READ                                                     00370000
*                                                                       00380000
PSB      EQU   *                                                        00390000
DBDALL   EQU   *                                                        00400000
WEDRNOCH EQU   *                                                        00410000
         B     READ                                                     00420000
ENDSYSIN EQU   *                                                        00430000
         CLOSE (CNTRL)                                                  00440000
         L     R13,SAVEAREA+4                                           00450000
         RETURN (14,12),RC=0                                            00460000
*                                                                       00470000
         EJECT                                                          00480000
BLANKOUT DS    0H                                                       00490000
         LA    R1,10(R1)                                                00500000
         LA    R2,8                                                     00510000
         LR    R3,R1                                                    00520000
LOOP     CLI   0(R1),X'40'                                              00530000
         BE    BLANK                                                    00540000
         LA    R1,1(R1)                                                 00550000
         BCT   R2,LOOP                                                  00560000
BLANK    MVC   0(8,R1),HEX40                                            00570000
         MVI   ERRORMSG,X'40'                                           00580000
         MVC   ERRORMSG+1(131),ERRORMSG                                 00590000
         BR    R4                                                       00600000
         SPACE 3                                                        00610000
SAVEPTR  DS    0H                                                       00620000
         USING DBDDSECT,R10                                             00630000
         L     R10,ENTRYPNT                                             00640000
         MVC   PTRPREF,APREFIX                                          00650000
         MVC   PTRSEG,ASEGTAB                                           00660000
         MVC   PTRFLD,AFLDTAB                                           00670000
         MVC   PTRLCH,ALCHILD                                           00680000
         MVC   PTREXT,AEXTDBD                                           00690000
         MVC   PTRSOR,ASORTAB                                           00700000
         MVC   PTRRMV,ARMVTAB                                           00710000
         MVC   PTRIND,AINDXTAB                                          00720000
         DROP  R10                                                      00730000
         BR    R4                                                       00740000
*                                                                       00750000
         EJECT                                                          00760000
BLDL     DS    0H                                                       00770000
         BLDL  DBDLIB,BLDLLIST                                          00780000
         B     *+4(R15)                                                 00790000
         B     SUCCESS                                                  00800000
         B     FAILED                                                   00810000
         B     PERMNENT                                                 00820000
         B     INSUFF                                                   00830000
FAILED   MVC   BLDL04+23(8),MEMBER                                      00840000
         MVC   ERRORMSG(31),BLDL04                                      00850000
         PUT   SYSPRINT,SYSABER                                         00860000
         B     READ                                                     00870000
PERMNENT MVC   ERRORMSG(34),BLDL08                                      00880000
         B     RET                                                      00890000
INSUFF   MVC   ERRORMSG(42),BLDL12                                      00900000
RET      PUT   SYSPRINT,SYSABER                                         00910000
         L     R13,SAVEAREA+4                                           00920000
         RETURN (14,12),RC=(15)                                         00930000
SUCCESS  BR    R4                                                       00940000
*                                                                       00950000
         SPACE 3                                                        00960000
LOAD     DS    0H                                                       00970000
         LOAD  DE=MEMBER,DCB=DBDLIB                                     00980000
         ST    R0,ENTRYPNT                                              00990000
         LA    R1,0(R1)                                                 01000000
         SLL   R1,4                                                     01010000
         CVD   R1,DOUBLE                                                01020000
         OI    DOUBLE+7,X'0F'                                           01030000
         UNPK  ENTRYLNG(8),DOUBLE+5(3)                                  01040000
         BR    R4                                                       01050000
         SPACE 3                                                        01060000
DELETE   DS    0H                                                       01070000
         DELETE DE=MEMBER                                               01080000
         BR    R4                                                       01090000
*                                                                       01100000
         EJECT                                                          01110000
INITITLE DS    0H                                                       01120000
         USING PREFIX,R10                                               01130000
         L     R10,PTRPREF                                              01140000
         MVC   TITNAME,PREDBDNM                                         01150000
ACC01    CLI   PREACCES,PREPROT                                         01160000
         BNE   ACC02                                                    01170000
         MVC   TITACCES,=CL20'IDX SYS DATA PROT'                        01180000
         B     GETIME                                                   01190000
ACC02    CLI   PREACCES,PREH1                                           01200000
         BNE   ACC03                                                    01210000
         MVC   TITACCES,=CL20'HISAM ISAM/SINGL DSG'                     01220000
         B     GETIME                                                   01230000
ACC03    CLI   PREACCES,PREH2                                           01240000
         BNE   ACC04                                                    01250000
         MVC   TITACCES,=CL20'HISAM ISAM/MULTI DSG'                     01260000
         B     GETIME                                                   01270000
ACC04    CLI   PREACCES,PRESS                                           01280000
         BNE   ACC05                                                    01290000
         MVC   TITACCES,=CL20'SHSAM'                                    01300000
         B     GETIME                                                   01310000
ACC05    CLI   PREACCES,PREHS                                           01320000
         BNE   ACC06                                                    01330000
         MVC   TITACCES,=CL20'HSAM'                                     01340000
         B     GETIME                                                   01350000
ACC06    CLI   PREACCES,PREHD                                           01360000
         BNE   ACC07                                                    01370000
         MVC   TITACCES,=CL20'HDAM OSAM'                                01380000
         MVI   HDAMFLG,X'10'                                            01390000
         B     GETIME                                                   01400000
ACC07    CLI   PREACCES,PREHI                                           01410000
         BNE   ACC08                                                    01420000
         MVC   TITACCES,=CL20'HIDAM OSAM'                               01430000
         B     GETIME                                                   01440000
ACC08    CLI   PREACCES,PRENDX                                          01450000
         BNE   ACC09                                                    01460000
         MVC   TITACCES,=CL20'INDEX ISAM'                               01470000
         B     GETIME                                                   01480000
ACC09    CLI   PREACCES,PREVH1                                          01490000
         BNE   ACC10                                                    01500000
         MVC   TITACCES,=CL20'HISAM VSAM'                               01510000
         B     GETIME                                                   01520000
ACC10    CLI   PREACCES,PREGSAM                                         01530000
         BNE   ACC11                                                    01540000
         MVC   TITACCES,=CL20'GSAM'                                     01550000
         B     GETIME                                                   01560000
ACC11    CLI   PREACCES,PREVH1SS                                        01570000
         BNE   ACC12                                                    01580000
         MVC   TITACCES,=CL20'SHISAM'                                   01590000
         B     GETIME                                                   01600000
ACC12    CLI   PREACCES,PREVINSS                                        01610000
         BNE   ACC13                                                    01620000
         MVC   TITACCES,=CL20'INDEX VSAM/KSDS'                          01630000
         B     GETIME                                                   01640000
ACC13    CLI   PREACCES,PREVHD                                          01650000
         BNE   ACC14                                                    01660000
         MVC   TITACCES,=CL20'HDAM VSAM'                                01670000
         MVI   HDAMFLG,X'10'                                            01680000
         B     GETIME                                                   01690000
ACC14    CLI   PREACCES,PREVHI                                          01700000
         BNE   ACC15                                                    01710000
         MVC   TITACCES,=CL20'HIDAM VSAM'                               01720000
         B     GETIME                                                   01730000
ACC15    CLI   PREACCES,PREVNDX                                         01740000
         BNE   ACC16                                                    01750000
         MVC   TITACCES,=CL20'INDEX VSAM/KSDS+ESDS'                     01760000
         B     GETIME                                                   01770000
ACC16    CLI   PREACCES,PREMSDB                                         01780000
         BNE   ACC17                                                    01790000
         MVC   TITACCES,=CL20'MSDB'                                     01800000
         B     GETIME                                                   01810000
ACC17    CLI   PREACCES,PREDEDB                                         01820000
         MVC   TITACCES,=CL20'DEDB'                                     01830000
GETIME   TIME                                                           01840000
GETNOP   NOP   GETRET                                                   01850000
         ST    0,WORD        R0=TIME (HHMMSSTH)  R1=DATE (00YYDDDF)     01860000
         MVO   HH,WORD(1)                                               01870000
         UNPK  HH,HH                                                    01880000
         MVO   MM,WORD+1(1)                                             01890000
         UNPK  MM,MM                                                    01900000
         MVO   SS,WORD+2(1)                                             01910000
         UNPK  SS,SS                                                    01920000
         ST    1,WORD                                                   01930000
         UNPK  DAY(3),WORD+2(2)                                         01940000
         MVO   YEAR,WORD+1(1)                                           01950000
         UNPK  YEAR,YEAR                                                01960000
         OI    GETNOP+1,X'F0'                                           01970000
GETRET   BR    R4                                                       01980000
*                                                                       01990000
         EJECT                                                          02000000
DSDESC1  DS    0H                                                       02010000
         XR    R0,R0                                                    02020000
INITLEV  LH    R0,PRENOLEV                                              02030000
         CVD   R0,DOUBLE                                                02040000
         MVC   DATLEV,MF##S                                             02050000
         ED    DATLEV,DOUBLE+6                                          02060000
INITSEG  LH    R0,PRENOSEG                                              02070000
         CVD   R0,DOUBLE                                                02080000
         MVC   DATSEGM,MF##S                                            02090000
         ED    DATSEGM,DOUBLE+6                                         02100000
INITDSG  XR    R0,R0                                                    02110000
         IC    R0,PRENODSG                                              02120000
         CVD   R0,DOUBLE                                                02130000
         MVC   DATDSG,MF##S                                             02140000
         ED    DATDSG,DOUBLE+6                                          02150000
*                                                                       02160000
         LA    R3,DATDESC1                                              02170000
         BAL   R2,PRINT                                                 02180000
         SPACE  5                                                       02190000
DSDESC2  CLI   HDAMFLG,X'10'                                            02200000
         BE    INITRNAM                                                 02210000
         MVI   HDAMFLG,X'00'                                            02220000
         B     DSDESC3                                                  02230000
INITRNAM MVC   DATRANDM,PRERNDM                                         02240000
INITRAPS LH    R0,PREAP                                                 02250000
         CVD   R0,DOUBLE                                                02260000
         MVC   DATRAPS,MF##S                                            02270000
         ED    DATRAPS,DOUBLE+6                                         02280000
INITRBN  L     R0,DBDPFRBN                                              02290000
         CVD   R0,DOUBLE                                                02300000
         MVC   DATRBN,MF8#S                                             02310000
         ED    DATRBN,DOUBLE+3                                          02320000
INITBYTS L     R0,DBDPFBYT                                              02330000
         CVD   R0,DOUBLE                                                02340000
         MVC   DATBYTES,MF8#S                                           02350000
         ED    DATBYTES,DOUBLE+3                                        02360000
         MVI   HDAMFLG,X'00'                                            02370000
*                                                                       02380000
         LA    R3,DATDESC2                                              02390000
         BAL   R2,PRINT                                                 02400000
         EJECT                                                          02410000
DSDESC3  XR    R7,R7                                                    02420000
         IC    R7,PRENODSG                                              02430000
         LA    R9,PREDD1                                                02440000
         USING DMAN,R9                                                  02450000
DMNLOOP  MVC   DATDDNPR,DMNDD1                                          02460000
         MVC   DATDEV,DMNDEV1                                           02470000
INITDSID XR    R3,R3                                                    02480000
         IC    R3,DMNID                                                 02490000
         CVD   R3,DOUBLE                                                02500000
         MVC   CHARL4,MF###                                             02510000
         ED    CHARL4,DOUBLE+6                                          02520000
         MVC   DATDSG#(2),CHARL4+2                                      02530000
INITDSIF MVC   DSTRT,DMNID                                              02540000
         TR    DSTRT,DSIDTAB                                            02550000
         MVC   DATDSID,DSTRT                                            02560000
INITSEG# XR    R3,R3                                                    02570000
         IC    R3,DMNNSGA                                               02580000
         CVD   R3,DOUBLE                                                02590000
         MVC   DATSEG#,MF###                                            02600000
         ED    DATSEG#,DOUBLE+6                                         02610000
INITLREC LH    R3,DMNLRECL                                              02620000
         CVD   R3,DOUBLE                                                02630000
         MVC   DATLRECL,MF######                                        02640000
         ED    DATLRECL,DOUBLE+5                                        02650000
INITBLKS LH    R3,DMNBLKSZ                                              02660000
         CVD   R3,DOUBLE                                                02670000
         MVC   DATBLKSZ,MF######                                        02680000
         ED    DATBLKSZ,DOUBLE+5                                        02690000
INITLSL  LH    R3,DMNLSL                                                02700000
         CVD   R3,DOUBLE                                                02710000
         MVC   DATMAXL,MF######                                         02720000
         ED    DATMAXL,DOUBLE+5                                         02730000
INITSSL  LH    R3,DMNSSL                                                02740000
         CVD   R3,DOUBLE                                                02750000
         MVC   DATMINL,MF######                                         02760000
         ED    DATMINL,DOUBLE+5                                         02770000
INITLKL  LH    R3,DMNLKL                                                02780000
         CVD   R3,DOUBLE                                                02790000
         MVC   DATMAXK,MF###                                            02800000
         ED    DATMAXK,DOUBLE+6                                         02810000
INITSKL  LH    R3,DMNSKL                                                02820000
         CVD   R3,DOUBLE                                                02830000
         MVC   DATMINK,MF###                                            02840000
         ED    DATMINK,DOUBLE+6                                         02850000
INITOVFL CLI   DMNDD2,X'40'                                             02860000
         BNE   OVFLW                                                    02870000
         MVI   DATDESC4+1,X'40'                                         02880000
         MVC   DATDESC4+2(78),DATDESC4+1                                02890000
         B     DESCPRNT                                                 02900000
OVFLW    MVC   DATDDNOF,DMNDD2                                          02910000
INITOLRC LH    R3,DMNOLREC                                              02920000
         CVD   R3,DOUBLE                                                02930000
         MVC   DATLRECO,MF######                                        02940000
         ED    DATLRECO,DOUBLE+5                                        02950000
INITOBLK LH    R3,DMNOBLKS                                              02960000
         CVD   R3,DOUBLE                                                02970000
         MVC   DATBLKSO,MF######                                        02980000
         ED    DATBLKSO,DOUBLE+5                                        02990000
         MVC   DATTEXTO,=CL26'  OSAM  DS LOG. RCD. LEN='                03000000
         MVC   DATTEXTB,=CL13', BLOCKSIZE='                             03010000
*                                                                       03020000
DESCPRNT LA    R3,DATDESC3                                              03030000
         BAL   R2,PRINT                                                 03040000
         LA    R3,DATDESC4                                              03050000
         BAL   R2,PRINT                                                 03060000
         LA    R9,DMANSZE(R9)                                           03070000
         BCT   R7,DMNLOOP                                               03080000
         MVI   HAEDRFLG,X'10'                                           03090000
         LH    R1,LINES                                                 03100000
         LA    R1,7(R1)                                                 03110000
         CH    R1,MAXLINES                                              03120000
         BH    NEXTPAGE                                                 03130000
         LA    R3,SEGHAED1                                              03140000
         BAL   R2,PRINT                                                 03150000
         LA    R3,SEGHAED2                                              03160000
         BAL   R2,PRINT                                                 03170000
         LA    R3,SEGHAED3                                              03180000
         BAL   R2,PRINT                                                 03190000
         B     SEGMDESC                                                 03200000
NEXTPAGE MVC   LINES,=H'99'                                             03210000
         SPACE 2                                                        03220000
         BCT   R7,DMNLOOP                                               03230000
         EJECT                                                          03240000
SEGMDESC XR    R7,R7                                                    03250000
         LH    R7,PRENOSEG                                              03260000
         L     R9,PTRSEG                                                03270000
         USING SEGTAB,R9                                                03280000
SEGLOOP  EQU   *                                                        03290000
SEG01    MVC   SEGMNAME,SEGSEGNM                                        03300000
SEG02    MVC   DSTRT,SEGDSNO                                            03310000
         TR    DSTRT,DSIDTAB                                            03320000
         MVC   SEGMDSID,DSTRT                                           03330000
SEG03    XR    R3,R3                                                    03340000
         IC    R3,SEGPHYCD                                              03350000
         CVD   R3,DOUBLE                                                03360000
         MVC   SEGMCODE,MF###                                           03370000
         ED    SEGMCODE,DOUBLE+6                                        03380000
SEG04    IC    R3,SEGLEVEL                                              03390000
         CVD   R3,DOUBLE                                                03400000
         MVC   SEGMLEVL,MF###                                           03410000
         ED    SEGMLEVL,DOUBLE+6                                        03420000
SEG05    IC    R3,SEGPARPC                                              03430000
         CVD   R3,DOUBLE                                                03440000
         MVC   SEGMPRNT,MF###                                           03450000
         ED    SEGMPRNT,DOUBLE+6                                        03460000
SEG06    MVC   SEGMLENT,=C'D'                                           03470000
         LH    R3,SEGLENG                                               03480000
         CVD   R3,DOUBLE                                                03490000
         MVC   SEGMLENG,MF#####                                         03500000
         ED    SEGMLENG,DOUBLE+5                                        03510000
SEG07    L     R3,SEGFREQ                                               03520000
         XR    R2,R2                                                    03530000
         LA    R1,100                                                   03540000
         DR    R2,R1                                                    03550000
         CVD   R3,DOUBLE                                                03560000
         MVC   CHARL8,MF7#                                              03570000
         ED    CHARL8,DOUBLE+4                                          03580000
         MVC   SEGMFREQ,CHARL8+2                                        03590000
         MVI   SEGMCTR,C'.'                                             03600000
COUNTER  TM    SEGFLG1,CTR                                              03610000
         BNO   TESTPYHI                                                 03620000
         MVI   SEGMCTR,C'X'                                             03630000
TESTPYHI MVI   SEGMHFWD,C'.'                                            03640000
         MVI   SEGMHBKD,C'.'                                            03650000
         MVI   SEGMPTF,C'.'                                             03660000
         MVI   SEGMPTB,C'.'                                             03670000
         TM    SEGFLG1,HIERPTR                                          03680000
         BNO   PHYSICAL                                                 03690000
HIERARCH TM    SEGFLG1,BKD                                              03700000
         BNO   HIERFWD                                                  03710000
         MVI   SEGMHBKD,C'X'                                            03720000
HIERFWD  MVI   SEGMHFWD,C'X'                                            03730000
         B     PHYSPRNT                                                 03740000
PHYSICAL TM    SEGFLG1,FWD                                              03750000
         BNO   PHYSBKD                                                  03760000
         MVI   SEGMPTF,C'X'                                             03770000
PHYSBKD  TM    SEGFLG1,BKD                                              03780000
         BNO   PHYSPRNT                                                 03790000
         MVI   SEGMPTF,C'X'                                             03800000
PHYSPRNT CLI   SEGFLG1,PP                                               03810000
         BNE   PTRLTF1                                                  03820000
         MVI   SEGMPP,C'X'                                              03830000
         B     PTRLTF2                                                  03840000
PTRLTF1  MVI   SEGMPP,C'.'                                              03850000
PTRLTF2  CLI   SEGFLG1,LTF                                              03860000
         BNE   PTRLTB1                                                  03870000
         MVI   SEGMLTF,C'X'                                             03880000
         B     PTRLTB2                                                  03890000
PTRLTB1  MVI   SEGMLTF,C'.'                                             03900000
PTRLTB2  CLI   SEGFLG1,LTB                                              03910000
         BNE   PTRLP1                                                   03920000
         MVI   SEGMLTB,C'X'                                             03930000
         B     PTRLP2                                                   03940000
PTRLP1   MVI   SEGMLTB,C'.'                                             03950000
PTRLP2   CLI   SEGFLG1,LP                                               03960000
         BNE   BLNKLP                                                   03970000
         MVI   SEGMLP,C'X'                                              03980000
         B     BLNKRULE                                                 03990000
BLNKLP   MVI   SEGMLP,C'.'                                              04000000
BLNKRULE MVC   SEGMRULI(5),=C'     '                                    04010000
LISRT    TM    SEGFLG2,LOGISRT                                          04020000
         BNO   PISRT                                                    04030000
         MVI   SEGMRULI,C'L'                                            04040000
         B     LDLET                                                    04050000
PISRT    TM    SEGFLG2,PHYISRT                                          04060000
         BNO   VISRT                                                    04070000
         MVI   SEGMRULI,C'P'                                            04080000
         B     LDLET                                                    04090000
VISRT    TM    SEGFLG2,VIRISRT                                          04100000
         BNO   NISRT                                                    04110000
         MVI   SEGMRULI,C'V'                                            04120000
         B     LDLET                                                    04130000
NISRT    MVI   SEGMRULI,C' '                                            04140000
LDLET    TM    SEGFLG2,LOGDLET                                          04150000
         BNO   PDLET                                                    04160000
         MVI   SEGMRULD,C'L'                                            04170000
         B     LREPL                                                    04180000
PDLET    TM    SEGFLG2,PHYDLET                                          04190000
         BNO   VDLET                                                    04200000
         MVI   SEGMRULD,C'P'                                            04210000
         B     LREPL                                                    04220000
VDLET    TM    SEGFLG2,VIRDLET                                          04230000
         BNO   NDLET                                                    04240000
         MVI   SEGMRULD,C'V'                                            04250000
         B     LREPL                                                    04260000
NDLET    MVI   SEGMRULD,C' '                                            04270000
LREPL    TM    SEGFLG2,LOGRPL                                           04280000
         BNO   PREPL                                                    04290000
         MVI   SEGMRULR,C'L'                                            04300000
         B     INSRTH                                                   04310000
PREPL    TM    SEGFLG2,PHYRPL                                           04320000
         BNO   VREPL                                                    04330000
         MVI   SEGMRULR,C'P'                                            04340000
         B     INSRTH                                                   04350000
VREPL    TM    SEGFLG2,VIRRPL                                           04360000
         BNO   NREPL                                                    04370000
         MVI   SEGMRULR,C'V'                                            04380000
         B     INSRTH                                                   04390000
NREPL    MVI   SEGMRULR,C' '                                            04400000
INSRTH   TM    SEGFLG2,ISRTH                                            04410000
         BNO   INSRTL                                                   04420000
         MVC   SEGMNSQI,=C'HERE '                                       04430000
         B     SEG08                                                    04440000
INSRTL   TM    SEGFLG2,ISRTL                                            04450000
         BNO   INSRTF                                                   04460000
         MVC   SEGMNSQI,=C'LAST '                                       04470000
         B     SEG08                                                    04480000
INSRTF   MVC   SEGMNSQI,=C'FIRST'                                       04490000
SEG08    CLI   SEGPACOP,SEGTYPVL                                        04500000
         BNE   FIXLEN                                                   04510000
         MVC   SEGMLTYP,=C'VAR LEN'                                     04520000
         XR    R3,R3                                                    04530000
         LH    R3,SEGLENGV                                              04540000
         CVD   R3,DOUBLE                                                04550000
         MVC   SEGMMINL,MF#####                                         04560000
         ED    SEGMMINL,DOUBLE+5                                        04570000
         MVC   SEGMMINT,=C'-MIN L'                                      04580000
FIXLEN   MVC   SEGMLTYP,=C'FIX LEN'                                     04590000
         MVI   SEGMMINL,X'40'                                           04600000
         MVC   SEGMMINL+1(11),SEGMMINL                                  04610000
SEG09    CLI   SEGPACOP,SEGCPRT                                         04620000
         BNE   NOCOMP                                                   04630000
         MVC   SEGMCOMP,=C'CMPRS RTNE-'                                 04640000
         MVC   SEGMCPNM,SEGMCPNM                                        04650000
         B     SEG10                                                    04660000
NOCOMP   MVI   SEGMCOMP,X'40'                                           04670000
         MVC   SEGMCOMP+1(18),SEGMCOMP                                  04680000
SEG10    EQU   *                                                        04690000
SEG201   MVC   SEGDESC2+1(132),SEGDESC2                                 04700000
         MVI   SEGDESC2+23,C'P'                                         04710000
         XR    R3,R3                                                    04720000
         LH    R3,DBDSPFSZ                                              04730000
         CVD   R3,DOUBLE                                                04740000
         MVC   SEGDESC2+24(6),MF#####                                   04750000
         ED    SEGDESC2+24(6),DOUBLE+5                                  04760000
         SPACE 3                                                        04770000
SEGPRINT LH    R3,LINES                                                 04780000
         LA    R3,3(R3)                                                 04790000
         CH    R3,MAXLINES                                              04800000
         BL    SEGPR                                                    04810000
         MVC   LINES,=H'99'                                             04820000
SEGPR    LA    R3,SEGDESC1                                              04830000
         BAL   R2,PRINT                                                 04840000
         LA    R3,SEGDESC2                                              04850000
         BAL   R2,PRINT                                                 04860000
         MVC   SEGDESC2+1(132),SEGDESC2                                 04870000
         EJECT                                                          04880000
SORCDESC TM    SEGFLG3,SEGPRDT                                          04890000
         BNO   LCHLDESC                                                 04900000
         XR    R6,R6                                                    04910000
         LH    R6,DBDSSN                                                04920000
         LTR   R6,R6                                                    04930000
         BZ    LCHLDESC                                                 04940000
         XR    R2,R2                                                    04950000
         LH    R2,DBDSSOFF                                              04960000
         L     R5,PTRSOR                                                04970000
         LA    R5,0(R2,R5)                                              04980000
         USING DBDSORTB,R5                                              04990000
SORCLOOP MVC   FLDSGNMS,DBDSORNM                                        05000000
         MVC   FLDSGNMP,DBDSORNM                                        05010000
SENSKEY  TM    DBDSSFLG,DBDSSK                                          05020000
         BNO   SENSPATH                                                 05030000
         MVC   FLDLCTY,=C'KEY '                                         05040000
         B     SORDBNM                                                  05050000
SENSPATH TM    DBDSSFLG,DBDSSP                                          05060000
         BNO   SENSDATA                                                 05070000
         MVC   FLDLCTY,=C'PATH'                                         05080000
         B     SORDBNM                                                  05090000
SENSDATA TM    DBDSSFLG,DBDSSD                                          05100000
         BNO   SENSBLK                                                  05110000
         MVC   FLDLCTY,=C'DATA'                                         05120000
         B     SORDBNM                                                  05130000
SENSBLK  MVC   FLDLCTY,=C'    '                                         05140000
SORDBNM  L     R2,DBDSSDBO                                              05150000
         L     R3,PTREXT                                                05160000
         LA    R3,0(R2,R3)                                              05170000
         USING EXTDBD,R3                                                05180000
         MVC   FLDDBNMS,EXTDBNM                                         05190000
         MVC   FLDDBNMP,EXTDBNM                                         05200000
         DROP  R3                                                       05210000
         SPACE 2                                                        05220000
         MVC   FLDDESCT,FLDPR                                           05230000
         LA    R3,FLDDESC                                               05240000
         BAL   R2,PRINT                                                 05250000
         MVC   FLDDESCT,FLDSRC                                          05260000
         LA    R3,FLDDESC                                               05270000
         BAL   R2,PRINT                                                 05280000
         SPACE 2                                                        05290000
         LA    R5,DBDSORSZ(R5)                                          05300000
         BCT   R6,SORCLOOP                                              05310000
         EJECT                                                          05320000
LCHLDESC EQU   *                                                        05330000
         DROP  R5                                                       05340000
         XR    R6,R6                                                    05350000
         IC    R6,SEGNOLCH                                              05360000
         LTR   R6,R6                                                    05370000
         BZ    FIELDESC                                                 05380000
         L     R8,PTRLCH                                                05390000
         L     R2,SEGLCHLD                                              05400000
         LA    R8,0(R2,R8)                                              05410000
         USING LCHILD,R8                                                05420000
LCHLOOP  EQU   *                                                        05430000
LCHDESC  MVC   FLDSGNML,LCHSEGNM                                        05440000
         TM    LCHCODE,TSGTAB                                           05450000
         BNO   EXTDBENT                                                 05460000
         MVC   FLDDBNML,TITNAME                                         05470000
         B     LCHISRTH                                                 05480000
EXTDBENT L     R2,PTREXT                                                05490000
         L     R1,LCHEDBD                                               05500000
         LA    R2,0(R1,R2)                                              05510000
         USING EXTDBD,R2                                                05520000
         MVC   FLDDBNML,EXTDBNM                                         05530000
LCHISRTH TM    LCHCODE,ISRTH                                            05540000
         BNO   LCHISRTF                                                 05550000
         MVC   FLDRULES,=C'HERE '                                       05560000
         B     LPARENT                                                  05570000
LCHISRTF TM    LCHCODE,ISRTF                                            05580000
         BNO   LCHISRTL                                                 05590000
         MVC   FLDRULES,=C'FIRST'                                       05600000
         B     LPARENT                                                  05610000
LCHISRTL TM    LCHCODE,ISRTL                                            05620000
         BNO   LCHRULBL                                                 05630000
         MVC   FLDRULES,=C'LAST '                                       05640000
         B     LPARENT                                                  05650000
LCHRULBL MVC   FLDRULES,=C'     '                                       05660000
LPARENT  TM    LSTLCH,LCHLP                                             05670000
         BNO   LOGCHILD                                                 05680000
         MVC   FLDLCHTY,=C'*LP**'                                       05690000
         TM    LSTLCH,LCHTKPH                                           05700000
         BNO   LPCKVIRT                                                 05710000
         MVC   FLDPTRTY,=C'PHYS'                                        05720000
         B     LCHINDX                                                  05730000
LPCKVIRT MVC   FLDPTRTY,=C'VIRT'                                        05740000
LOGCHILD MVC   FLDLCHTY,=C'*LC**'                                       05750000
LCHINDX  TM    LSTLCH,LCHNDX                                            05760000
         BNO   LCHSNGL                                                  05770000
         MVC   FLDPTRTY,=C'INDX'                                        05780000
         B     LCHPRINT                                                 05790000
LCHSNGL  TM    LSTLCH,LCHLCF                                            05800000
         BNO   LCHDBLE                                                  05810000
         MVC   FLDPTRTY,=C'SNGL'                                        05820000
         B     LCHPRINT                                                 05830000
LCHDBLE  TM    LSTLCH,LCHLCB                                            05840000
         BNO   LCHPTRBL                                                 05850000
         MVC   FLDPTRTY,=C'DBLE'                                        05860000
         B     LCHPRINT                                                 05870000
LCHPTRBL MVC   FLDPTRTY,=C'    '                                        05880000
         SPACE 2                                                        05890000
LCHPRINT MVC   FLDDESCT,FLDLC                                           05900000
         LA    R3,FLDDESC                                               05910000
         BAL   R2,PRINT                                                 05920000
         SPACE  3                                                       05930000
         LA    R8,LCHSZE(R8)                                            05940000
         BCT   R6,LCHLOOP                                               05950000
         SPACE 3                                                        05960000
FIELDESC EQU   *                                                        05970000
         DROP  R8                                                       05980000
         XR    R6,R6                                                    05990000
         IC    R6,SEGNOFLD                                              06000000
         LTR   R6,R6                                                    06010000
         BZ    SEGBUMP                                                  06020000
         L     R2,SEGFLDTB                                              06030000
         L     R8,PTRFLD                                                06040000
         LA    R8,0(R2,R8)                                              06050000
         USING FLDTAB,R8                                                06060000
FLDLOOP  EQU   *                                                        06070000
         MVC   FLDNAME1,FLDNAME                                         06080000
         XR    R1,R1                                                    06090000
         IC    R1,FLDLEN                                                06100000
         LA    R1,1(R1)                                                 06110000
         CVD   R1,DOUBLE                                                06120000
         MVC   FLDLENGT,MF###                                           06130000
         ED    FLDLENGT,DOUBLE+6                                        06140000
         LH    R1,FLDSTART                                              06150000
         LA    R1,1(R1)                                                 06160000
         CVD   R1,DOUBLE                                                06170000
         MVC   FLDSTRT,MF###                                            06180000
         ED    FLDSTRT,DOUBLE+6                                         06190000
FLDCHAR  TM    FLDFLAG,FLDC                                             06200000
         BNO   FLDBINF                                                  06210000
         MVC   FLDFORM,=CL11'CHARACTER'                                 06220000
         B     FLDSEQ                                                   06230000
FLDBINF  TM    FLDFLAG,FLDF                                             06240000
         BNO   FLDBINH                                                  06250000
         MVC   FLDFORM,=CL11'BINARY FULL'                               06260000
         B     FLDSEQ                                                   06270000
FLDBINH  TM    FLDFLAG,FLDH                                             06280000
         BNO   FLDHEX                                                   06290000
         MVC   FLDFORM,=CL11'BINARY HALF'                               06300000
         B     FLDSEQ                                                   06310000
FLDHEX   TM    FLDFLAG,FLDX                                             06320000
         BNO   FLDPACD                                                  06330000
         MVC   FLDFORM,=CL11'HEXADECIMAL'                               06340000
         B     FLDSEQ                                                   06350000
FLDPACD  TM    FLDFLAG,FLDP                                             06360000
         BNO   FLDSEQ                                                   06370000
         MVC   FLDFORM,=CL11'PACKED'                                    06380000
FLDSEQ   TM    FLDFLAG,KEYFLD                                           06390000
         BNO   FLDKEYBL                                                 06400000
         TM    FLDFLAG,FLDMSEQ                                          06410000
         BNO   FLDUNIQE                                                 06420000
         MVC   FLDKEYT,=C'SEQ,MULTIPLE'                                 06430000
         B     FLDPRINT                                                 06440000
FLDUNIQE MVC   FLDKEYT,=C'SEQ,UNIQUE  '                                 06450000
         B     FLDPRINT                                                 06460000
FLDKEYBL MVC   FLDKEYT,=CL11' '                                         06470000
         SPACE 2                                                        06480000
FLDPRINT MVC   FLDDESCT,FLDFLD                                          06490000
         LA    R3,FLDDESC                                               06500000
         BAL   R2,PRINT                                                 06510000
         SPACE 2                                                        06520000
FLDLP    LA    R8,FLDSZE(R8)                                            06530000
         BCT   R6,FLDLOOP                                               06540000
         SPACE 3                                                        06550000
SEGBUMP  LA    R9,SEGSZE(R9)                                            06560000
         BCT   R7,SEGLOOP                                               06570000
         BR    R4                                                       06580000
         EJECT                                                          06590000
PRINT    DS    0H                                                       06600000
         LH    R1,LINES                                                 06610000
         CH    R1,MAXLINES                                              06620000
         BNH   VORSCHUB                                                 06630000
PRINTITL PUT   REPORT,TITLE                                             06640000
         LA    R1,1                                                     06650000
         CLI   HAEDRFLG,X'10'                                           06660000
         BNE   VORSCHUB                                                 06670000
         PUT   REPORT,SEGHAED1                                          06680000
         PUT   REPORT,SEGHAED2                                          06690000
         PUT   REPORT,SEGHAED3                                          06700000
         LA    R1,6                                                     06710000
VORSCHUB CLI   0(R3),C' '                                               06720000
         BNE   VORSCH1                                                  06730000
         LA    R1,1(R1)                                                 06740000
         B     PR                                                       06750000
VORSCH1  CLI   0(R3),C'0'                                               06760000
         BNE   VORSCH2                                                  06770000
         LA    R1,2(R1)                                                 06780000
         B     PR                                                       06790000
VORSCH2  CLI   0(R3),C'-'                                               06800000
         BNE   VORSCH3                                                  06810000
         LA    R1,3(R1)                                                 06820000
         B     PR                                                       06830000
VORSCH3  CLI   0(R3),C'+'                                               06840000
         BE    PR                                                       06850000
WRONGASA L     R13,SAVEAREA+4                                           06860000
         RETURN (14,12),RC=2000                                         06870000
PR       STH   R1,LINES                                                 06880000
         LA    R1,REPORT                                                06890000
         LR    R0,R3                                                    06900000
         PUT   (1),(0)                 R1 ==> DCB, R0 ==> AREA          06910000
         BR    R2                                                       06920000
*                                                                       06930000
         EJECT                                                          06940000
*********************************************************************** 06950000
*                                                                     * 06960000
*********************************************************************** 06970000
BLDLLIST DS    0F                                                       06980000
         DC    H'1'                                                     06990000
         DC    H'60'                                                    07000000
MEMBER   DC    CL8'        '                                            07010000
         DC    52C' '                                                   07020000
         SPACE 3                                                        07030000
TRTTAB   DS    0CL256                                                   07040000
         DC    123X'00'                                                 07050000
         DC    CL2'#õ'                                                  07060000
         DC    X'00'                                                    07070000
         DC    C'='                                                     07080000
         DC    2X'00'                                                   07090000
         DC    CL9'ABCDEFGHI'                                           07100000
         DC    7X'00'                                                   07110000
         DC    CL9'JKLMNOPQR'                                           07120000
         DC    8X'00'                                                   07130000
         DC    CL8'STUVWXVZ'                                            07140000
         DC    23X'00'                                                  07150000
         DC    CL9'ABCDEFGHI'                                           07160000
         DC    7X'00'                                                   07170000
         DC    CL9'JKLMNOPQR'                                           07180000
         DC    8X'00'                                                   07190000
         DC    CL8'STUVWXVZ'                                            07200000
         DC    6X'00'                                                   07210000
         DC    CL10'0123456789'                                         07220000
         DC    6X'00'                                                   07230000
         SPACE 3                                                        07240000
DSIDTAB  DS    0CL256                                                   07250000
         DC    X'00'                                                    07260000
         DC    X'5C4E7E506C7B7C7F5B4C' =C'*+=&%#õ"$<'                   07270000
         DC    245X'00'                                                 07280000
         EJECT                                                          07290000
DOUBLE   DS    D'0'                                                     07300000
WORD     DC    F'0'                                                     07310000
SAVEAREA DC    18F'0'                                                   07320000
SAVE410  DC    7F'0'                                                    07330000
SAVE14   DC    F'0'                                                     07340000
BLDL04   DC    C'BLDL FAILED FOR MEMBER XXXXXXXX'                       07350000
BLDL08   DC    C'A PERMANENT I/O ERROR WAS DETECTED'                    07360000
BLDL12   DC    C'INSUFFICIENT VIRTUAL STORAGE WAS AVAILABLE'            07370000
ENTRYPNT DS    A                                                        07380000
ENTRYLNG DC    CL8'        '                                            07390000
CHARL8   DC    CL8'        '                                            07400000
CHARL4   DC    CL4'    '                                                07410000
HAEDRFLG DC    X'00'                                                    07420000
DSTRT    DC    X'40'                                                    07430000
HEX40    DC    8X'40'                                                   07440000
HDAMFLG  DC    X'00'                                                    07450000
LINES    DC    H'99'                                                    07460000
MAXLINES DC    H'61'                                                    07470000
*                                                                       07480000
EBER     DC    CL80' '                                                  07490000
         DC    CL8'        '                                            07500000
         SPACE 3                                                        07510000
PTRPREF  DS    A                                                        07520000
PTRSEG   DS    A                                                        07530000
PTRFLD   DS    A                                                        07540000
PTRLCH   DS    A                                                        07550000
PTREXT   DS    A                                                        07560000
PTRSOR   DS    A                                                        07570000
PTRRMV   DS    A                                                        07580000
PTRIND   DS    A                                                        07590000
         EJECT                                                          07600000
*********************************************************************** 07610000
*                   AUSGABEBEREICHE                                   * 07620000
*********************************************************************** 07630000
SYSABER  DS    0CL133                                                   07640000
         DC    C' '                                                     07650000
ERRORMSG DC    CL132' '                                                 07660000
FLDDESC  DS    0CL133                                                   07670000
         DC    C' '                                                     07680000
         DC    80C' '                                                   07690000
FLDDESCT DS    CL50                                                     07700000
         SPACE 3                                                        07710000
*********************************************************************** 07720000
*                   MASKEN                                            * 07730000
*********************************************************************** 07740000
MF##     DC    X'402020'                                                07750000
MF##S    DC    X'40202021'                                              07760000
MF###    DC    X'40202020'                                              07770000
MF###S   DC    X'4020202021'                                            07780000
MF#####  DC    X'402020202020'                                          07790000
MF###### DC    X'40202020202020'                                        07800000
MF7#     DC    X'4020202020202020'                                      07810000
MF8#S    DC    X'40202020202020202021'                                  07820000
         EJECT                                                          07830000
*********************************************************************** 07840000
*                   H E A D E R                                       * 07850000
*********************************************************************** 07860000
TITLE    DS    0CL133                                                   07870000
         DC    C'1'                                                     07880000
         DC    7C' '                                                    07890000
         DC    CL10'DBDMAP OF '                                         07900000
TITNAME  DC    CL8'        '                                            07910000
         DC    C'                * * *   I M S / V S   * * *'           07920000
         DC    C'          ACCESS='                                     07930000
TITACCES DC    CL20'                    '                               07940000
         DC    CL7' DATE= '                                             07950000
YEAR     DC    X'000F'                                                  07960000
         DC    C'.'                                                     07970000
DAY      DC    X'000F'                                                  07980000
         DC    C'   '                                                   07990000
HH       DC    X'000F'                                                  08000000
         DC    C'.'                                                     08010000
MM       DC    X'000F'                                                  08020000
         DC    C'.'                                                     08030000
SS       DC    X'000F'                                                  08040000
         DC    4C' '                                                    08050000
         EJECT                                                          08060000
*********************************************************************** 08070000
*                   D A T A  D E S C R I P T I O N                    * 08080000
*********************************************************************** 08090000
DATDESC1 DS    0CL133                                                   08100000
         DC    C'-'                                                     08110000
         DC    CL27'                    LEVELS='                        08120000
DATLEV   DC    CL4'    '                                                08130000
         DC    CL18'         SEGMENTS='                                 08140000
DATSEGM  DC    CL4'    '                                                08150000
         DC    CL23'       DATA SET GROUPS='                            08160000
DATDSG   DC    CL4'    '                                                08170000
         DC    52C' '                                                   08180000
*                                                                       08190000
DATDESC2 DS    0CL133                                                   08200000
         DC    C' '                                                     08210000
         DC    CL41'                    RANDOMIZING ROUTINE= '          08220000
DATRANDM DC    CL8'        '                                            08230000
         DC    CL23'    ROOT ANCHOR POINTS='                            08240000
DATRAPS  DC    CL4'    '                                                08250000
         DC    CL16'        MAX RBN='                                   08260000
DATRBN   DC    CL10'          '                                         08270000
         DC    CL8'  BYTES='                                            08280000
DATBYTES DC    CL10'         '                                          08290000
         DC    12C' '                                                   08300000
*                                                                       08310000
DATDESC3 DS    0CL133                                                   08320000
         DC    C'0'                                                     08330000
         DC    CL3'ID='                                                 08340000
DATDSG#  DC    CL4'  '                                                  08350000
DATDSID  DC    XL1'40'                                                  08360000
         DC    CL2'  '                                                  08370000
DATDDNPR DC    CL8'        '                                            08380000
         DC    CL26'  PRIME DS LOG. RCD. LEN= '                         08390000
DATLRECL DC    CL6'      '                                              08400000
         DC    CL13', BLOCKSIZE= '                                      08410000
DATBLKSZ DC    CL6'       '                                             08420000
         DC    CL31'           SEGMENT LENGTH MAX= '                    08430000
DATMAXL  DC    CL6'       '                                             08440000
         DC    CL7', MIN= '                                             08450000
DATMINL  DC    CL6'      '                                              08460000
         DC    CL8'   DEV= '                                            08470000
DATDEV   DC    CL4'    '                                                08480000
         DC    CL1' '                                                   08490000
*                                                                       08500000
DATDESC4 DS    0CL133                                                   08510000
         DC    C' '                                                     08520000
         DC    10C' '                                                   08530000
DATDDNOF DC    CL8'        '                                            08540000
DATTEXTO DC    CL26'  OSAM  DS LOG. RCD. LEN= '                         08550000
DATLRECO DC    CL6'       '                                             08560000
DATTEXTB DC    CL13', BLOCKSIZE= '                                      08570000
DATBLKSO DC    CL6'       '                                             08580000
         DC    11C' '                                                   08590000
         DC    CL16'KEY LENGTH MAX='                                    08600000
DATMAXK  DC    CL4'    '                                                08610000
         DC    CL6', MIN='                                              08620000
DATMINK  DC    CL4'    '                                                08630000
         DC    CL17'         NUMBSEG='                                  08640000
DATSEG#  DC    CL4'    '                                                08650000
         DC    CL2'  '                                                  08660000
         EJECT                                                          08670000
*********************************************************************** 08680000
*                   S E G M E N T  H A E D E R                        * 08690000
*********************************************************************** 08700000
SEGHAED1 DS    0CL133                                                   08710000
         DC    C'-'                                                     08720000
         DC    CL38'                                      '             08730000
         DC    CL42'C P  P L  L P   P  P  L  L  RULES  PHYS.  '         08740000
         DC    CL42'       SEG-NAME  D-B-NAME  FORM           '         08750000
         DC    CL10'           '                                        08760000
*                                                                       08770000
SEGHAED2 DS    0CL133                                                   08780000
         DC    C' '                                                     08790000
         DC    CL38'SEG-NAME  SC#  LV PAR ..LEN.. -FREQ-  '             08800000
         DC    CL42'T T  P T  P H   C  C  C  C         N-SEQ  '         08810000
         DC    CL42'          OR        OR      OR   INSRT  IN'         08820000
         DC    CL10'DX-FLD     '                                        08830000
*                                                                       08840000
SEGHAED3 DS    0CL133                                                   08850000
         DC    C' '                                                     08860000
         DC    CL38'                                      '             08870000
         DC    CL42'R FB   FB   FB .F .L .F .L  I D R  INSRT  '         08880000
         DC    CL42'       FLD-NAME  LEN STRT  PNTR  RULES    '         08890000
         DC    CL10'           '                                        08900000
*                                                                       08910000
         EJECT                                                          08920000
*********************************************************************** 08930000
*                   S E G M E N T  D E S C R I P T I O N              * 08940000
*********************************************************************** 08950000
SEGDESC1 DS    0CL133                                                   08960000
         DC    C'0'                                                     08970000
SEGMNAME DC    CL8'        '                                            08980000
SEGMDSID DC    C' '                                                     08990000
SEGMCODE DC    CL4'    '                                                09000000
SEGMLEVL DC    CL4'    '                                                09010000
SEGMPRNT DC    CL4'    '                                                09020000
         DC    C' '                                                     09030000
SEGMLENT DC    C' '                                                     09040000
SEGMLENG DC    CL6'      '                                              09050000
         DC    C' '                                                     09060000
SEGMFREQ DC    CL6'      '                                              09070000
         DC    CL2'  '                                                  09080000
SEGMCTR  DC    C' '                                                     09090000
         DC    C' '                                                     09100000
SEGMPTF  DC    C' '                                                     09110000
SEGMPTB  DC    C' '                                                     09120000
         DC    C' '                                                     09130000
SEGMPP   DC    C' '                                                     09140000
         DC    C' '                                                     09150000
SEGMLTF  DC    C' '                                                     09160000
SEGMLTB  DC    C' '                                                     09170000
         DC    C' '                                                     09180000
SEGMLP   DC    C' '                                                     09190000
         DC    C' '                                                     09200000
SEGMHFWD DC    C' '                                                     09210000
SEGMHBKD DC    C' '                                                     09220000
SEGM1    DC    CL3'   '                                                 09230000
SEGM2    DC    CL3'   '                                                 09240000
SEGM3    DC    CL3'   '                                                 09250000
SEGM4    DC    CL3'   '                                                 09260000
         DC    CL2'  '                                                  09270000
SEGMRULI DC    C' '                                                     09280000
         DC    C' '                                                     09290000
SEGMRULD DC    C' '                                                     09300000
         DC    C' '                                                     09310000
SEGMRULR DC    C' '                                                     09320000
         DC    CL2'  '                                                  09330000
SEGMNSQI DC    CL5'     '                                               09340000
         DC    CL2'  '                                                  09350000
SEGMTYP1 DC    CL6'      '                                              09360000
         DC    C' '                                                     09370000
SEGMCOMP DC    CL11'           '                                        09380000
SEGMCPNM DC    CL8'        '                                            09390000
         DC    C' '                                                     09400000
SEGMLTYP DC    CL7'       '                                             09410000
         DC    CL5'     '                                               09420000
SEGMMINL DC    CL6'      '                                              09430000
SEGMMINT DC    CL6'      '                                              09440000
         DC    CL3'   '                                                 09450000
         SPACE 3                                                        09460000
SEGDESC2 EQU   FLDDESC                                                  09470000
         EJECT                                                          09480000
*********************************************************************** 09490000
*                   F I E L D  D E S C R I P T I O N                  * 09500000
*********************************************************************** 09510000
FLDFLD   DS    0CL50                                                    09520000
         DC    CL5'*FLD*'                                               09530000
         DC    CL2'  '                                                  09540000
FLDNAME1 DC    CL8'        '                                            09550000
         DC    C' '                                                     09560000
FLDLENGT DC    CL4'    '                                                09570000
         DC    C' '                                                     09580000
FLDSTRT  DC    CL4'    '                                                09590000
         DC    CL2'  '                                                  09600000
FLDFORM  DC    CL11'           '                                        09610000
         DC    C' '                                                     09620000
FLDKEYT  DC    CL11'           '                                        09630000
         SPACE 3                                                        09640000
FLDPR    DS    0CL50                                                    09650000
         DC    CL5'*PR**'                                               09660000
         DC    CL2'  '                                                  09670000
FLDSGNMP DC    CL8'        '                                            09680000
         DC    C' '                                                     09690000
FLDDBNMP DC    CL8'        '                                            09700000
         DC    26C' '                                                   09710000
         SPACE 3                                                        09720000
FLDSRC   DS    0CL50                                                    09730000
         DC    CL5'*SRC*'                                               09740000
         DC    CL2'  '                                                  09750000
FLDSGNMS DC    CL8'        '                                            09760000
         DC    C' '                                                     09770000
FLDDBNMS DC    CL8'        '                                            09780000
         DC    CL2'  '                                                  09790000
FLDLCTY  DC    CL4'    '                                                09800000
         DC    20C' '                                                   09810000
         SPACE 3                                                        09820000
FLDLC    DS    0CL50                                                    09830000
FLDLCHTY DC    CL5'*LC**'                                               09840000
         DC    CL2'  '                                                  09850000
FLDSGNML DC    CL8'        '                                            09860000
         DC    C'  '                                                    09870000
FLDDBNML DC    CL8'        '                                            09880000
         DC    CL2'  '                                                  09890000
FLDPTRTY DC    CL4'    '                                                09900000
         DC    CL2'  '                                                  09910000
FLDRULES DC    CL5'     '                                               09920000
         DC    13C' '                                                   09930000
         EJECT                                                          09940000
*********************************************************************** 09950000
*                   PARTITIONED DATA SET DIRECTORY                    * 09960000
*********************************************************************** 09970000
         SPACE 1                                                        09980000
DBDDIR   DCB   DDNAME=DBDLIB,MACRF=(R),BUFNO=1,DSORG=PS,DEVD=DA,       X09990000
               RECFM=F,LRECL=256,BLKSIZE=256 EODAD=                     10000000
         SPACE 3                                                        10010000
*********************************************************************** 10020000
*                   PARTITIONED DATA SET                              * 10030000
*********************************************************************** 10040000
         SPACE 1                                                        10050000
DBDLIB   DCB   DDNAME=DBDLIB,MACRF=(R,W),BUFNO=1,DSORG=PO,DEVD=DA       10060000
         SPACE 3                                                        10070000
*********************************************************************** 10080000
*                   INPUT / OUTPUT DCB`S                              * 10090000
*********************************************************************** 10100000
         SPACE 1                                                        10110000
CNTRL    DCB   DSORG=PS,MACRF=(GM),DDNAME=SYSIN,EODAD=ENDSYSIN          10120000
SYSPRINT DCB   DSORG=PS,MACRF=(PM),DDNAME=SYSPRINT,RECFM=FBA,          X10130000
               LRECL=133,BLKSIZE=133                                    10140000
REPORT   DCB   DSORG=PS,MACRF=(PM),DDNAME=REPORT,RECFM=FBA,            X10150000
               LRECL=133,BLKSIZE=133                                    10160000
         SPACE 3                                                        10170000
*********************************************************************** 10180000
*              LITERALS                                               * 10190000
*********************************************************************** 10200000
         LTORG                                                          10210000
         EJECT                                                          10220000
*********************************************************************** 10230000
*              EQUATES                                                * 10240000
*********************************************************************** 10250000
CTR      EQU   X'80'                                                    10260000
FWD      EQU   X'40'                                                    10270000
BKD      EQU   X'20'                                                    10280000
PP       EQU   X'10'                                                    10290000
LTF      EQU   X'08'                                                    10300000
LTB      EQU   X'04'                                                    10310000
LP       EQU   X'02'                                                    10320000
HIERPTR  EQU   X'01'                                                    10330000
         SPACE 3                                                        10340000
*********************************************************************** 10350000
*              REGISTER EQUATES                                       * 10360000
*********************************************************************** 10370000
R0       EQU   0                                                        10380000
R1       EQU   1                                                        10390000
R2       EQU   2                                                        10400000
R3       EQU   3                                                        10410000
R4       EQU   4                                                        10420000
R5       EQU   5                                                        10430000
R6       EQU   6                                                        10440000
R7       EQU   7                                                        10450000
R8       EQU   8                                                        10460000
R9       EQU   9                                                        10470000
R10      EQU   10                                                       10480000
R11      EQU   11                                                       10490000
R12      EQU   12                                                       10500000
R13      EQU   13                                                       10510000
R14      EQU   14                                                       10520000
R15      EQU   15                                                       10530000
         EJECT                                                          10540000
*********************************************************************** 10550000
*              IMS DSECT`S                                            * 10560000
*********************************************************************** 10570000
         SPACE 2                                                        10580000
         PRINT NOGEN                                                    10590000
         IDBD                                                           10600000
         END                                                            10610000
