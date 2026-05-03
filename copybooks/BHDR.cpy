      *>--------------------------------------------------------------*
      *> BHDR  -  NACHA Batch Header Record (Type 5, 94 bytes)        *
      *>--------------------------------------------------------------*
      *> Service Class Codes (BH-SERV-CLASS):                         *
      *>   200  Mixed debits and credits                              *
      *>   220  Credits only                                          *
      *>   225  Debits only                                           *
      *>   280  Automated accounting advices                          *
      *>--------------------------------------------------------------*
       01  BATCH-HEADER-REC.
           05  BH-RECORD-TYPE       PIC X(01)  VALUE '5'.
           05  BH-SERV-CLASS        PIC X(03).
           05  BH-COMPANY-NAME      PIC X(16).
           05  BH-COMPANY-DISC      PIC X(20).
           05  BH-COMPANY-ID        PIC X(10).
           05  BH-SEC-CODE          PIC X(03).
           05  BH-ENTRY-DESC        PIC X(10).
           05  BH-DESC-DATE         PIC X(06).
           05  BH-EFFECTIVE-DATE    PIC X(06).
           05  BH-SETTLEMENT-DATE   PIC X(03)  VALUE SPACES.
           05  BH-ORIG-STATUS       PIC X(01)  VALUE '1'.
           05  BH-ORIG-DFI-ID       PIC X(08).
           05  BH-BATCH-NUMBER      PIC 9(07).
