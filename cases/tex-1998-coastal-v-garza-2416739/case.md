# Coastal Corp. v. Garza

- Court: Supreme Court of Texas
- Docket: 96-1208
- Decided: 14 July 1998 (979 S.W.2d 318)
- CourtListener cluster: 2416739
- Block: `TxLaw.Rules.CP.AppellateJurisdiction`

## Facts (from the opinion)

Property owners in Corpus Christi sued chemical plant owners for damage from
emissions. The trial court certified two property-damage classes with
subclasses; the court of appeals affirmed. Defendants asked the Supreme Court
to take the interlocutory appeal for conflict with *RSR Corp. v. Hayes* (Dallas
1984). RSR had also involved personal-injury claims and a single class. There
was no dissent relied on.

## What the court held

No conflict, so no jurisdiction; the writ grant is withdrawn and the appeal
dismissed. Three justices dissented, finding a conflict.

> "In short, cases do not conflict if a material factual difference legitimately distinguishes their holdings."

## Formalization notes

- Governing date: the certification order (not dated; 1996 assumed; the docket
  is 96-1208). Suit and order are before both September 2003 and September 2017.
- `conflict := some {}` (`wouldOverrule := false`) is the majority's finding
  that material differences distinguish RSR. What the block then computes is
  the consequence: a class-certification appeal was then final below (the
  petition route for § 51.014(a)(3) orders in former § 22.225(d) applies only
  to actions filed from September 2003).

Not legal advice.
