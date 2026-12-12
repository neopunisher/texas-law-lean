# DeLay v. State

- Court: Court of Criminal Appeals of Texas, No. PD-1465-13, delivered 1 October 2014 (465 S.W.3d 232); Price, J., for the Court; Johnson, J., concurring; Meyers, J., dissenting
- CourtListener opinion ids: 2949165 (majority), 2949164 (Johnson, J., concurring), 2949166 (Meyers, J., dissenting)
- Block: `TxLaw.Rules.PE.MoneyLaundering`

It is contested because it ended the prosecution of a United States House
Republican leader, convicted by a jury of laundering corporate campaign money, on
what the statutes require a contributor and an accused to have known.

## Facts

From the opinion. In 2002 DeLay was Republican Majority Whip. A Texas
general-purpose committee connected with him (TRMPAC) raised more than $350,000
from corporations. On 13 September 2002 it sent $190,000 of that money to the
Republican National State Election Committee (RNSEC), after giving it a list of
seven candidates for the Texas House; in October RNSEC paid those candidates
$190,000 from money given by individuals. A jury convicted DeLay of money
laundering and of conspiracy to commit it. The court of appeals rendered an
acquittal on both.

## What the court held (results checked)

1. Affirmed: the State did not prove either offense.
2. The transaction from RNSEC to the candidates did not involve the corporate
   money.
3. The transfer to RNSEC did involve it, but the money was not proceeds of
   criminal activity: § 253.003(a) requires that the contributor "actually
   realized" that the contribution in those circumstances violated the Election
   Code, and nothing showed that anyone at the corporations did.
4. §§ 253.094 and 253.003 are read together as one third degree felony, which
   must be committed knowingly; recklessness is not enough.
5. The knowledge in § 34.02(a)(2) reaches the fact that the money is proceeds of
   felony criminal activity, not that moving it is money laundering.
6. A contribution expressly designated for the committee's administration (Philip
   Morris) was lawfully made.

## Formalization notes

- Governing date: 13 September 2002, the check to RNSEC. The grade uses the 1993
  text of § 34.02(e), read from the struck words of H.B. 3376 (2005); the
  Election Code sections are as quoted in the opinion and, for § 253.094(a), from
  the struck words of H.B. 2359 (2011).
- `knewViolation` is a **finding of fact**. The jury's verdict implies the
  opposite of what `corporate` records; the value `false` is the Court's holding
  that no evidence supported it. The claims of acquittal therefore test that the
  block requires that knowledge, not whether the evidence showed it.
- `toCandidates.source := none`: the money that moved was individuals' money. The
  claim about those checks follows from that input. The Court's holding that a
  prior agreement to swap did not change the character of the money is reflected
  in the input, not computed by the block.
- Both transfers are given `knewProceeds := true`, so that the claims about where
  the money came from cannot pass merely because awareness is absent; a separate
  claim tests the knowledge holding.
- Only the contributor's felony under § 253.003(a) is modelled. Knowing acceptance
  by the committee under § 253.003(b) was not alleged in the indictment, and the
  Court expressed no opinion on it.
- `asTheJuryFound` is not a fact of the case as the Court saw it; it is the
  verdict's theory, used to check the grade.
- Not modelled: the sufficiency standard; the "agreement" theory's question
  whether an exchange agreement is itself a contribution (left open by the
  Court, recorded as `CaseLaw.agreementAsContribution`); the earlier rulings on
  conspiracy to violate the Election Code.

## Analysis

The block gives the Court's results once the knowledge element is read as the
Court read it. `readings_differ` shows what turned on it: a corporation that knew
it was contributing and was aware of a risk, without realizing the act was
unlawful, commits no felony on the Court's reading, but would on the reading
given to the civil statute in *Osterberg v. Peca*, and on § 253.094(c) read
alone.

One small disagreement is recorded. Footnote 1 says laundering was then a first
degree felony for a value "greater than $100,000"; the statute said $100,000 or
more. Nothing turned on it, the value charged being $190,000.

This is not legal advice.
