      *>--------------------------------------------------------------*
      *> BCTL  -  NACHA Batch Control Record (Type 8, 94 bytes)       *
      *>--------------------------------------------------------------*
       01  BATCH-CONTROL-REC.
           05  BC-RECORD-TYPE       PIC X(01)  VALUE '8'.
           05  BC-SERV-CLASS        PIC X(03).
           05  BC-ENTRY-ADDA-COUNT  PIC 9(06).
           05  BC-ENTRY-HASH        PIC 9(10).
           05  BC-TOTAL-DEBIT       PIC 9(12).
           05  BC-TOTAL-CREDIT      PIC 9(12).
           05  BC-COMPANY-ID        PIC X(10).
           05  BC-MSG-AUTH-CODE     PIC X(19)  VALUE SPACES.
           05  BC-RESERVED          PIC X(06)  VALUE SPACES.
           05  BC-ORIG-DFI-ID       PIC X(08).
           05  BC-BATCH-NUMBER      PIC 9(07).
