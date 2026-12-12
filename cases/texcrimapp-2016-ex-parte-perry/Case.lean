import TxLaw.Cases.Harness
import TxLaw.Rules.PE.ChallengedOffenses
open TxLaw.Rules TxLaw.Cases TxLaw.Rules.PE.ChallengedOffenses

/-! Ex parte Perry, 483 S.W.3d 884 (Tex. Crim. App. 2016), PD-1067-15. See case.md. -/

namespace Cases.Texcrimapp2016ExPartePerry

#date "the offenses were alleged to have been committed (10 to 14 June 2013)" (date 2013 6 14)
def committed : Day := date 2013 6 14

/-- Count II: "threatening to veto legislation" funding the Public Integrity
Unit "unless Travis County District Attorney Rosemary Lehmberg resigned". The
Governor is a single officeholder, not a member of a multi-member body, and is
not on any body with the district attorney. `influencedOrAttempted` is as
alleged. -/
def countII : CoercionFacts :=
  { threat := .officialAction, sought := .resignation, influencedOrAttempted := true,
    threatIsFelony := false, actorOnMultiMemberBody := false, actionAsMember := false,
    targetOnSameBody := false }

/-- Count I: misuse of the appropriated funds, the act relied on being the veto
(the State's bill of particulars). Intent to harm and misuse are as alleged. -/
def countI : MisuseFacts :=
  { publicServant := true, intentToBenefitOrHarm := true, misusedGovernmentThing := true,
    onlyActIsVeto := true }

/-- The example the court drew from the legislative history (State v. Hanson):
a county judge threatening, as a member of the commissioners court, to end
funding for salaries in other offices. Not a fact of this case. -/
def hanson : CoercionFacts :=
  { threat := .officialAction, sought := .performanceOfDuty, influencedOrAttempted := true,
    actorOnMultiMemberBody := true, actionAsMember := true, targetOnSameBody := false }

#rules countII committed
#rules countI committed

#claim "The § 36.03(c) exception does not cover the Governor: an office held by one person is not a governing body" :
  exception3603On committed countII = some false

#claim "The exception covers a member's threat to act as a member, even to a recipient outside the body" :
  exception3603On committed hanson = some true

#rejected "The State: the exception applies only when both are members of the same governing body" :
  exception3603On committed hanson = some (s3603cSameBody hanson)

#claim "On the indictment's theory that a demanded resignation concerns performance of duty (not decided by the court), Count II is within § 36.03(a)(1) with § 1.07(a)(9)(F)" :
  text3603On committed countII = some true

#claim "That portion of § 36.03(a)(1) is unconstitutionally overbroad: Count II cannot be punished" :
  punishable3603On committed countII = some false

#claim "Count I, prosecuting only the veto, violates separation of powers: it cannot be punished" :
  punishable3902a2On committed countI = some false

end Cases.Texcrimapp2016ExPartePerry
