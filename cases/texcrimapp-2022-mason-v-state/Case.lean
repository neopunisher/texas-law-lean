import TxLaw.Cases.Harness
import TxLaw.Rules.EL.IllegalVoting
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.EL

/-! The facts of `cases/texcrimapp-2022-mason-v-state/case.md`, formalized. -/

namespace Cases.MasonVState

#date "the offense was committed" (date 2016 11 8)
def committed : Day := date 2016 11 8

/-- A citizen, adult (she voted in 2004), resident of Tarrant County, whose
registration had been cancelled, with a final federal felony conviction and
still on supervised release. -/
def mason : EL.VoterEligibility.Person :=
  { ageMonths := 480, registeredVoter := false,
    felonies := [{ outcome := .convictedFinal }] }

/-- The record as the court of appeals on remand read it: a provisional ballot
cast and not counted; she knew she was on supervised release; it was not
proved that she knew this made her ineligible. -/
def onRemand : EL.IllegalVoting.Facts :=
  { voter := mason, castBallot := true, provisional := true, counted := false,
    knewFactsOfIneligibility := true, knewIneligible := false,
    signedProvisionalAffidavit := true, evidenceBesidesAffidavit := true }

/-- The same acts if the knowledge of ineligibility had been proved
(Slaughter, J., dissenting, would have held the evidence sufficient). -/
def ifKnown : EL.IllegalVoting.Facts := { onRemand with knewIneligible := true }

/-- The same record with her registration supposed still in place, so that
eligibility turns on the unfinished felony sentence alone. -/
def onRemandIfRegistered : EL.IllegalVoting.Facts :=
  { onRemand with voter := { mason with registeredVoter := true } }

#rules onRemand committed
#rules ifKnown committed

#claim "Governed by § 64.012 as S.B. 14 left it (version v2012)" :
  EL.IllegalVoting.versionOn committed = some .v2012

#claim "Not discharged from her felony sentence, so not eligible even if she had stayed registered (the ground alleged)" :
  EL.IllegalVoting.eligible onRemandIfRegistered = false

#claim "CCA 2022: casting a provisional ballot that was never counted is voting" :
  EL.IllegalVoting.voted onRemand = true

#rejected "Court of appeals 2020: knowing she was on supervised release was enough, without knowing it made her ineligible" :
  EL.IllegalVoting.s64012a1 .v2012 onRemand = true

#claim "Court of appeals 2020: on its reading, knowing the circumstances, these facts would be an offense" :
  EL.IllegalVoting.s64012a1_circumstancesReading onRemand = true

#claim "Court of appeals on remand 2024 (left standing 2026): no offense proved, acquittal" :
  EL.IllegalVoting.gradeOn committed onRemand = none

#claim "CCA 2022: the offense charged was then a second degree felony" :
  EL.IllegalVoting.gradeOn committed ifKnown = some .second

#rejected "Appellant's supplemental brief: S.B. 1's § 64.012(c) by itself decriminalized the conduct" :
  EL.IllegalVoting.convictable committed ifKnown none = false

#claim "CCA 2022: § 64.012(c) reaches this not-yet-final case, so signing the affidavit alone could not convict her" :
  EL.IllegalVoting.convictable committed { ifKnown with evidenceBesidesAffidavit := false } none = false

#disputed "Concurring and dissenting opinion (Yeary, J.): at the time of the offense an attempt to vote illegally was a Class A misdemeanor"
  "S.B. 14 had made an attempt a state jail felony for offenses committed on or after 1 January 2012; Class A was the penalty before that" :
  EL.IllegalVoting.gradeOn committed ifKnown true = some .classA

end Cases.MasonVState
