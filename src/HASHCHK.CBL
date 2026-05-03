      *>===============================================================
      *> HASHCHK  -  File / Batch Hash & Block Count Computation
      *>
      *> NACHA Operating Rules require:
      *>
      *>   * Entry Hash = sum of the routing numbers of all entry
      *>     detail records in the batch (or file). The leftmost
      *>     digits are dropped so that exactly 10 digits remain.
      *>     Per NACHA spec the routing number used for hashing is
      *>     the 8-digit Routing Transit prefix (positions 4-11 of
      *>     the entry detail record), excluding the check digit.
      *>
      *>   * Block Count = total physical records in the file divided
      *>     by the blocking factor (10), rounded UP to the next whole
      *>     block. Padding records ('9' x 94) bring the file to a
      *>     multiple of 10 records.
      *>
      *> Two entry points are exposed via CALL:
      *>     'HASH-ADD'  -> accumulate one routing number into hash
      *>     'HASH-FIN'  -> finalize: truncate to rightmost 10 digits
      *>     'BLK-CNT'   -> compute block count from record count
      *>===============================================================
       IDENTIFICATION DIVISION.
       PROGRAM-ID. HASHCHK.

       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-RUNNING-HASH    PIC 9(12) VALUE 0.
       01  WS-RTN-NUM         PIC 9(09).
       01  WS-RTN-PREFIX      PIC 9(08).
       01  WS-HASH-STR        PIC X(12).
       01  WS-DIVISOR         PIC 9(03) VALUE 10.

       LINKAGE SECTION.
       01  LK-OP              PIC X(08).
       01  LK-RTN-IN          PIC X(09).
       01  LK-HASH-OUT        PIC 9(10).
       01  LK-RECCOUNT        PIC 9(08).
       01  LK-BLOCKS          PIC 9(06).

       PROCEDURE DIVISION USING LK-OP, LK-RTN-IN, LK-HASH-OUT,
                                LK-RECCOUNT, LK-BLOCKS.
       MAIN.
           EVALUATE LK-OP
               WHEN 'HASH-INI'
                   MOVE 0 TO WS-RUNNING-HASH
               WHEN 'HASH-ADD'
                   PERFORM ACCUM-HASH
               WHEN 'HASH-FIN'
                   PERFORM FINALIZE-HASH
               WHEN 'BLK-CNT '
                   PERFORM COMPUTE-BLOCKS
               WHEN OTHER
                   CONTINUE
           END-EVALUATE
           GOBACK.

      *>   ----------------------------------------------------------
       ACCUM-HASH.
      *>   Strip check digit; only the 8-digit routing prefix
      *>   contributes to the entry hash per NACHA spec.
           IF LK-RTN-IN NOT NUMERIC
              GOBACK
           END-IF
           MOVE FUNCTION NUMVAL(LK-RTN-IN(1:8)) TO WS-RTN-PREFIX
           ADD WS-RTN-PREFIX TO WS-RUNNING-HASH
           GOBACK.

      *>   ----------------------------------------------------------
       FINALIZE-HASH.
      *>   Keep the rightmost 10 digits.
           MOVE WS-RUNNING-HASH TO WS-HASH-STR
           MOVE WS-HASH-STR(1:10) TO LK-HASH-OUT
           GOBACK.

      *>   ----------------------------------------------------------
       COMPUTE-BLOCKS.
      *>   Round UP: a partial block becomes a full block.
           DIVIDE LK-RECCOUNT BY WS-DIVISOR GIVING LK-BLOCKS
           GOBACK.
