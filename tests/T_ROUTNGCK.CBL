      *>===============================================================
      *> T_ROUTNGCK  -  Unit harness for ROUTNGCK
      *>
      *> Compile:
      *>   cobc -x -free tests/T_ROUTNGCK.CBL src/ROUTNGCK.CBL
      *>===============================================================
       IDENTIFICATION DIVISION.
       PROGRAM-ID. T-ROUTNGCK.

       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-RC PIC 9(02).
       01  WS-CASES.
      *>     Routing       Expected
           05  FILLER PIC X(11) VALUE '021000021 0'.
           05  FILLER PIC X(11) VALUE '091000019 0'.
           05  FILLER PIC X(11) VALUE '011000015 0'.
           05  FILLER PIC X(11) VALUE '123456789 8'.
           05  FILLER PIC X(11) VALUE '00000000A 4'.
           05  FILLER PIC X(11) VALUE '999999999 12'.
       01  WS-CASE-TBL REDEFINES WS-CASES.
           05  WS-CASE OCCURS 6 TIMES.
              10 WS-RTN  PIC X(09).
              10 FILLER  PIC X(01).
              10 WS-EXP  PIC 9(02).
       01  I PIC 9(02).
       01  WS-PASS PIC 9(02) VALUE 0.
       01  WS-FAIL PIC 9(02) VALUE 0.

       PROCEDURE DIVISION.
       MAIN.
           PERFORM VARYING I FROM 1 BY 1 UNTIL I > 6
              CALL 'ROUTNGCK' USING WS-RTN(I), WS-RC
              IF WS-RC = WS-EXP(I)
                 ADD 1 TO WS-PASS
                 DISPLAY 'PASS ' WS-RTN(I) ' RC=' WS-RC
              ELSE
                 ADD 1 TO WS-FAIL
                 DISPLAY 'FAIL ' WS-RTN(I)
                         ' RC=' WS-RC ' EXP=' WS-EXP(I)
              END-IF
           END-PERFORM
           DISPLAY 'PASS=' WS-PASS ' FAIL=' WS-FAIL
           GOBACK.
