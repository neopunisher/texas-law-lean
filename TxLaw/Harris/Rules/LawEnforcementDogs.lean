import TxLaw.Harris.Rules.Core

/-!
# Harris County Code ch. 34, Subchapter 34A: retirement of K-9, rescue and service dogs

The Harris County Policy for Retirement of K-9, Rescue, and Service Dogs
(Order of 1-27-2004): who gets a dog when it retires from county service.
Written from the text in `data/derived/harris/text.jsonl`, in three passes as
in `TxLaw.Rules.Theft`. The first three paragraphs (what the dogs do, the
handler bond, the Court's finding of public purpose) state no rule beyond the
grounds of retirement, which are encoded; the fourth paragraph is the rule.

The order of preference: (1) the current handler, at the handler's option;
(2) a previous handler who applies; (3) a person to whom the Sheriff, Constable
or agency head transfers the dog, who gives "reasonable assurance" of
adequate care, no unlawful use and no danger to the public, with the handler's
recommendation "considered".

Findings stated as theorems rather than settled silently:
* With several previous handlers applying, the text does not say who wins;
  the model takes the first applicant in the list and shows the result depends
  on the order (`previous_handlers_order_matters`).
* If no previous handler applies and no one gives the required assurance, the
  policy says nothing about what happens to the dog (`no_placement_gap`).
* The handler's recommendation is only "considered": it cannot place a dog
  with someone who lacks the assurance (`recommendation_not_binding`).
* "the Sheriff Constable, or head of the emergency service agency" is missing
  a comma; read as three officials.

This is a reading aid, not legal advice.
-/

namespace TxLaw.Harris.Rules.LawEnforcementDogs

open TxLaw TxLaw.Rules TxLaw.Harris.Rules

/-! ## 1. Types -/

/-- The kinds of dog the policy covers. -/
inductive DogKind where
  | k9
  | rescue
  | service
  deriving DecidableEq, Repr

/-- Grounds on which a dog is "retired from service to Harris County". -/
inductive Ground where
  | injury
  | illness
  | age
  | failingAbilities
  deriving DecidableEq, Repr

/-- The official to whose agency the dog is assigned and who makes the
transfer in step (3). -/
inductive Agency where
  | sheriff
  | constable
  | emergencyServiceAgency
  deriving DecidableEq, Repr

/-- A person who might receive the dog. -/
structure Candidate where
  name : String
  /-- "reasonable assurance that the dog will be adequately cared for" -/
  adequateCare : Bool
  /-- "will not be used for unlawful purposes" -/
  noUnlawfulUse : Bool
  /-- "will not present a danger to the public" -/
  noPublicDanger : Bool
  deriving DecidableEq, Repr

/-- A retirement. -/
structure Retirement where
  kind : DogKind
  ground : Ground
  agency : Agency
  currentHandler : String
  /-- "at the option of the dog's handler". -/
  handlerElects : Bool
  /-- Previous handlers who apply for ownership, in the order they applied. -/
  previousApplicants : List String := []
  /-- Others the agency head considers for step (3). -/
  others : List Candidate := []
  /-- The current handler's recommendation, if any. -/
  recommendation : Option String := none
  deriving DecidableEq, Repr

/-- Who ends up with the dog, and by which step. -/
inductive Placement where
  | currentHandler (name : String)
  | previousHandler (name : String)
  | transferee (name : String)
  deriving DecidableEq, Repr

/-! ## 2. The text, clause by clause -/

/-- ¶3: retirement "due to injury, illness, age, or failing abilities" – every
ground listed qualifies. -/
def isRetirementGround (_g : Ground) : Bool := true

/-- ¶4, step (3): the transferee must give reasonable assurance of all three. -/
def assured (c : Candidate) : Bool := c.adequateCare && c.noUnlawfulUse && c.noPublicDanger

/-- ¶4, step (3): "The recommendation of the dog's handler shall be
considered": among assured candidates, the recommended one first; otherwise
the first assured. Choice: "considered" is read as a tie-breaker. -/
def chooseTransferee (rec : Option String) (cs : List Candidate) : Option Candidate :=
  let ok := cs.filter assured
  match rec with
  | some r => match ok.find? (·.name == r) with
    | some c => some c
    | none => ok.head?
  | none => ok.head?

/-- ¶4: the order of preference. -/
def place (r : Retirement) : Option Placement :=
  if r.handlerElects then some (.currentHandler r.currentHandler)
  else match r.previousApplicants with
    | p :: _ => some (.previousHandler p)
    | [] => (chooseTransferee r.recommendation r.others).map (fun c => .transferee c.name)

/-- ¶4: the new owner "shall assume all ownership rights, duties, and
responsibilities"; "All necessary documents shall be executed"; "A copy of the
dog's veterinary records shall be given to the new owner". -/
structure Transfer where
  documentsExecuted : Bool
  vetRecordsCopyGiven : Bool
  ownerAssumesAll : Bool
  deriving DecidableEq, Repr

def Transfer.complete (t : Transfer) : Bool :=
  t.documentsExecuted && t.vetRecordsCopyGiven && t.ownerAssumesAll

/-! ## 3. Statements and proofs -/

/-- The handler who elects always gets the dog, whoever else applies. -/
theorem handler_first (r : Retirement) (h : r.handlerElects = true) :
    place r = some (.currentHandler r.currentHandler) := by
  simp [place, h]

/-- A previous handler who applies beats every outsider. -/
theorem previous_before_outsiders (r : Retirement) (p : String) (ps : List String)
    (h : r.handlerElects = false) (hp : r.previousApplicants = p :: ps) :
    place r = some (.previousHandler p) := by
  simp [place, h, hp]

/-- **The order of previous handlers decides**, though the text gives none. -/
theorem previous_handlers_order_matters :
    let base : Retirement :=
      { kind := .k9, ground := .age, agency := .sheriff,
        currentHandler := "H", handlerElects := false }
    place { base with previousApplicants := ["A", "B"] } ≠
      place { base with previousApplicants := ["B", "A"] } := by decide

/-- **No placement gap**: with no election, no previous handler and no assured
candidate, the policy places the dog with no one. -/
theorem no_placement_gap (r : Retirement) (h : r.handlerElects = false)
    (hp : r.previousApplicants = []) (ho : r.others.all (fun c => !assured c) = true) :
    place r = none := by
  have hf : r.others.filter assured = [] := by
    rw [List.filter_eq_nil_iff]
    intro c hc
    have := List.all_eq_true.mp ho c hc
    simpa using this
  simp only [place, h, hp, Bool.false_eq_true, ↓reduceIte, chooseTransferee, hf]
  cases r.recommendation <;> simp

/-- **The recommendation is not binding**: a recommended candidate without the
assurances is passed over. -/
theorem recommendation_not_binding :
    let r : Retirement :=
      { kind := .rescue, ground := .injury, agency := .emergencyServiceAgency,
        currentHandler := "H", handlerElects := false, recommendation := some "R",
        others := [⟨"R", true, true, false⟩, ⟨"S", true, true, true⟩] }
    place r = some (.transferee "S") := by decide

/-- Any transferee chosen in step (3) gave all three assurances. -/
theorem transferee_assured (rec : Option String) (cs : List Candidate) (c : Candidate)
    (h : chooseTransferee rec cs = some c) : assured c = true := by
  unfold chooseTransferee at h
  have mem : ∀ x, (cs.filter assured).head? = some x → assured x = true := by
    intro x hx
    have := List.mem_of_mem_head? hx
    exact (List.mem_filter.mp this).2
  cases rec with
  | none => exact mem c h
  | some r =>
    simp only at h
    split at h
    · rename_i x hx
      injection h with h; subst h
      exact (List.mem_filter.mp (List.mem_of_find?_eq_some hx)).2
    · exact mem c h

/-- A transfer is complete only with the veterinary records handed over. -/
example : Transfer.complete ⟨true, false, true⟩ = false := by decide

/-! ### Citations -/

def countyCites : List (Nat × String) :=
  [(34, "Subchapter_34A_-_Retirement_Of_K-9,_Rescue,_And_Service_Dogs")]

#guard countyCitesExist countyCites

end TxLaw.Harris.Rules.LawEnforcementDogs
