      *>--------------------------------------------------------------*
      *> POSTREC  -  Internal posting batch input record              *
      *> Read by NACHAGEN from the upstream payments queue (PMTQ).    *
      *> Amounts in cents (USD), no implied decimal.                  *
      *>--------------------------------------------------------------*
       01  POST-INPUT-REC.
           05  PI-BATCH-ID          PIC X(08).
           05  PI-PAYMENT-ID        PIC X(20).
           05  PI-COMPANY-ID        PIC X(10).
           05  PI-COMPANY-NAME      PIC X(16).
           05  PI-SEC-CODE          PIC X(03).
           05  PI-RDFI-ROUTING      PIC X(09).
           05  PI-DDA-NUMBER        PIC X(17).
           05  PI-ACCT-TYPE         PIC X(01).
              88 ACCT-CHECKING      VALUE 'C'.
              88 ACCT-SAVINGS       VALUE 'S'.
           05  PI-DR-CR             PIC X(01).
              88 IS-DEBIT           VALUE 'D'.
              88 IS-CREDIT          VALUE 'C'.
           05  PI-AMOUNT-CENTS      PIC 9(11).
           05  PI-PAYEE-ID          PIC X(15).
           05  PI-PAYEE-NAME        PIC X(22).
           05  PI-EFFECTIVE-DATE    PIC X(08).
           05  PI-IS-PRENOTE        PIC X(01).
              88 PRENOTE-YES        VALUE 'Y'.
              88 PRENOTE-NO         VALUE 'N'.
           05  PI-ADDENDA-TEXT      PIC X(80).
