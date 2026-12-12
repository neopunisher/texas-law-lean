import TxLaw.Precedent.Mandamus
import TxLaw.CourtRules.ElectronicDiscovery

/-!
# Unrequested relief, direct access to another's computers, and nonparties

* *State v. Brown*, 262 S.W.3d 365 (Tex. 2008): a party is generally not
  entitled to relief it does not seek.
* *In re Weekley Homes, L.P.*, 295 S.W.3d 309 (Tex. 2009): what must be shown
  before one side may search another's electronic storage.
* *In re Shipman*, 540 S.W.3d 562 (Tex. 2018): prompt though late production,
  and skepticism, do not show a default.
* *In re Berry*, 578 S.W.3d 173 (Tex. App.—Corpus Christi 2019): a nonparty
  cannot appeal. (A court of appeals decision.)
-/

namespace TxLaw.Precedent.ForensicDiscovery

open TxLaw.Authority
open TxLaw.Precedent

def brown : Node :=
  { key := "262_SW3d_365", kind := .precedent
    cite := "State v. Brown, 262 S.W.3d 365, 370 (Tex. 2008)"
    supplies := "A party generally is not entitled to relief it does not seek."
    source := "data/raw/scotx/precedents/262_SW3d_365.txt"
    words := "A party generally is not entitled to relief it does not seek."
    alsoRelies := ["Stevens v. Nat'l Educ. Ctrs., Inc., 11 S.W.3d 185 (Tex. 2000)"] }

def weekley : Node :=
  { key := "295_SW3d_309", kind := .precedent
    cite := "In re Weekley Homes, L.P., 295 S.W.3d 309, 315-23 (Tex. 2009)"
    supplies := "Direct access to another's electronic storage needs a showing of default and of a qualified, system-familiar examiner with a methodology likely to yield the information, by the least intrusive means."
    source := "data/raw/scotx/precedents/295_SW3d_309.txt"
    words := "the requesting party must show that the responding party has somehow defaulted in its obligation to search its records and produce the requested data."
    restsOn := ["TRCP-196.4", "TRCP-192.4"] }

def shipman : Node :=
  { key := "540_SW3d_562", kind := .precedent
    cite := "In re Shipman, 540 S.W.3d 562, 567-68 (Tex. 2018)"
    supplies := "Prompt though late production of responsive files indicates an effort to comply, not a default; skepticism does not show one."
    source := "data/raw/scotx/precedents/540_SW3d_562.txt"
    words := "indicates an effort to comply with discovery rather than a default."
    restsOn := ["295_SW3d_309"] }

def berry : Node :=
  { key := "578_SW3d_173", kind := .precedent
    cite := "In re Berry, 578 S.W.3d 173, 182 (Tex. App.—Corpus Christi–Edinburg 2019)"
    supplies := "A nonparty has no right to appeal and so no adequate appellate remedy."
    source := "data/raw/scotx/precedents/578_SW3d_173.txt"
    words := "would have no right to appeal and therefore no adequate appellate remedy"
    restsOn := ["827_SW2d_833"]
    alsoRelies := ["City of Houston v. Chambers, 899 S.W.2d 306 (Tex. App.—Houston [14th Dist.] 1995)"] }

/-! ## Unrequested relief (*Brown*) -/

inductive Method where
  | production
  | deposition
  | forensicExamination
  deriving DecidableEq, Repr

/-- What an order grants that nobody asked for. -/
def unrequested (requested ordered : List Method) : List Method :=
  ordered.filter fun m => !requested.contains m

theorem asked_for_all (requested : List Method) : unrequested requested requested = [] := by
  unfold unrequested
  rw [List.filter_eq_nil_iff]
  intro a ha
  simp [ha]

/-! ## Default (*Weekley*, *Shipman*) -/

/-- What the requester offers to show that the responder has defaulted. -/
inductive DefaultEvidence where
  | skepticismOrBareAllegation
  | promptThoughLateProduction
  /-- Something more than doubt or late production that shows the responder has
  not met its duty to search and produce. The opinions give no closed list;
  *Shipman* leaves open that technical ineptitude could do it. -/
  | concreteFailure
  deriving DecidableEq, Repr

def showsDefault (es : List DefaultEvidence) : Bool := es.contains .concreteFailure

/-- *Shipman*: doubt and late production, however much of them, are not a
default. -/
theorem doubt_is_not_default (es : List DefaultEvidence)
    (h : DefaultEvidence.concreteFailure ∉ es) : showsDefault es = false := by
  simp [showsDefault, h]

/-! ## Direct access (*Weekley*) -/

structure DirectAccess where
  defaultEvidence : List DefaultEvidence := []
  /-- A search could recover deleted relevant material. -/
  couldRecoverDeleted : Bool := false
  /-- The examiner is familiar with the particularities of the system. -/
  examinerKnowsSystem : Bool := false
  /-- The examiner is qualified to search it. -/
  examinerQualified : Bool := false
  /-- The proposed methodology is reasonably likely to yield the information. -/
  methodLikelyToYield : Bool := false
  /-- The material is sensitive. -/
  sensitive : Bool := false
  /-- A less intrusive way of getting it has not been tried. -/
  lessIntrusiveUntried : Bool := false

/-- The threshold. -/
def threshold (a : DirectAccess) : Bool :=
  showsDefault a.defaultEvidence && a.couldRecoverDeleted

/-- Whether the record holds the showings without which a court may not order the
examination. They are necessary, not sufficient: the benefit-and-burden balance
of Rules 192.4 and 196.4 is not modeled. -/
def mayOrder (a : DirectAccess) : Bool :=
  threshold a && a.examinerKnowsSystem && a.examinerQualified && a.methodLikelyToYield
    && !(a.sensitive && a.lessIntrusiveUntried)

theorem no_default_no_access (a : DirectAccess) (h : showsDefault a.defaultEvidence = false) :
    mayOrder a = false := by
  simp [mayOrder, threshold, h]

theorem no_method_no_access (a : DirectAccess) (h : a.methodLikelyToYield = false) :
    mayOrder a = false := by
  simp [mayOrder, h]

/-! ## Remedy -/

/-- The mandamus facts of a discovery order: a nonparty cannot appeal (*Berry*),
and harm from revealing private material cannot be undone on appeal
(*Weekley*, 295 S.W.3d at 322-23). -/
def mandamusFacts (abuse nonparty irreparableRevelation : Bool) : Mandamus.Facts :=
  { misappliedLaw := abuse, benefitsOutweighDetriments := nonparty || irreparableRevelation }

theorem nonparty_writ_on_abuse (r : Bool) :
    Mandamus.writIssues (mandamusFacts true true r) = true := by
  cases r <;> rfl

end TxLaw.Precedent.ForensicDiscovery
