# Board of Pardons & Paroles ex rel. Keene v. Court of Appeals for the Eighth District

- Court: Court of Criminal Appeals of Texas (en banc), No. 72062
- Decided: 28 June 1995 (910 S.W.2d 481)
- CourtListener cluster: 1637927
- Block: `TxLaw.Rules.CR.HabeasCorpus`

## Facts (from the opinion)

Delgado, convicted of murder in 1981 (25 years), was paroled in 1989. In 1994-95
a blue warrant issued and parole was revoked. On 15 February 1995 he applied for
habeas corpus to a district judge (not the convicting court), complaining of
irregularities in the revocation. The judge and a magistrate granted partial
relief and bail, holding they could because revocation was not yet final.

## What the court decided

Mandamus granted: a parole revocation complaint must be brought under art.
11.07, and only the Court of Criminal Appeals may grant relief.

> "Article 11.07 provides the exclusive means to challenge a final felony conviction."

## Formalization notes

- Governing date: the district court application, 15 February 1995.
- `inCustody := true`: on parole or held on the warrant ("Parole is a form of
  restraint"). `attacks := .sentenceAdministration`.
- The trial judge who acted is entered as the forum `convictingCourt` (the block
  has no "other district court"); no forum but the Court of Criminal Appeals
  passes, so the choice does not matter.
- Dates in the Clinton concurrence (1994) differ from the majority's (1995);
  the majority's are used.
- Not modelled: the mandamus standard; bail.
- The forum and article claims are reported *stale*: `vehicle` and
  `mayGrantRelief` take no day. They hold under today's text, and the text the
  court applied, art. 11.07, § 3, said the same about the Court of Criminal
  Appeals' exclusive authority.
