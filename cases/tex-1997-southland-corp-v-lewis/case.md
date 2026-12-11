# Southland Corp. v. Lewis

- Court: Supreme Court of Texas (per curiam)
- Docket: 96-0478
- Decided: 28 February 1997 (940 S.W.2d 83)
- CourtListener cluster: 1781154
- Block: `TxLaw.Rules.AL.FurnishingAlcoholAndDramShop`

## Facts (from the opinion)

Dori Sue Lewis was injured in a collision with a truck driven by Reed
Bulaich, 21, who had been drinking at a party and a bar. On the way, Bulaich
drove friends to a 7-Eleven, where Chris Ernemann, 25, a passenger, bought
beer. Bulaich did not enter the store, buy, or drink any of that beer. Lewis
sued 7-Eleven (Southland) under chapter 2 and for negligence and negligence
per se. The trial court granted summary judgment for 7-Eleven; the court of
appeals reversed and remanded.

## What the court decided

Reversed and rendered: Lewis takes nothing.

> "section 2.03 expressly precludes a negligence or negligence per se cause of
> action against a provider of alcohol when the purchaser is at least eighteen
> years of age."

and on chapter 2, the sale to a passenger cannot be the cause of the accident
unless he interfered with the driving; there was no evidence 7-Eleven
provided alcohol to an obviously intoxicated Bulaich.

Results checked:

1. 7-Eleven is a provider (§ 2.01).
2. § 2.03 exclusivity applies (purchaser 18 or older).
3. No § 2.02(b) claim for the sale to Ernemann.
4. No § 2.02(b) claim as to Bulaich.
5. Court of appeals (reversed): negligence claims survive; should fail.

## Formalization notes

- Governing date: the opinion does not give the date of the sale or the
  collision (before 1997). `Day` cannot express days before 2000, so the
  `#date` is 1 January 2000; the amendment list therefore omits any change
  between the collision and 2000.
- `licensedServer := true`: the opinion says 7-Eleven "is a provider of
  alcohol, as defined in section 2.01" (a licensed retailer).
- `actorAge := 21`: 7-Eleven is a corporation; the field matters only to
  §§ 106.06 and 2.02(c), which concern minors and do not apply (recipient 25).
  `knowingly` and `contributed` (§ 2.02(c) facts) set false; irrelevant.
- `apparentlyObviouslyIntoxicated := false` and
  `intoxicationCausedDamages := false` for Ernemann: the summary-judgment
  record had no evidence of either. These two facts decide claim 3, so that
  claim tests only the structure of § 2.02(b), not the evidence ruling.
- For Bulaich, `gave := false`: nothing was sold or served to him by 7-Eleven.
  The block's `b02With` requires "a provider provided" (the opinion: Lewis
  "must first show that 7-Eleven actually provided alcohol to an obviously
  intoxicated Bulaich").

## Analysis

The court's claims hold and the court of appeals' claim fails. All are stale
because §§ 2.02 and 106.06 were amended after 2000 (the checker cannot list
earlier changes): H.B. 2868 (2005) on § 2.02, and several acts on § 106.06
and § 106.16. The § 2.02(c) adult-furnishing-to-minor liability and § 2.03(c)
wording postdate this case too; the § 2.03 exclusivity for purchasers 18 or
older, and the § 2.02(b) elements, are the same in substance as the court
quoted them.

**Date update (2026-12-11):** `Day` now reaches dates before 2000, so the `#date` above is the actual (or stated assumed) date, and the report lists the amendments made since it. Earlier notes saying the date was shown as 1 January 2000 no longer apply.
