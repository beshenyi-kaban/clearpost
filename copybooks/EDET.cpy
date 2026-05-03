      *>--------------------------------------------------------------*
      *> EDET  -  NACHA Entry Detail Record (Type 6, 94 bytes)        *
      *>--------------------------------------------------------------*
      *> Transaction Codes:                                           *
      *>   22  Checking credit                                        *
      *>   27  Checking debit                                         *
      *>   32  Savings credit                                         *
      *>   37  Savings debit                                          *
      *>   23  Checking prenote credit                                *
      *>   28  Checking prenote debit                                 *
      *>   33  Savings prenote credit                                 *
      *>   38  Savings prenote debit                                  *
      *>--------------------------------------------------------------*
       01  ENTRY-DETAIL-REC.
           05  ED-RECORD-TYPE       PIC X(01)  VALUE '6'.
           05  ED-TRAN-CODE         PIC X(02).
           05  ED-RDFI-ROUTING      PIC X(08).
           05  ED-RDFI-CHECK-DIGIT  PIC X(01).
           05  ED-DFI-ACCOUNT       PIC X(17).
           05  ED-AMOUNT            PIC 9(10).
           05  ED-INDIVIDUAL-ID     PIC X(15).
           05  ED-INDIVIDUAL-NAME   PIC X(22).
           05  ED-DISCRETIONARY     PIC X(02).
           05  ED-ADDENDA-IND       PIC X(01)  VALUE '0'.
           05  ED-TRACE-NUMBER      PIC X(15).
