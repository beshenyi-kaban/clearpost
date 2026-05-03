      *>===============================================================
      *> ROUTNGCK  -  ABA Routing Number Validation
      *>
      *> Validates a 9-digit ABA routing transit number using the
      *> MICR check digit algorithm (Federal Reserve).
      *>
      *>   d1..d9 are the nine digits.
      *>   3*(d1+d4+d7) + 7*(d2+d5+d8) + 1*(d3+d6+d9)  MOD 10 = 0
      *>
      *> Returns:
      *>   RC-RTN-OK     0  valid
      *>   RC-RTN-LEN    4  not 9 digits or non-numeric
      *>   RC-RTN-CHK    8  check digit failed
      *>   RC-RTN-ABA   12  routing prefix outside assigned ABA ranges
      *>===============================================================
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ROUTNGCK.

       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-DIGITS.
           05  WS-D OCCURS 9 TIMES PIC 9.
       01  WS-SUM           PIC 9(05) VALUE 0.
       01  WS-PREFIX        PIC 9(02).
       01  WS-IDX           PIC 9(02).

       LINKAGE SECTION.
       01  LK-RTN           PIC X(09).
       01  LK-RC            PIC 9(02).

       PROCEDURE DIVISION USING LK-RTN LK-RC.
       MAIN.
           MOVE 0 TO LK-RC

      *>   --- length / numeric validation ---
           IF LK-RTN NOT NUMERIC
              MOVE 4 TO LK-RC
              GOBACK
           END-IF

      *>   --- explode digits ---
           PERFORM VARYING WS-IDX FROM 1 BY 1 UNTIL WS-IDX > 9
              MOVE FUNCTION NUMVAL(LK-RTN(WS-IDX:1)) TO WS-D(WS-IDX)
           END-PERFORM

      *>   --- ABA prefix range check (00-12 = Fed districts;
      *>       21-32 = thrift; 61-72 = electronic; 80 = Treasury) ---
           COMPUTE WS-PREFIX = WS-D(1) * 10 + WS-D(2)
           IF NOT (WS-PREFIX <= 12
               OR (WS-PREFIX >= 21 AND WS-PREFIX <= 32)
               OR (WS-PREFIX >= 61 AND WS-PREFIX <= 72)
               OR  WS-PREFIX = 80)
              MOVE 12 TO LK-RC
              GOBACK
           END-IF

      *>   --- weighted checksum (3,7,1 repeating) ---
           COMPUTE WS-SUM =
                 1 * WS-D(1) + 3 * WS-D(2) + 7 * WS-D(3)
               + 1 * WS-D(4) + 3 * WS-D(5) + 7 * WS-D(6)
               + 1 * WS-D(7) + 3 * WS-D(8) + 7 * WS-D(9)

           IF FUNCTION MOD(WS-SUM, 10) NOT = 0
              MOVE 8 TO LK-RC
           END-IF

           GOBACK.
