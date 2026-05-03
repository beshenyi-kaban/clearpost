      *>--------------------------------------------------------------*
      *> FHDR  -  NACHA File Header Record (Type 1, 94 bytes)         *
      *>--------------------------------------------------------------*
      *> Position 01     : Record Type Code  (always '1')             *
      *> Position 02-03  : Priority Code     (always '01')            *
      *> Position 04-13  : Immediate Destination (10, leading blank   *
      *>                   then 9-digit RDFI routing number)          *
      *> Position 14-23  : Immediate Origin (10, ODFI routing or EIN) *
      *> Position 24-29  : File Creation Date (YYMMDD)                *
      *> Position 30-33  : File Creation Time (HHMM)                  *
      *> Position 34     : File ID Modifier (A-Z, 0-9)                *
      *> Position 35-37  : Record Size       (always '094')           *
      *> Position 38-39  : Blocking Factor   (always '10')            *
      *> Position 40     : Format Code       (always '1')             *
      *> Position 41-63  : Immediate Destination Name (23, RDFI bank) *
      *> Position 64-86  : Immediate Origin Name (23, ODFI bank)      *
      *> Position 87-94  : Reference Code (8, optional)               *
      *>--------------------------------------------------------------*
       01  FILE-HEADER-REC.
           05  FH-RECORD-TYPE       PIC X(01)  VALUE '1'.
           05  FH-PRIORITY-CODE     PIC X(02)  VALUE '01'.
           05  FH-IMMED-DEST        PIC X(10).
           05  FH-IMMED-ORIGIN      PIC X(10).
           05  FH-FILE-CREATE-DATE  PIC X(06).
           05  FH-FILE-CREATE-TIME  PIC X(04).
           05  FH-FILE-ID-MODIFIER  PIC X(01)  VALUE 'A'.
           05  FH-RECORD-SIZE       PIC X(03)  VALUE '094'.
           05  FH-BLOCKING-FACTOR   PIC X(02)  VALUE '10'.
           05  FH-FORMAT-CODE       PIC X(01)  VALUE '1'.
           05  FH-IMMED-DEST-NAME   PIC X(23).
           05  FH-IMMED-ORIG-NAME   PIC X(23).
           05  FH-REFERENCE-CODE    PIC X(08)  VALUE SPACES.
