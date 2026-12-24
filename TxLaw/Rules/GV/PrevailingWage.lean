import TxLaw.Rules.Core
import TxLaw.Authority

/-!
# Government Code §§ 2258.021–2258.022: prevailing wages on public works

Who has the right to the prevailing wage (§ 2258.021), the public utility
exception (§ 2258.002(b)), and how a political subdivision determines the rate
(§ 2258.022(a), (d)). Money is cents.

Assumed: the work is construction of a public work paid for in whole or in part
from public funds (§ 2258.002(a)).

Not modelled: § 2258.022(b) (contracts awarded by the state in border
counties), (c), (e) (the determination "is final"; no court here has said what
that bars), penalties and complaints (§§ 2258.023, 2258.051-.058). Reading aid,
not legal advice.
-/

namespace TxLaw.Rules.GV.PrevailingWage

open TxLaw.Rules TxLaw.Authority

structure Worker where
  /-- § 2258.021(c): employed by a contractor or subcontractor in executing a
  contract for the public work. -/
  employedByContractor : Bool
  /-- § 2258.021(b): maintenance work. -/
  maintenance : Bool := false
  /-- What the worker is paid, per day. -/
  paid : Cents := 0
  /-- The general prevailing rate for similar work in the locality. -/
  prevailing : Cents := 0
  /-- § 2258.021(a): employed on the public work "by or on behalf of the state
  or a political subdivision of the state", other than through a contractor. -/
  employedByOrForState : Bool := false
  /-- § 2258.002(b): the work is "done directly by a public utility company
  under an order of a public authority". -/
  utilityWorkUnderOrder : Bool := false
  /-- § 2258.021(a)(2): the worker did legal holiday or overtime work. -/
  holidayOrOvertimeWork : Bool := false
  /-- What the worker is paid for that work, per day. -/
  holidayOvertimePaid : Cents := 0
  /-- The general prevailing rate for legal holiday and overtime work. -/
  holidayOvertimePrevailing : Cents := 0
  deriving DecidableEq, Repr

/-- § 2258.002(b): "This chapter does not apply to work done directly by a
public utility company under an order of a public authority." -/
def s002b (w : Worker) : Bool := w.utilityWorkUnderOrder

/-- § 2258.021(c): "employed on a public work ... if the worker is employed by a
contractor or subcontractor in the execution of a contract for the public work". -/
def s021c (w : Worker) : Bool := w.employedByContractor

/-- § 2258.021(a), (c): employed on a public work, whether "by or on behalf of"
the state or a political subdivision or, by (c), by a contractor.

A choice: (c) says "if", not "only if", so it brings in contractors' employees
and takes no one out of (a) (`CaseLaw.directEmployeesCovered`). -/
def s021_employedOnPublicWork (w : Worker) : Bool := w.employedByOrForState || s021c w

/-- § 2258.021(a)-(c): the worker holds the right, unless the work is maintenance
or outside the chapter. -/
def s021_right (w : Worker) : Bool :=
  !s002b w && s021_employedOnPublicWork w && !w.maintenance

/-- § 2258.021(a)(1): "not less than the general prevailing rate ... for work of
a similar character" is violated. -/
def s021a1_underpaid (w : Worker) : Bool := s021_right w && decide (w.paid < w.prevailing)

/-- § 2258.021(a)(2): "not less than the general prevailing rate ... for legal
holiday and overtime work" is violated. -/
def s021a2_underpaid (w : Worker) : Bool :=
  s021_right w && w.holidayOrOvertimeWork &&
    decide (w.holidayOvertimePaid < w.holidayOvertimePrevailing)

/-- § 2258.021(a): the right is violated under (1) or (2). -/
def s021_underpaid (w : Worker) : Bool := s021a1_underpaid w || s021a2_underpaid w

/-- A contractor's labourer paid half the rate. -/
def exWorker : Worker := { employedByContractor := true, paid := 10000, prevailing := 20000 }

#guard s021_underpaid exWorker
#guard !s021_right { exWorker with maintenance := true }
-- A labourer the city hires directly on a new road.
#guard s021_underpaid { exWorker with employedByContractor := false, employedByOrForState := true }
-- The ordinary rate is paid, but legal holiday work is paid below the holiday rate.
#guard s021_underpaid
  { exWorker with
    paid := 20000, holidayOrOvertimeWork := true,
    holidayOvertimePaid := 20000, holidayOvertimePrevailing := 30000 }
#guard !s021_underpaid { exWorker with paid := 20000 }
-- Work a utility does directly under a city order.
#guard !s021_right { exWorker with utilityWorkUnderOrder := true }

/-- How the rate was set. -/
structure Determination where
  /-- § 2258.022(a)(1): surveyed wages on projects of a similar character in the
  political subdivision. -/
  localSimilarSurvey : Bool
  /-- § 2258.022(a)(2): used the U.S. Department of Labor Davis-Bacon rate. -/
  usedDavisBacon : Bool
  /-- § 2258.022(d): rates specified in the call for bids and in the contract. -/
  ratesInCallAndContract : Bool
  deriving DecidableEq, Repr

/-- § 2258.022(a): a permitted method. -/
def s022a (d : Determination) : Bool := d.localSimilarSurvey || d.usedDavisBacon

/-- § 2258.022(d). -/
def s022d (d : Determination) : Bool := d.ratesInCallAndContract

/-- **Someone employed on the work neither by a contractor nor by or on behalf
of the government has no wage right**, and so cannot be underpaid under the
chapter. -/
theorem not_employed_not_underpaid (w : Worker) (h : w.employedByContractor = false)
    (hs : w.employedByOrForState = false) : s021_underpaid w = false := by
  simp [s021_underpaid, s021a1_underpaid, s021a2_underpaid, s021_right,
    s021_employedOnPublicWork, s021c, h, hs]

/-- Utility work under an order is outside the chapter, whatever it pays. -/
theorem utility_work_not_underpaid (w : Worker) (h : w.utilityWorkUnderOrder = true) :
    s021_underpaid w = false := by
  simp [s021_underpaid, s021a1_underpaid, s021a2_underpaid, s021_right, s002b, h]

/-- **The method and the specification duty are separate**: rates can be in the
call and contract though set by neither permitted method. -/
theorem specified_but_noncompliant :
    ∃ d : Determination, s022d d = true ∧ s022a d = false :=
  ⟨{ localSimilarSurvey := false, usedDavisBacon := false, ratesInCallAndContract := true },
    by decide⟩

def cites : List (Code × String) :=
  [(.GV, "2258.002"), (.GV, "2258.021"), (.GV, "2258.022")]

#guard citesExist cites

def node2258021 : Node :=
  { key := "GV-2258.021", kind := .statute
    cite := "Tex. Gov't Code § 2258.021"
    supplies := "A worker employed on a public work, including by a contractor or subcontractor, has a right to at least the prevailing wage, and the prevailing holiday and overtime rate."
    source := "data/derived/text/GV.jsonl"
    words := "A worker is employed on a public work for the purposes of this section if the worker is employed by a contractor or subcontractor in the execution of a contract for the public work" }

def node2258022 : Node :=
  { key := "GV-2258.022", kind := .statute
    cite := "Tex. Gov't Code § 2258.022(a), (d)"
    supplies := "The public body sets prevailing rates by a local survey of similar projects or the Davis-Bacon rate and specifies the rates in the call for bids and the contract."
    source := "data/derived/text/GV.jsonl"
    words := "A public body shall specify in the call for bids for the contract and in the contract itself the wage rates determined under this section." }

namespace CaseLaw

/-- `s021_employedOnPublicWork`, and through it `s021_right`, `s021a1_underpaid`,
`s021a2_underpaid` and `s021_underpaid`, depend on this. -/
def directEmployeesCovered : OpenQuestion where
  sections := [(.GV, "2258.021")]
  question := "Does § 2258.021(a) reach a worker whom the state or a political \
    subdivision employs directly, or only the contractors' and subcontractors' \
    employees that (c) names?"
  assumed := "Direct employees are covered: (a) says \"by or on behalf of\", and (c) says \
    \"if\", not \"only if\". Clark v. Rodriguez, No. 25-0182 (Tex. Dec. 4, 2026), \
    describes the protection by (c), but no direct employee was before it."

theorem directEmployeesCovered_settled : Settled directEmployeesCovered := sorry

end CaseLaw

end TxLaw.Rules.GV.PrevailingWage
