# Walton v. State

- Court: Court of Criminal Appeals of Texas
- Decided: 29 November 1978
- CourtListener cluster: 2431849
- Block: `TxLaw.Rules.CR.JuryChargeAndPunishment` (`preservesOn`, `reversal`)

## Facts (from the opinion)

Robbery committed on or about 18 July 1975, life under § 12.42(d). The
indictment alleged that Walton intentionally and knowingly caused bodily injury
(§ 29.02(a)(1), without "recklessly"). The application paragraph let the jury
convict if he "intentionally, knowingly, or recklessly caused bodily injury" or
"intentionally or knowingly threatened or placed said owner in fear". Walton
objected that this authorized conviction on theories not alleged; the objection
was not in writing but was "timely dictated to the court reporter in the
presence and consent of the court", and was overruled.

## What the court held

Reversed and remanded. The State's contention that the objection did not comply
with art. 36.14 was rejected (footnote 3):

> "It is true that the objection was not in writing, but it was timely dictated
> to the court reporter in the presence and consent of the court"

## Formalization notes

- Theories are listed as data, one per mental state or mode, and
  `convictsOnUnallegedTheory` is computed from the two lists.
- Objection: `means := .dictated`, before the charge was read ("timely"),
  ground specified, overruled.
- Trial date not stated; 1 March 1976 is assumed. It matters for preservation:
  before 1 September 1975 a dictated objection presented nothing. Reversal would
  follow anyway as fundamental error before *Almanza*.
- The § 12.42(d) life sentence was not decided; not claimed.
