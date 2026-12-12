# Wicker v. State

- Court: Court of Criminal Appeals of Texas (en banc)
- Docket: 1175-85 (740 S.W.2d 779)
- Decided: 21 October 1987
- CourtListener cluster: 1655134
- Block: `TxLaw.Rules.CR.StatementsAndSuppression`

## Facts (from the opinion)

A Department of Human Resources social worker, Thatiah, took Wicker's
fourteen-year-old daughter into protective custody after an abuse referral in
April 1984. On Sunday 8 April Wicker telephoned Thatiah and admitted what he
had done. On Monday 9 April he went to Thatiah's office, wrote out a statement
admitting sexual assault, and swore to it. He was given no warnings. No
promises preceded the statement (a promise of probation was alleged and
denied; the court says there were none). He left afterwards and was arrested
later. Trial to the court; conviction under § 22.011(a)(2)(A).

## What the court decided

Affirmed. Even assuming Thatiah was an agent of the State and his office the
equivalent of a station house, there was no custodial interrogation, so neither
*Miranda* nor art. 38.22 kept the statement out.

> "we hold that appellant was not in custody when he made his oral statements to
> Thatiah. The statement was admissible evidence pursuant to Article 38.22,
> supra."

(The line breaks of the reporter text are removed.) The court also held that
art. 38.22 § 6 asks for findings on voluntariness in a bench trial too.

Results checked:

1. The telephone admission of 8 April is admissible.
2. The written statement of 9 April, at the DHR office, is admissible.
3. The same, assuming with the court that the office is a station house.

## Formalization notes

- Governing date: the day of each statement (the block keys on it).
- `listener := .policeAgent`: the court's assumption in Wicker's favor.
- The written statement was drawn out by an interview (`expressQuestion`); the
  telephone call he placed himself (`volunteered`).
- `probableCauseManifested := true` for the written statement: the field's
  docstring counts an admission that supplied probable cause before the
  statement, and he had admitted the act by telephone the day before.
- No field records that he came voluntarily and left afterwards.
  `toldFreeToLeave` stays `false`: the opinion reports no one telling him so.
- Not formalized: the § 6 findings (not modelled), preservation, and the
  offense itself (§ 22.011 before 1 September 1991 is not read).

## Analysis

Claims 1 and 2 hold. **Claim 3 fails, and it looks like a block error.**

`inCustody` returns `true` whenever
`probableCauseManifested && atPoliceStation && !toldFreeToLeave`. That is the
fourth situation of *Dowthitt v. State*, 931 S.W.2d 244, 255, as the block's
docstring cites it. *Dowthitt* (the project holds its text, cluster 1777832)
says the opposite of automatic:

> "situation four does not automatically establish custody; rather, custody is
> established if the manifestation of probable cause, combined with other
> circumstances, would lead a reasonable person to believe that he is under
> restraint to the degree associated with an arrest."

The clause needs another fact ("other circumstances" leading a reasonable
person to believe he is restrained as on arrest), which `Custody` does not
carry. On Wicker's facts, as the court read them (he came of his own accord,
left when done, nothing hampered him), a reasonable person would not believe
that. The court decided Wicker under the pre-*Dowthitt* four-factor test, but
its result agrees with *Dowthitt*'s words and not with the block's clause.

## Block change since the analysis above (December 2026)

Manifested probable cause is no longer custody without other circumstances
(`otherRestraintSigns`, false here), wherever the interview was. All claims hold.
