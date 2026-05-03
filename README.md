# clearpost

Batch ACH (NACHA) origination, validation, and returns processing in COBOL.

`clearpost` is a back-office library used by ODFIs to assemble NACHA-formatted
files for the Federal Reserve's FedACH service, validate inbound files (returns,
NOCs, prenotes), and post entries against the demand-deposit ledger. It targets
IBM Enterprise COBOL on z/OS but compiles cleanly under GnuCOBOL 3.x for unit
testing.

## Layout

```
src/        Programs (CBL)
  NACHAVAL  Validate routing numbers, amounts, SEC codes
  NACHAGEN  Build outbound NACHA file from a posting batch
  NACHAPRS  Parse inbound NACHA file (returns, NOC, credits)
  RETPROC   Apply return reason codes (R01..R85) to ledger
  HASHCHK   Compute file/batch hash totals and block count
  ROUTNGCK  ABA routing-number check-digit validation
  TRACEGEN  Generate 15-digit trace numbers
  POSTLDG   Post settled entries to the DDA ledger
  FEEMOD    Compute return / NOC fees
  DRVR      Driver / batch orchestrator
copybooks/  Record layouts (94-byte fixed) and shared structures
jcl/        Sample JCL for production scheduling
tests/      GnuCOBOL test harness
```

## Standards

NACHA Operating Rules (current edition). Records are 94 bytes, fixed.
Files are blocked at 10 records per block; short blocks padded with `9`s.

## Compilation

```
cobc -x -free -Wall src/DRVR.CBL src/*.CBL -o clearpost
```

## Status

Production at two community banks since 2018. Returns processing module
reworked Q1 2024 for UCC Article 4A alignment.
