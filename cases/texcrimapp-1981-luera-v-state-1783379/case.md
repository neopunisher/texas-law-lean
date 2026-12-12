# Luera v. State

- Court: Court of Criminal Appeals of Texas, Panel No. 3 (Odom, J.); State's motion for rehearing denied en banc (T. G. Davis, J.)
- Decided: 21 October 1981; rehearing denied 26 October 1983 (658 S.W.2d 566)
- CourtListener cluster: 1783379
- Block: `TxLaw.Rules.CR.JuryChargeAndPunishment` (arts. 36.19, 37.09)

## Facts (from the opinion)

Appellant fired a shotgun at Charles Robinson's truck. The attempted murder
count alleged that with intent to commit murder he attempted to cause
Robinson's death "by shooting at the said Charles Robinson with a gun and
narrowly missing" him. The charge submitted aggravated assault as a lesser
included offense on two theories: causing bodily injury with a gun, or
threatening imminent bodily injury with a gun. No objection to the charge.
Convicted of aggravated assault (five years).

## What the court decided

Reversed: the bodily-injury theory was not included in an indictment that
alleged a miss, so the charge authorized a conviction on an unalleged theory,
which is fundamental error.

> "The first of the two theories submitted in this paragraph of the charge is not included within the acts constituting attempted murder as alleged in the indictment."

Results checked:

1. The threat theory is included in the attempted murder count.
2. The bodily-injury theory is not.
3. The conviction is reversed although no objection was made.

## Formalization notes

- Governing date: the offense date is not stated; 1 January 1978 stands in.
- Appeal decided on rehearing, 26 October 1983, before *Almanza*. The trial date
  is a stand-in.
- The attempted murder count is encoded with `attempt := true` and `injury := 0`:
  it alleges a miss, so no injury is required to establish it. The block's
  docstring of `attempt` ("an attempt to commit the offense the other fields
  describe") would instead put death in `injury`; with that encoding clause (1)
  would admit the bodily-injury theory, which the court rejects.
- Both lesser theories carry the gun as an element.

## Analysis (claim 1 fails: suspected block error)

`lesserIncluded` returns `false` for every completed offense when the offense
charged is an attempt, because it then runs only art. 37.09(4). Clause (1), "it
is established by proof of the same or less than all the facts required to
establish the commission of the offense charged", is not limited that way;
`s3709_1` is `true` for the threat theory. The court treats that theory as
properly submitted. The rejection in claim 2 therefore agrees for the wrong
reason under `lesserIncluded`, so claim 4 checks it on clause (1) itself. See
*Teal* (cluster 2430739). Art. 37.09 has not changed since 1974, so the *stale*
mark does not explain the failure.

## Update: block revised

`lesserIncluded` now tries art. 37.09(1) for a completed offense under a charged attempt, against the facts and injury the attempt averments show were done (`averred`, `injuryAverred`). The count alleged a miss, so `injuryAverred` is 0 and `injury` is now the intended death, as the `attempt` field means it. The analysis above of a failing claim no longer applies.
