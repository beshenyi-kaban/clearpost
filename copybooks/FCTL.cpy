      *>--------------------------------------------------------------*
      *> FCTL  -  NACHA File Control Record (Type 9, 94 bytes)        *
      *>--------------------------------------------------------------*
       01  FILE-CONTROL-REC.
           05  FC-RECORD-TYPE       PIC X(01)  VALUE '9'.
           05  FC-BATCH-COUNT       PIC 9(06).
           05  FC-BLOCK-COUNT       PIC 9(06).
           05  FC-ENTRY-ADDA-COUNT  PIC 9(08).
           05  FC-ENTRY-HASH        PIC 9(10).
           05  FC-TOTAL-DEBIT       PIC 9(12).
           05  FC-TOTAL-CREDIT      PIC 9(12).
           05  FC-RESERVED          PIC X(39)  VALUE SPACES.
