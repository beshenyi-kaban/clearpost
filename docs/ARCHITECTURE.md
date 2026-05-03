# clearpost — Architecture

## Cycle overview

```
+-----------+     +----------+      +----------+      +---------+
| Posting   | --> | NACHAGEN | -->  | ACHFILE  | -->  | FedACH  |
| Queue     |     |          |      | (94B FB) |      | (RDFI)  |
+-----------+     +----------+      +----------+      +---------+
                                                            |
                                                            v
                                                       +---------+
                                                       | Returns |
                                                       | / NOC   |
                                                       +---------+
                                                            |
                                          +-----------------+
                                          v
                                   +----------+    +---------+
                                   | NACHAPRS | -> | RETPROC |
                                   +----------+    +---------+
                                                        |
                                                        v
                                                   +---------+
                                                   | DDA L/G |
                                                   +---------+
```

## File contracts

| DD       | Format        | Producer  | Consumer  |
|----------|---------------|-----------|-----------|
| PMTQ     | 240B FB       | upstream  | NACHAGEN  |
| ACHFILE  | 94B FB / x10  | NACHAGEN  | FedACH    |
| INACH    | 94B FB / x10  | FedACH    | NACHAPRS  |
| EVTQ     | 200B FB       | NACHAPRS  | RETPROC   |
| PSTREG   | VSAM KSDS     | NACHAGEN  | RETPROC   |
| SETTLE   | 120B FB       | FedACH    | POSTLDG   |
| GLJNL    | 132B FB       | RETPROC   | downstream|

## Hashing & control totals

* Entry hash uses the 8-digit routing transit prefix (positions
  4-11 of the type-6 record), summed across all entries in the
  scope (batch or file), with the rightmost 10 digits retained.
* The block count is the total physical records in the file
  (including the file header and file-control record) divided
  by the blocking factor of 10, rounded up.
* The pad block writes all-9 records to bring the file to the
  next 10-record boundary.

## Tran-code matrix

| Tran | Direction | Account  | Prenote |
|------|-----------|----------|---------|
| 22   | Credit    | Checking | No      |
| 23   | Credit    | Checking | Yes     |
| 27   | Debit     | Checking | No      |
| 28   | Debit     | Checking | Yes     |
| 32   | Credit    | Savings  | No      |
| 33   | Credit    | Savings  | Yes     |
| 37   | Debit     | Savings  | No      |
| 38   | Debit     | Savings  | Yes     |

## Returns lifecycle

1. NACHAPRS reads the inbound file and dispatches addenda-99
   records as RTN events.
2. RETPROC looks up the original posting in PSTREG by trace
   number, applies the action coded in the return-code table
   (`X`/`R`/`N`/`A`), and rewrites the register status.
3. FEEMOD is invoked to compute the per-return fee, applied
   against the originator's billing account at month-end.

## Effective date handling

NACHAGEN expects the upstream feed to supply an `effective_date`
that is already 1-2 banking days forward; no calendar adjustment
is applied here.

## Reconciliation

GLJNL is consumed by the daily GL feed; downstream reconciliation
matches `POSTED` lines to the SETTLE feed and `REV` lines back
to the originating posting.
