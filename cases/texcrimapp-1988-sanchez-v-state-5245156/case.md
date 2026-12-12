# Sanchez v. State

- Court: Court of Criminal Appeals of Texas, en banc (Teague, J.; Duncan, J., concurring in the result; White, J., dissenting)
- Decided: 27 January 1988
- CourtListener cluster: 5245156
- Block: `TxLaw.Rules.CR.JuryChargeAndPunishment` (art. 37.09 and the second step)

## Facts (from the opinion)

On or about 6 October 1983 appellant took Arlene Mullin to a field and stabbed
her once with a butcher knife, then eventually took her to a hospital. He
testified that he did not intend to cause serious bodily injury or to hurt her,
only to make her listen, and did not want her to die. He did not dispute that
the injury was serious. Convicted of attempted capital murder (in the course of
kidnapping). His requested charge on aggravated assault was refused; the court
of appeals affirmed, holding the issue was not raised.

## What the court decided

Reversed. A jury could have found that he did not intend to cause death, only to
injure:

> "that the evidence raised the issue of aggravated assault to the degree that a jury could have found appellant guilty of that offense and not guilty of the charged offense of attempted capital murder"

Results checked:

1. Aggravated assault is a lesser included offense of attempted capital murder.
2. The testimony raised that, if guilty, he was guilty only of aggravated assault.
3. He was entitled to the instruction.
4. Rejected: the court of appeals' view that the issue was not raised.

## Formalization notes

- Governing date: the offense, 6 October 1983.
- Aggravated assault: serious bodily injury, recklessly or more (§ 22.02(a)(1)
  with § 22.01(a)(1)). The § 22.02 text of 1983 is not modelled by
  `PE.AssaultGrading`, so no grade is checked.
- Appellant's version allows at most recklessness as to the result (no intent
  to kill). The block asks only that the version allow less than intent and
  still leave the lesser offense.

## Analysis (claims 1 and 3 fail: suspected block error)

`lesserIncluded` returns `false` whenever the offense charged is an attempt and
the lesser one is not, so `defenseEntitled` is `false` too. Art. 37.09(1),
"established by proof of the same or less than all the facts required to
establish the commission of the offense charged", has no such limit; `s3709_1`
and `secondStep` are both `true` here. See *Teal* (cluster 2430739). Claim 4
agrees because it asks only the second step. Art. 37.09 has not changed since
1974.

## Update: block revised

`lesserIncluded` now tries art. 37.09(1) for a completed offense under a charged attempt, against the facts and injury the attempt averments show were done (`averred`, `injuryAverred`). Claims 1, 2 (art. 37.09(1)) and 3 are now `#disputed`: an attempt 'tends but fails' (Penal Code § 15.01(a)) and proving it proves no serious injury, so assault by causing one is not proof of 'the same or less than all the facts' (art. 37.09(1)). The opinion quotes no averment of injury; had the indictment averred a stabbing, assault with a deadly weapon causing bodily injury would be included. The second-step claims are unchanged.
