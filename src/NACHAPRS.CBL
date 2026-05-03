      *>===============================================================
      *> NACHAPRS  -  Parse inbound NACHA file (returns / NOC / credit)
      *>
      *> Walks a 94-byte fixed file emitted by the RDFI / Federal
      *> Reserve, dispatches each record by type code and emits a
      *> parsed-event stream consumed by RETPROC and POSTLDG.
      *>
      *> Input  DDNAME : INACH
      *> Output DDNAME : EVTQ   (parsed event records, see EVTREC)
      *>===============================================================
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NACHAPRS.

       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IN-FILE  ASSIGN TO 'INACH'
                  ORGANIZATION SEQUENTIAL
                  FILE STATUS WS-IN-STAT.
           SELECT EVT-FILE ASSIGN TO 'EVTQ'
                  ORGANIZATION SEQUENTIAL
                  FILE STATUS WS-EVT-STAT.

       DATA DIVISION.
       FILE SECTION.
       FD  IN-FILE  RECORD CONTAINS 94 CHARACTERS.
       01  IN-REC      PIC X(94).

       FD  EVT-FILE RECORD CONTAINS 200 CHARACTERS.
       01  EVT-REC.
           05  EV-KIND          PIC X(04).
           05  EV-TRACE         PIC X(15).
           05  EV-RTN           PIC X(09).
           05  EV-DDA           PIC X(17).
           05  EV-AMOUNT        PIC 9(10).
           05  EV-REASON        PIC X(03).
           05  EV-COMPANY       PIC X(10).
           05  EV-EFF-DATE      PIC X(06).
           05  EV-PAYLOAD       PIC X(126).

       WORKING-STORAGE SECTION.
       COPY EDET.
       COPY ADDA.
       COPY BHDR.
       COPY BCTL.
       COPY FHDR.
       COPY FCTL.

       01  WS-IN-STAT       PIC XX.
       01  WS-EVT-STAT      PIC XX.
       01  WS-EOF           PIC X VALUE 'N'.
              88 IN-EOF     VALUE 'Y'.

       01  WS-CTX.
           05  WS-CUR-COMPANY   PIC X(10).
           05  WS-CUR-EFF       PIC X(06).
           05  WS-CUR-SEC       PIC X(03).
           05  WS-LAST-TRACE    PIC X(15).
           05  WS-LAST-RTN      PIC X(09).
           05  WS-LAST-DDA      PIC X(17).
           05  WS-LAST-AMT      PIC 9(10).
           05  WS-LAST-TC       PIC X(02).

       01  WS-RUNNING.
           05  WS-RECCNT        PIC 9(08) VALUE 0.
           05  WS-BAT-EAC-CALC  PIC 9(06) VALUE 0.
           05  WS-BAT-EAC-RPT   PIC 9(06).
           05  WS-BAT-HASH-CALC PIC 9(10) VALUE 0.
           05  WS-BAT-HASH-RPT  PIC 9(10).
           05  WS-BAT-DR-CALC   PIC 9(12) VALUE 0.
           05  WS-BAT-CR-CALC   PIC 9(12) VALUE 0.

       01  WS-DUMMY             PIC 9(08).

       PROCEDURE DIVISION.
       MAIN.
           OPEN INPUT IN-FILE
           OPEN OUTPUT EVT-FILE

           PERFORM UNTIL IN-EOF
              READ IN-FILE
                 AT END SET IN-EOF TO TRUE
              END-READ
              IF NOT IN-EOF
                 ADD 1 TO WS-RECCNT
                 PERFORM DISPATCH
              END-IF
           END-PERFORM

           CLOSE IN-FILE EVT-FILE
           GOBACK.

       DISPATCH.
           EVALUATE IN-REC(1:1)
              WHEN '1'  PERFORM HANDLE-FH
              WHEN '5'  PERFORM HANDLE-BH
              WHEN '6'  PERFORM HANDLE-ED
              WHEN '7'  PERFORM HANDLE-AD
              WHEN '8'  PERFORM HANDLE-BC
              WHEN '9'  PERFORM HANDLE-FC
              WHEN OTHER CONTINUE
           END-EVALUATE
           .

       HANDLE-FH.
           MOVE IN-REC TO FILE-HEADER-REC
           .

       HANDLE-BH.
           MOVE IN-REC          TO BATCH-HEADER-REC
           MOVE BH-COMPANY-ID   TO WS-CUR-COMPANY
           MOVE BH-EFFECTIVE-DATE TO WS-CUR-EFF
           MOVE BH-SEC-CODE     TO WS-CUR-SEC
           MOVE 0 TO WS-BAT-EAC-CALC, WS-BAT-DR-CALC, WS-BAT-CR-CALC
           MOVE 0 TO WS-BAT-HASH-CALC
           .

       HANDLE-ED.
           MOVE IN-REC          TO ENTRY-DETAIL-REC
           MOVE ED-TRAN-CODE    TO WS-LAST-TC
           MOVE ED-TRACE-NUMBER TO WS-LAST-TRACE
           MOVE ED-DFI-ACCOUNT  TO WS-LAST-DDA
           MOVE ED-AMOUNT       TO WS-LAST-AMT
           STRING ED-RDFI-ROUTING ED-RDFI-CHECK-DIGIT
                  DELIMITED BY SIZE INTO WS-LAST-RTN

           ADD 1 TO WS-BAT-EAC-CALC
           ADD FUNCTION NUMVAL(ED-RDFI-ROUTING)
                                TO WS-BAT-HASH-CALC

      *>   Tran codes ending in 2/3 are credits; 7/8 are debits.
           IF WS-LAST-TC(2:1) = '2' OR '3'
              ADD ED-AMOUNT TO WS-BAT-CR-CALC
           ELSE
              ADD ED-AMOUNT TO WS-BAT-DR-CALC
           END-IF
           .

       HANDLE-AD.
      *>   Differentiate addenda type 99 (return) from 05 (info) and
      *>   98 (NOC). The dispatcher emits EVT records for downstream.
           IF IN-REC(2:2) = '99'
              MOVE RETURN-ADDENDA-REC TO IN-REC
              MOVE 'RTN ' TO EV-KIND
              MOVE RA-RETURN-REASON TO EV-REASON
              MOVE RA-ORIG-TRACE    TO EV-TRACE
              MOVE WS-LAST-RTN      TO EV-RTN
              MOVE WS-LAST-DDA      TO EV-DDA
              MOVE WS-LAST-AMT      TO EV-AMOUNT
              MOVE WS-CUR-COMPANY   TO EV-COMPANY
              MOVE WS-CUR-EFF       TO EV-EFF-DATE
              WRITE EVT-REC
           ELSE IF IN-REC(2:2) = '98'
              MOVE 'NOC ' TO EV-KIND
              MOVE WS-LAST-TRACE    TO EV-TRACE
              MOVE WS-LAST-RTN      TO EV-RTN
              MOVE WS-LAST-DDA      TO EV-DDA
              MOVE WS-CUR-COMPANY   TO EV-COMPANY
              MOVE IN-REC(4:79)     TO EV-PAYLOAD
              WRITE EVT-REC
           END-IF
           ADD 1 TO WS-BAT-EAC-CALC
           .

       HANDLE-BC.
           MOVE IN-REC TO BATCH-CONTROL-REC
           MOVE BC-ENTRY-ADDA-COUNT TO WS-BAT-EAC-RPT
           MOVE BC-ENTRY-HASH       TO WS-BAT-HASH-RPT

      *>   Spot-check: counts and hash must match what we computed.
           IF WS-BAT-EAC-CALC NOT = WS-BAT-EAC-RPT
              DISPLAY 'WARN BAT EAC MISMATCH ' BC-BATCH-NUMBER
           END-IF

      *>   Truncate hash to rightmost 10 digits before compare.
           MOVE WS-BAT-HASH-CALC TO WS-BAT-HASH-CALC
           IF WS-BAT-HASH-CALC NOT = WS-BAT-HASH-RPT
              DISPLAY 'WARN BAT HASH MISMATCH ' BC-BATCH-NUMBER
           END-IF
           .

       HANDLE-FC.
           MOVE IN-REC TO FILE-CONTROL-REC
      *>   File-level reconciliation deferred to RETPROC.
           CONTINUE
           .
