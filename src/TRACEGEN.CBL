      *>===============================================================
      *> TRACEGEN  -  Generate 15-digit NACHA Trace Numbers
      *>
      *> Trace number layout:
      *>   Positions 1-8   ODFI routing transit prefix (first 8 digits
      *>                   of the originating bank's routing number).
      *>   Positions 9-15  Sequence number, monotonically increasing
      *>                   within the file.
      *>
      *> The sequence counter resets at the start of each file; callers
      *> invoke 'TRACE-INI' before the first call of a run.
      *>===============================================================
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TRACEGEN.

       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-COUNTER         PIC 9(07) VALUE 0.
       01  WS-PREFIX          PIC X(08).

       LINKAGE SECTION.
       01  LK-OP              PIC X(08).
       01  LK-ODFI-RTN        PIC X(09).
       01  LK-TRACE-OUT       PIC X(15).

       PROCEDURE DIVISION USING LK-OP, LK-ODFI-RTN, LK-TRACE-OUT.
       MAIN.
           EVALUATE LK-OP
               WHEN 'TRACE-IN'
                   MOVE LK-ODFI-RTN(1:8) TO WS-PREFIX
               WHEN 'TRACE-NX'
                   ADD 1 TO WS-COUNTER
                   STRING WS-PREFIX
                          WS-COUNTER
                          DELIMITED BY SIZE INTO LK-TRACE-OUT
           END-EVALUATE
           GOBACK.
