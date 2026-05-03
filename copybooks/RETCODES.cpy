      *>--------------------------------------------------------------*
      *> RETCODES  -  Return reason code dispatch table.              *
      *> Reference: NACHA Operating Rules, Appendix Four.             *
      *> RC-ACTION values:                                            *
      *>   'X'  Hard return -> reverse posting, debit suspense        *
      *>   'R' Re-presentable (RCK / NSF first attempt)              *
      *>   'N'  Notify customer only, no posting reversal             *
      *>   'A'  Account update required (NOC, addresses)              *
      *>--------------------------------------------------------------*
       01  RETURN-CODE-TABLE.
           05  FILLER OCCURS 18 TIMES INDEXED BY RC-IDX.
              10  RC-CODE          PIC X(03).
              10  RC-ACTION        PIC X(01).
              10  RC-DAYS-LIMIT    PIC 9(03).
              10  RC-DESC          PIC X(40).

       01  RETURN-CODE-INIT.
      *>   Code Action  Days  Description
           05  FILLER PIC X(47) VALUE
               'R01X002Insufficient funds                          '.
           05  FILLER PIC X(47) VALUE
               'R02X002Account closed                              '.
           05  FILLER PIC X(47) VALUE
               'R03X002No account / unable to locate account       '.
           05  FILLER PIC X(47) VALUE
               'R04X002Invalid account number structure            '.
           05  FILLER PIC X(47) VALUE
               'R05X060Unauthorized debit to consumer account      '.
           05  FILLER PIC X(47) VALUE
               'R06X002Returned per ODFI request                   '.
           05  FILLER PIC X(47) VALUE
               'R07X060Authorization revoked by customer           '.
           05  FILLER PIC X(47) VALUE
               'R08X002Payment stopped                             '.
           05  FILLER PIC X(47) VALUE
               'R09R002Uncollected funds                           '.
           05  FILLER PIC X(47) VALUE
               'R10X060Customer advises originator not authorized  '.
           05  FILLER PIC X(47) VALUE
               'R11X060Customer advises entry not in accordance    '.
           05  FILLER PIC X(47) VALUE
               'R14X002Representative payee deceased               '.
           05  FILLER PIC X(47) VALUE
               'R15X002Beneficiary or account holder deceased      '.
           05  FILLER PIC X(47) VALUE
               'R16X002Account frozen / OFAC match                 '.
           05  FILLER PIC X(47) VALUE
               'R17X002File record edit criteria                   '.
           05  FILLER PIC X(47) VALUE
               'R20X002Non-transaction account                     '.
           05  FILLER PIC X(47) VALUE
               'R23N002Credit entry refused by receiver            '.
           05  FILLER PIC X(47) VALUE
               'R29X002Corporate customer advises not authorized   '.
