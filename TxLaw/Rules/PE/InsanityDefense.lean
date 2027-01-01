import TxLaw.Rules.Core
import TxLaw.Rules.PE.VoluntaryIntoxication

/-!
# Penal Code § 8.01: the insanity defense

From the official text. § 8.01 was last amended by the 1993 recodification
(effective 1 September 1994), so an offense committed on or after that day is
decided under the words modelled here. The earlier text is not modelled: "Prior
to 1983" one who knew his conduct was wrong could still defend on being
"incapable of conforming his conduct to the requirements of the law" (*Bigby v.
State*, 892 S.W.2d 864 (Tex. Crim. App. 1994)); that prong was "eliminated in
August of 1983".

**Modelled.** § 8.01(a) and (b), the burden in § 2.04(d), and the bar of
§ 8.04(a): "Voluntary intoxication does not constitute a defense to the
commission of crime", so a condition that voluntary intoxication caused is no
defense under § 8.01 (evidence of temporary insanity so caused may still be
introduced "in mitigation of the penalty", § 8.04(b):
`VoluntaryIntoxication.admissibleInMitigation`). The fields are the findings of
fact a jury (or a judge) makes; the rules say what follows from them.

**One word, two readings.** (a) asks whether the actor "did not know that his
conduct was wrong" and does not say wrong by what measure. `a` reads it as
"against the law", which is how the Court of Criminal Appeals reads it
(*Bigby v. State*, 892 S.W.2d 864, 878 (Tex. Crim. App. 1994); *Ruffin v.
State*, 270 S.W.3d 586 (Tex. Crim. App. 2008)). `insaneUnder` also gives the
moral reading, and `readings_differ` shows where they part.

**Not modelled.** What makes a disease or defect "severe"; whether a lasting
disease left by past use of a substance is still "intoxication" under § 8.04(d)
(it decides what goes in `causedByIntoxication`); who must find the
conduct was committed, and the verdict and commitment procedure of Code of
Criminal Procedure ch. 46C; whether the evidence was enough to submit the issue
(§ 2.04(c)). This is a reading aid, not legal advice.
-/

namespace TxLaw.Rules.PE.InsanityDefense

/-- The findings § 8.01 turns on, each "at the time of the conduct charged". -/
structure Facts where
  /-- The actor had a "severe mental disease or defect". A finding of fact. -/
  severeDiseaseOrDefect : Bool
  /-- (b): the abnormality is "manifested only by repeated criminal or otherwise
  antisocial conduct". -/
  manifestedOnlyByAntisocialConduct : Bool := false
  /-- Whatever the actor did not know, he did not know it "as a result of" the
  disease or defect. -/
  asResultOfDisease : Bool := true
  /-- The intoxication (§ 8.04(d)) that caused the condition relied on, if
  intoxication caused it: a finding. `none` if it did not, including when the
  actor was also intoxicated but the disease is what kept him from knowing. -/
  causedByIntoxication : Option VoluntaryIntoxication.Facts := none
  /-- The actor knew that society's law forbids the conduct. A finding of fact. -/
  knewAgainstLaw : Bool
  /-- The actor knew the conduct was wrong by his own moral lights, whatever the
  law said. `false` covers both believing it right and having no grasp of right
  and wrong about it. A finding of fact. -/
  knewMorallyWrong : Bool
  deriving DecidableEq, Repr

/-- What "wrong" is measured by. -/
inductive Wrong where
  /-- Against the law (*Bigby*, *Ruffin*). -/
  | illegal
  /-- Morally wrong, by the actor's own moral code (the reading *Bigby* and
  *Ruffin* reject). -/
  | moral
  deriving DecidableEq, Repr

/-- (b): "The term \"mental disease or defect\" does not include an abnormality
manifested only by repeated criminal or otherwise antisocial conduct." -/
def b (f : Facts) : Bool :=
  f.severeDiseaseOrDefect && !f.manifestedOnlyByAntisocialConduct

/-- "did not know that his conduct was wrong", under each reading. -/
def didNotKnowWrong (f : Facts) : Wrong → Bool
  | .illegal => !f.knewAgainstLaw
  | .moral => !f.knewMorallyWrong

/-- § 8.04(a): "Voluntary intoxication does not constitute a defense to the
commission of crime." The condition relied on was caused by intoxication that
this bars. Involuntary intoxication is not barred here: (a) speaks only of the
voluntary kind (`VoluntaryIntoxication.CaseLaw.involuntaryIntoxication`). -/
def barredByIntoxication (f : Facts) : Bool :=
  f.causedByIntoxication.any fun i => VoluntaryIntoxication.defense i == .noDefense

/-- (a) under a chosen reading of "wrong": "the actor, as a result of severe
mental disease or defect, did not know that his conduct was wrong", unless
§ 8.04(a) bars the cause. -/
def insaneUnder (f : Facts) (w : Wrong) : Bool :=
  b f && f.asResultOfDisease && didNotKnowWrong f w && !barredByIntoxication f

/-- (a), the affirmative defense as the Court of Criminal Appeals reads it. The
defendant must prove it "by a preponderance of evidence" (§ 2.04(d)); the fields
of `Facts` are what was found under that burden. -/
def a (f : Facts) : Bool := insaneUnder f .illegal

/-! ## What follows from the words -/

/-- A severe disease is not enough: one who knew the conduct was against the law
has no defense under `a`, however ill. -/
theorem disease_alone_insufficient (f : Facts) (h : f.knewAgainstLaw = true) : a f = false := by
  simp [a, insaneUnder, didNotKnowWrong, h]

/-- Under `a`, what the actor thought of the act's morality makes no difference. -/
theorem moral_belief_irrelevant (f : Facts) (m : Bool) :
    a { f with knewMorallyWrong := m } = a f := rfl

/-- (b): an abnormality shown only by antisocial conduct is never a defense,
under either reading. -/
theorem antisocial_excluded (f : Facts) (w : Wrong)
    (h : f.manifestedOnlyByAntisocialConduct = true) : insaneUnder f w = false := by
  simp [insaneUnder, b, h]

/-- Not knowing must come from the disease. -/
theorem needs_causation (f : Facts) (w : Wrong) (h : f.asResultOfDisease = false) :
    insaneUnder f w = false := by
  simp [insaneUnder, h]

/-- § 8.04(a): insanity caused by voluntary intoxication is no defense, under
either reading of "wrong", whatever else was found. -/
theorem voluntary_intoxication_no_defense (f : Facts) (w : Wrong) (i : VoluntaryIntoxication.Facts)
    (hc : f.causedByIntoxication = some i) (hi : i.intoxicated = true) (hv : i.voluntary = true) :
    insaneUnder f w = false := by
  simp [insaneUnder, barredByIntoxication, VoluntaryIntoxication.defense, hc, hi, hv]

/-- A temporary psychosis from a drug taken voluntarily is no defense (it may go
to the penalty, § 8.04(b)); the same findings without that cause are one. -/
example :
    let f : Facts := { severeDiseaseOrDefect := true, knewAgainstLaw := false,
                       knewMorallyWrong := false }
    let i : VoluntaryIntoxication.Facts := { temporaryInsanity := true }
    a { f with causedByIntoxication := some i } = false ∧
    VoluntaryIntoxication.admissibleInMitigation i = true ∧
    a { f with causedByIntoxication := some { i with voluntary := false } } = true ∧
    a f = true := by decide

/-- **The two readings give two answers** for one who knew the act was against
the law and believed it morally right. -/
theorem readings_differ :
    insaneUnder { severeDiseaseOrDefect := true, knewAgainstLaw := true,
                  knewMorallyWrong := false } .illegal = false ∧
    insaneUnder { severeDiseaseOrDefect := true, knewAgainstLaw := true,
                  knewMorallyWrong := false } .moral = true := by decide

/-- A severely ill actor who did not know the law forbids the act has the defense. -/
example : a { severeDiseaseOrDefect := true, knewAgainstLaw := false,
              knewMorallyWrong := false } = true := by decide

/-- No severe disease, no defense, whatever the actor knew. -/
example : a { severeDiseaseOrDefect := false, knewAgainstLaw := false,
              knewMorallyWrong := false } = false := by decide

def cites : List (Code × String) := [(.PE, "8.01"), (.PE, "2.04"), (.PE, "8.04")]

#guard citesExist cites

/-! ### Questions for case law

The answer assumed is the Court of Criminal Appeals' (*Ruffin v. State*, 270
S.W.3d 586 (2008), a unanimous court: "Under Texas law, “wrong” in this context
means “illegal.”"; CourtListener cluster 1589753). It stays a stub here only
because the opinion's text is not filed under
`data/raw/caselaw/candidates/opinions/`, where `tools/check_rulings.py` could
check the quotation. -/

namespace CaseLaw

/-- "Wrong" by what measure (`readings_differ`). -/
def meaningOfWrong : OpenQuestion where
  sections := [(.PE, "8.01")]
  question := "In § 8.01(a), does \"did not know that his conduct was wrong\" mean that the \
    actor did not know it was against the law, or that he did not know it was morally wrong?"
  assumed := "Against the law (`a`, `insaneUnder _ .illegal`)."

def meaningOfWrong_ruling : Ruling meaningOfWrong where
  citation := "Bigby v. State, 892 S.W.2d 864, 878 (Tex. Crim. App. 1994)"
  opinion := 1768830
  court := .highest
  words := "This focus upon appellant's morality is misplaced. The question of insanity should focus on \
    whether a defendant understood the nature and quality of his action and whether it was an \
    act he ought to do. ... By accepting and acknowledging his action was \"illegal\" by \
    societal standards, he understood that others believed his conduct was \"wrong.\""
  holding := "Against the law. One who knew that his act was illegal by society's standards knew it was \
    wrong, whatever his own moral code said of it."
  changed := false
  currency := "§ 8.01(a) reads as it has since 1983; the 1994 recodification did not change the word. The \
    same court repeats that \"wrong\" means \"illegal\" in Ruffin v. State, 270 S.W.3d 586 (Tex. \
    Crim. App. 2008)."

end CaseLaw

end TxLaw.Rules.PE.InsanityDefense
