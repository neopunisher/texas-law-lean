# Ex parte Collier

- Court: Court of Criminal Appeals of Texas (en banc)
- Decided: 15 April 1981 (614 S.W.2d 429)
- CourtListener cluster: 1724392
- Blocks: `TxLaw.Rules.CR.HabeasCorpus`, `TxLaw.Rules.CR.PleasAndWaivers`

## Facts (from the opinion)

On 30 May 1978 Collier pleaded guilty to aggravated robbery before the court
and was sentenced to five to twenty-two years. He signed a jury waiver with his
counsel; the court approved it. The judgment recites that the State agreed in
writing, but the filed form lacks the district attorney's signature. The
district attorney swore that he did consent and that the filed copy was
inadvertently not signed. Collier did not claim he wanted a jury or that the
State had not consented. He attacked the conviction by art. 11.07.

## What the court held

Relief denied. A missing signature, where the State in fact consented, is no
ground for setting the conviction aside by habeas corpus without harm; contrary
cases overruled.

> "We hold that in the absence of a showing of harm a valid conviction may not be set aside by habeas corpus or collateral attack merely because the State failed to sign the consent to the jury waiver of a defendant"

## Formalization notes

- `ground := .statutoryOnly`: the complaint is a breach of art. 1.13 and
  nothing more (no claim of a lost jury right).
- `stateSigned := false`; `stateFiledBeforePlea := true` (the form was filed,
  unsigned).
- Harm is not a field of the habeas block; the holding's "without a showing of
  harm" is not tested.
- `PleasAndWaivers.waiverReversed` is the direct-appeal rule and is not claimed
  here (collateral attack).
- Filing day not stated; 1 January 1980 stands in.

## Analysis

The block and the court agree: the waiver missed a requirement of art. 1.13,
and a statutory violation alone is not cognizable.
