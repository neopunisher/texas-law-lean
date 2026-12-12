# State v. Zurawski

- Court: Supreme Court of Texas (direct appeal; Justice Bland, with concurrences
  by Justice Lehrmann and by Justice Busby)
- Citation: 690 S.W.3d 644 (No. 23-0629)
- Decided: 31 May 2024
- CourtListener clusters: 9509688 (opinion of the Court), 9509689, 9509690
- Block: `TxLaw.Rules.HS.Abortion` (Health and Safety Code ch. 170A, 2022 text)

The case is contested because women who had serious pregnancy complications,
and physicians, asked the courts to read the medical exception to cover more
circumstances, or to hold that the Texas Constitution requires it to.

## Facts

Women and physicians sued the State, the Attorney General and the Medical Board.
Amanda Zurawski testified that at seventeen weeks, after premature dilation and
preterm pre-labor rupture of membranes, her doctors would not perform an
abortion while there was still a heartbeat; three days later she developed
septic shock. Samantha Casiano testified that her daughter was diagnosed with
anencephaly at twenty weeks; her physician would not perform an abortion, and
she carried the pregnancy another three months to a premature birth. The trial
court enjoined enforcement as to any pregnant person who, in the treating
physician's good faith judgment, had (1) a complication that poses a risk of
infection or otherwise makes continuing the pregnancy unsafe, (2) a condition
exacerbated by pregnancy that cannot be effectively treated during pregnancy or
that requires recurrent invasive intervention, or (3) a fetal condition where
the fetus is unlikely to survive the pregnancy and sustain life after birth.

## What the court held (results checked)

The court vacated the injunction. It did not decide the plaintiffs' claims on
anything but the Attorney General's civil enforcement.

1. Preterm pre-labor rupture of membranes is an example of a risk that
   "satisfies the law's inquiry"; the law does not require imminence or prior
   damage.
2. The Legislature had also amended other laws so that a physician treating that
   diagnosis is not liable (footnote 52).
3. "the burden is the State's to prove that no reasonable physician would have
   concluded" that the condition existed.
4. The law "plainly does not permit abortion based solely on a diagnosis that an
   unborn child has an abnormal condition".
5. The injunction's good-faith standard, "unsafe" pregnancy standard and fetal
   condition standard are not the statute.
6. "a woman who obtains an abortion cannot be prosecuted".
7. The Attorney General "has no authority to enforce the Heartbeat Act".

## Formalization notes

- Governing date: the decision. The opinion gives no dates for the plaintiffs'
  own pregnancies, so the claims are about the law on that day, not about what
  happened to any of them.
- Ms. Zurawski's rupture, at seventeen weeks, is entered as `previableRupture`,
  the words of H.B. 3058; the court says "preterm pre-labor rupture of
  membranes".
- The first claim takes its medical findings from the court, so it does not test
  them. It tests that the statute, given those findings, asks no imminence or
  prior harm, and that a licensed physician using the default manner is within
  the exception.
- `rupture` is the finding the court reports: "The experts agreed that an
  abortion is recommended to prevent a woman's death or serious bodily injury".
  The statute says "substantial impairment of a major bodily function";
  `riskOfImpairment := true` treats the court's "serious bodily injury" as that.
- `manner` is the default (the method gave the unborn child the best chance),
  which former (b)(3) required. The court's "a physician can provide an
  abortion" leaves the physician to choose a method that complies.
- The H.B. 3058 defense (former CPRC section 74.552 and Penal Code section 9.35,
  1 September 2023 to 19 June 2025) is read from the enrolled bill,
  `data/raw/session-laws/88R/HB03058F.htm`.
- Twins: Ms. Brandt testified she wanted the twin with acrania aborted so the
  other might survive. The court did not decide whether section 245.002(1)(A)
  takes that out of "abortion"; footnote 56 mentions the exclusion only for
  treating "the child in utero". The block records it as `qOtherUnbornChild`.
- Not modelled: standing, sovereign immunity, and the due course of law and
  equal protection holdings. The court upheld the statute, so there is no
  `Invalidation`. It left open a due course defense in a particular enforcement
  case.

## Analysis

The claims hold, with one recorded disagreement about wording. The court twice
summarizes the exception by the (b)(2) findings alone: "a physician may perform
an abortion if, exercising reasonable medical judgment, the physician determines
that a woman has a life-threatening physical condition" that places her at risk.
On 31 May 2024 the text also required former (b)(3), so a physician who had the
(b)(2) finding but chose a manner that did not give the unborn child the best
chance, though no riskier for the woman, was outside the exception. Nobody had
put (b)(3) in issue, and footnote 38 says paraphrases "are not intended to
supplant the statutory text". S.B. 31 removed (b)(3) in 2025 and made it a
separate duty (section 170A.0021).

The statement of the burden of proof ("no reasonable
physician") is the source of the block's reading that one reasonably prudent
physician's judgment suffices; the statute's own words do not say whose judgment
in so many terms.
