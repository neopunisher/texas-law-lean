# Dickerson v. State

- Court: Court of Criminal Appeals of Texas
- Decided: 18 October 1978
- CourtListener cluster: 2443895
- Block: `TxLaw.Rules.CR.CriminalLimitations`

## Facts (from the opinion)

After Ex parte Dickerson (cluster 1526894), a new indictment presented 8 June
1977 charged the same burglary of 29 January 1971. To show tolling it alleged a
complaint filed 26 June 1974, an indictment returned 12 February 1976, and the
holding of 13 April 1977 that that indictment was invalid. Dickerson was
convicted and sentenced to eleven years.

## What the court decided

Reversed and the indictment dismissed. A complaint in justice court does not
toll limitations on a felony, so the pleaded facts did not show tolling:

> "The filing of a complaint in justice court does not toll the running of the period of limitations in a felony case."

Results checked:

1. Burglary: five years.
2. Out of time with nothing excluded.
3. Still out of time if the pendency of the 1976 indictment is excluded.

## Formalization notes

- Governing date: the offense, 29 January 1971.
- The justice court complaint is left out of `pendingDays`: art. 12.05(c) counts
  pendency only for a charge filed "in a court of competent jurisdiction".
  Which court is competent is decided by no block, and this is the question
  the case turns on. Entered as a pending complaint from 26 June 1974 to 13
  April 1977, the block would find the 1977 indictment in time.
- `t_c` takes `competentCourt`, and the `Dates.pendingDays` docstring now says
  that pendency begins only on filing in a court of competent jurisdiction.
  Which court is competent is still for the caller.
- The 1976 indictment was itself filed after the five years had run. Claim 3
  counts it anyway, as art. 12.05(b) reads, and the result is the same.
