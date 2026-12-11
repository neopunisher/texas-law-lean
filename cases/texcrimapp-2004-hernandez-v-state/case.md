# Hernandez v. State

- Court: Court of Criminal Appeals of Texas
- Docket: 826-02
- Decided: 4 February 2004 (127 S.W.3d 768)
- CourtListener cluster: 1652100
- Block: `TxLaw.Rules.CR.CriminalLimitations`

## Facts (from the opinion)

Hernandez was arrested 19 July 1997 with a baggie of powder. On 24 July 1997
he was indicted for possession of 4 to 400 grams of amphetamine (H&S Code
§ 481.113). On 27 September 2000 the State filed a second indictment for
possession of 4 to 200 grams of methamphetamine (§ 481.112), alleging tolling
by the first indictment under art. 12.05(b). He pleaded guilty to the second;
the first was dismissed under the plea agreement. The Eastland court of
appeals held the second indictment barred by the three-year limitation
because it charged a different statutory offense.

## What the court decided

Reversed. "[T]he first indictment tolls the statute of limitations if both
indictments allege the same conduct, same act, or same transaction, even if
the offenses charged do not fall within the same statute."

Results checked:

1. The offense falls in the residual three-year felony subdivision.
2. Timely, with the first indictment's pendency excluded (the court).
3. Barred (the court of appeals, reversed): should fail.
4. Without tolling it would be late (shows tolling decides the case).

## Formalization notes

- Dates before 2000 are shifted by 400 years; see the header of Case.lean. The
  `#date` line shows 1 January 2000 for the same reason.
- `kind := .other`: a Health & Safety Code drug felony is not named in
  art. 12.01(1)–(10) (then 12.01(1)–(4)); the residual subdivision gives three
  years. `grade := .first` (§ 481.112(d), 4–200 g, penalty group 1); any felony
  grade gives the same period.
- `pendingDays`: the first indictment was pending from 24 July 1997 through the
  presentment of the second (it was dismissed afterwards, under the plea).
- The block's `pendingDays` counts the pendency of any "indictment,
  information, or complaint", as art. 12.05(b) reads; it has no field for the
  court's "same conduct" requirement. Here the court found the requirement met,
  so the block and the court agree.

## Analysis

The court's claims hold and the court of appeals' claim fails, as expected;
all are stale only because art. 12.01 has been amended since 1997 (new
categories, renumbering the residual subdivision from (4)/(8) to (11)). The
three-year residual period and art. 12.05(b) are unchanged in substance. The
block's literal art. 12.05(b) (any pending instrument) agrees with the court
here because the court found the same-conduct test met; contrast
`texcrimapp-2021-state-v-west`, where it does not.

**Date update (2026-12-11):** `Day` now reaches dates before 2000, so the `#date` above is the actual (or stated assumed) date, and the report lists the amendments made since it. Earlier notes saying the date was shown as 1 January 2000 no longer apply.
