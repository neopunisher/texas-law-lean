import TxLaw.Authority

/-!
# A premises owner's duty to protect against others' crimes

No duty generally; an exception when the owner knows or has reason to know of an
unreasonable **and** foreseeable risk of harm to an invitee. *Timberwalk
Apartments v. Cain*, 972 S.W.2d 749 (Tex. 1998): foreseeability from prior
crimes (proximity, recency, frequency, similarity, publicity). *Trammell Crow
v. Gutierrez*, 267 S.W.3d 9 (Tex. 2008): prior crimes not similar and frequent
enough give no duty. *UDR Texas Properties v. Petrie*, 517 S.W.3d 98 (Tex.
2017): a risk is unreasonable only if it outweighs the burden of preventing it.

The factors are weighed "holistically", so the weighing is an input; what the
rules fix is what can count at all.
-/

namespace TxLaw.Precedent.PremisesCrime

open TxLaw.Authority

def timberwalk : Node :=
  { key := "972_SW2d_749", kind := .precedent
    cite := "Timberwalk Apartments, Partners, Inc. v. Cain, 972 S.W.2d 749, 756-59 (Tex. 1998)"
    supplies := "A duty exists only when the risk of criminal conduct is both unreasonable and foreseeable; foreseeability turns on similar prior crimes on or near the property."
    source := "data/raw/scotx/precedents/972_SW2d_749.txt"
    words := "A duty exists only when the risk of criminal conduct is so great that it is both unreasonable and foreseeable."
    alsoRelies := ["Walker v. Harris, 924 S.W.2d 375 (Tex. 1996)",
      "Lefmark Management Co. v. Old, 946 S.W.2d 52 (Tex. 1997)"] }

def trammellCrow : Node :=
  { key := "267_SW3d_9", kind := .precedent
    cite := "Trammell Crow Cent. Tex., Ltd. v. Gutierrez, 267 S.W.3d 9, 16-17 (Tex. 2008)"
    supplies := "Prior violent crimes that are not sufficiently frequent and similar give rise to no duty."
    source := "data/raw/scotx/precedents/267_SW3d_9.txt"
    words := "these previous crimes were not sufficiently frequent and similar to give rise to a duty"
    restsOn := ["972_SW2d_749"] }

def udr : Node :=
  { key := "517_SW3d_98", kind := .precedent
    cite := "UDR Tex. Props., L.P. v. Petrie, 517 S.W.3d 98, 100-03 (Tex. 2017)"
    supplies := "A risk is unreasonable when the risk of a foreseeable crime outweighs the burden on owners and society of preventing it."
    source := "data/raw/scotx/precedents/517_SW3d_98.txt"
    words := "A risk is unreasonable when the risk of a foreseeable crime outweighs the burden placed on property owners—and society at large—to prevent the risk."
    restsOn := ["972_SW2d_749", "267_SW3d_9"]
    alsoRelies := ["Del Lago Partners, Inc. v. Smith, 307 S.W.3d 762 (Tex. 2010)"] }

/-- An incident the plaintiff points to. -/
structure Prior where
  /-- An actual crime, not merely a call to police or fire (*Timberwalk*). -/
  actualCrime : Bool
  /-- On the property or in its immediate vicinity. -/
  onOrNear : Bool
  /-- Farther off, but "especially strong" evidence that crime is approaching
  the property and likely there. -/
  strongRemoteTrend : Bool := false
  /-- Similar enough to put the owner on notice of the specific danger. -/
  similar : Bool
  deriving DecidableEq, Repr

/-- Whether the incident can itself support foreseeability. One that does not
count may still be of "little help" (*Simon* on calls to police and fire); it
cannot carry the point. -/
def counts (p : Prior) : Bool :=
  p.actualCrime && (p.onOrNear || p.strongRemoteTrend) && p.similar

structure Foreseeability where
  priors : List Prior
  /-- The court's holistic judgment that the incidents that count are recent,
  frequent and publicised enough. -/
  recentFrequentPublicised : Bool
  /-- The owner had direct knowledge that criminal conduct was imminent (*Del Lago*). -/
  imminentKnowledge : Bool := false
  deriving DecidableEq, Repr

def foreseeable (f : Foreseeability) : Bool :=
  f.imminentKnowledge || (f.priors.any counts && f.recentFrequentPublicised)

/-- A premises owner and the risk a plaintiff says it should have guarded against. -/
structure Premises where
  /-- The defendant controls the premises and the plaintiff was an invitee. -/
  controlsPremises : Bool := true
  foreseeability : Foreseeability
  /-- The risk of the foreseeable crime outweighs the burden of preventing it on
  owners and society (*UDR*): the court's weighing. A duty needing "conspicuous
  security" at every point of contact or extraordinary measures weighs against it. -/
  riskOutweighsBurden : Bool
  deriving DecidableEq, Repr

/-- The exception to the no-duty rule. -/
def dutyToProtect (p : Premises) : Bool :=
  p.controlsPremises && foreseeable p.foreseeability && p.riskOutweighsBurden

/-- Calls that are not crimes establish nothing by themselves. -/
theorem calls_are_not_crimes (f : Foreseeability) (h : ∀ p ∈ f.priors, p.actualCrime = false)
    (hk : f.imminentKnowledge = false) : foreseeable f = false := by
  have : f.priors.any counts = false := by
    rw [List.any_eq_false]
    intro p hp
    simp [counts, h p hp]
  simp [foreseeable, hk, this]

/-- Neither do crimes elsewhere, without an especially strong trend toward the property. -/
theorem elsewhere_is_not_enough (f : Foreseeability)
    (h : ∀ p ∈ f.priors, p.onOrNear = false ∧ p.strongRemoteTrend = false)
    (hk : f.imminentKnowledge = false) : foreseeable f = false := by
  have : f.priors.any counts = false := by
    rw [List.any_eq_false]
    intro p hp
    simp [counts, (h p hp).1, (h p hp).2]
  simp [foreseeable, hk, this]

/-- Piling up dissimilar incidents never helps. -/
theorem dissimilar_prior_adds_nothing (f : Foreseeability) (p : Prior) (h : p.similar = false) :
    foreseeable { f with priors := p :: f.priors } = foreseeable f := by
  have : counts p = false := by simp [counts, h]
  simp [foreseeable, this]

/-- Foreseeability alone is never enough, and neither is an unreasonable risk
that could not be foreseen. -/
theorem duty_needs_both (p : Premises) (h : dutyToProtect p = true) :
    foreseeable p.foreseeability = true ∧ p.riskOutweighsBurden = true := by
  simp only [dutyToProtect, Bool.and_eq_true] at h
  exact ⟨h.1.2, h.2⟩

end TxLaw.Precedent.PremisesCrime
