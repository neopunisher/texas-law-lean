# Gressett v. State

- Court: Court of Criminal Appeals of Texas (en banc)
- Docket: 806-83
- Decided: 17 December 1986 (723 S.W.2d 695)
- CourtListener cluster: 1485436
- Block: `TxLaw.Rules.CR.StatementsAndSuppression`

## Facts (from the opinion)

On 23 May 1981 Gressett drove into two pickups and his passenger was killed. At
the hospital Officer Hazard found him intoxicated and asked him to take a blood
alcohol test. He refused. Hazard testified he was not under arrest or in
custody. The refusal was admitted at his trial for involuntary manslaughter.

## What the court held

Affirmed. Art. 38.22 did not exclude the refusal, following *Bass v. State*.

> "We hold that the refusal of appellant in the instant cause to submit to the breathalyzer test did not come about as the result of"

custodial interrogation for purposes of art. 38.22.

Results checked:

1. No custodial interrogation.
2. Art. 38.22 does not bar the refusal.

## Formalization notes

- Governing date: the refusal, 23 May 1981.
- `custody := {}`: not arrested, not restrained, not told he could not leave,
  from the officer's testimony.
- The request is entered as `expressQuestion`, which is what was literally
  done. So the block's answer rests on the absence of custody.
- **Gap in the block.** *Bass* and *McCambridge* hold that asking a DWI arrestee
  whether he will take a chemical test is not interrogation at all. `Prompt`
  has no value for such a request, so the same facts with `formallyArrested`
  would come out as custodial interrogation and bar the refusal. That variant
  is not this case, so no claim is made about it.
- The block treats the refusal as a statement; the court did not decide whether
  it is one.

Not legal advice.

## Block change since the analysis above (December 2026)

`Prompt` now has `attendantToArrest`, which covers a request for a chemical test,
and the refusal is entered with it. An arrested suspect would now get the same
answer. All claims hold.
