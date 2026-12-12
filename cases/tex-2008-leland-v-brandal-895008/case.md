# Leland v. Brandal

- Court: Supreme Court of Texas
- Docket: 06-1028 (257 S.W.3d 204)
- Decided: 13 June 2008
- CourtListener cluster: 895008
- Related cluster: 2834263 (Brister, J., dissenting; not the Court's holding)
- Blocks: `TxLaw.Rules.CP.CommonClaims` (CPRC § 74.351) and
  `TxLaw.Rules.CP.AppellateJurisdiction` (CPRC § 51.014(a)(9), Gov't Code
  §§ 22.001(a)(1), 22.225(c))

## Facts (from the opinion)

Dr. Leland, a dentist, extracted George Brandal's teeth in April 2003 and
allegedly told him to stop his anticoagulant; Brandal had a stroke. The
Brandals served expert reports within 120 days of filing suit. Leland objected;
before the hearing, and still within 120 days, the Brandals supplemented. The
trial court found the reports timely and adequate and denied Leland's motion to
dismiss. On interlocutory appeal the court of appeals held one of the two
reports deficient (the expert's qualification to opine on causation was not
shown) and held a 30-day extension could be granted on remand. The court of
appeals' justices disagreed on that point. The Brandals did not appeal the
deficiency ruling.

## What the court decided

Affirmed. The supplemented reports were timely; one 30-day extension may be
granted when a report is found deficient, whether by the trial court or on
appeal. The dissent below gave the Court jurisdiction.

> "We hold that when elements of a timely filed expert report are found
> deficient, either by the trial court or on appeal, one thirty-day extension to
> cure the report may be granted."

Results checked:

1. With the deficiency taken as settled, a cure extension is available.
2. Rejected: Leland's position that the claim had to be dismissed.
3. The denial of the motion was appealable under § 51.014(a)(9).
4. The dissent below gave the Supreme Court jurisdiction of this
   interlocutory appeal.

## Formalization notes

- Stand-in days: suit filed 15 September 2003 (the 2003 text of § 74.351
  applies, so on or after 1 September 2003); reports served 15 October 2003,
  objections 30 October, supplements 1 December; ruling 1 February 2004.
- The two reports are modelled so that no qualified author explains causation:
  the first is a dentist's report on standard and breach, the second a
  physician's causation report with `qualifiedOnCausation := false`. The
  opinion does not describe the reports' contents beyond that defect.
- Leland's objections are taken as timely (the court of appeals reached them).
- Not claimed: Leland's argument that the 120 days ran from his pre-suit notice.
  The block counts from filing, and with stand-in dates a claim would test
  nothing.
- The block does not ask which court found the report deficient, which is the
  reading the Court took.
- Not legal advice.
