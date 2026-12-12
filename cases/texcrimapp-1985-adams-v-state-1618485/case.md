# Adams v. State

- Court: Court of Criminal Appeals of Texas
- Decided: 27 February 1985 (opinion by W.C. Davis, J.)
- CourtListener cluster: 1618485
- Block: `TxLaw.Rules.CR.StatementsAndSuppression`

## Facts (from the opinion)

The appellant was convicted of murdering a woman on 15 July 1978. Valerie
Campbell, a co-defendant, testified that she and the appellant went to the
victim's house, where the appellant stabbed and beat her, and that Campbell held
a towel over her mouth and tied her hands. A neighbour testified that shortly
after 9 a.m. that day the appellant, in a blue pants suit, came to her door and
called Campbell in, and saw no one else with them. The blue pants suit was found
at the scene covered in blood and rolled up in a bloody sheet, and the
appellant's fingerprint was on a file cabinet. The jury was told Campbell was an
accomplice as a matter of law.

## What the court decided

Affirmed: the accomplice testimony was corroborated.

> "There is no shortage of evidence tending to connect appellant with the
> murder."

## Formalization notes

- `chargedSameOrLesser := true`: the opinion calls her a co-defendant.
- The neighbour's testimony is `withAccompliceNearOffense`; the fingerprint and
  the bloody clothing are together one `physicalTrace` entry.
- Only art. 38.14 is used. The claims are marked stale by the checker because
  the block's heading also names arts. 38.22 and 38.23, amended since 1978, and
  these rules take no date. Art. 38.14 has not changed, so the mark does not
  matter here.
- The photographs, the appellant's statements and the deadly-weapon finding are
  not tested.

Not legal advice.
