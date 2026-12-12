# Richards v. State

- Court: Court of Criminal Appeals of Texas (en banc on rehearing)
- Docket: 54344
- Decided: November 23, 1977; on State's motion for rehearing March 1, 1978
  (562 S.W.2d 456)
- CourtListener cluster: 2457440
- Block: `TxLaw.Rules.CR.PleasAndWaivers`

## Facts (from the opinion)

Richards pleaded guilty to a jury to burglary of a building and got 15 years.
The plea was taken while art. 26.13 read as amended effective June 19, 1975
(and before the August 29, 1977 amendment). The court told him of his rights,
asked whether he had been promised anything, confirmed the punishment range
discussed on voir dire (two to twenty years and a fine up to $10,000), and
asked about mental competency. It did not ask about fear or persuasion, did not
ask in terms whether the plea was voluntary, and (as far as the quoted
admonishment shows) did not say that a prosecutor's recommendation is not
binding. He did not claim he was misled or harmed.

## What the court held

On original submission: reversed. On rehearing (the final judgment): affirmed.
The inquiries of the former statute were no longer required, the court
substantially complied, and in a footnote the court added that a plea before a
jury made the "not binding" admonishment unnecessary.

> "We cannot agree that there must be an express inquiry as to whether a
> defendant is freely and voluntarily entering a plea of guilty to constitute
> substantial compliance with Art. 26.13"

> "Plea of guilty was before a jury and therefore obviates the necessity of
> admonishing appellant that the prosecuting attorney's recommendation was not
> binding on the court."

## Formalization notes

- Governing date: the plea. Its day is not given; the text in force runs from
  June 19, 1975 to August 29, 1977, and January 1, 1976 stands in. Any day in
  that window gives the same results.
- `askedAboutFear := false`, `askedAboutPersuasion := false`: no inquiry into
  fear or persuasion. These matter only before June 19, 1975.
- No threat, promise, misinformation or doubt about competence is recited.
- The metadata calls the case "overturned" because of the original opinion; the
  final judgment on rehearing affirmed.

## Analysis

The first claim and the rejected reading (that the former inquiries were still
required) agree with the block.

The claim about the "not binding" admonishment **fails**: `required` says it
was owed for every felony plea accepted from June 19, 1975. The statute's words
quoted by the court ("Prior to accepting a plea of guilty or a plea of nolo
contendere, the court shall admonish the defendant of ... the fact that any
recommendation of the prosecuting attorney as to punishment is not binding on
the court") make no exception for a plea to a jury. The court read one in:
where the jury assesses punishment there is no recommendation the court is free
to reject. `PleaContext` has no field for a plea before a jury, so the block
cannot express the exception. This is a gap in the block (a case-law exception
it does not model), not a formalization error. It is left failing and not
marked `#disputed`, because the court's reading is a settled-looking exception
rather than plainly a misreading of the text. The point should be checked
against later cases on jury pleas before the block is changed.

Not legal advice.

## Block review (later)

The analysis above describes the block before this review. Art. 26.13(a) has no exception for a plea to a jury, so the block was not changed and the claim is now `#disputed`.
