import TxLaw.Rules.Core
import TxLaw.Authority

/-!
# Government Code §§ 2258.021–2258.022: prevailing wages on public works

Who has the right to the prevailing wage (§ 2258.021) and how a political
subdivision determines it (§ 2258.022(a), (d)). Money is cents.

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
  deriving DecidableEq, Repr

/-- § 2258.021(a)-(c): the worker holds the right. -/
def s021_right (w : Worker) : Bool := w.employedByContractor && !w.maintenance

/-- § 2258.021(a)(1): the right is violated. -/
def s021_underpaid (w : Worker) : Bool := s021_right w && decide (w.paid < w.prevailing)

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

/-- **Someone no contractor employs on the work has no wage right**, and so
cannot be underpaid under the chapter. -/
theorem not_employed_not_underpaid (w : Worker) (h : w.employedByContractor = false) :
    s021_underpaid w = false := by
  simp [s021_underpaid, s021_right, h]

/-- **The method and the specification duty are separate**: rates can be in the
call and contract though set by neither permitted method. -/
theorem specified_but_noncompliant :
    ∃ d : Determination, s022d d = true ∧ s022a d = false :=
  ⟨{ localSimilarSurvey := false, usedDavisBacon := false, ratesInCallAndContract := true },
    by decide⟩

def cites : List (Code × String) := [(.GV, "2258.021"), (.GV, "2258.022")]

#guard citesExist cites

def node2258021 : Node :=
  { key := "GV-2258.021", kind := .statute
    cite := "Tex. Gov't Code § 2258.021"
    supplies := "A worker employed on a public work by a contractor or subcontractor has a right to at least the prevailing wage."
    source := "data/derived/text/GV.jsonl"
    words := "A worker is employed on a public work for the purposes of this section if the worker is employed by a contractor or subcontractor in the execution of a contract for the public work" }

def node2258022 : Node :=
  { key := "GV-2258.022", kind := .statute
    cite := "Tex. Gov't Code § 2258.022(a), (d)"
    supplies := "The public body sets prevailing rates by a local survey of similar projects or the Davis-Bacon rate and specifies the rates in the call for bids and the contract."
    source := "data/derived/text/GV.jsonl"
    words := "A public body shall specify in the call for bids for the contract and in the contract itself the wage rates determined under this section." }

end TxLaw.Rules.GV.PrevailingWage
