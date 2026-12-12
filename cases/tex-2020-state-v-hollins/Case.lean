import TxLaw.Cases.Harness
import TxLaw.Rules.EL.MailBallotEligibility
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.EL.MailBallotEligibility

/-! The facts of `cases/tex-2020-state-v-hollins/case.md`, formalized. -/

namespace Cases.StateVHollins

#date "the Clerk announced the mailing" (date 2020 8 25)
def announced : Day := date 2020 8 25

/-- The plan: the Harris County early voting clerk mails an application to a
registered voter under 65 who did not ask for one. -/
def unrequested : Sending := {}

/-- The same clerk, a voter who asked. -/
def onRequest : Sending := { requested := true }

/-- A private individual or organization handing a form to a voter who did not
ask for one. -/
def privateDistributor : Sending := { official := false, earlyVotingClerk := false }

#rules unrequested announced
#rules onRequest announced

#claim "Supreme Court: the clerk may not send an application to a voter who has not requested one" :
  maySend announced unrequested = false

#claim "Supreme Court: the Code's words neither authorized nor forbade the mailing (the question was implied authority)" :
  textOnSending announced unrequested = none

#claim "§ 84.012: the clerk mails an application to a voter who requests one" :
  maySend announced onRequest = true

#claim "Supreme Court (reasoning): the Code recognizes private distribution of the forms (§ 84.013)" :
  maySend announced privateDistributor = true

#rejected "Clerk's position (and the trial court's denial of an injunction): authority to conduct early voting carries authority to mass-mail" :
  maySend announced unrequested = true

#claim "Text, not a holding: § 276.016(a)(2), added 2021, did not make the 2020 plan a crime" :
  s276_016a2 announced unrequested = false

-- The July mailing to voters 65 and older was not before the Court, so it is not
-- a claim here; see `CaseLaw.unsolicitedToThoseOver65`.

/-! Guards, so that a change in the block that lost a result stops this file
compiling (the report marks claims stale once later amendments are read). -/

#guard maySend announced unrequested = false
#guard textOnSending announced unrequested = none
#guard maySend announced onRequest = true
#guard maySend announced privateDistributor = true
#guard s276_016a2 announced unrequested = false

end Cases.StateVHollins
