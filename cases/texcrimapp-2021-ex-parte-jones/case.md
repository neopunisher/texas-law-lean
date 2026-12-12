# Ex parte Jones

Texas Court of Criminal Appeals. No. PD-0552-18, decided May 26, 2021. Per curiam, "Do Not Publish".
Contested because it weighs the First Amendment against the privacy interest behind the "revenge porn" statute, reversing a published court of appeals opinion that had held the statute void on its face.

## Facts

From the Court of Criminal Appeals opinion (CourtListener cluster 4887719), its concurrence (4887720) and the court of appeals opinion (Tyler, No. 12-17-00346-CR, cluster 4488968). Facial challenge before trial; these are the charging allegations.

- Jones was charged by information under § 21.16(b) with intentionally disclosing, without the complainant's effective consent, a photograph depicting her with her genitals exposed.
- The photograph was alleged to have been obtained by him under circumstances in which she had a reasonable expectation that it would remain private.
- The disclosure was alleged to have harmed her (embarrassment) and revealed her identity through accompanying or subsequent information he provided.
- He applied for habeas relief on September 6, 2017. The trial court denied it; the court of appeals held § 21.16(b) facially unconstitutional.

## What the court held (results checked)

1. The charge is under § 21.16(b) as it existed in 2017.
2. The court of appeals is reversed: "Properly construed, the statute does not violate the First Amendment."
3. As charged and construed, the State must show (1) intentional disclosure of a sexually explicit image obtained under circumstances in which the depicted person reasonably expected it to remain private; (2) knowledge or conscious disregard of a substantial risk that there was no effective consent; (3) knowing or reckless identification of the person, causing harm.
4. If the material "simply appeared in the defendant's inbox with nothing to indicate that the depicted person expected the material to remain private", the State could not prove the circumstances element. He "cannot be convicted under this accusation based solely on someone else having created the photograph under circumstances that were unknown to Appellant".
5. Nor can he be convicted under it for disclosing a photograph whose subject was identified by a third party.

## Formalization notes

- **The 2019 text** no longer says "intentionally" (H.B. 98 struck the word), so the block asks for an intentional disclosure only before 1 September 2019. Whatever culpable mental state § 6.02 would then require of the disclosure is not modelled.
- **Date.** Not stated. The concurrence says the offense preceded the 2019 amendment. (b) was the same from 1 September 2015 to 31 August 2019, so the claims do not depend on the day. The grade does (Class A before 1 September 2017, state jail felony after), so no grade is claimed.
- **Texts.** 84R S.B. 1135 (original, Class A), 85R H.B. 2552 § 16(b) (state jail felony), 86R H.B. 98 (intent to harm; knows or has reason to believe), 89R S.B. 1621 (digital files in "visual material").
- `awareNoConsent` and `identifiedKnowinglyOrRecklessly` are findings no one made: the case had not been tried. They are set true in `charged` to state the offense as the court said it must be proved.
- `inbox` sets `obtainedUnderExpectation := false` (the court's example) and `createdUnderExpectation := true` (not in the example; the harder case). The construction rejects it; the words, read with the uncharged "created" clause, do not.
- Claims 4, 5 and 8 check that the block's `jonesConstruction` carries the elements the opinion lists; they follow from how it is written and are not independent evidence about the statute.
- **Precedential weight.** Unpublished; the block does not treat the construction as binding (`jonesMentalStates`) and records no `Invalidation` for the court of appeals' reversed holding.

## Analysis

The court read into the pre-2019 words two mental states the words do not state, and confined its reading to the route charged. The block keeps the words (`former2116b`) and the construction (`jonesConstruction`) apart and proves the construction only narrows them (`jones_narrows`). Two points a reader of the text should see:

- (b)(2) is in the alternative, "obtained by the person or created under circumstances" of expected privacy. The court's inbox example holds for the "obtained" route charged here. If the image was made in private, the "created" clause reaches a recipient who knew nothing (worked example in the block).
- The opinion's footnote 1 says the Legislature amended § 21.16 "In response to the court of appeals opinion in this case" by 85R H.B. 2552 (2017). The court of appeals opinion is dated 2018, and H.B. 2552 changed only the punishment in (g). The amendment to (b) is 86R H.B. 98 (2019).

Not legal advice.
