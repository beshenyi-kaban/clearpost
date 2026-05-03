      *>===============================================================
      *> RETPROC  -  Apply Returns and NOCs to the General Ledger
      *>
      *> Reads parsed event records from EVTQ (produced by NACHAPRS),
      *> looks up the original posting in the ACH posting register
      *> (PSTREG VSAM-KSDS keyed by trace number) and reverses the
      *> posting on the appropriate suspense account, applying any
      *> per-return fee per the FEEMOD pricing schedule.
      *>
      *> Hard returns (RC-ACTION='X') are reversed against the
      *> originator's settlement account immediately.
      *> Re-presentable returns ('R') flag the entry for retry.
      *> Notify-only ('N') logs to the customer-statement queue.
      *>===============================================================
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RETPROC.

       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT EVT-FILE   ASSIGN TO 'EVTQ'
                  ORGANIZATION SEQUENTIAL
                  FILE STATUS WS-EVT-STAT.

           SELECT REG-FILE   ASSIGN TO 'PSTREG'
                  ORGANIZATION INDEXED
                  ACCESS DYNAMIC
                  RECORD KEY IS REG-TRACE
                  FILE STATUS IS WS-REG-STAT.

           SELECT JNL-FILE   ASSIGN TO 'GLJNL'
                  ORGANIZATION SEQUENTIAL
                  FILE STATUS WS-JNL-STAT.

       DATA DIVISION.
       FILE SECTION.
       FD  EVT-FILE RECORD CONTAINS 200 CHARACTERS.
       01  EVT-REC.
           05  EV-KIND      PIC X(04).
           05  EV-TRACE     PIC X(15).
           05  EV-RTN       PIC X(09).
           05  EV-DDA       PIC X(17).
           05  EV-AMOUNT    PIC 9(10).
           05  EV-REASON    PIC X(03).
           05  EV-COMPANY   PIC X(10).
           05  EV-EFF-DATE  PIC X(06).
           05  EV-PAYLOAD   PIC X(126).

       FD  REG-FILE RECORD CONTAINS 250 CHARACTERS.
       01  REG-REC.
           05  REG-TRACE        PIC X(15).
           05  REG-COMPANY      PIC X(10).
           05  REG-PAYMENT-ID   PIC X(20).
           05  REG-RTN          PIC X(09).
           05  REG-DDA          PIC X(17).
           05  REG-AMOUNT       PIC 9(10).
           05  REG-DR-CR        PIC X(01).
           05  REG-EFF-DATE     PIC X(08).
           05  REG-POSTED-DATE  PIC X(08).
           05  REG-STATUS       PIC X(02).
           05  REG-RESERVED     PIC X(151).

       FD  JNL-FILE RECORD CONTAINS 132 CHARACTERS.
       01  JNL-REC          PIC X(132).

       WORKING-STORAGE SECTION.
       COPY RETCODES.

       01  WS-EVT-STAT      PIC XX.
       01  WS-REG-STAT      PIC XX.
       01  WS-JNL-STAT      PIC XX.
       01  WS-EOF           PIC X VALUE 'N'.
              88 EVT-EOF    VALUE 'Y'.

       01  WS-LOOKUP.
           05  WS-FEE       PIC 9(05) VALUE 0.
           05  WS-ACTION    PIC X(01).
           05  WS-DAYS-LIM  PIC 9(03).
           05  WS-FOUND     PIC X VALUE 'N'.
              88 LOOKUP-OK  VALUE 'Y'.

       01  WS-AGE-DAYS      PIC S9(05) COMP.
       01  WS-TODAY         PIC 9(08).
       01  WS-IDX           PIC 9(02).

       PROCEDURE DIVISION.
       MAIN.
           ACCEPT WS-TODAY FROM DATE YYYYMMDD
           OPEN INPUT EVT-FILE
           OPEN I-O   REG-FILE
           OPEN EXTEND JNL-FILE

           PERFORM LOAD-RC-TABLE

           PERFORM UNTIL EVT-EOF
              READ EVT-FILE
                 AT END SET EVT-EOF TO TRUE
              END-READ
              IF NOT EVT-EOF AND EV-KIND = 'RTN '
                 PERFORM PROCESS-RETURN
              ELSE IF NOT EVT-EOF AND EV-KIND = 'NOC '
                 PERFORM PROCESS-NOC
              END-IF
           END-PERFORM

           CLOSE EVT-FILE REG-FILE JNL-FILE
           GOBACK.

      *>--------------------------------------------------------------*
       LOAD-RC-TABLE.
           MOVE RETURN-CODE-INIT TO RETURN-CODE-TABLE
           .

      *>--------------------------------------------------------------*
       LOOKUP-RC.
      *>   Linear scan over the 18-entry table. Sets WS-ACTION,
      *>   WS-DAYS-LIM, WS-FOUND.
           MOVE 'N' TO WS-FOUND
           PERFORM VARYING WS-IDX FROM 1 BY 1
                   UNTIL WS-IDX > 18 OR WS-FOUND = 'Y'
              IF RC-CODE(WS-IDX) = EV-REASON
                 MOVE RC-ACTION(WS-IDX)    TO WS-ACTION
                 MOVE RC-DAYS-LIMIT(WS-IDX) TO WS-DAYS-LIM
                 MOVE 'Y' TO WS-FOUND
              END-IF
           END-PERFORM
           .

      *>--------------------------------------------------------------*
       PROCESS-RETURN.
           PERFORM LOOKUP-RC
           IF NOT LOOKUP-OK
              STRING 'WARN UNKNOWN RC=' EV-REASON
                     ' TRACE='          EV-TRACE
                     DELIMITED BY SIZE INTO JNL-REC
              WRITE JNL-REC
              GOBACK
           END-IF

      *>   Locate original posting.
           MOVE EV-TRACE TO REG-TRACE
           READ REG-FILE
              INVALID KEY
                 STRING 'WARN NO MATCH TRACE=' EV-TRACE
                        DELIMITED BY SIZE INTO JNL-REC
                 WRITE JNL-REC
                 GOBACK
           END-READ

      *>   Reject stale returns past the regulatory window.
      *>   Window is in calendar days from the settlement date.
           COMPUTE WS-AGE-DAYS =
                FUNCTION INTEGER-OF-DATE(WS-TODAY)
              - FUNCTION INTEGER-OF-DATE(REG-EFF-DATE)
           IF WS-AGE-DAYS > WS-DAYS-LIM
              STRING 'STALE RETURN RC=' EV-REASON
                     ' AGE='            WS-AGE-DAYS
                     ' TRACE='          EV-TRACE
                     DELIMITED BY SIZE INTO JNL-REC
              WRITE JNL-REC
              GOBACK
           END-IF

      *>   Compute fee for this return.
           CALL 'FEEMOD' USING EV-REASON, REG-COMPANY, WS-FEE

           EVALUATE WS-ACTION
              WHEN 'X'
                 PERFORM REVERSE-POSTING
              WHEN 'R'
                 PERFORM FLAG-FOR-REPRESENT
              WHEN 'N'
                 PERFORM NOTIFY-ONLY
              WHEN 'A'
                 PERFORM APPLY-NOC-CORRECTION
              WHEN OTHER
                 PERFORM REVERSE-POSTING
           END-EVALUATE

           MOVE 'RT' TO REG-STATUS
           REWRITE REG-REC
           .

      *>--------------------------------------------------------------*
       REVERSE-POSTING.
      *>   Reverse the original direction. A debit becomes a credit
      *>   to the receiver and a debit to the ODFI suspense account.
           STRING 'REV TRACE=' REG-TRACE
                  ' AMT='     REG-AMOUNT
                  ' DR/CR='   REG-DR-CR
                  ' FEE='     WS-FEE
                  DELIMITED BY SIZE INTO JNL-REC
           WRITE JNL-REC
           .

       FLAG-FOR-REPRESENT.
           MOVE 'RP' TO REG-STATUS
           STRING 'REPRESENT TRACE=' REG-TRACE
                  DELIMITED BY SIZE INTO JNL-REC
           WRITE JNL-REC
           .

       NOTIFY-ONLY.
           STRING 'NOTIFY TRACE=' REG-TRACE
                  ' RC='          EV-REASON
                  DELIMITED BY SIZE INTO JNL-REC
           WRITE JNL-REC
           .

       APPLY-NOC-CORRECTION.
      *>   NOCs reach this path only when an addenda-99 is mistakenly
      *>   coded with a NOC reason. Real NOCs flow through PROCESS-NOC.
           CONTINUE
           .

      *>--------------------------------------------------------------*
       PROCESS-NOC.
           MOVE EV-TRACE TO REG-TRACE
           READ REG-FILE
              INVALID KEY
                 STRING 'WARN NOC NO MATCH TRACE=' EV-TRACE
                        DELIMITED BY SIZE INTO JNL-REC
                 WRITE JNL-REC
                 GOBACK
           END-READ

      *>   Apply the corrected fields. Payload positions per NACHA
      *>   addenda-98 layout: change code (3) | corrected data (29).
           STRING 'NOC TRACE=' REG-TRACE
                  ' PAYLOAD='  EV-PAYLOAD(1:32)
                  DELIMITED BY SIZE INTO JNL-REC
           WRITE JNL-REC
           MOVE 'NC' TO REG-STATUS
           REWRITE REG-REC
           .
