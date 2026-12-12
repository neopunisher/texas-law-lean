# Duron v. State

- Court: Court of Criminal Appeals of Texas (en banc)
- Docket: No. 0568-96 (956 S.W.2d 547)
- Decided: 8 October 1997
- CourtListener cluster: 1629039
- Block: `TxLaw.Rules.CR.PleasAndWaivers` (art. 1.14(b))

## Facts (from the opinion and the indictment it sets out)

An indictment presented on 21 June 1994 alleged that on or about 2 April 1994
Duron, with intent to arouse his own sexual desire, had sexual contact with a
child under 17, not his spouse, "by rubbing his penis between [A.B.'s] legs".
He did not object to it. On 22 September 1994 he waived a jury, pleaded guilty
and confessed in the terms of the indictment; two years. On appeal he argued
that legs are not in the definition of "sexual contact", so the paper charged no
offense and was not an indictment.

## What the court held

The paper is an indictment: it alleges all the statutory elements and accuses
him of an offense, even with added facts that may point to innocence, so the
complaint was not available on appeal without an objection before trial.

> "there is no doubt that the State intended to accuse appellant of indecency with a child"

The judgment of the court of appeals was affirmed.

Results checked:

1. The paper is a charging instrument.
2. The complaint is forfeited under art. 1.14(b).

## Formalization notes

- Governing date: the presentment, 21 June 1994 (art. 1.14(b) keys on it).
- `defect := .showsDefenseOrBar`: facts on the face of the instrument said to
  show no offense. `offenseIdentifiable := true`: the paper pleads the elements
  of § 21.11(a)(1) in its words. `objected := none`. `trialDay`: the day of the
  plea, 22 September 1994.
- `forfeited` picks the law by the day of presentment (before or after
  1 December 1985), so the statements name that day.
- **Not decided, not claimed:** whether rubbing the penis between a child's legs
  is "sexual contact". The dated indecency rule would answer `none` for 1994
  where only `touchedChildWithIntimatePart` is set.
