import TxLaw.Cases.Harness
import TxLaw.Precedent.EcclesiasticalAbstention
open TxLaw.Rules TxLaw.Cases
open TxLaw.Precedent.EcclesiasticalAbstention TxLaw.Precedent.JurisdictionalPleading

/-! The facts of
`cases/tex-2026-united-methodist-rio-texas-v-first-methodist-alice/case.md`,
formalized. -/

namespace Cases.RioTexasConferenceVFirstMethodistAlice

def node : TxLaw.Authority.Node :=
  { key := "tex-2026-united-methodist-rio-texas-v-first-methodist-alice", kind := .decision
    cite := "United Methodist Rio Tex. Conf. Bd. of Trs. v. First Methodist Church of Alice, No. 25-1086 (Tex. Dec. 4, 2026)"
    supplies := "A claim is not barred merely because its obligation appears in a church's governing document; a petition that neither shows nor negates jurisdiction must be given leave to amend."
    source := "data/raw/scotx/2026-12-04/txt/251086.txt"
    words := "We hold that the court of appeals erred in dismissing the case solely because the provisions giving rise to the breach of contract claim appear in the Book of Discipline, an ecclesiastical document."
    restsOn := ["US-CONST-I", "422_SW3d_594", "624_SW3d_506__4891315", "133_SW3d_217"]
    alsoRelies := ["S. Methodist Univ. v. S. Cent. Jurisdictional Conf., 716 S.W.3d 475 (Tex. 2025)",
      "Westbrook v. Penley, 231 S.W.3d 389 (Tex. 2007)",
      "Jones v. Wolf, 443 U.S. 595 (1979)"] }

#date "the suit (not dated; the opinion counts departures as of June 2023)" (date 2023 6 1)

/-- Unfunded pension liability under ¶ 1504.23, as the live petition pleads it:
no contracting parties, no formation, and no telling yet what proof would take. -/
def pensionClaim : ChurchClaim :=
  { inGoverningDocument := true, doctrinalDisputeBehind := true }

/-- The claim under ¶ 2549, whose text is not even in the record. -/
def propertyClaim : ChurchClaim :=
  { inGoverningDocument := true, doctrinalDisputeBehind := true }

/-- A hypothetical, what the Court says would be heard: the basis pleaded, and
no doctrinal inquiry, intrusion or risk of entanglement. -/
def wellPleaded : ChurchClaim :=
  { pensionClaim with
    basisPleaded := true
    needsDoctrinalInquiry := some false
    intrudesOnGovernance := some false
    risksEntanglement := some false }

#rules pensionClaim

#claim "Appearing in the Book of Discipline does not put the surviving claims beyond the courts" :
  status pensionClaim ≠ .negate ∧ status propertyClaim ≠ .negate

#claim "The petition does not affirmatively establish jurisdiction over them" :
  status pensionClaim = .insufficient ∧ status propertyClaim = .insufficient

#claim "Nor does it negate jurisdiction: the Conference must be allowed to replead" :
  onPlea (status pensionClaim) = .allowAmendment ∧
  onPlea (status propertyClaim) = .allowAmendment

#claim "A secular claim properly pleaded may proceed though it turns on the Book of Discipline" :
  onPlea (status wellPleaded) = .proceed

#rejected "Court of appeals (reversed): a claim that requires reading the Book of Discipline is barred" :
  status wellPleaded = .negate

#rejected "Trial court and court of appeals: dismissal without an opportunity to amend" :
  onPlea (status pensionClaim) = .dismiss

end Cases.RioTexasConferenceVFirstMethodistAlice
