# Ex parte Smith

- Court: Court of Criminal Appeals of Texas (en banc)
- Decided: order 17 June 1981; opinion after remand 3 February 1982; rehearing
  denied 1 June 1983 (650 S.W.2d 68)
- CourtListener cluster: 1502667
- Block: `TxLaw.Rules.CR.HabeasCorpus`

## Facts (from the opinion)

Smith was tried on 13 September 1977 for murder on an information, having been
indicted for capital murder and aggravated robbery. His conviction was affirmed
on appeal (595 S.W.2d 120). By art. 11.07 he contended for the first time that
he had not waived indictment, so the trial court had no jurisdiction. Neither
the appeal record nor the habeas record held a waiver. The convicting court
concluded that the allegation raised no question that would entitle him to
relief now that the conviction was final, and after remand found that a waiver
had been made.

## What the court held

Jurisdictional matters may not be waived; without a proper waiver of indictment
the court could not try him on an information, and none was shown. Judgment set
aside.

> "without the proper waiver of an indictment by an accused, the trial court does not have jurisdiction to try an accused upon an information in a felony case."

McCormick, J., dissented from the denial of rehearing: the burden was on the
applicant and the trial court had found a waiver.

## Formalization notes

- `ground := .jurisdiction`: the applicant's pleaded ground (no jurisdiction
  without indictment or waiver), and the court's long-standing rule.
- `couldHaveAppealed := true`: the appeal record showed no waiver.
- Art. 1.141 (waiver of indictment) and whether a waiver was in fact made are
  not computed by any block; the finding of fact is not tested.
- Filing day not stated (after the 1980 affirmance, before June 1981);
  1 June 1980 stands in.

## Analysis

The block agrees: lack of jurisdiction is cognizable although not raised on
appeal, and the convicting court's contrary conclusion is rejected.
