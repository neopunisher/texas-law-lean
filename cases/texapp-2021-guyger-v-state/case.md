# Guyger v. State

Court of Appeals, Fifth District (Dallas), No. 05-19-01236-CR, opinion of
17 November 2021 (Burns, C.J.), marked "Do Not Publish"; appeal from the 204th
District Court of Dallas County, No. F18-00737-Q. On its own motion the court
withdrew its opinion of 5 August 2021 and vacated that judgment; the November
opinion is the one that stands. The Court of Criminal Appeals refused review on
30 March 2022 (No. PD-0918-21; Yeary, J., joined by Slaughter, J., dissenting),
and the Supreme Court of the United States denied certiorari on 7 November 2022
(No. 22-5019).

Text read: the November opinion, the dissent and the refusal notice as printed
in the appendix to the certiorari petition (supremecourt.gov, No. 22-5019), and
the Supreme Court's docket. CourtListener opinion 4710407 is the withdrawn
August opinion and was not relied on.

It is contested because a police officer, off duty, shot a man in his own
apartment, saying she believed it was hers, and the law of mistake and of
self-defense had to be applied to that belief.

## Facts

On 6 September 2018 Amber Guyger, a Dallas police officer, finished work and
parked on the fourth floor of her apartment building's garage, believing it was
the third. She went to apartment 1478, believing it was her own (1378). The
door was ajar and not latched; her key fob did not unlock it (the fob turned in
the lock opened the door farther). She testified that she heard shuffling,
concluded there was a threat inside, saw a silhouette, called for the person to
show his hands (other witnesses did not hear that), and that he walked toward
her. She fired twice, intending, in her testimony, to kill. Botham Jean, the
resident, was struck in the chest and died. Nothing showed he held a weapon.
The bullet's path suggested he was bent forward or rising from the couch.

A jury found her guilty of murder and assessed ten years. According to the
dissent from the refusal of review, the trial court had instructed the jury on
self-defense, including § 9.32(c) on retreat, and on mistake of fact applied to
self-defense. She argued on appeal that the evidence was insufficient (mistake
of fact negated the culpability for murder, and no rational jury could reject
self-defense), and alternatively that the offense was at most criminally
negligent homicide.

## What the court held (results checked)

1. Mistake of fact under § 8.02 did not apply: her mistake did not negate the
   intent to kill. "We conclude the hypothetically correct jury charge should
   not have included a mistake of fact instruction."
2. The evidence was sufficient for the murder verdict: she intended to kill.
3. It was not criminally negligent homicide.
4. A rational jury could reject self-defense; the § 9.32(b) presumption was
   defeated and the jury could find her belief not reasonable.
5. Among the reasons the jury could reject self-defense: she admitted she could
   have taken cover and called for backup rather than shooting. The court did
   not discuss §§ 9.32(c)–(d).
6. Affirmed.

The dissent would have granted review to decide whether mistake of fact can
apply to self-defense, including to whether she had a right to be present and
so need not have retreated. A refusal of review decides neither.

## Formalization notes

- Governing date 6 September 2018 (the offense): the 2007 text.
- `foundReasonable := false` and `knewForcibleEntry := false` are the jury's
  findings as the court of appeals read the verdict ("a reasonable jury could
  have determined"). The verdict was general. The claims that rest on them
  (4, and the result of 2) therefore test how the statute connects those
  findings to the result, not whether the findings were right.
- `place := anothersPremisesUninvited`: it was Jean's apartment and she was not
  invited. That makes `rightToBePresent` false, so §§ 9.31(e)–(f) and
  9.32(c)–(d) do not apply. Whether her belief could supply the right is the
  open question `mistakenRightToBePresent`.
- `believedForceNecessary`, `believedDeadlyNecessary`: her testimony that she
  believed he was going to kill her.
- `provoked := false`, `activity := none`: no one's finding. Whether entering
  with a drawn gun is provocation, or whether a mistaken entry is criminal
  activity, was not decided.
- `guygerMistake.mistakenAbout := [whosePlace, otherIsIntruder]`: what she said
  she was wrong about. Neither is whether a person was there, which is why the
  block does not treat it as negating the intent to kill.
- Culpability `.intentional` is her own testimony.
- The claim that self-defense was a jury issue records that the trial court
  submitted it (per the dissent); it is not a holding on appeal.
- Not modelled: sufficiency review under *Jackson v. Virginia*; the ten-year
  sentence; sudden passion.

## Analysis

All results are proved from the formalized facts; none conflicts with the text
as the block reads it. Points where the text and the opinion's way of putting
it differ, or where the text leaves room:

- **The presumption asks what she "knew or had reason to believe".** The
  opinion answers it partly by what had happened: "Jean had not unlawfully and
  with force entered Guyger's occupied home or attempted to murder her." The
  words of §§ 9.31(a)(1) and 9.32(b)(1) ask about the actor's knowledge and
  reason to believe, not about what was true. The verdict is consistent with the
  text if the jury found she had no such reason; the second hypothetical in
  `Case.lean` shows that had it found she did, and nothing else defeated the
  presumption, the text would presume her belief reasonable. The block records
  this as the open question `mistakenPremises`.
- The opinion says "Mistake of fact, however, plays no role in self-defense".
  The block reads § 8.02 the same way for a mistake that leaves the intent in
  place; a reasonable mistaken belief still counts inside §§ 9.31 and 9.32,
  which ask what the actor reasonably believed. Whether § 8.02(a) reaches
  further is the open question `mistakeBeyondMentalState`.
- **Retreat.** § 9.32(d) forbids weighing a failure to retreat only for one
  described by § 9.32(c), who has a right to be present. The third hypothetical
  shows that the answer turns on that right.
- The opinion says she could have established a defense "if she had proved her
  conduct" was justified, and also says the State retained the burden of
  persuasion to disprove her defenses. The block follows §§ 2.03(d) and
  2.05(b).

This is a reading of a statute against a reported case, not legal advice.
