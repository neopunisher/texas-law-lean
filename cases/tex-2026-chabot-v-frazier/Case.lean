import TxLaw.Cases.Harness
import TxLaw.Precedent.ActualMalice
import TxLaw.Rules.CP.TcpaProtectedActivity
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CP TxLaw.Rules.CP.TcpaProtectedActivity
open TxLaw.Precedent.ActualMalice

/-! The facts of `cases/tex-2026-chabot-v-frazier/case.md`, formalized. -/

namespace Cases.ChabotVFrazier

def node : TxLaw.Authority.Node :=
  { key := "tex-2026-chabot-v-frazier", kind := .decision
    cite := "Chabot v. Frazier, No. 25-0995 (Tex. Dec. 4, 2026)"
    supplies := "A public official's defamation claim over campaign speech is dismissed under the TCPA without clear and specific evidence of actual malice for each pleaded statement; later denials, refusals to retract and later developments do not supply it."
    source := "data/raw/scotx/2026-12-04/txt/250995.txt"
    words := "we see no clear and specific evidence of such “knowledge” or “reckless disregard.”"
    restsOn := ["CP-27.001", "CP-27.005", "CP-27.009", "376_US_254", "19_SW3d_413",
      "38_SW3d_103", "124_SW3d_167", "401_US_279", "491_US_657"]
    alsoRelies := ["In re Lipsky, 460 S.W.3d 579 (Tex. 2015)",
      "Bentley v. Bunton, 94 S.W.3d 561 (Tex. 2002)",
      "Glassdoor, Inc. v. Andra Grp., LP, 575 S.W.3d 523 (Tex. 2019)",
      "Youngkin v. Hines, 546 S.W.3d 675 (Tex. 2018)"] }

#date "Frazier's suit was filed" (date 2024 6 25)

/-- The statements the operative petition identifies are treated as made by the
end of February 2024, as the Court says they apparently were. -/
def spoken : Nat := day 2024 2 29

/-- One of the eight pleaded statements, with falsity and damage assumed in
Frazier's favor. -/
def pleadedStatement : Statement :=
  { pleaded := true, publishedFalseDefamatory := true, damages := true
    publicPlaintiff := true, day := spoken }

def eightStatements : List Statement := List.replicate 8 pleadedStatement

/-- The register of actions Chabot had in December 2023. That reading
"deferred adjudication" after a finding of guilt as a conviction is one rational
reading is the Court's finding. -/
def docketSheet : Item :=
  { sort := .document, day := day 2023 12 31, rationalReading := true }

/-- The headlines' omissions: not shown known to mislead, and no gross
distortion. -/
def headlineOmission : Item := { sort := .omission, day := day 2024 2 14 }

/-- The May 9 cease-and-desist letter, as a denial and as a demand. -/
def letterDenial : Item := { sort := .denial, day := day 2024 5 9 }
def noRetraction : Item := { sort := .refusalToRetract, day := day 2024 5 9 }

/- The later items are given Frazier's own gloss (that each showed Chabot the
statements were false), so that only the timing is doing the work. -/

/-- The WFAA story and campaign page on the redesignated discharge. -/
def redesignationNews : Item :=
  { sort := .document, day := day 2024 5 9, appreciatedFalsity := true }

/-- TCOLE's May 22 letter declining to release the F-5 report. -/
def tcoleLetter : Item :=
  { sort := .document, day := day 2024 5 22, appreciatedFalsity := true }

/-- Chabot's asking TCOLE for the record. -/
def recordsRequest : Item := { sort := .soughtMoreInformation, day := day 2024 5 22 }

/-- The signs at polling places, May 27. -/
def pollSigns : Item :=
  { sort := .document, day := day 2024 5 27, appreciatedFalsity := true }

/-- The July reposting of the December 2023 articles. -/
def julyRepost : Item :=
  { sort := .document, day := day 2024 7 15, appreciatedFalsity := true }

def frazierEvidence : List Item :=
  [docketSheet, headlineOmission, letterDenial, noRetraction, redesignationNews,
    tcoleLetter, recordsRequest, pollSigns, julyRepost]

/-- Campaign speech about an officeholder. -/
def campaignSpeech : Communication :=
  { regardsPublicPerson := true, regardsCommunityInterest := true, madePublicly := true }

/-- The motion: the suit is based on Chabot's speech (uncontested), and the
prima facie case is whatever any pleaded statement can carry, even before a
court satisfied by any evidence that counts. -/
def motion : TcpaMotionTimeline.Showing :=
  { showing campaignSpeech true with
    primaFacie := eightStatements.any (fun s => primaFacie s frazierEvidence true) }

#rules docketSheet spoken frazierEvidence pleadedStatement true

#claim "Nothing Frazier offers is evidence of actual malice for a statement made by February 2024" :
  someEvidence spoken frazierEvidence = false

#claim "Nor for the latest publications in the record (May 6, 2024)" :
  someEvidence (day 2024 5 6) frazierEvidence = false

#claim "No pleaded statement has a prima facie case, even assuming falsity and damage" :
  eightStatements.all (fun s => !primaFacie s frazierEvidence true) = true

#claim "Chabot's TCPA motion must be granted and the action dismissed" :
  TcpaMotionTimeline.dismiss motion = true

#claim "On dismissal § 27.009(a)(1) requires an award of costs and reasonable attorney's fees to Chabot" :
  TcpaMotionTimeline.movantFees (TcpaMotionTimeline.dismiss motion) {} = .mandatory

#claim "A statement raised only in the response is not a claim before the court, whatever the evidence" :
  primaFacie { pleadedStatement with pleaded := false }
    [{ sort := .document, day := 0, appreciatedFalsity := true }] true = false

#rejected "Court of appeals (reversed): the timing of the posts after the letter and suit alone establishes a prima facie case of actual malice" :
  someEvidence spoken [pollSigns, julyRepost] = true

#rejected "Frazier: the docket sheet Chabot posted shows he knew 'conviction' was false" :
  probative (day 2024 2 14) docketSheet = true

#rejected "Frazier: not retracting after the demand shows actual malice" :
  probative (day 2024 7 1) noRetraction = true

#disputed "The movant is 'entitled to' sanctions along with fees (quoted from Youngkin v. Hines)" "§ 27.009(a)(2), as amended in 2019 and governing a 2024 suit, says the court may award sanctions; the quoted 'other expenses ... as justice and equity may require' is gone too" :
  TcpaMotionTimeline.s009a2 (TcpaMotionTimeline.dismiss motion) {} = .mandatory

end Cases.ChabotVFrazier
