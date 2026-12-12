import TxLaw.Authority

/-!
# Tex. R. Civ. P. 171, 192.4 and 196.4: masters, limits, and electronic data

Rule 171 lets a court appoint a master in chancery in an exceptional case for
good cause. Rule 196.4 asks a party who wants electronic data to request it
specifically; Rule 192.4 limits any discovery whose burden outweighs its
benefit or that can be had more conveniently elsewhere.
-/

namespace TxLaw.CourtRules.ElectronicDiscovery

open TxLaw.Authority

def r171 : Node :=
  { key := "TRCP-171", kind := .courtRule
    cite := "Tex. R. Civ. P. 171"
    supplies := "A court may, in exceptional cases and for good cause, appoint a master in chancery who acts under its orders."
    source := "data/derived/court-rules-text/TRCP.txt"
    words := "The court may, in exceptional cases, for good cause appoint a master in chancery, who shall be a citizen of this State, and not an attorney for either party to the action, nor related to either party, who shall perform all of the duties required of him by the court" }

def r192_4 : Node :=
  { key := "TRCP-192.4", kind := .courtRule
    cite := "Tex. R. Civ. P. 192.4"
    supplies := "Discovery is limited when it is unreasonably cumulative or duplicative, is obtainable from a better source, or its burden outweighs its likely benefit."
    source := "data/derived/court-rules-text/TRCP.txt"
    words := "the discovery sought is unreasonably cumulative or duplicative, or is obtainable from some other source that is more convenient, less burdensome, or less expensive; or" }

def r196_4 : Node :=
  { key := "TRCP-196.4", kind := .courtRule
    cite := "Tex. R. Civ. P. 196.4"
    supplies := "Electronic data must be specifically requested, and a court ordering extraordinary retrieval steps must order the requester to pay for them."
    source := "data/derived/court-rules-text/TRCP.txt"
    words := "party must specifically request production of electronic or magnetic data and specify the form in" }

/-- Someone a court puts to work on a case. -/
structure Appointee where
  /-- The court appointed this person master in chancery under Rule 171. -/
  appointedMaster : Bool := false
  exceptionalCaseAndGoodCause : Bool := false
  /-- A citizen of the State. -/
  citizen : Bool := false
  /-- Neither an attorney for a party nor related to one. -/
  disinterested : Bool := false

/-- A validly appointed master, who acts for the court. -/
def isMaster (a : Appointee) : Bool :=
  a.appointedMaster && a.exceptionalCaseAndGoodCause && a.citizen && a.disinterested

theorem not_appointed_not_master (a : Appointee) (h : a.appointedMaster = false) :
    isMaster a = false := by simp [isMaster, h]

/-- A request for electronic data. -/
structure DataRequest where
  specificallyRequested : Bool := false
  formSpecified : Bool := false
  /-- Reasonably available to the responding party in the ordinary course. -/
  reasonablyAvailable : Bool := false

/-- Rule 196.4: what must be produced without any order. -/
def mustProduce (r : DataRequest) : Bool :=
  r.specificallyRequested && r.formSpecified && r.reasonablyAvailable

/-- Rule 192.4: whether the court should limit the discovery. -/
def shouldLimit (unreasonablyCumulative obtainableFromBetterSource burdenOutweighsBenefit : Bool) :
    Bool :=
  unreasonablyCumulative || obtainableFromBetterSource || burdenOutweighsBenefit

end TxLaw.CourtRules.ElectronicDiscovery
