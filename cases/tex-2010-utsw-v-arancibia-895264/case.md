# University of Texas Southwestern Medical Center at Dallas v. Estate of Arancibia

- Court: Supreme Court of Texas
- Docket: 08-0215
- Decided: 22 October 2010 (324 S.W.3d 544)
- CourtListener cluster: 895264
- Block: `TxLaw.Rules.CP.AppellateJurisdiction`

## Facts (from the opinion)

Irene Arancibia had surgery on 4 September 2003 and died three days later. Her
family sued the physicians, then nonsuited them and named Southwestern, a
governmental unit, and Parkland. Southwestern moved to dismiss for want of
jurisdiction: no timely notice under Tort Claims Act § 101.101. The trial court
denied the plea and the court of appeals affirmed. The suit was pending when
the 2005 amendment to Government Code § 311.034 took effect.

## What the court decided

Affirmed. The 2005 amendment applies to suits pending when it took effect, so a
failure of notice would be jurisdictional and could be raised on interlocutory
appeal; but Southwestern had actual notice.

> "Because the amendment applies, the purported failure to provide notice would
> deprive the trial court of jurisdiction, an issue that may be raised on
> interlocutory appeal."

Results checked:

1. The notice requirement is jurisdictional in this pending suit.
2. The order denying Southwestern's plea was appealable under § 51.014(a)(8).
3. Rejected: that the old law (*Loutzenhiser*) still governed, leaving no
   interlocutory appeal.

## Formalization notes

- The filing date of the suit and the date of the order are not in the opinion.
  Stand-ins: filed 1 January 2005 (before the amendment, as the opinion makes
  clear the suit was pending), order signed 1 June 2006.
- `dueBeforeSuit := true`: the six months ran in March 2004. The opinion does not
  say the suit was filed within them.
- The block applies the § 311.034 sentence to an (a)(8) order by the day the
  order was signed. An order signed before 1 September 2005 and reviewed after
  it would read the old law there, though *Arancibia* says present law governs
  at decision. Not at issue with the stand-in date; recorded for whoever
  revisits the block.
- Not modelled: actual notice (§ 101.101(c)), on which the case turned.
- Not legal advice.
