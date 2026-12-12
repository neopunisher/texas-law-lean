# French v. State

- Court: Court of Criminal Appeals of Texas
- Docket: 52006
- Decided: 16 February 1977 (546 S.W.2d 612), original submission
- CourtListener cluster: 1571832
- Block: `TxLaw.Rules.CN.BillOfRightsAndProperty` (`ordinanceValid`)

## Facts (from the opinion)

French was placed on probation in May 1975 for DWI. His probation was revoked
for marihuana found under a search warrant issued by R. A. Hargrave, one of
three "temporary judges" of the Hurst Municipal Court appointed by the mayor on
15 April 1974 under Hurst Code of Ordinances § 12C-3, which let the city
appoint persons to act for the municipal judge when the judge temporarily
failed to act. Hurst is a home rule city of about 30,250. Art. 1196(a) then
said a home rule city's corporation court "shall be presided over by a judge"
selected as the charter provides. The city had a sitting municipal judge.

## What the court decided

The ordinance conflicted with art. 1196(a) and was void under art. XI, § 5; the
appointments were void, the warrant was not issued by a magistrate, and the
revocation order was set aside.

> "Clearly the Legislature provided that there would be one municipal judge for such courts."

On the State's second motion for rehearing (15 November 1978, cluster 1774086)
a majority said a temporary judge of a home rule city is at least a de facto
judge since art. 1196(a) does not expressly prohibit the appointment, and still
reversed, because Hargrave had not taken the constitutional oath.

Results checked:

1. Ordinance § 12C-3 is invalid as inconsistent with the general law.

## Formalization notes

- Governing date: the warrant and search, 1975 (the motion to revoke was filed
  8 August 1975); `date 1975 8 1` stands in.
- The first four fields are read from the two texts:
  `conflictsWithConstitution := false` (no other constitutional provision is
  in play), `expresslyPreempted := false` (art. 1196(a) as quoted does not say
  a city may not appoint additional or temporary judges),
  `cannotObeyBoth := false` (the ordinance only permits appointments, so a city
  obeys both by not appointing), `statuteOnSameSubject := true`.
- `authorizesWhatLawForbids := true`: the 1977 court's reading that art. 1196(a)
  provides one judge, so that three appointed alternates are ruled out. This is
  a reading of the statute, taken from the opinion.
- The de facto officer and oath points are not modelled by any block.

## Analysis

The claim holds. Art. XI, § 5 says no ordinance "shall contain any provision
inconsistent with ... the general laws", and `Ordinance.authorizesWhatLawForbids`
states an inconsistency by clear implication that obeying both would not show.
The input carries the construction of art. 1196(a), so the claim tests the rule
only as far as that reading. On second rehearing in 1978 a majority relied on
art. 1196(a) not expressly prohibiting the appointment (to give the judge at
least de facto status) without expressly calling the ordinance valid, so the
reading is debatable.

Not legal advice.
