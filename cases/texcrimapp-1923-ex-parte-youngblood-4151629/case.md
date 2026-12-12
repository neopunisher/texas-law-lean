# Ex parte Youngblood

- Court: Court of Criminal Appeals of Texas
- Decided: 7 May 1923
- CourtListener cluster: 4151629
- Block: `TxLaw.Rules.CN.BillOfRightsAndProperty` (art. II, § 1)

## Facts (from the opinion)

During a special session, Youngblood made a speech alleging corruption in the
Legislature. A committee of three senators and five representatives was
appointed to investigate. Youngblood appeared but refused to be sworn. The
committee itself adjudged him in contempt and ordered him jailed for twenty
days or until the session ended, relying on R.C.S. art. 5517, which gave
investigating committees power to fine or imprison witnesses. The District
Court denied habeas corpus.

## What the court held

Reversed; relator discharged. The power to punish for contempt is judicial, the
constitution permits it to each House (art. III, § 15, up to forty-eight
hours), and it cannot be given to a committee of members.

> "There is no express grant in the constitution permitting this to be done."

Results checked:

1. A legislative committee's judgment of contempt is an exercise of judicial
   power that art. II, § 1 forbids.
2. Punishing for contempt by a House itself, which the constitution permits,
   does not offend art. II, § 1.

## Formalization notes

- Governing date: the decision, 7 May 1923. Art. II, § 1 has not changed.
- Actor `.legislative`: the committee was made up of members of both houses.
- Power `.decideCases`: adjudging a person guilty and fixing imprisonment. That
  contempt punishment is judicial is the classification the opinion takes from
  earlier cases; it is a choice this formalization makes, not something the
  block derives.
- `expresslyPermitted := false` for the committee: art. III, § 15 names "Each
  House", not a committee. `true` for a House itself, within that section.
- Art. III, § 15 is in no block. The second ground, that twenty days exceeds the
  forty-eight hours allowed even to a House, is not checked.

Not legal advice.
