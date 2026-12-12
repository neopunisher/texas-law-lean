# In re State of Texas (Cox)

- Court: Supreme Court of Texas (per curiam, original mandamus)
- Citation: 682 S.W.3d 890 (No. 23-0994)
- Decided: 11 December 2023
- CourtListener cluster: 9452859
- Block: `TxLaw.Rules.HS.Abortion` (Health and Safety Code ch. 170A, 2022 text)

The case is contested because a woman asked a court in advance to allow an
abortion during a pregnancy with a fatal fetal diagnosis, and the court held the
pleading did not bring it within the statute's medical exception.

## Facts

Kate Cox was "about twenty weeks pregnant" with a third child diagnosed with
trisomy 18; no one disputed that the pregnancy had been extremely complicated.
She, her husband and Dr. Damla Karsan sued to prevent enforcement of the
abortion laws. The pleadings said Dr. Karsan believed Ms. Cox qualified for the
medical exception. The opinion says Dr. Karsan asserted a "good faith belief"
but "did not assert that Ms. Cox has a 'life-threatening physical condition' or
that, in Dr. Karsan's reasonable medical judgment, an abortion is necessary
because Ms. Cox has the type of condition the exception requires".
The trial court restrained enforcement. The court was told Ms. Cox had traveled
to another state for care.

## What the court held (results checked)

The court conditionally granted mandamus and directed the trial court to vacate
its temporary restraining order.

1. The pleading did not assert what the exception requires.
2. A good-faith belief is not enough: "the statute requires that judgment be a
   'reasonable medical' judgment".
3. "A woman who meets the medical-necessity exception need not seek a court
   order", and "the statute does not require 'imminence'".
4. "An exercise of reasonable medical judgment does not mean that every doctor
   would reach the same conclusion."
5. Footnote 2: no state official may enforce subchapter H; chapter 170A is
   enforceable by the Attorney General through civil penalties.

## Formalization notes

- Governing date: the decision; the abortion had not been performed. The text of
  section 170A.002 then in force is H.B. 1280's (`v2022`). S.B. 31 (2025)
  amended it and says (section 15) its exceptions are to be read consistently
  with this opinion.
- `pleading` records what was asserted, not what was true. The opinion does not
  say whether the pleading tied the condition to the pregnancy, so
  `assertsArisingFromPregnancy` is set in the pleading's favor. The first claim
  is close to the facts themselves (two elements the opinion says were not
  asserted are `false`); what it tests is that a good-faith belief is not read
  as one of the elements. The court decided
  nothing about Ms. Cox's condition. `not_shown := []` means no reasonable
  medical judgment of a qualifying condition was before the court; it is not a
  finding that none existed.
- `ifShown` is hypothetical: the court's statement of when no order is needed.
- `manner` uses the default, that the method gave the unborn child the best
  chance. The 2022 text also required this (former (b)(3)); neither party's
  pleading is reported to address it, and the opinion does not mention it.
- The civil penalty claim is the penalty that would attach if the abortion fell
  outside the exception; no penalty was sought or assessed.
- Not modelled: the State's plea to the jurisdiction (not decided); the Attorney
  General's lack of criminal authority (*State v. Stephens*); the trial court's
  order as to sections 171.152, 171.0124 and 285.202.

## Analysis

All claims hold. The opinion states the exception through section 170A.002(b)(2)
("then the exception applies"), speaking of a doctor. Under the text then in
force (b)(3) was also a condition; the block's theorem
`manner_stopped_being_an_element` shows a case where (b)(2) is met and (b)(3) is
not. Nobody had put (b)(3) in issue. The difference is recorded once, as a
`#disputed` of wording, in the *Zurawski* case file, and not repeated here.
