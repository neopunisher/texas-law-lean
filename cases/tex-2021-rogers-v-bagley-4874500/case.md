# Rogers v. Bagley

- Court: Supreme Court of Texas
- Docket: 19-0634
- Decided: 16 April 2021
- CourtListener cluster: 4874500
- Block: `TxLaw.Rules.CP.CommonClaims` (§§ 74.001(a)(13), 74.351, 51.014(a)(9))

## Facts (from the opinion)

Jeremiah Bagley was committed to Rio Grande State Center (RGSC), a state mental
health facility. Five psychiatric nurse assistants (PNAs) restrained him and
injected sedative and antipsychotic drugs; he went into cardiac arrest and died.
His father sued RGSC (negligence under the Tort Claims Act) and ten employees
under 42 U.S.C. § 1983: excessive force (PNAs), deliberate indifference in
training and supervision (four supervisors) and deliberate indifference to
medical care (Dr. Rogers, the treating physician). The defendants answered and
referred to chapter 74. No expert report was served. More than 120 days later
they moved to dismiss. At the hearing Bagley nonsuited the negligence claim
against RGSC. The trial court denied the motion; on interlocutory appeal the
court of appeals held the claims were health care liability claims but that
§ 1983 preempts the report requirement.

## What the court decided

All the claims are health care liability claims, and § 1983 does not preempt
§ 74.351. The claims against RGSC are to be dismissed with prejudice with fees.
Because the court had substantially clarified the law, it remanded the claims
against the individuals with an added sixty days to serve reports.

> "We agree with the court of appeals that all of the causes of action Bagley asserted in the
> trial court are health care liability claims under the TMLA."

Results checked:

1. The claims against the PNAs, the supervisors and Dr. Rogers are health care
   liability claims, however pleaded.
2. No report served: the claim against RGSC is dismissed with fees.
3. Rejected: the court of appeals' result, that the motion was rightly denied.
4. The denial of the motion could be appealed (the appeal was heard).

## Formalization notes

- Governing date: the filing of the suit, not given. The opinion applies the
  answer-based deadline (suits from 1 September 2013), so 4 January 2016
  (filed), 1 February 2016 (answer) and 1 June 2017 (decision) stand in.
- The block takes no theory of pleading, so the § 1983 label plays no part, as
  the court held. Preemption is not modelled; claim 3 holds only because the
  block never preempts.
- `duringPatientCare`: the restraint, injection, supervision and treatment were
  of a committed patient. `healthExpertNeeded` is left false (the court also
  relied on it, and on safety standards).
- **Not modelled:** the sixty extra days for the claims against the
  individuals. That is the Supreme Court's remand in the interest of justice,
  not anything § 74.351 gives; under the text alone the block would dismiss
  those claims too.
