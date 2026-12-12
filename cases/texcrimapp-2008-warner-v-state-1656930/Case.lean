import TxLaw.Cases.Harness
import TxLaw.Rules.PE.SexualOffenses
import TxLaw.Rules.CR.JuryChargeAndPunishment
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/texcrimapp-2008-warner-v-state-1656930/case.md`, formalized. -/

namespace Cases.C1656930

open TxLaw.Rules.PE.SexualOffenses
open TxLaw.Rules.CR

#date "the offense was committed" (date 2003 3 23)
def committed : Day := date 2003 3 23

/-- Paragraph one: his finger. -/
def paragraphOne : Facts := { victimAge := 13, penetratedSexualOrgan := true }
/-- Paragraph two: her sexual organ, his mouth. -/
def paragraphTwo : Facts := { victimAge := 13, victimOrganContact := true }
/-- Paragraph three: her anus, his sexual organ. -/
def paragraphThree : Facts := { victimAge := 13, victimAnusContact := true }

def finger : Act := .penetration .sexualOrgan .hand
def mouth : Act := .contact .sexualOrgan .mouth false
def anus : Act := .contact .anus .sexualOrgan false

/-- No objection to the charge. -/
def objection : Option JuryChargeAndPunishment.Complaint := none

#rules paragraphOne committed finger mouth

#claim "The three paragraphs are separate statutory offenses" :
  separateOffenses finger mouth = some true ∧ separateOffenses finger anus = some true ∧
    separateOffenses mouth anus = some true

#claim "Each paragraph is an aggravated sexual assault" :
  offense22021On committed paragraphOne = some true ∧
    offense22021On committed paragraphTwo = some true ∧
    offense22021On committed paragraphThree = some true

#claim "No objection: only egregious harm reverses" :
  JuryChargeAndPunishment.preserved (date 2004 1 1) objection = false ∧
    JuryChargeAndPunishment.s3619 false JuryChargeAndPunishment.Degree.some = false ∧
    JuryChargeAndPunishment.s3619 false JuryChargeAndPunishment.Degree.egregious = true

end Cases.C1656930
