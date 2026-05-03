      *>===============================================================
      *> FEEMOD  -  Compute return / NOC fees
      *>
      *> Fee schedule (cents):
      *>   Administrative returns (R02-R04, R06, R08, R20)   500
      *>   Unauthorized returns   (R05, R07, R10, R11, R29) 2500
      *>   NSF / Uncollected      (R01, R09)                 350
      *>   Notification of change (any C0x)                  150
      *>   Death-related          (R14, R15)                   0
      *>   Other                                             500
      *>
      *> Volume discount: a company billing more than 10,000 returns
      *> in the current month receives a 10% discount on the total.
      *>===============================================================
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FEEMOD.

       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-COMPANY-PREV   PIC X(10) VALUE SPACES.
       01  WS-MONTH-COUNT    PIC 9(06) VALUE 0.
       01  WS-RAW-FEE        PIC 9(05).
       01  WS-DISCOUNT       PIC 9(05).

       LINKAGE SECTION.
       01  LK-REASON         PIC X(03).
       01  LK-COMPANY        PIC X(10).
       01  LK-FEE            PIC 9(05).

       PROCEDURE DIVISION USING LK-REASON, LK-COMPANY, LK-FEE.
       MAIN.
           ADD 1 TO WS-MONTH-COUNT
           IF LK-COMPANY NOT = WS-COMPANY-PREV
              MOVE 0 TO WS-MONTH-COUNT
              MOVE LK-COMPANY TO WS-COMPANY-PREV
           END-IF

           EVALUATE LK-REASON
              WHEN 'R01' WHEN 'R09'
                 MOVE 350  TO WS-RAW-FEE
              WHEN 'R02' WHEN 'R03' WHEN 'R04' WHEN 'R06'
              WHEN 'R08' WHEN 'R20'
                 MOVE 500  TO WS-RAW-FEE
              WHEN 'R05' WHEN 'R07' WHEN 'R10' WHEN 'R11'
              WHEN 'R29'
                 MOVE 2500 TO WS-RAW-FEE
              WHEN 'R14' WHEN 'R15'
                 MOVE 0    TO WS-RAW-FEE
              WHEN OTHER
                 IF LK-REASON(1:1) = 'C'
                    MOVE 150 TO WS-RAW-FEE
                 ELSE
                    MOVE 500 TO WS-RAW-FEE
                 END-IF
           END-EVALUATE

           IF WS-MONTH-COUNT > 10000
              COMPUTE WS-DISCOUNT = WS-RAW-FEE / 10
              COMPUTE LK-FEE      = WS-RAW-FEE - WS-DISCOUNT
           ELSE
              MOVE WS-RAW-FEE TO LK-FEE
           END-IF

           GOBACK.
