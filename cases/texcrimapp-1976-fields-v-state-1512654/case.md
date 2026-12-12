# Fields v. State

- Court: Court of Criminal Appeals of Texas
- Decided: 8 December 1976 (opinion on rehearing, 544 S.W.2d 153)
- CourtListener cluster: 1512654
- Block: `TxLaw.Rules.CR.JuryChargeAndPunishment`

## Facts (from the opinion)

On 3 September 1974 two appellants, seen flagging down cars at 2:45 a.m. by an
officer who had arrested them for prostitution before, ran when a second officer
shouted "Police Officer". They were convicted of evading arrest (Class B) by a
jury; the court assessed 30 and 60 days. The charge instructed the jury that it
could convict only if the officer was lawfully attempting to arrest. There was
no objection to the charge and no requested instruction; lawfulness was not a
contested issue at trial. On appeal they said the charge should have instructed
on the law applicable to that question.

## What the court decided

The judgments are affirmed: the evidence sufficed (probable cause), and the
unobjected charge presents no error.

> "In absence of a timely objection to the charge or a special requested charge, no error
> is reflected."

Results checked:

1. The complaint about the charge does not reverse the convictions.
2. It is not fundamental error.

## Formalization notes

- Governing date: the trial; its date is not stated, and 1 January 1975 stands
  in. The appeal was decided in 1976, before *Almanza*.
- `lawNeverApplied := false`: the charge did require a finding that the officer
  was lawfully attempting to arrest. `contested := false` is the opinion's
  statement. No complaint was made.
- **Not tested:** the sufficiency holding. It turns on whether there was
  probable cause to arrest, which `PE.EvadingArrest` takes as a fact field
  (`lawfulAttempt`), so claiming the offense from it would only repeat the
  court's conclusion. The Class B grade was not in dispute, and the block has no
  1974 text.
- Not legal advice.
