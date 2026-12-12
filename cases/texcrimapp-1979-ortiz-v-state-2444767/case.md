# Ortiz v. State

- Court: Court of Criminal Appeals of Texas (Panel No. 2)
- Docket: No. 57331
- Decided: 21 February 1979 (577 S.W.2d 246)
- CourtListener cluster: 2444767
- Block: `TxLaw.Rules.PE.CulpabilityAndParties`

## Facts (from the opinion)

About 1:45 a.m. on 8 December 1976 Mata left the Wooden Nickel Lounge in
Laredo. Salas came up behind him. Ortiz stood outside his truck, door open,
about twenty-five feet from Salas. Salas shot Mata once, and Salas and Ortiz
left in Ortiz's truck. Hours later Ortiz asked a friend to let Salas stay with
her. Ortiz had greeted Mata in the lounge; nothing showed bad blood between
them. Both were convicted of attempted murder, Ortiz as a party under
§ 7.02(a)(2).

## What the court decided

Ortiz's conviction was reversed for insufficient evidence (an acquittal).
Salas's was affirmed. On Ortiz:

> "mere presence is not alone sufficient to support a conviction under Section
> 7.02(a)(2)"

Results checked:

1. Ortiz is not a party: presence and driving the shooter away are not enough.
2. The jury's verdict that he was a party is rejected.

## Formalization notes

- Governing date: the offense, 8 December 1976. § 7.02(a) has not changed.
- § 7.02(a)(2) asks what was done toward the offense, before or while it was
  committed. Presence is `present := true`. Driving Salas away came afterwards,
  so it is not in `acts`. Standing by the open truck twenty-five feet off is
  treated as presence, not as `.aided`; the State's get-away theory would read
  it otherwise, and that reading is the one judgment here.
- First claim: `wantedOffense := true`, which grants the State the intent. The
  answer is still "not a party", because he did no listed act.
- Second claim: the other route, granting the State an act (`acts := [.aided]`)
  but with no evidence he wanted Mata shot (no bad blood, a friendly greeting).
  Also not a party.
- Salas's points (argument, evidence, lesser included offense, verdict form,
  counsel) are not tested.
- The checker marks the three claims *stale*. The only unaccounted amendment it
  names is to § 15.01, which none of them uses, and the block has no dated form
  of §§ 7.01 or 7.02(a); by its "Earlier texts" note those read as before. All
  three agree with the court.
