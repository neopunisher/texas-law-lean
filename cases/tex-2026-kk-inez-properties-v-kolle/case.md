# K&K Inez Properties, LLC v. Kolle

- Court: Supreme Court of Texas (tex)
- Docket: 24-0045
- Decided: 22 May 2026
- CourtListener cluster: 10863325
- Block: `CP.ExemplaryDamagesCap` (§ 41.008(b))

## Facts (from the opinion)

Clay and Lacy Kolle own a 126-acre property in Victoria County. Their neighbours
David and Valerie Kucera, through K&K Inez Properties, built a dam and berms that
the Kolles said flooded their land. The jury found intentional nuisance and gross
negligence, apportioned responsibility David Kucera 40%, Valerie Kucera 20%, K&K
40%, and found $175,000 decrease in market value, $210,000 past and $40,000
future loss of use (one award to the Kolles jointly; no noneconomic damages). It
made separate exemplary awards to each Kolle. The trial court's judgment ordered
David to pay $200,000 exemplary damages to each Kolle ($400,000) and K&K $250,000
to each ($500,000). The court of appeals held loss of use unrecoverable, reduced
economic damages to $175,000, and otherwise affirmed, applying the cap to each
plaintiff's award separately. The parties agreed § 41.008(b) applies and no
exception in (c) or (f) is at issue.

## Holding

The cap uses "the amount of economic damages attributable to that defendant,
based on the defendant's percentage of responsibility", and applies once per
defendant, not per plaintiff's award, where economic damages were awarded jointly:
"'the amount of economic damages' for purposes of calculating each defendant's
cap is $70,000 (40% of $175,000). Two times $70,000 is $140,000, which is less
than $200,000, so Section 41.008(b) caps the exemplary damages that may be awarded
against David Kucera and K&K at $200,000 each." The awards ($400,000 and
$500,000) exceed it; reversed and remanded for allocation between the Kolles.

## Governing date

§ 41.008's current structure applies to actions filed on or after 1 September
2003. The opinion does not say when suit was filed (court of appeals decision in
2023); 1 January 2020 is assumed. If the suit was filed after 1 September 2021
the claims are not stale.

## Claims

1. Cap against David is $200,000, economic damages = his 40% share ($70,000) — holds.
2. Same, economic damages = the jury's $175,000 finding — **fails**: the block gives $350,000.
3. David's $400,000 total exceeds the cap — holds.
4. K&K's $500,000 total exceeds the cap — holds.
5. Court of appeals (reversed): David's $200,000 to Clay is within the cap — holds under the block.
6. Court of appeals (reversed): K&K's $250,000 to each Kolle is within the cap — holds under the block.
7. Court of appeals (reversed): David's $400,000 in all within the cap (share reading) — fails, as it should.

## Formalization notes

- `Findings.economic` is documented as the "economic damages" found for one cause
  of action against one defendant; the jury made one finding, $175,000 (after the
  court of appeals' reduction), and a percentage for each defendant. Which figure
  goes in is exactly the question the court decided, so both are entered.
- K&K's figures equal David's (40% each); Valerie had no exemplary award at issue.
- The block applies the cap per cause of action and never adds a defendant's
  awards to several claimants (`Claim` docstring). `withinLimit` is given the
  defendant's total ($400,000 / $500,000) to state the court's per-defendant
  result, and a single award ($200,000 / $250,000) to state the court of appeals'
  per-award result.

## Analysis

This is a real disagreement between the court and two of the block's choices:

- **Economic damages per defendant.** The block takes "the amount of economic
  damages" as the finding of the trier of fact; the court reads it as the share
  attributable to the defendant by its percentage of responsibility (relying on
  §§ 41.006 and 41.011(a)(3)). Entered as the jury's finding, the block gives a
  $350,000 cap (the Kolles' losing argument); claim 2 fails.
- **Per defendant, not per claimant.** The block's `Claim` docstring: "This file
  applies the cap to each cause of action on its own findings and never adds
  several causes against one defendant together." The court held the cap applies
  once per defendant across both plaintiffs when economic damages were awarded
  jointly. The block's reading reproduces the reversed court of appeals: each
  per-award claim (5, 6) holds under the block, though the Supreme Court reversed.

The block can match the court only when the caller enters the defendant's share
and the defendant's total award, neither of which its docstrings direct. A
`perDefendant` reading exists, but it adds two causes' findings, which here would
double count the one joint award. Stale only because the filing date is unknown;
the 2021 amendments to § 41.008 appear to concern the list in (c), not (b) (to be confirmed).
