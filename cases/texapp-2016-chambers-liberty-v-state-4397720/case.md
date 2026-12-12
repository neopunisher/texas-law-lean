# Chambers-Liberty Counties Navigation District v. State

- Court: Court of Appeals of Texas, Third District (memorandum opinion of
  8 July 2016, corrected 2 June 2017; CourtListener files the copy sent to the
  Supreme Court under `tex`, dated 2 June 2017)
- Docket: 03-15-00744-CV (Supreme Court 17-0365)
- CourtListener cluster: 4397720
- Block: `TxLaw.Rules.CP.AppellateJurisdiction` (CPRC § 51.014(a)(8))

## Facts (from the opinion)

The District is a political subdivision. In August 2015 the State sued it, its
commissioners in their official capacities, and STORM over a lease of submerged
land for oyster production. The District and Commissioners filed a plea to the
jurisdiction and a motion to dismiss under Rule 91a making the same
jurisdictional arguments. The district court denied both, and they appealed.

## What the court decided

The denial of the Rule 91a motion may be considered in the interlocutory appeal
because the motion rests on jurisdictional grounds (note 2). On the merits, the
court of appeals held that Parks and Wildlife Code §§ 12.301 and 12.303 waive
immunity and affirmed in part; the Supreme Court later held they do not
(cluster 4618868).

> "Because the District’s Rule 91a motion rests on jurisdictional grounds, we
> may consider it in this interlocutory appeal."

Results checked:

1. The denial of the District's plea to the jurisdiction was appealable.
2. So was the denial of its Rule 91a motion on the same grounds.
3. The same for the Commissioners, sued in their official capacities.

## Formalization notes

- The District is `specialDistrict`; the Commissioners sued officially are
  `officialCapacity`. The grounds are governmental immunity.
- The Rule 91a motion is `.dismissal` (the block reads (a)(8) by substance).
- Suit filed August 2015 (the day is a stand-in). The day the order was signed
  is not given; 1 November 2015 stands in.
- Not claimed: the waiver under §§ 12.301/.303 (the block's `waivesImmunity`
  takes the contested reading as an input) and the ultra vires claim (not
  modelled).
