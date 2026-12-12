# Black v. State

- Court: Court of Criminal Appeals of Texas
- Docket: PD-1551-10
- Decided: 15 February 2012
- CourtListener cluster: 2947091
- Blocks: `TxLaw.Rules.CR.StatementsAndSuppression`

## Facts (from the opinion)

On 8 August 2007 an investigator who believed, and confirmed by telephone,
that Black had active arrest warrants had a marked police car stop him. Black
had no driver's license. He was arrested on the warrants and for driving
without a license; a pat-down found a tin with methamphetamine.

A justice of the peace had signed both warrants on 19 April 2007. The complaint
for the license-plate warrant was not sworn until 1 May 2007, and the jurat of
the complaint for the failure-to-appear warrant is dated 20 April 2007, the day
after the warrant. At a reopened suppression hearing the justice testified
that Black failed to appear in her presence.

## What the court decided

Affirmed. The trial court could reopen the suppression hearing. Art. 45.103
lets a justice of the peace issue a warrant for an offense she may try that is
committed within her view, so the failure-to-appear warrant was good although
the complaint recited on its face was defective.

> "Because the appellant was arrested pursuant to a valid arrest warrant, the
> trial court did not err to deny the appellant's motion to suppress the
> evidentiary fruit of that arrest."

Results checked:

1. The failure-to-appear warrant was valid.
2. The evidence that came from the stop to execute it was not to be excluded.

## Formalization notes

- Governing date: the stop, 8 August 2007.
- `affidavitSworn := false`: no sworn complaint or affidavit supported the
  warrant when it issued (the jurat is a day later). The other features of
  `Warrant` are left at their good defaults: a justice of the peace issued it,
  and nothing suggests falsity or a knowing defect.
- The evidence is tested at the stop: the officers stopped Black only to execute
  the warrants, so everything found afterwards (the missing license, the
  methamphetamine) rests on that stop. `specificFacts` is left false: the only
  fact pointing to a crime was the warrant itself. Driving without a license was
  seen only after the stop.
- The reopening of the hearing (the main question on review) is procedural and
  not modelled.

## Analysis

Both claims fail. This is a gap in the block, not in the court's reasoning.
`validWarrant` requires `affidavitSworn` for every warrant, and the block has no
way to say that a magistrate issued the warrant on an offense committed in her
own view. Art. 45.103, as the opinion quotes it: "If a criminal offense that a
justice of the peace has jurisdiction to try is committed within the view of the
justice, the justice may issue a warrant for the arrest of the offender." Such a
warrant needs no sworn complaint (art. 15.03(a)(3) preserves it beside the
oath route of art. 15.03(a)(2)). `s3823b` also requires a sworn affidavit, so
the good-faith exception cannot save the result either. The court did not reach
good faith. The block documents that it models a warrant "and its affidavit" by
their visible features; art. 45.103 (and the like route of art. 15.03(a)(1))
is outside it.

## Block change since the analysis above (December 2026)

`Warrant` now has `onMagistratesView` (arts. 15.03(a)(1), 45A.105), true here on
the justice's testimony that Black failed to appear in her presence. Both claims
hold.
