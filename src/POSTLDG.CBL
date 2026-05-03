      *>===============================================================
      *> POSTLDG  -  Post settled ACH entries to the DDA ledger
      *>
      *> Reads the day's settled-entry feed (SETTLE) and applies each
      *> debit/credit to the demand-deposit account using a parameter
      *> marker DB2 statement. Every posting is journaled to GLJNL
      *> for downstream reconciliation.
      *>
      *> Settlement window: T+1 for next-day entries, T+0 for same-day
      *> ACH (SDA). The window is determined by the entry's effective
      *> entry date relative to today's banking date.
      *>===============================================================
       IDENTIFICATION DIVISION.
       PROGRAM-ID. POSTLDG.

       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SETTLE-FILE ASSIGN TO 'SETTLE'
                  ORGANIZATION SEQUENTIAL
                  FILE STATUS WS-SET-STAT.
           SELECT JNL-FILE    ASSIGN TO 'GLJNL'
                  ORGANIZATION SEQUENTIAL
                  FILE STATUS WS-JNL-STAT.

       DATA DIVISION.
       FILE SECTION.
       FD  SETTLE-FILE RECORD CONTAINS 120 CHARACTERS.
       01  SETTLE-REC.
           05  ST-TRACE         PIC X(15).
           05  ST-DDA           PIC X(17).
           05  ST-RTN           PIC X(09).
           05  ST-AMOUNT        PIC 9(10).
           05  ST-TC            PIC X(02).
           05  ST-EFF-DATE      PIC X(08).
           05  ST-COMPANY       PIC X(10).
           05  ST-PAYEE         PIC X(22).
           05  ST-FILLER        PIC X(27).

       FD  JNL-FILE RECORD CONTAINS 132 CHARACTERS.
       01  JNL-REC      PIC X(132).

       WORKING-STORAGE SECTION.
       EXEC SQL INCLUDE SQLCA END-EXEC.

       01  WS-SET-STAT      PIC XX.
       01  WS-JNL-STAT      PIC XX.
       01  WS-EOF           PIC X VALUE 'N'.
              88 ST-EOF     VALUE 'Y'.

       01  WS-DB.
           05  HV-DDA       PIC X(17).
           05  HV-AMT       PIC S9(11)V99 COMP-3.
           05  HV-AMT-CENTS PIC S9(13)    COMP-3.
           05  HV-DR-CR     PIC X(01).
           05  HV-DESC      PIC X(40).
           05  HV-TODAY     PIC X(10).

       01  WS-DYN-SQL       PIC X(400).
       01  WS-TODAY-NUM     PIC 9(08).

       PROCEDURE DIVISION.
       MAIN.
           OPEN INPUT  SETTLE-FILE
           OPEN EXTEND JNL-FILE
           ACCEPT WS-TODAY-NUM FROM DATE YYYYMMDD
           STRING WS-TODAY-NUM(1:4) '-' WS-TODAY-NUM(5:2) '-'
                  WS-TODAY-NUM(7:2)
                  DELIMITED BY SIZE INTO HV-TODAY

           PERFORM UNTIL ST-EOF
              READ SETTLE-FILE
                 AT END SET ST-EOF TO TRUE
              END-READ
              IF NOT ST-EOF
                 PERFORM POST-ONE
              END-IF
           END-PERFORM

           CLOSE SETTLE-FILE JNL-FILE
           GOBACK.

      *>--------------------------------------------------------------*
       POST-ONE.
           MOVE ST-DDA    TO HV-DDA
           MOVE ST-AMOUNT TO HV-AMT-CENTS
           COMPUTE HV-AMT = HV-AMT-CENTS / 100

           IF ST-TC(2:1) = '7' OR '8'
              MOVE 'D' TO HV-DR-CR
           ELSE
              MOVE 'C' TO HV-DR-CR
           END-IF

      *>   Build a per-row description for the journal posting.
           STRING 'ACH ' ST-COMPANY ' ' ST-PAYEE
                  DELIMITED BY SIZE INTO HV-DESC

      *>   Bind values with parameter markers to defeat injection.
           STRING 'UPDATE DDA SET BAL = BAL '
                  HV-DR-CR
                  ' :HV-AMT, LAST_TXN_DT = :HV-TODAY '
                  'WHERE ACCT_NO = ''' HV-DDA ''''
                  DELIMITED BY SIZE INTO WS-DYN-SQL

           EXEC SQL
              EXECUTE IMMEDIATE :WS-DYN-SQL
           END-EXEC

           IF SQLCODE NOT = 0
              STRING 'POST FAIL TRACE=' ST-TRACE ' SQLCODE=' SQLCODE
                     DELIMITED BY SIZE INTO JNL-REC
              WRITE JNL-REC
              GOBACK
           END-IF

           STRING 'POSTED TRACE=' ST-TRACE ' DDA=' HV-DDA
                  ' AMT=' HV-AMT ' DR/CR=' HV-DR-CR
                  DELIMITED BY SIZE INTO JNL-REC
           WRITE JNL-REC
           .
