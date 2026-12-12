import TxLaw.Rules.Core
import TxLaw.Authority

/-!
# Business Organizations Code § 153.412: derivative suits for a foreign limited partnership

Which law governs the matters of chapter 153, subchapter I, when the
partnership was formed elsewhere. Written from the text in
`data/derived/text/BO.jsonl`.

§ 153.412(a) gives those matters to the law of the jurisdiction of formation,
"except for Sections 153.405, 153.410, and 153.411" (stay, discontinuance or
settlement, expenses), and then qualifies the exception for § 153.405 "unless
applying the laws of the jurisdiction of formation ... requires otherwise".

Not modelled: § 153.412(b) (who may make the determination a stay awaits, and
its standard of review), and § 153.413 (closely held partnerships, which does
not displace § 153.412). A reading aid, not legal advice.
-/

namespace TxLaw.Rules.BO.ForeignLimitedPartnershipDerivative

open TxLaw.Rules TxLaw.Authority

def s153_412 : Node :=
  { key := "BO-153.412", kind := .statute
    cite := "Tex. Bus. Orgs. Code § 153.412(a)"
    supplies := "In a derivative proceeding for a foreign limited partnership, the law of the jurisdiction of formation governs the subchapter's matters, except §§ 153.405, 153.410 and 153.411 (§ 153.405 yielding again where the formation law requires)."
    source := "data/derived/text/BO.jsonl"
    words := "In a derivative proceeding brought in the right of a foreign limited partnership, the matters covered by this subchapter are governed by the laws of the jurisdiction of formation of the foreign limited partnership" }

inductive GoverningLaw where
  | texas | jurisdictionOfFormation
  deriving DecidableEq, Repr

/-- The matters of the subchapter, by the section that covers each. -/
inductive Matter where
  /-- § 153.402: standing. -/
  | standing
  /-- § 153.403: demand. -/
  | demand
  /-- § 153.404: determination by independent persons. -/
  | determination
  /-- § 153.405: stay. -/
  | stay
  /-- § 153.406: discovery. -/
  | discovery
  /-- § 153.407: tolling. -/
  | tolling
  /-- § 153.408: dismissal. -/
  | dismissal
  /-- § 153.409: pleading after a rejected demand. -/
  | allegationsAfterRejection
  /-- § 153.410: discontinuance or settlement. -/
  | settlement
  /-- § 153.411: expenses. -/
  | expenses
  deriving DecidableEq, Repr

structure Proceeding where
  /-- The partnership was formed outside Texas. -/
  foreign : Bool
  /-- "applying the laws of the jurisdiction of formation ... requires
  otherwise with respect to Section 153.405". -/
  formationRequiresItsStayRule : Bool := false
  deriving DecidableEq, Repr

/-- § 153.412(a). -/
def lawFor (p : Proceeding) (m : Matter) : GoverningLaw :=
  if !p.foreign then .texas
  else match m with
    | .settlement | .expenses => .texas
    | .stay => if p.formationRequiresItsStayRule then .jurisdictionOfFormation else .texas
    | _ => .jurisdictionOfFormation

/-- Demand on a foreign partnership is always the formation state's matter. -/
theorem demand_follows_formation (b : Bool) :
    lawFor ⟨true, b⟩ .demand = .jurisdictionOfFormation := rfl

/-- The only matter the formation state can take back from the exception is the stay. -/
theorem settlement_and_expenses_stay_texan (b : Bool) :
    lawFor ⟨true, b⟩ .settlement = .texas ∧ lawFor ⟨true, b⟩ .expenses = .texas :=
  ⟨rfl, rfl⟩

def cites : List (Code × String) :=
  [(.BO, "153.402"), (.BO, "153.403"), (.BO, "153.404"), (.BO, "153.405"), (.BO, "153.406"),
   (.BO, "153.407"), (.BO, "153.408"), (.BO, "153.409"), (.BO, "153.410"), (.BO, "153.411"),
   (.BO, "153.412")]

#guard citesExist cites

end TxLaw.Rules.BO.ForeignLimitedPartnershipDerivative
