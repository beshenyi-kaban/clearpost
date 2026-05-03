      *>===============================================================
      *> NACHAGEN  -  Build outbound NACHA file from posting batches
      *>
      *> Reads sequential POST-INPUT-REC records grouped by company /
      *> SEC code, emits a single NACHA file with one batch per
      *> company-SEC group, terminated by a file-control record and
      *> a 9-pad block.
      *>
      *> SYSIN/SYSOUT contract:
      *>   PMTQ      input  - posting queue (POSTREC.cpy)
      *>   ACHFILE   output - 94-byte fixed file
      *>   SYSPRINT  output - run report
      *>===============================================================
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NACHAGEN.

       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PMTQ-FILE   ASSIGN TO 'PMTQ'
                  ORGANIZATION IS SEQUENTIAL
                  FILE STATUS IS WS-PMTQ-STAT.
           SELECT ACH-FILE    ASSIGN TO 'ACHFILE'
                  ORGANIZATION IS SEQUENTIAL
                  FILE STATUS IS WS-ACH-STAT.
           SELECT REPORT-FILE ASSIGN TO 'SYSPRINT'
                  ORGANIZATION IS SEQUENTIAL.

       DATA DIVISION.
       FILE SECTION.
       FD  PMTQ-FILE
           RECORD CONTAINS 240 CHARACTERS.
           COPY POSTREC.

       FD  ACH-FILE
           RECORD CONTAINS 94 CHARACTERS.
       01  ACH-RECORD          PIC X(94).

       FD  REPORT-FILE
           RECORD CONTAINS 132 CHARACTERS.
       01  RPT-LINE            PIC X(132).

       WORKING-STORAGE SECTION.
       COPY FHDR.
       COPY BHDR.
       COPY EDET.
       COPY ADDA.
       COPY BCTL.
       COPY FCTL.

       01  WS-PMTQ-STAT        PIC XX.
       01  WS-ACH-STAT         PIC XX.

       01  WS-FLAGS.
           05  WS-EOF-PMTQ     PIC X VALUE 'N'.
              88 PMTQ-EOF      VALUE 'Y'.
           05  WS-FIRST-REC    PIC X VALUE 'Y'.

       01  WS-CTRS.
           05  WS-FILE-RECCNT  PIC 9(08) VALUE 0.
           05  WS-FILE-BATCH   PIC 9(06) VALUE 0.
           05  WS-FILE-EAC     PIC 9(08) VALUE 0.
           05  WS-FILE-DEBIT   PIC 9(12) VALUE 0.
           05  WS-FILE-CREDIT  PIC 9(12) VALUE 0.
           05  WS-FILE-HASH    PIC 9(10) VALUE 0.
           05  WS-FILE-BLOCKS  PIC 9(06).

           05  WS-BAT-EAC      PIC 9(06) VALUE 0.
           05  WS-BAT-DEBIT    PIC 9(12) VALUE 0.
           05  WS-BAT-CREDIT   PIC 9(12) VALUE 0.
           05  WS-BAT-HASH     PIC 9(10).

       01  WS-CURR-COMPANY     PIC X(10) VALUE SPACES.
       01  WS-CURR-SEC         PIC X(03) VALUE SPACES.
       01  WS-PREV-COMPANY     PIC X(10).
       01  WS-PREV-SEC         PIC X(03).

       01  WS-ODFI-RTN         PIC X(09) VALUE '021000021'.
       01  WS-ODFI-NAME        PIC X(23)
                                   VALUE 'CLEARPOST FED ACH ORIG '.
       01  WS-IMM-DEST         PIC X(09) VALUE '091000019'.
       01  WS-IMM-DEST-NAME    PIC X(23)
                                   VALUE 'FEDERAL RESERVE BANK   '.

       01  WS-DATES.
           05  WS-TODAY        PIC 9(08).
           05  WS-NOW          PIC 9(06).
           05  WS-EFF-DATE     PIC X(06).

       01  WS-TRACE            PIC X(15).
       01  WS-RTNCODE          PIC 9(02).
       01  WS-PADREC           PIC X(94) VALUE ALL '9'.

       01  WS-WORK.
           05  WS-AMT-EDIT     PIC 9(10).
           05  WS-DUMMY-RTN    PIC X(09).

       PROCEDURE DIVISION.
       MAIN-FLOW.
           PERFORM 0000-INIT
           PERFORM 1000-WRITE-FILE-HEADER

           PERFORM UNTIL PMTQ-EOF
              PERFORM 2000-READ-PMTQ
              IF NOT PMTQ-EOF
                 PERFORM 3000-PROCESS-RECORD
              END-IF
           END-PERFORM

      *>   close out final batch if any
           IF WS-FIRST-REC NOT = 'Y'
              PERFORM 4000-WRITE-BATCH-CONTROL
           END-IF

           PERFORM 5000-WRITE-FILE-CONTROL
           PERFORM 6000-PAD-BLOCK
           PERFORM 9000-CLOSE
           GOBACK.

      *>--------------------------------------------------------------*
       0000-INIT.
           OPEN INPUT  PMTQ-FILE
           OPEN OUTPUT ACH-FILE
           OPEN OUTPUT REPORT-FILE

           ACCEPT WS-TODAY FROM DATE YYYYMMDD
           ACCEPT WS-NOW   FROM TIME

           CALL 'HASHCHK' USING 'HASH-INI', WS-DUMMY-RTN,
                                WS-FILE-HASH, WS-FILE-RECCNT,
                                WS-FILE-BLOCKS

           CALL 'TRACEGEN' USING 'TRACE-IN', WS-ODFI-RTN, WS-TRACE
           .

      *>--------------------------------------------------------------*
       1000-WRITE-FILE-HEADER.
           INITIALIZE FILE-HEADER-REC
           MOVE '1'             TO FH-RECORD-TYPE
           MOVE '01'            TO FH-PRIORITY-CODE

      *>   Immediate destination = leading blank + 9-digit RDFI of
      *>   the receiving Federal Reserve point.
           MOVE WS-IMM-DEST     TO FH-IMMED-DEST(2:9)
           MOVE WS-ODFI-RTN     TO FH-IMMED-ORIGIN(2:9)

      *>   File creation date YYMMDD (last 6 of YYYYMMDD).
           MOVE WS-TODAY(3:6)   TO FH-FILE-CREATE-DATE
           MOVE WS-NOW(1:4)     TO FH-FILE-CREATE-TIME

           MOVE 'A'             TO FH-FILE-ID-MODIFIER
           MOVE '094'           TO FH-RECORD-SIZE
           MOVE '10'            TO FH-BLOCKING-FACTOR
           MOVE '1'             TO FH-FORMAT-CODE
           MOVE WS-IMM-DEST-NAME TO FH-IMMED-DEST-NAME
           MOVE WS-ODFI-NAME     TO FH-IMMED-ORIG-NAME
           MOVE SPACES           TO FH-REFERENCE-CODE

           WRITE ACH-RECORD FROM FILE-HEADER-REC
           ADD 1 TO WS-FILE-RECCNT
           .

      *>--------------------------------------------------------------*
       2000-READ-PMTQ.
           READ PMTQ-FILE
              AT END SET PMTQ-EOF TO TRUE
           END-READ
           .

      *>--------------------------------------------------------------*
       3000-PROCESS-RECORD.
      *>   On change of company-id OR SEC code, close current batch
      *>   and open a new one.
           IF WS-FIRST-REC = 'Y'
              MOVE 'N'             TO WS-FIRST-REC
              MOVE PI-COMPANY-ID   TO WS-CURR-COMPANY
              MOVE PI-SEC-CODE     TO WS-CURR-SEC
              PERFORM 3100-OPEN-BATCH
           ELSE
              IF PI-COMPANY-ID NOT = WS-CURR-COMPANY
              OR PI-SEC-CODE   NOT = WS-CURR-SEC
                 PERFORM 4000-WRITE-BATCH-CONTROL
                 MOVE PI-COMPANY-ID TO WS-CURR-COMPANY
                 MOVE PI-SEC-CODE   TO WS-CURR-SEC
                 PERFORM 3100-OPEN-BATCH
              END-IF
           END-IF

           PERFORM 3200-WRITE-ENTRY
           IF PI-ADDENDA-TEXT NOT = SPACES
              PERFORM 3300-WRITE-ADDENDA
           END-IF
           .

      *>--------------------------------------------------------------*
       3100-OPEN-BATCH.
           ADD 1 TO WS-FILE-BATCH
           MOVE 0 TO WS-BAT-EAC, WS-BAT-DEBIT, WS-BAT-CREDIT

           CALL 'HASHCHK' USING 'HASH-INI', WS-DUMMY-RTN,
                                WS-BAT-HASH, WS-FILE-RECCNT,
                                WS-FILE-BLOCKS

           INITIALIZE BATCH-HEADER-REC
           MOVE '5'                TO BH-RECORD-TYPE

      *>   Service Class: 200 mixed; 220 credits-only; 225 debits-only.
      *>   Default to credits-only when this batch is push payment.
           IF IS-CREDIT
              MOVE '220'           TO BH-SERV-CLASS
           ELSE
              MOVE '225'           TO BH-SERV-CLASS
           END-IF

           MOVE PI-COMPANY-NAME    TO BH-COMPANY-NAME
           MOVE PI-COMPANY-ID      TO BH-COMPANY-ID
           MOVE PI-SEC-CODE        TO BH-SEC-CODE
           MOVE 'PAYMENT   '       TO BH-ENTRY-DESC
           MOVE WS-TODAY(3:6)      TO BH-DESC-DATE

      *>   Effective date: caller-supplied YYYYMMDD -> NACHA YYMMDD.
           MOVE PI-EFFECTIVE-DATE(3:6) TO WS-EFF-DATE
           MOVE WS-EFF-DATE        TO BH-EFFECTIVE-DATE
           MOVE SPACES             TO BH-SETTLEMENT-DATE
           MOVE '1'                TO BH-ORIG-STATUS
           MOVE WS-ODFI-RTN(1:8)   TO BH-ORIG-DFI-ID
           MOVE WS-FILE-BATCH      TO BH-BATCH-NUMBER

           WRITE ACH-RECORD FROM BATCH-HEADER-REC
           ADD 1 TO WS-FILE-RECCNT
           .

      *>--------------------------------------------------------------*
       3200-WRITE-ENTRY.
      *>   Validate routing number on every entry; bad RTNs would be
      *>   rejected by the Fed and returned R13.
           CALL 'ROUTNGCK' USING PI-RDFI-ROUTING, WS-RTNCODE
           IF WS-RTNCODE NOT = 0
              PERFORM 8000-LOG-REJECT
              GOBACK
           END-IF

           INITIALIZE ENTRY-DETAIL-REC
           MOVE '6'                  TO ED-RECORD-TYPE
           PERFORM 3210-MAP-TRANCODE
           MOVE PI-RDFI-ROUTING(1:8) TO ED-RDFI-ROUTING
           MOVE PI-RDFI-ROUTING(9:1) TO ED-RDFI-CHECK-DIGIT
           MOVE PI-DDA-NUMBER        TO ED-DFI-ACCOUNT

      *>   Prenotes carry a zero-dollar amount.
           IF PRENOTE-YES
              IF PI-AMOUNT-CENTS > 0
                 PERFORM 8000-LOG-REJECT
                 GOBACK
              END-IF
              MOVE 0 TO WS-AMT-EDIT
           ELSE
              MOVE PI-AMOUNT-CENTS TO WS-AMT-EDIT
           END-IF

           MOVE WS-AMT-EDIT       TO ED-AMOUNT
           MOVE PI-PAYEE-ID       TO ED-INDIVIDUAL-ID
           MOVE PI-PAYEE-NAME     TO ED-INDIVIDUAL-NAME
           MOVE SPACES            TO ED-DISCRETIONARY

           IF PI-ADDENDA-TEXT NOT = SPACES
              MOVE '1'            TO ED-ADDENDA-IND
           ELSE
              MOVE '0'            TO ED-ADDENDA-IND
           END-IF

           CALL 'TRACEGEN' USING 'TRACE-NX', WS-ODFI-RTN, WS-TRACE
           MOVE WS-TRACE          TO ED-TRACE-NUMBER

           WRITE ACH-RECORD FROM ENTRY-DETAIL-REC
           ADD 1 TO WS-FILE-RECCNT
           ADD 1 TO WS-BAT-EAC
           ADD 1 TO WS-FILE-EAC

      *>   Hash and money totals.
           CALL 'HASHCHK' USING 'HASH-ADD', PI-RDFI-ROUTING,
                                WS-BAT-HASH, WS-FILE-RECCNT,
                                WS-FILE-BLOCKS

           IF IS-DEBIT
              ADD WS-AMT-EDIT TO WS-BAT-DEBIT
              ADD WS-AMT-EDIT TO WS-FILE-DEBIT
           ELSE
              ADD WS-AMT-EDIT TO WS-BAT-CREDIT
              ADD WS-AMT-EDIT TO WS-FILE-CREDIT
           END-IF
           .

      *>--------------------------------------------------------------*
       3210-MAP-TRANCODE.
      *>   See EDET.cpy for the canonical mapping.
           EVALUATE TRUE
              WHEN ACCT-CHECKING AND IS-CREDIT AND PRENOTE-NO
                 MOVE '22' TO ED-TRAN-CODE
              WHEN ACCT-CHECKING AND IS-DEBIT  AND PRENOTE-NO
                 MOVE '27' TO ED-TRAN-CODE
              WHEN ACCT-SAVINGS  AND IS-CREDIT AND PRENOTE-NO
                 MOVE '32' TO ED-TRAN-CODE
              WHEN ACCT-SAVINGS  AND IS-DEBIT  AND PRENOTE-NO
                 MOVE '37' TO ED-TRAN-CODE
              WHEN ACCT-CHECKING AND IS-CREDIT AND PRENOTE-YES
                 MOVE '23' TO ED-TRAN-CODE
              WHEN ACCT-CHECKING AND IS-DEBIT  AND PRENOTE-YES
                 MOVE '28' TO ED-TRAN-CODE
              WHEN ACCT-SAVINGS  AND IS-CREDIT AND PRENOTE-YES
                 MOVE '38' TO ED-TRAN-CODE
              WHEN ACCT-SAVINGS  AND IS-DEBIT  AND PRENOTE-YES
                 MOVE '33' TO ED-TRAN-CODE
              WHEN OTHER
                 MOVE '22' TO ED-TRAN-CODE
           END-EVALUATE
           .

      *>--------------------------------------------------------------*
       3300-WRITE-ADDENDA.
           INITIALIZE ADDENDA-REC
           MOVE '7'                  TO AD-RECORD-TYPE
           MOVE '05'                 TO AD-ADDENDA-TYPE
           MOVE PI-ADDENDA-TEXT      TO AD-PAYMENT-INFO
           MOVE 1                    TO AD-ADDENDA-SEQ
           MOVE WS-TRACE(9:7)        TO AD-ENTRY-DETAIL-SEQ

           WRITE ACH-RECORD FROM ADDENDA-REC
           ADD 1 TO WS-FILE-RECCNT
           ADD 1 TO WS-BAT-EAC
           ADD 1 TO WS-FILE-EAC
           .

      *>--------------------------------------------------------------*
       4000-WRITE-BATCH-CONTROL.
           CALL 'HASHCHK' USING 'HASH-FIN', WS-DUMMY-RTN,
                                WS-BAT-HASH, WS-FILE-RECCNT,
                                WS-FILE-BLOCKS

           INITIALIZE BATCH-CONTROL-REC
           MOVE '8'                TO BC-RECORD-TYPE
           MOVE BH-SERV-CLASS      TO BC-SERV-CLASS
           MOVE WS-BAT-EAC         TO BC-ENTRY-ADDA-COUNT
           MOVE WS-BAT-HASH        TO BC-ENTRY-HASH
           MOVE WS-BAT-DEBIT       TO BC-TOTAL-DEBIT
           MOVE WS-BAT-CREDIT      TO BC-TOTAL-CREDIT
           MOVE WS-CURR-COMPANY    TO BC-COMPANY-ID
           MOVE WS-ODFI-RTN(1:8)   TO BC-ORIG-DFI-ID
           MOVE WS-FILE-BATCH      TO BC-BATCH-NUMBER

           WRITE ACH-RECORD FROM BATCH-CONTROL-REC
           ADD 1 TO WS-FILE-RECCNT

      *>   Roll batch hash into file hash.
           ADD WS-BAT-HASH TO WS-FILE-HASH
           .

      *>--------------------------------------------------------------*
       5000-WRITE-FILE-CONTROL.
           ADD 1 TO WS-FILE-RECCNT
           CALL 'HASHCHK' USING 'BLK-CNT ', WS-DUMMY-RTN,
                                WS-FILE-HASH, WS-FILE-RECCNT,
                                WS-FILE-BLOCKS

           INITIALIZE FILE-CONTROL-REC
           MOVE '9'                TO FC-RECORD-TYPE
           MOVE WS-FILE-BATCH      TO FC-BATCH-COUNT
           MOVE WS-FILE-BLOCKS     TO FC-BLOCK-COUNT
           MOVE WS-FILE-EAC        TO FC-ENTRY-ADDA-COUNT
           MOVE WS-FILE-HASH       TO FC-ENTRY-HASH
           MOVE WS-FILE-DEBIT      TO FC-TOTAL-DEBIT
           MOVE WS-FILE-CREDIT     TO FC-TOTAL-CREDIT

           WRITE ACH-RECORD FROM FILE-CONTROL-REC
           .

      *>--------------------------------------------------------------*
       6000-PAD-BLOCK.
      *>   Pad to next 10-record boundary with all-9 records.
           PERFORM UNTIL FUNCTION MOD(WS-FILE-RECCNT, 10) = 0
              WRITE ACH-RECORD FROM WS-PADREC
              ADD 1 TO WS-FILE-RECCNT
           END-PERFORM
           .

      *>--------------------------------------------------------------*
       8000-LOG-REJECT.
           STRING 'REJECT TRACE=' WS-TRACE
                  ' RTN='  PI-RDFI-ROUTING
                  ' RC='   WS-RTNCODE
                  DELIMITED BY SIZE INTO RPT-LINE
           WRITE RPT-LINE
           .

      *>--------------------------------------------------------------*
       9000-CLOSE.
           CLOSE PMTQ-FILE, ACH-FILE, REPORT-FILE
           .
