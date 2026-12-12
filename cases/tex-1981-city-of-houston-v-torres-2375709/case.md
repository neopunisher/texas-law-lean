# City of Houston v. Torres

- Court: Supreme Court of Texas
- Docket: B-9948
- Decided: 23 September 1981 (621 S.W.2d 588)
- CourtListener cluster: 2375709
- Block: `TxLaw.Rules.CN.BillOfRightsAndProperty` (`noticeBars`)

## Facts (from the opinion)

Gerardo Torres, a letter carrier, stepped into an uncovered water meter hole in
Houston on 11 May 1974. He felt sharp pain, filed a federal injury form that
day and saw a doctor on 14 May, but was not overly concerned and kept working.
The pain grew around August; he had back surgery on 3 October. The City's first
notice was a verified claim received 29 October 1974, the 171st day after the
injury. The City Charter required written notice within 90 days. Torres was an
adult, claimed no physical or mental disability, and there was no evidence of
estoppel. He said he was excused because he believed the injury trivial.

## What the court decided

He was not excused. The trial court and court of civil appeals had given him
judgment on the jury's verdict; the Supreme Court reversed and rendered that he
take nothing.

> "We hold that he was not excused from giving the required notice."

Results checked:

1. The 90-day notice condition bars the claim.
2. Rejected (both courts below): the claim is not barred.

## Formalization notes

- Governing date: the injury, 11 May 1974.
- `daysAllowed := 90` (charter art. IX, § 11); `daysTaken := 171`;
  `daysAsMinor := 0`; `thoughtTrivial := true`.
- The federal form filed with the Postal Service is not notice to the City.
- `noticeBars` excuses only minority. The opinion says strict compliance is
  also excused for "physical, mental or legal incapacity" and where the city
  misled the claimant (estoppel). Torres claimed neither, so the result here
  does not depend on it, but the block would give the wrong answer for an
  incapacitated adult.
- Art. XI § 5 is cited for the city's home-rule power; the notice rule itself
  is a charter condition.

Not legal advice.
