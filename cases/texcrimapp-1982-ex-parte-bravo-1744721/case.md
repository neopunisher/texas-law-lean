# Ex parte Bravo

- Court: Court of Criminal Appeals of Texas (en banc)
- Decided: 15 December 1982; rehearing denied 30 October 1985 and 29 January
  1986 (702 S.W.2d 189)
- CourtListener cluster: 1744721
- Block: `TxLaw.Rules.CR.HabeasCorpus`

## Facts (from the opinion)

Bravo was convicted of capital murder and sentenced to death; the conviction
was affirmed (627 S.W.2d 152, 1982). By an application under art. 11.07 he
contended, for the first time after trial, that venire member Madrigal had been
wrongly excused on the State's challenge. His trial lawyer had noted an
exception; the point was not raised on appeal. Voir dire was in early 1977,
before Adams v. Texas (1980).

## What the court held

The court entertained the art. 11.07 application, held that constitutional
error may be raised there although not raised on direct appeal, held the
excusal impermissible, and granted a new trial. On rehearing it rejected the
State's argument that the omission on appeal barred the claim.

> "error rising to the level of constitutional error may be raised for the first time in a post-conviction application for writ of habeas corpus even though not raised in the direct appeal."

## Formalization notes

- `disposition := .death`; `couldHaveAppealed := true` (objected at trial, on
  the record, not raised on appeal).
- Filing day not stated (after the 1982 affirmance); 1 June 1982 stands in.
- The voir dire ruling itself (art. 35.16) is not claimed: the block has no
  stance for "cannot say the death penalty would not affect deliberations"
  (former Penal Code § 12.31(b)), and choosing "could follow the instructions"
  would put the court's conclusion into the facts.

## Analysis

Both claims fail. They are two different things.

1. **Vehicle (suspected block gap).** `screen1107` returns `wrongArticle`
   because `vehicle` sends every death judgment to art. 11.071. Art. 11.071 was
   added, and art. 11.07 § 1 limited to "a felony judgment imposing a penalty
   other than death", by Acts 1995, 74th Leg., ch. 319, effective 1 September
   1995. In 1982 a death-sentenced applicant proceeded under art. 11.07, as
   here. `vehicle` takes no day, though the block says its dated rules account
   for the amendments.
2. **Cognizability (change in case law).** `cognizable` returns `false`: a
   constitutional claim that could have been raised on appeal is forfeited
   (*Townsend*, 2004), unless it rests on new evidence. The court in 1982-1986
   held the opposite. The block states that it applies today's cognizability law
   whatever the date, so this is the expected effect of that choice, not a
   reading of any statute. The rehearing opinion also relied on the right
   having been unexplained until *Adams*; the block has no exception of that
   kind for cognizability.

## Resolution (block review)

The vehicle gap is fixed: `vehicleOn` sends a death sentence filed before 1 September 1995 to art. 11.07. What remains is the change in case law on forfeiture, recorded as `#disputed`.
