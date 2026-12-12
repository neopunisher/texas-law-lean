# State v. Stephens

- Court: Court of Criminal Appeals of Texas, Nos. PD-1032-20 and PD-1033-20, delivered 15 December 2021 (663 S.W.3d 45); McClure, J., for the Court, Yeary, J., dissenting
- CourtListener opinion ids: 5136340 (majority), 5136341 (dissent)
- Block: `TxLaw.Rules.EL.AttorneyGeneralProsecution`

It is contested because it decided who may bring election prosecutions in Texas:
the Attorney General on his own authority, or only the county and district
attorneys (and the Attorney General when they ask).

## Facts

From the opinion. Zena Collins Stephens was elected sheriff of Jefferson County
in 2016. Texas Rangers concluded that she received individual cash campaign
contributions over $100. The Jefferson County District Attorney declined to
prosecute and referred the Rangers to the Attorney General, who presented the
case to a grand jury in adjoining Chambers County. She was indicted in April
2018 on three counts: tampering with a governmental record (Penal Code § 37.10)
by reporting a $5,000 cash contribution among contributions of $50 or less, and
two counts of accepting cash contributions over $100 (Election Code
§ 253.033(a)). The trial court quashed the first count and not the other two;
the First Court of Appeals held the Attorney General could prosecute all three.

## What the court held (results checked)

1. Section 273.021 violates the separation of powers clause (Tex. Const. art.
   II, § 1): "We hold that the grant of prosecutorial authority in section
   273.021 of the Texas Election Code violates article II, section 1 of the
   Texas Constitution, the Separation of Powers Clause." The indictment was to
   be dismissed.
2. Without "the consent and deputization order of a local prosecutor or the
   request of a district or county attorney for assistance, the Attorney General
   has no authority to independently prosecute criminal cases in trial courts."
3. Penal Code § 37.10(i) prevails over § 273.021, so for § 37.10 the Attorney
   General reaches only Medicaid cases, with consent.
4. Stephens's other grounds (whether "election laws" reaches outside the
   Election Code, and whether a campaign report is an election record) were not
   addressed.

## Formalization notes

- Governing date: the 2016 campaign. The exact days of the acts are not in the
  opinion; 8 November 2016 is a stand-in, and any day before 4 December 2025
  gives the same results.
- `concernsElection := true` for all counts: each is about a campaign
  contribution or its report.
- No request or deputization by the District Attorney: the opinion says he
  declined and referred the matter on. `countIIOnRequest` is a hypothetical for
  the court's statement about consent.
- The words and the bar are separate: `textAuthorizes` is true for counts II and
  III, and `aloneEnforceable` is false because of the `stephens` invalidation.
- The block lets the Attorney General take part on request under Gov't Code
  § 402.028 whatever the charge, including a § 37.10 charge outside Medicaid. The
  opinion's closing words on § 37.10 ("only Medicaid fraud") are read as limiting
  the Attorney General's own jurisdiction, not help given under a deputization;
  the opinion does not say which.
- Not modelled: venue (§ 273.024, the Chambers County grand jury), the
  contribution offense itself, and the pretrial habeas and motion-to-quash
  posture.

## Analysis

The block gives each result. What it does not settle: S.B. 12 (2025, 2nd C.S.)
rewrote § 273.021(a) to say the Attorney General "has jurisdiction to prosecute
and shall represent the state", added Gov't Code §§ 402.151–.153, and applies to
offenses committed on or after 4 December 2025. *Stephens* rested both on the
statute saying "may" and on the Constitution. No court decision on the new words
was found (a web search on 11 December 2026). The block assumes the holding
still bars independent prosecution and states the other view as
`aloneIfSB12Repaired`; `sb12_readings_differ` shows they give different answers.

This is not legal advice.
