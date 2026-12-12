# Jackson v. State

- Court: Court of Criminal Appeals of Texas (en banc, per curiam)
- Docket: 72622 (992 S.W.2d 469)
- Decided: 28 April 1999
- CourtListener cluster: 2425752
- Block: `TxLaw.Rules.CR.JuryChargeAndPunishment`

## Facts (from the opinion)

Capital murder: Jackson shot and killed Mario Stubblefield in retaliation for
grand jury testimony, on 31 August 1993. He confessed to being paid; at trial he
testified that he meant only to scare the man out of testifying. There was no
dispute that he caused the death and no evidence of any lesser injury. He asked
for an instruction on aggravated assault by recklessly causing serious bodily
injury, which was refused. At punishment the State offered a juvenile
adjudication for indecency with a child, school discipline, and a shooting of a
former classmate. He asked for a reasonable-doubt instruction on unadjudicated
acts and for an instruction that he would not be eligible for parole for 35
years. Both were refused. He was sentenced to death.

## What the court decided

All points overruled; affirmed.

> "A murder defendant is not entitled to an instruction on the lesser included
> offense of aggravated assault when the evidence showed him, at the least, to
> be guilty of a homicide."

The only lesser offense the evidence of recklessness raised was (then)
involuntary manslaughter. In a capital case art. 37.071, not art. 37.07,
governs punishment evidence, and no separate burden instruction on extraneous
offenses is owed. Parole is not a proper matter for a capital jury.

Results checked:

1. No instruction on aggravated assault. **Fails under the block.**
2. Recklessly causing the death was raised as a lesser offense.
3. No reasonable-doubt instruction on extraneous offenses. **Fails.**
4. Art. 37.07 does not keep out the unadjudicated shooting. **Fails.**
5. No parole instruction was owed.

## Formalization notes

- Governing date: the offense, 31 August 1993.
- Capital murder under § 19.03(a)(2): intentional, death, "in the course of
  retaliation". Aggravated assault: reckless, serious bodily injury (2), same
  victim. Involuntary manslaughter: reckless, death (3), same victim.
- The one version in evidence is the testimony that he meant only to scare:
  `mentalShown := some .reckless`. It does not dispute the injury (death), so
  `injuryShown` is left `none`.
- For claim 4, `couldBeFoundBRD := true`; the opinion does not discuss it, and
  for this offense date the block's answer does not depend on it.
- Not modelled: the special issues (no dispute on them here), voir dire, the
  refused limiting instructions, the polygraph expert and the juror subpoenas.
- Not legal advice.

## Analysis of the failing claims

**Claim 1 (lesser included offense).** Art. 37.09 makes aggravated assault
included in the charge: it "is established by proof of the same or less than all
the facts required to establish the commission of the offense charged". The
court refused it at the second step: on the only version in evidence Jackson is
guilty of a homicide, so not guilty *only* of aggravated assault. The block's
`secondStep l c accounts` asks only whether one version defeats `c` and leaves
`l`. It never asks whether that version also leaves an offense between them, so
it gives `true` for aggravated assault here. Its own docstring states the test
("he is guilty only of the lesser offense"); the function does not carry it out
when the lesser offense sits below another lesser offense. The formalization
cannot say this: an `Account` can dispute an element, the mental state, the
injury or completion, and the death was not disputed. **Suspected block error.**

**Claims 3 and 4 (capital case).** Art. 37.07, § 2(b) opens "Except as provided
by Article 37.071 or 37.072". The court held § 3's burden wording and
restrictions do not apply at a capital sentencing, where art. 37.071,
§ 2(a)(1) admits "any matter that the court deems relevant to sentence".
`needsReasonableDoubtCharge` and `extraneousAdmissible` take nothing that says
the trial is capital, so they answer with the art. 37.07 rule: an instruction is
owed, and the unadjudicated act (offense one day before 1 September 1993) is
inadmissible. The block's header says capital punishment issues are not
modelled, but these two functions do not say they are limited to non-capital
trials, as `juryAssesses` does. **Block gap: no capital exclusion.**

## How the report labels these

The tool marks claims 1 to 3 *stale* because art. 37.07, one of the block's
heading sections, was amended after 31 August 1993. That does not explain
claim 1: it turns on art. 37.09, whose words have not changed since, and on the
second-step case law. Claim 3 would give the same answer under any version,
since the function takes no date and no capital input. Both are findings, not
staleness. Only claim 4 is counted as failing by the tool.

## Update: block revised

The block now takes the offenses between the lesser and the charged one (here involuntary manslaughter) and a `deathSought` flag for art. 37.071 sentencing. The claims pass them, so the analysis above of failing claims no longer applies.
