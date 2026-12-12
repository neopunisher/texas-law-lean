import TxLaw.Cases.Harness
import TxLaw.Rules.PE.InsanityDefense
import TxLaw.Rules.PE.CapitalMurder
import TxLaw.Rules.CR.CapitalSentencing
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.PE TxLaw.Rules.CR

/-! The facts of `cases/texapp-2005-yates-v-state/case.md`, formalized. -/

namespace Cases.TexappYatesVState

def committed : Day := date 2001 6 20

#date "the offense was committed" (date 2001 6 20)

/-! ## The two charges -/

def noah : CapitalMurder.Death := { age := 7, intentionally := true }
def john : CapitalMurder.Death := { age := 5, intentionally := true }
def mary : CapitalMurder.Death := { age := 0, intentionally := true }

/-- Cause no. 880205: Noah and John, under § 19.03(a)(7)(A). -/
def charge880205 : CapitalMurder.Charge :=
  { deaths := [noah, john], sameTransaction := true, actorAge := 36 }

/-- Cause no. 883590: Mary, under § 19.03(a)(8). -/
def charge883590 : CapitalMurder.Charge := { deaths := [mary], actorAge := 36 }

#rules charge880205 committed
#rules charge883590 committed

/-! ## Insanity

The jury rejected the defense by general verdict and the court of appeals did not
review that. The two accounts below are testimony, not findings:

* `dietz`: the State's expert, "although psychotic on June 20, knew that what she
  did was wrong". His "wrong" is taken for both law and morality.
* `others lawKnown`: five experts testified that she "did not know right from
  wrong or that she thought what she did was right". The opinion does not report
  that they spoke to whether she knew it was against the law, so that is left as
  a parameter. Severe disease and causation are assumed for both. -/

def dietz : InsanityDefense.Facts :=
  { severeDiseaseOrDefect := true, knewAgainstLaw := true, knewMorallyWrong := true }

def others (lawKnown : Bool) : InsanityDefense.Facts :=
  { severeDiseaseOrDefect := true, knewAgainstLaw := lawKnown, knewMorallyWrong := false }

#rules dietz
#rules (others true)

/-! ## Punishment

"at least 10 jurors had a reasonable doubt" that she would be a continuing
threat: at least ten "no" answers, at most two "yes". -/

def jury (no : Nat) : CapitalSentencing.Votes := { threatYes := 12 - no, threatNo := no }

#rules (jury 10) committed

/-! ## What the courts held -/

#claim "880205: two children drowned in one transaction is capital murder (§ 19.03(a)(7)(A))" :
  CapitalMurder.gradeOn committed charge880205 = some .capital

#claim "880205 rests on the two deaths being in one transaction (§ 19.03(a)(7)(A)): without that, (a)(7) is not met" :
  -- (`versionOn` ties the claim to the offense day: (a)(7) has read the same in every version)
  (CapitalMurder.versionOn committed).map (fun _ =>
    (CapitalMurder.a7 charge880205, CapitalMurder.a7 { charge880205 with sameTransaction := false }))
      = some (true, false)

#claim "883590: the drowning of a child under six is capital murder (§ 19.03(a)(8))" :
  CapitalMurder.gradeOn committed charge883590 = some .capital

#claim "883590 rests on (a)(8), as it read in 2001 (\"under six years of age\")" :
  (CapitalMurder.versionOn committed).map (CapitalMurder.a8 · mary) = some true

#claim "Reading check, not a holding: the testimony that she did not know right from wrong or thought it right decides nothing by itself under § 8.01(a) as read in Ruffin; the answer turns on whether she knew it was against the law" :
  [true, false].map (fun lawKnown => InsanityDefense.a (others lawKnown)) = [false, true]

#claim "Reading check, not a holding: if \"wrong\" meant morally wrong, that testimony would make out the defense either way" :
  ([true, false].all fun lawKnown => InsanityDefense.insaneUnder (others lawKnown) .moral) = true

#claim "Reading check, not a holding: on the State expert's account there is no defense under either reading, psychotic or not" :
  InsanityDefense.a dietz = false ∧ InsanityDefense.insaneUnder dietz .moral = false

#claim "Noah, seven, was outside (a)(8) as it read in 2001 (today it would reach him)" :
  (CapitalMurder.versionOn committed).map (CapitalMurder.a8 · noah) = some false

#claim "With ten or more jurors answering \"no\" on continuing threat, punishment is life in prison" :
  ([10, 11, 12].all fun no => CapitalSentencing.sentenceOn committed (jury no) == .life) = true

end Cases.TexappYatesVState
