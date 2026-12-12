# Chase v. Swayne

- Court: Supreme Court of Texas
- Decided: 6 May 1895
- CourtListener cluster: 4139675
- Block: `TxLaw.Rules.CN.BillOfRightsAndProperty` (art. XVI, § 50)

## Facts (from the opinion)

Chase and his wife owned and lived in a homestead in Fort Worth. Chase, a
married man and head of a family, owed John F. Swayne $22,000, reduced to
judgment. The house burned. Swayne garnished an insurer of the house. Swayne
alleged that Chase, insolvent and intending to defraud his creditors, had put
$125,000 into the improvements to place it beyond their reach. The District
Court sustained a demurrer to that allegation and gave judgment for the Chases.
The Court of Civil Appeals reversed: insurance money above a reasonable sum for
rebuilding was subject to the debt.

## What the court held

Reversed the Court of Civil Appeals and affirmed the District Court. The
alleged fraud does not take the house out of the exemption, the insurance money
on it is exempt too, and no court may cap the amount.

> "The object of the constitutional provision is to protect the homes of
> insolvent debtors from forced sale"

Results checked:

1. The family homestead may not be sold for Swayne's judgment debt, despite the
   alleged intent to defraud.

## Formalization notes

- Governing date: the opinion's date, 6 May 1895, standing in for the day of the
  garnishment, which the opinion does not give. The words of § 50 then in force
  are those of 1876; any date from 1876 to 1973 gives the same answer.
- `family := true`: the opinion says Chase was married and the head of a family.
  `singleAdult := false`.
- Kind of debt `.judgment`: the opinion calls it a debt on which judgment had
  been rendered, and says it is not claimed that the money invested came from
  Swayne, so it is not purchase money or an improvement debt.
- The block has no fraud exception, so the alleged intent is not a fact field.
  The claim agrees with the court because the text lists no such exception.
- Not modelled: that insurance money on the homestead is exempt like the house
  (the second and third questions, the larger part of the opinion), and the
  absence of any limit on the value of improvements (art. XVI, § 51). The Court
  of Civil Appeals' result was about the insurance money, so it is not stated as
  a `#rejected`; Swayne's fraud argument is.
- The opinion's remark that adding a limit by construction would be judicial
  legislation against art. II, § 1 is not claimed: whether the limit is
  construction or legislation is the whole point, so a claim would restate it.

Not legal advice.
