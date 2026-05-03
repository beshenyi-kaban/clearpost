      *>--------------------------------------------------------------*
      *> ADDA  -  NACHA Addenda Record (Type 7, 94 bytes)             *
      *>--------------------------------------------------------------*
      *> Addenda Type Codes:                                          *
      *>   05  Standard CCD/PPD/CTX payment-related information       *
      *>   98  Notification of Change (NOC)                           *
      *>   99  Return Entry                                           *
      *>--------------------------------------------------------------*
       01  ADDENDA-REC.
           05  AD-RECORD-TYPE       PIC X(01)  VALUE '7'.
           05  AD-ADDENDA-TYPE      PIC X(02)  VALUE '05'.
           05  AD-PAYMENT-INFO      PIC X(80).
           05  AD-ADDENDA-SEQ       PIC 9(04).
           05  AD-ENTRY-DETAIL-SEQ  PIC 9(07).

      *>--------------------------------------------------------------*
      *> Return-specific addenda overlay (Type Code 99).              *
      *> Used by RETPROC. Reason code in pos 4-6.                     *
      *>--------------------------------------------------------------*
       01  RETURN-ADDENDA-REC.
           05  RA-RECORD-TYPE       PIC X(01)  VALUE '7'.
           05  RA-ADDENDA-TYPE      PIC X(02)  VALUE '99'.
           05  RA-RETURN-REASON     PIC X(03).
           05  RA-ORIG-TRACE        PIC X(15).
           05  RA-DATE-OF-DEATH     PIC X(06)  VALUE SPACES.
           05  RA-ORIG-RDFI         PIC X(08).
           05  RA-ADDENDA-INFO      PIC X(44).
           05  RA-ADDENDA-SEQ       PIC 9(04).
           05  RA-ENTRY-DETAIL-SEQ  PIC 9(07).
