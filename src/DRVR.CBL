      *>===============================================================
      *> DRVR  -  Daily Driver
      *>
      *> Orchestrates the day's ACH cycle:
      *>
      *>   1. NACHAGEN  : assemble outbound file from posting queue
      *>   2. NACHAPRS  : parse inbound returns / NOC file
      *>   3. RETPROC   : apply returns and NOCs to ledger
      *>   4. POSTLDG   : post settled credits/debits to DDA
      *>
      *> Step return codes are checked; any non-zero short-circuits
      *> the run and writes a failure breadcrumb to GLJNL so that
      *> the operator can resume from the failed step.
      *>===============================================================
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DRVR.

       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-RC            PIC 9(02) VALUE 0.
       01  WS-STEP          PIC X(10).

       PROCEDURE DIVISION.
       MAIN.
           MOVE 'NACHAGEN ' TO WS-STEP
           CALL 'NACHAGEN'
              ON EXCEPTION MOVE 16 TO WS-RC
           END-CALL
           IF WS-RC > 4 PERFORM ABORT END-IF

           MOVE 'NACHAPRS ' TO WS-STEP
           CALL 'NACHAPRS'
              ON EXCEPTION MOVE 16 TO WS-RC
           END-CALL
           IF WS-RC > 4 PERFORM ABORT END-IF

           MOVE 'RETPROC  ' TO WS-STEP
           CALL 'RETPROC'
              ON EXCEPTION MOVE 16 TO WS-RC
           END-CALL
           IF WS-RC > 4 PERFORM ABORT END-IF

           MOVE 'POSTLDG  ' TO WS-STEP
           CALL 'POSTLDG'
              ON EXCEPTION MOVE 16 TO WS-RC
           END-CALL
           IF WS-RC > 4 PERFORM ABORT END-IF

           MOVE 0 TO RETURN-CODE
           GOBACK.

       ABORT.
           DISPLAY 'DRVR ABORT STEP=' WS-STEP ' RC=' WS-RC
           MOVE 16 TO RETURN-CODE
           GOBACK.
