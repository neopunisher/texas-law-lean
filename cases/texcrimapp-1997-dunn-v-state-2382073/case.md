# Dunn v. State

- Court: Court of Criminal Appeals of Texas (en banc)
- Docket: 72264
- Decided: 17 September 1997 (951 S.W.2d 478)
- CourtListener cluster: 2382073
- Block: `TxLaw.Rules.CR.StatementsAndSuppression`

## Facts (from the opinion)

The police gave a magistrate affidavits and warrants; he found probable cause
for all and signed all but Dunn's arrest warrant, which he overlooked. Dunn was
arrested on it, and the victim's car keys and a stereo receipt were seized in
the search incident to arrest. The missing signature was noticed only after he
was in custody and was then added. Hours later Dunn, given Miranda warnings and
after saying he understood them, waived his rights and gave a videotaped
statement. He offered no evidence that it was involuntary.

## What the court held

The warrant did not comply with art. 15.02(3), but art. 38.23(b) (good faith)
applies, so the seized items were admissible. The statement was properly
admitted. Affirmed.

> "This appears to be exactly the type of situation intended to be covered by article 38.23(b)."

Results checked:

1. The arrest on the unsigned warrant was in violation of law.
2. The items are nonetheless not excluded (art. 38.23(b)).
3. Rejected: the appellant's claim that they are excluded.
4. The statement was not involuntary and *Miranda* was satisfied.

## Formalization notes

- The arrest date is not given; 1 January 1994 stands in. Any date from
  1 September 1987 gives the same result.
- The missing signature is `formalDefect := true` (a defect of form on a good
  affidavit). It is not entered as `brokeStatute`, though art. 15.02 is a
  statute: entering it so would defeat art. 38.23(b) for every defect of form.
- `officerKnewDefect := false`: the omission was found only after the arrest.
- The court decided the statement only on voluntariness. Whether all the
  art. 38.22 warnings were on the tape is not stated by the majority, so
  admissibility under art. 38.22 is not claimed.
- The `violation` claim is reported *stale* because it takes no day and art.
  38.22 (same block) has since been amended.
- Not legal advice.
