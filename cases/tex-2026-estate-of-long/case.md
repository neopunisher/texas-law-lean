# Estate of Long

- Court: Supreme Court of Texas
- Docket: No. 25-0601 (Justice Hawkins)
- Decided: 4 December 2026
- Opinion: `data/raw/scotx/2026-12-04/txt/250601.txt`
- Modules: `TxLaw.Precedent.WillSpeaksAtDeath`,
  `TxLaw.Precedent.RemedialExclusivity`, `TxLaw.Rules.GV.CodeConstructionWords`,
  `TxLaw.Rules.PR.JudicialTrustModification`

## Facts (from the opinion)

In the 1950s H.L. and Virginia Long made a trust for each of four sons, each to
end on the son's thirtieth birthday. In 1976 Charles Long left his residuary
estate to the four trusts. He died in 2020, after all four had passed thirty.
His daughter, Barbara Ann Zazulak, says the trusts had ended, the gift lapsed
and the residue passes by intestacy. The petitioners say each brother agreed
with his trustees to continue his trust, which has operated since. The trial
court and court of appeals held for Zazulak; the court of appeals would not
consider the competing evidence because the will is unambiguous.

## What the court decided

Reversed and remanded. The four-corners rule governs the meaning of the will,
not whether a named beneficiary exists at death; relevant extrinsic evidence
must be considered. The Court was unpersuaded that § 112.054 makes a decree the
only way to continue a trust, and did not decide whether these continuations
were effective.

> "when parties dispute whether a will’s beneficiary continues to exist upon the testator’s death, courts must consider relevant evidence beyond the four corners."

Results checked:

1. The continuation evidence must be considered although the will is
   unambiguous; the court of appeals' contrary view is rejected.
2. The same evidence offered to change the meaning of the words would stay out.
3. Zazulak's reading of § 112.054 as exclusive is rejected.

## Formalization notes

- The day of death is not stated; 1 January 2020 stands in.
- That the will is unambiguous is taken as found.
- That the continuation evidence goes to facts at death and not to the meaning
  of the words is the step the Court took. It is entered as the input `purpose`,
  so claims 1 and 2 show only what follows from that classification.
- No claim says whether the trusts exist or who takes the residue: the Court did
  not decide it.
- `TxLaw.Rules.PR.JudicialTrustModification` states § 112.054 for reference; it
  is not run, since no one petitioned a court to modify these trusts.
- Exclusivity (express words or necessary implication) is judgment; both inputs
  are false here.

## Analysis

The opinion quotes Government Code § 311.016(1) as "grants permission or power";
the statute reads "grants permission or a power". Section 112.054 is applied
without saying which version governs, though it was amended in 2017 and 2019
(subsection (b-1) dates from 2017) and the trusts are said to have been
continued decades ago; the point decided turns on the word "may".

*Lang* is cited for the use of later facts to decide what a will conveys. It
does use them, about land sold before death; applying it to whether a
beneficiary exists is this opinion's step.
