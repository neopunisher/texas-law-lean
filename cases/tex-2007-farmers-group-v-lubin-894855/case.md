# Farmers Group, Inc. v. Lubin

- Court: Supreme Court of Texas
- Decided: 27 April 2007
- Docket / cite: 222 S.W.3d 417
- CourtListener cluster: 894855

## Facts (from the opinion)

The Attorney General sued Farmers companies over homeowners insurance rating
practices; the parties quickly settled, and the district court certified a
settlement class under Rule 42 and the Insurance Code. Intervening policyholders
took an interlocutory appeal; the court of appeals reversed the certification.
The State and Farmers filed petitions for review in March 2005. The
certification hearing came before the Insurance Code revision of June 2003.

## What the court held

The court had jurisdiction because the 2003 Legislature added § 22.225(d),
allowing a petition for review from a class-certification interlocutory order.
It relied on no dissent and no conflict. Footnote 6 says the change "applies to
petitions for review filed after September 1, 2003", citing Act of June 2003,
ch. 204, § 1.05(a).

> "The change applies to petitions for review filed after September 1, 2003."

## Formalization notes

- Block: `TxLaw.Rules.CP.AppellateJurisdiction`.
- Dates are stand-ins: the opinion dates neither the suit nor the order. Both came before June 2003 (footnote 11: the certification hearing preceded the June 2003 revision), and so before 1 September 2003.
- No `dissent` and no `conflict`: the opinion relies on neither.
- Not modelled: the class-action requirements for Attorney General suits.

Not legal advice.

## Analysis of the failing claims

The two claims on § 22.225(d) fail. `d_petitionAllowed` gives the (a)(3) route
only where the **action** was filed on or after 1 September 2003. This action
was filed earlier, so the block treats the appeal as final below. The court
keyed the same amendment to the day the **petition for review** was filed
("petitions for review filed after September 1, 2003", citing ch. 204,
§ 1.05(a)), and took the case on petitions filed in March 2005.

The text of H.B. 4 (78th Leg., ch. 204) is not in `data/`, so § 1.05 could not
be read. The block's author appears to have followed the Act's general
transition rule (§ 23.02(d), "action filed"), which footnote 5 of *State Farm v.
Lopez* (156 S.W.3d 550) also cites for the (b) change; § 23.02(d) yields to "a
specific provision in an article", which is what *Farmers* cites. This looks like
a block error in `d_petitionAllowed` for (a)(3) and (6) (and perhaps in how
§ 22.225(e) and § 22.001(e) are dated), to be confirmed against the enrolled
bill. The claims are left failing.
