# Roof v. State

- Court: Court of Criminal Appeals of Texas
- Reporter: 665 S.W.2d 490
- Decided: 14 March 1984
- CourtListener cluster: 1505418
- Block: `TxLaw.Rules.PE.SexualOffenses`

## Facts (from the opinion)

Roof was convicted of indecency with a child under § 21.11(a)(2) (exposure,
knowing the child is present, with intent to arouse or gratify), punishment
enhanced by a prior conviction. The opinion narrates no other facts. He argued
that the State had to prove he knew the child was under 17.

## What the court held

Knowledge that the victim is under seventeen is not an element:

> "a defendant is not required to have knowledge that the victim is under seventeen years of age"

The judgment of the court of appeals was affirmed.

Results checked:

1. Exposure to a child, knowing the child is present, with the intent, is the
   offense even if the actor did not know the child was under 17.
2. The knowledge of presence that the section does name is required.
3. Appellant's reading (no offense without knowledge of age) is rejected.

## Formalization notes

- Governing date: not stated. The conviction had been through the court of
  appeals by 1984; 1 January 1982 stands in.
- The facts are the elements of § 21.11(a)(2) as the court quotes them.
  `actorBelievedVictimAdult := true` puts the actor in the position the
  argument assumes. The child's age is not given; claims cover every age under
  17.
- `monthsActorOlder := 240`: an adult (there is a prior conviction); no age
  defense was raised.
- The block was written with this holding in mind (its header cites *Roof*), so
  agreement is expected.
