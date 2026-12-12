# In re N.G.

- Court: Supreme Court of Texas (per curiam), No. 18-0508
- Decided: 17 May 2019 (577 S.W.3d 230)
- CourtListener cluster: 4621173
- Block: `TxLaw.Rules.CP.CommonClaims` (§ 5, `appealsMustReview`)

## Facts (from the opinion)

The Department received allegations on 25 October 2015 that N.G. had been
exposed to methamphetamine and marijuana and was living in a hoarder home, and
took protective custody. The trial court ordered services; both parents missed
drug tests and did not complete the services. The trial court terminated both
parents' rights on grounds (D), (E) and (O) of § 161.001(b)(1), with a
best-interest finding. The mother challenged the evidence for all three. The
Dallas court of appeals affirmed on (O) alone, declined to review (D) and (E),
and did not consider whether the order was specific enough for (O). Only the
mother petitioned.

## What the court decided

Reversed and remanded. A court of appeals must review a challenged (D) or (E)
finding even when another ground supports the judgment, because of (M). It must
also consider the specificity of the order under (O).

> "requirements mandate that an appellate court detail its analysis for an appeal of
> termination of parental rights under section 161.001(b)(1)(D) or (E)"

Results checked:

1. Review of the challenged (D) finding is required although (O) was upheld.
2. The same for the challenged (E) finding.
3. Rejected: the court of appeals' course of stopping at (O).

## Formalization notes

- Governing date: the petition date is not given; 25 October 2015, the day of
  the allegations, stands in. `appealsMustReview` is not dated.
- The block's `appealsMustReview` was written from this opinion, so the test
  checks the encoding, not an independent reading of a statute. § 161.001 says
  nothing about appellate review; the rule rests on due process.
- "Challenged" is the fact that the mother raised sufficiency of (D) and (E) in
  the court of appeals.
- Not modelled: the second holding, that an appeals court must consider whether
  the order was specific enough under (O). The block has no specificity input
  (see also *In re R.J.G.*, cluster 9452857).
- Not legal advice.

## Analysis

All three hold. `appealsMustReview` gives `true` for a challenged (D) or (E)
finding and takes no account of which other ground was upheld.
