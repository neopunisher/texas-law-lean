# Free Speech Coalition v. Paxton (U.S. Supreme Court, 2025)

*Free Speech Coalition, Inc. v. Paxton*, 606 U.S. 461, No. 23-1122, decided June 27, 2025. 6-3 (Thomas, J.; Kagan, J., dissenting with Sotomayor and Jackson, JJ.). Text read from the slip opinion at `supremecourt.gov/opinions/24pdf/23-1122_3e04.pdf`.

## Facts

- A trade association for the pornography industry, companies that operate pornographic websites, and a performer sued the Texas Attorney General to enjoin H.B. 1181 as unconstitutional on its face. This was before enforcement, so the Court found no facts about any one site.
- The Court granted review to decide only whether the age-verification requirement is likely constitutional on its face.

## What the court held

- H.B. 1181's age-verification requirement survives a facial First Amendment challenge: "H. B. 1181 is a constitutionally permissible exercise of that authority." Intermediate scrutiny applies and is met; the Fifth Circuit's judgment is affirmed.
- The methods it permits that use government-issued identification and transactional data are legitimate.

The rules check what the words require, not whether they are constitutional, so
the first holding itself is not something a claim can test.

## Results checked

1. A website more than one-third harmful material must verify age; one using government-ID or transactional-data methods meets the requirement, one with no check does not.
2. As the opinion describes the statute: up to $10,000 per day, up to $250,000 more if minors get access, and search engines exempted (§ 129B.005(b)).
3. History, not a holding of this opinion: on 1 September 2023 the district court's order, later stayed and then vacated as to age verification, was still in force.

**Not decided:** the health warnings (§ 129B.004), § 230, the 2025 amendments (subsections (a-1), (a-2) and § 129B.0045 were not at issue), whether material must be harmful to all minors and whether a site may verify only for its harmful material (footnote 7), and whether the statute allows face scans (footnote 14; Texas said it does).

## Formalization notes

- Block: `TxLaw.Rules.CP.AgeVerification`.
- `idGate` checks for 18, the age § 129B.002(a) names; `noGate`, a site with no check, lets every age through (`Gate.admitsFromAge` 0).
- `coveredSite` is not a party's site. It is an invented stand-in for the class the statute reaches: a company knowingly publishing, with two of every three units harmful to minors.
- `#date` is 1 September 2023, the day H.B. 1181 took effect. The Court read the text as enacted in 2023; the age-verification words of § 129B.002(a) have not changed.
- "Knowing violations" subject entities to suit: `knowingAndIntentional` and the Attorney General's belief are entered as given.
- The Court assumed without deciding that no "digital identification" then existed in Texas. The block accepts the method the statute names; it says nothing about whether any product qualifies.
- The court's First Amendment reasoning is not modelled.

## Plain-words duties

A business whose website is more than one-third sexual material harmful to minors must make visitors prove they are 18 or older, by digital ID or a commercial check of government ID or transaction records, and must not keep identifying information. Not legal advice.
