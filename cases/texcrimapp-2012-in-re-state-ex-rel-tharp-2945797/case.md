# In re State ex rel. Tharp

- Court: Court of Criminal Appeals of Texas
- Docket: AP-76,916
- Decided: 14 November 2012
- CourtListener cluster: 2945797
- Blocks: `TxLaw.Rules.CR.PleasAndWaivers`, `TxLaw.Rules.CR.JuryChargeAndPunishment`

## Facts (from the opinion)

Faulkner was charged with felony DWI. The judge rejected a plea agreement and
set a jury trial; Faulkner elected to have the judge assess punishment. After
the jury was sworn he pleaded guilty before it. The State would not consent to
a waiver of the jury, and asked that the jury assess punishment. The judge ruled
that he would assess it himself.

## What the court decided

Mandamus conditionally granted. A plea of guilty before the jury makes the trial
unitary; to take punishment from the jury the defendant needed a waiver under
art. 1.13, with the State's consent, and art. 37.07's election did not apply.

> "To waive a jury under Article 1.13, the defendant must have the State's consent."

## Formalization notes

- Governing date: the plea before the jury. Not given (cause CR2011-325);
  1 June 2012 stands in.
- The block's `Waiver` does not separate waiving the jury on guilt from waiving
  it on punishment; `mayTryWithoutJury` is read here as "may the judge take the
  case from the jury".
- `stateAgreed := false` (both sides agreed the State did not consent).
  `stateSigned` and `stateFiledBeforePlea` are false for the same reason.
- Art. 26.14 (a jury assesses punishment on a felony guilty plea unless waived)
  is not modelled. `JuryChargeAndPunishment.juryAssesses` was looked at and not
  used: it is § 2(b) of art. 37.07, which this opinion says does not reach a
  plea of guilty, and it takes no argument for the plea. Only `bifurcated`
  (§ 2(a)) is used.
