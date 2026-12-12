# Aaron v. State

- Court: Court of Criminal Appeals of Texas
- Docket: 51044 (546 S.W.2d 277)
- Decided: opinion 16 June 1976; State's motion for rehearing overruled 16 February 1977
- CourtListener cluster: 1572057
- Block: `TxLaw.Rules.CR.JuryChargeAndPunishment`

## Facts (from the opinion)

Burglary (habitual). The primary offense was committed on 17 February 1973 and
trial began on 8 July 1974. The jury found guilt and two prior felony
convictions and assessed life. To prove the Louisiana prior the State offered a
penitentiary packet. Letters and papers in it referred to three other Louisiana
theft or burglary offenses, not alleged for enhancement. The packet held
informations and sentences for them, without matching cause numbers, the
sentences being for theft where the informations charged burglary, and no
judgments.

## What the court decided

Extraneous convictions may be proved at punishment under art. 37.07, but only
final ones. These were not shown to be final. The error was not harmless, and
the judgment was reversed.

> "A conviction that is not final cannot be used at the punishment stage of a
> trial under Art. 37.07, Sec. 3(a), V.A.C.C.P."

Results checked:

1. The three Louisiana offenses, not shown to be final convictions, were not
   admissible at punishment.
2. A final prior conviction not alleged for enhancement is admissible.

## Formalization notes

- Governing date: the offense, 17 February 1973.
- `convictedOrProbated := false` for the Louisiana offenses rests on the
  absence of any judgment in the packet ("without a sentence no final
  conviction has resulted"). Whether the papers proved finality is the court's
  reading of the record, not something a block computes. The block computes what
  follows: a non-final matter does not come in.
- `couldBeFoundBRD := true` is the assumption most favourable to admission, so
  the result does not depend on the strength of the proof. For a 1973 offense
  the block gives the same answer either way.
- Not modelled: the harm ruling; the variance between "attempted burglary" in
  the indictment and "simple burglary" in the Louisiana sentence; the enhancement
  itself (Penal Code § 12.42).
- Not legal advice.
