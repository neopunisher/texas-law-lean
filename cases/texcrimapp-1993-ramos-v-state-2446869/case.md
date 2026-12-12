# Ramos v. State

- Court: Court of Criminal Appeals of Texas (en banc)
- Docket: No. 331-92 (865 S.W.2d 463)
- Decided: 6 October 1993 (rehearing denied 24 November 1993)
- CourtListener cluster: 2446869
- Blocks: `TxLaw.Rules.CR.JuryChargeAndPunishment` (art. 37.09 and the two-step
  test), `TxLaw.Rules.PE.SexualOffenses` (§§ 22.011, 22.021)

## Facts (from the opinion)

Ramos was convicted of aggravated sexual assault. The victim testified that he
grabbed her, dragged her to several places and sexually assaulted her under
threats of stabbing and death; she did not resist because she was afraid.
Ramos testified that he did not threaten her and that she consented. Asked
whether she resisted, he said she resisted "like most other girls"; on cross he
said he "wouldn't say resisting" and that she "acted like she wanted it".

## What the court held

The court of appeals held that this testimony raised the lesser included
offense of sexual assault. The CCA reversed. The first step was met (sexual
assault is within aggravated sexual assault); the second was not.

> "Therefore, appellant's testimony raised no fact issues on the lesser included offense of sexual assault"

Results checked:

1. Sexual assault is a lesser included offense of the aggravated sexual assault
   charged.
2. The victim's account makes out aggravated sexual assault.
3. Ramos's account (consent, no threats) is no offense at all.
4. The instruction on sexual assault was not owed (and the court of appeals'
   contrary result is rejected).

## Formalization notes

- Governing date: the offense date is not in the opinion. The trial preceded the
  court of appeals' 1991 decision; 1 January 1990 stands in. The dated rule
  `offense22021On` returns `none` for an adult before 1 September 1991
  (§ 22.011(b) is not read that far back), so the claims use the current-text
  functions and are marked stale by the checker. The words the case turns on
  (force or threats believed; a threat of death or serious bodily injury) are
  long-standing.
- The victim's age is not stated. She is treated as an adult (default 30), since
  consent was the defense.
- "Sexually assaulted her" / "had sex with him": entered as penetration of the
  female sexual organ. Any of the (a)(1) acts gives the same answers.
- "Threats of stabbing and death": entered as threats of force believed
  (§ 22.011(b)(2), (b)(7)) and as the aggravating threat of § 22.021(a)(2)(A)(iii).
- For art. 37.09 each offense is a list of the elements as alleged; the strings
  are this formalization's, with the same words for the same fact.
- The accounts for the second step are the two testimonies as the opinion
  reports them. Reading the "like most other girls" answer is a judgment about
  the evidence that no block makes: had it been read as admitting that she did
  not consent while denying only the threats (the court of appeals' reading),
  `defenseEntitled` would give `true`. The court held the record as a whole did
  not support that reading.
