# Donaldson v. State

- Court: Court of Criminal Appeals of Texas
- Docket: PD-0572-14 · Decided: 16 December 2015 · 476 S.W.3d 433
- CourtListener cluster: 5446140
- Block: `TxLaw.Rules.PE.RepeatFelonyOffenders`

## Facts (from the opinion)

Two state-jail-felony counts (false statement to obtain property or credit; tampering
with a governmental record), enhanced by (1) a 1992 Texas credit-card abuse conviction
(offense December 1991, convicted July 1992) and (2) a 1990 federal mail-fraud conviction
(sentenced 8 November 1990 to boot camp and supervised release; affirmed 19 September
1991; supervised release revoked 24 January 1992). She pleaded true to both. The trial
judge found the first true, expressly declined to find the second, and sentenced her to
10 years on each count. The Dallas court of appeals implied a finding of true and affirmed.

## What the court said

Reversed. "§ 12.425 does not contain any provision that allows enhancement ... of the
state-jail-felony convictions at issue in this case — with only one prior felony
conviction." The trial court "lacked the authority to assess punishment outside the
statutory range for a state jail felony once it refused to find the prior mail-fraud
enhancement allegation true." Also: "Under Texas law, the mail-fraud conviction would not
be considered final for purposes of enhancement because appellant committed the subsequent
offense prior to the revocation".

Claims: state-jail range on the one prior found (CCA); second-degree range (court of
appeals, reversed — should fail); with both priors and Texas finality, still no § 12.425(b)
sequence (CCA's statement).

## Formalization notes

- Offense date not in the opinion; cause numbers F10- point to 2010 or earlier;
  1 January 2010 chosen. The court applied § 12.425 (enacted 2011) as the governing text.
- Credit card abuse in 1991 was a third-degree felony: `other`.
- Mail fraud: offense day not in the opinion (1 January 1990 assumed); `daysToFinal` set
  to the 24 January 1992 revocation, the Texas-law finality the court states. The block
  says finality is not modelled, so this is entered as a fact. On federal finality
  (mandate after 19 September 1991) the sequence would hold and the block would give
  second degree; the court did not adopt that.

## Analysis

All claims are stale: the block has no dated rules and § 12.42 was amended after the governing date (in every case at least by Acts 2025, H.B. 1422 and S.B. 1610, eff. 1 September 2025). The CCA's claims hold; the court of appeals' (reversed) result fails, as expected. If the offenses predate 1 September 2011, the governing text was former § 12.42(a)(2) (two felonies in sequence), moved to § 12.425(b) by H.B. 3384; the CCA applied § 12.425, and the result is the same either way.
