# Free Speech Coalition v. Paxton (Fifth Circuit, 2024)

*Free Speech Coalition, Inc. v. Paxton*, 95 F.4th 263 (5th Cir. 2024), No. 23-50627, decided March 7, 2024. Smith, J., with Elrod, J.; Higginbotham, J., dissenting in part. Text read from `ca5.uscourts.gov/opinions/pub/23/23-50627-CV0.pdf`; the district court's order from the petition appendix filed in the Supreme Court (No. 23-1122).

## Facts

- An adult-industry trade association, domestic and foreign companies that produce, sell and host pornography, and one individual creator brought a facial challenge to H.B. 1181 before it took effect.
- On August 31, 2023 the district court preliminarily enjoined the Attorney General from enforcing any provision of it.
- The Fifth Circuit administratively stayed that order on September 19, 2023, later stayed it pending appeal, and then decided the appeal.

## What the court held

1. "we VACATE the stay, VACATE the injunction as to the age-verification requirement, and AFFIRM the injunction as to the health warnings."
2. Age verification: rational-basis review; upheld. The Supreme Court later affirmed the judgment on a different standard (see `scotus-2025-free-speech-coalition-v-paxton`).
3. Health warnings (§ 129B.004(1) and (2)): unconstitutionally compelled commercial speech. They may not be enforced, though the words remain in the code.
4. 47 U.S.C. § 230 does not preempt H.B. 1181. (The district court had held it did as to four website plaintiffs.) Not modelled.
5. Not a holding: the opinion describes the penalties as up to $10,000 for each day without age verification, up to $10,000 for each improper retention, and up to $250,000 for a minor's access; and says whoever performs the verification may not retain identifying information.

## Status of the warnings holding (checked 2026-12-11)

The Supreme Court reviewed only age verification. The case went back to the district court, where web search results showing docket text report voluntary dismissals by some plaintiffs (August 2025), an amended complaint (October 2025) and a motion to dismiss. No order dissolving the warnings injunction and no final judgment was found. The CourtListener docket refused the fetch (HTTP 403), so the docket itself was not read. It is a preliminary injunction, not a final judgment.

## Formalization notes

- Block: `TxLaw.Rules.CP.AgeVerification`. The holding on the warnings is `fscWarnings`.
- `noGate` is a site with no check: it lets every age through (`Gate.admitsFromAge` 0).
- `coveredSite` is an invented stand-in for the class of site the statute reaches, not a party's site.
- The rules say what the words require and what `fscWarnings` bars. The court's decision to vacate the injunction against age verification is not something a claim can test.
- `#date` is 1 September 2023. `warningsEnforceableOn` applies the injunction to every day, including the months the district court's order was stayed; that is the open question `warningsWhileStayed`.
- The dissent is not formalized.

## Plain-words duties

A covered website must verify age and keep no identifying information. The health warnings and helpline notice are still printed in § 129B.004, but a preliminary injunction bars the Attorney General from enforcing them; it is not a final judgment, and whether it protects businesses that are not plaintiffs was not decided in the opinions read. Not legal advice.
