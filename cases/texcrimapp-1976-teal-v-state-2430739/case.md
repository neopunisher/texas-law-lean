# Teal v. State

- Court: Court of Criminal Appeals of Texas (opinion by Keith, Commissioner)
- Decided: 10 November 1976
- CourtListener cluster: 2430739
- Blocks: `TxLaw.Rules.CR.JuryChargeAndPunishment` (art. 37.09), `TxLaw.Rules.PE.AssaultGrading` (§ 22.02)

## Facts (from the opinion)

On 2 November 1974, in a cafe in Lufkin, appellant pointed a pistol between
Brooks's eyes and pulled the trigger; it did not fire. He then shot Brooks in
the arm, followed him outside and kept shooting in his direction. He was
convicted of attempted murder (ten years). The charge had also submitted
aggravated assault and voluntary manslaughter, and appellant objected that
aggravated assault was not a lesser included offense.

## What the court decided

Affirmed. Aggravated assault is a lesser included offense of attempted murder
under art. 37.09:

> "We conclude that aggravated assault is a lesser included offense of attempted murder under the plain provisions of"

In a footnote the court also said that aggravated assault (1974 text) is a
felony of the third degree.

Results checked:

1. Aggravated assault is a lesser included offense of attempted murder.
2. Art. 37.09(1), the clause on the same or less than all the facts, is met.
3. Shooting a man in the arm with a pistol is aggravated assault, third degree.

## Formalization notes

- Governing date: the offense, 2 November 1974. Art. 37.09 has not changed
  since 1 January 1974.
- Attempted murder is encoded as the block's `attempt` field says: the murder
  fields (intentional, death) with `attempt := true`.
- The elements follow the court's list: serious bodily injury "by using a
  deadly weapon" against proof that includes use of a deadly weapon. The
  indictment is not quoted in the opinion.
- Grade: a gunshot wound to the arm is bodily injury (impairment); no serious
  bodily injury is claimed. Aggravation rests on the firearm.

## Analysis (claim 1 fails: suspected block error)

`lesserIncluded l c` runs clauses (1) to (3) only when `l.attempt == c.attempt`;
otherwise it runs (4) alone, and (4) needs `l.attempt`. So whenever the offense
charged is an attempt and the lesser offense is a completed one, the answer is
`false` without any comparison. Art. 37.09 does not say that. Its words are:

> An offense is a lesser included offense if: (1) it is established by proof of
> the same or less than all the facts required to establish the commission of
> the offense charged; ...

Nothing in (1) excepts a charged attempt. `s3709_1` on the same two values is
`true` (claim 2). The same gate defeats *Hart*, *Godsey*, *Sanchez* and
*Luera* in this batch.

The report marks claims 1 and 2 *stale* only because other sections this block
heads (arts. 36.14 and 37.07) were later amended. Art. 37.09 reads today as it
did in 1974, so the failure of claim 1 is a real finding, not staleness.

A repair needs more than removing the gate: under the block's encoding the
`injury` field of an attempt describes the completed offense (death), while the
attempt itself requires no injury, so clause (1) would then admit a
bodily-injury assault that *Luera* holds is not included.

## Update: block revised

`lesserIncluded` now tries art. 37.09(1) for a completed offense under a charged attempt, against the facts and injury the attempt averments show were done (`averred`, `injuryAverred`). Claims 1 and 2 are now `#disputed`: an attempt 'tends but fails' (Penal Code § 15.01(a)) and proving it proves no serious injury, so assault by causing one is not proof of 'the same or less than all the facts' (art. 37.09(1)). The opinion quotes no averment of injury. The analysis above, of a failing gate, no longer applies.
