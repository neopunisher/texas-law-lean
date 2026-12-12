import TxLaw.Cases.Harness
import TxLaw.Rules.CR.JuryChargeAndPunishment
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CR.JuryChargeAndPunishment

/-! The facts of `cases/texcrimapp-1999-jackson-v-state-2425752/case.md`, formalized. -/

namespace Cases.C2425752

#date "the offense was committed" (date 1993 8 31)
def committed : Day := date 1993 8 31

def capitalMurder : Offense :=
  { mental := .intentional, injury := 3, victim := "Stubblefield",
    elements := ["in the course of retaliation"] }

def aggravatedAssault : Offense :=
  { mental := .reckless, injury := 2, victim := "Stubblefield" }

def involuntaryManslaughter : Offense :=
  { mental := .reckless, injury := 3, victim := "Stubblefield" }

/-- He testified he meant only to scare. The death was not disputed. -/
def accounts : List Account := [{ mentalShown := some .reckless }]

/-- Convicted of capital murder. -/
def convicted : Convicted := { grade := .capital }

#rules aggravatedAssault capitalMurder accounts true

#rules convicted committed

#claim "No instruction on aggravated assault: the evidence showed at least a homicide" :
  defenseEntitled true aggravatedAssault capitalMurder accounts [involuntaryManslaughter] = false

#claim "Recklessly causing the death was raised as a lesser included offense" :
  defenseEntitled true involuntaryManslaughter capitalMurder accounts = true

#claim "Capital case: no reasonable-doubt instruction on extraneous offenses is required" :
  needsReasonableDoubtCharge true false true = false

#claim "Capital case: art. 37.07 does not bar the unadjudicated shooting" :
  extraneousAdmissible committed false true true = true

#claim "Capital case: the parole instruction was properly refused" :
  paroleText committed convicted = .notOwed

end Cases.C2425752
