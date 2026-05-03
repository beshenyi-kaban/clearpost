//DAILYACH JOB (BANKOPS),'CLEARPOST DAILY',CLASS=A,MSGCLASS=X,
//             NOTIFY=&SYSUID,TIME=NOLIMIT,REGION=0M
//*-------------------------------------------------------------------*
//* CLEARPOST DAILY ACH CYCLE                                         *
//* Step 010  :  Outbound origination                                 *
//* Step 020  :  Inbound parse / returns / settle                     *
//*-------------------------------------------------------------------*
//STEP010  EXEC PGM=NACHAGEN,COND=(0,NE)
//STEPLIB   DD DSN=BANK.PROD.LOADLIB,DISP=SHR
//PMTQ      DD DSN=BANK.ACH.PMTQ(0),DISP=SHR
//ACHFILE   DD DSN=BANK.ACH.OUT(+1),DISP=(NEW,CATLG,DELETE),
//             SPACE=(CYL,(50,10),RLSE),
//             DCB=(LRECL=94,BLKSIZE=940,RECFM=FB)
//SYSPRINT  DD SYSOUT=*
//SYSOUT    DD SYSOUT=*
//*
//STEP020  EXEC PGM=DRVR,COND=(4,LT)
//STEPLIB   DD DSN=BANK.PROD.LOADLIB,DISP=SHR
//INACH     DD DSN=BANK.ACH.IN(0),DISP=SHR
//EVTQ      DD DSN=&&EVTQ,DISP=(NEW,PASS,DELETE),
//             SPACE=(CYL,(20,5)),
//             DCB=(LRECL=200,BLKSIZE=4000,RECFM=FB)
//PSTREG    DD DSN=BANK.ACH.PSTREG,DISP=SHR
//SETTLE    DD DSN=BANK.ACH.SETTLE(0),DISP=SHR
//GLJNL     DD DSN=BANK.GL.JNL(+1),DISP=(NEW,CATLG,DELETE),
//             SPACE=(CYL,(10,5)),
//             DCB=(LRECL=132,BLKSIZE=27984,RECFM=FB)
//SYSPRINT  DD SYSOUT=*
//SYSOUT    DD SYSOUT=*
//
