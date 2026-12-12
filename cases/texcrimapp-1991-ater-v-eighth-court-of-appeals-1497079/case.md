# Ater v. Eighth Court of Appeals

- Court: Court of Criminal Appeals of Texas (en banc), No. 71131
- Decided: 16 January 1991 (802 S.W.2d 241)
- CourtListener cluster: 1497079
- Block: `TxLaw.Rules.CR.HabeasCorpus`

## Facts (from the opinion)

A defendant pleaded guilty to aggravated assault (ten years, probated). Probation
was later revoked; on appeal the Eighth Court of Appeals reformed the judgment to
delete the grant of probation, leaving the ten years. The defendant then asked
that court, by mandamus, to set the conviction aside as void, and it ordered the
trial judges to vacate the judgment. The judges sought mandamus against it.

## What the court decided

The Court of Appeals clearly abused its discretion: the defendant's remedy was a
writ under art. 11.07, and only the Court of Criminal Appeals may grant relief
from a final felony conviction.

> "We are the only court with jurisdiction in final post-conviction felony proceedings."

## Formalization notes

- Governing date: the Court of Appeals' mandamus order (11 July 1990).
- `disposition := .sentence`: after the reformed judgment the ten-year sentence
  is in effect. `appealOpen := false`: the appeal was over (the court treats the
  conviction as final).
- Not modelled: the mandamus standard. The block's
  `appealsCourtMayHearMandamus` is about material for a future application
  (*Padieu*) and was not used.
- The forum and article claims are reported *stale*: `vehicle` and
  `mayGrantRelief` take no day. They hold under today's text, and the text the
  court applied, art. 11.07, § 3, said the same about the Court of Criminal
  Appeals' exclusive authority.
