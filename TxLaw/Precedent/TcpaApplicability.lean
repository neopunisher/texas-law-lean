import TxLaw.Authority
import TxLaw.Rules.CP.TcpaProtectedActivity

/-!
# TCPA step one: what the Supreme Court of Texas has said about applicability

* *Lippincott v. Whisenhunt*, 462 S.W.3d 507 (Tex. 2015): a court may not add
  words to the Act; "communication" need not be public.
* *Hersh v. Tatum*, 526 S.W.3d 462 (Tex. 2017): when the plaintiff's pleadings
  make clear the action is covered, the defendant need show no more.
* *Weldon v. Lilith Fund*, 735 S.W.3d 702 (Tex. 2026): a suit that seeks to
  stop the protected activity is based on or in response to it.

*Minns v. Hettinger* (Tex. 2026) also cites *D Magazine Partners v. Rosenthal*,
529 S.W.3d 429, 441, as treating accusations of welfare fraud as a matter of
public concern. At 441 it does so in putting the burden of proving falsity on
the plaintiff; it does not decide whether the TCPA applies, since "the parties
do not dispute that the TCPA applies". No node is made for it.
-/

namespace TxLaw.Precedent.TcpaApplicability

open TxLaw.Authority
open TxLaw.Rules.CP.TcpaProtectedActivity

def lippincott : Node :=
  { key := "462_SW3d_507", kind := .precedent
    cite := "Lippincott v. Whisenhunt, 462 S.W.3d 507, 508-09 (Tex. 2015) (per curiam)"
    supplies := "Courts may not add words to the TCPA; a communication need not take a public form."
    source := "data/raw/scotx/precedents/462_SW3d_507.txt"
    words := "imposes no requirement that the form of the communication be public"
    restsOn := ["CP-27.001"] }

def hersh : Node :=
  { key := "526_SW3d_462", kind := .precedent
    cite := "Hersh v. Tatum, 526 S.W.3d 462, 467 (Tex. 2017)"
    supplies := "When the plaintiff's pleadings make clear the action is covered by the TCPA, the defendant need show no more."
    source := "data/raw/scotx/precedents/526_SW3d_462.txt"
    words := "action is covered by the Act, the defendant need show no more"
    restsOn := ["CP-27.006"] }

def weldon : Node :=
  { key := "735_SW3d_702", kind := .precedent
    cite := "Weldon v. Lilith Fund for Reprod. Equity, 735 S.W.3d 702, 708 (Tex. 2026)"
    supplies := "A legal action seeking to enjoin protected activity is based on or in response to it."
    source := "data/raw/scotx/precedents/735_SW3d_702.txt"
    words := "results in a legal action seeking to enjoin that activity, the legal action is based on or in response to the protected activity"
    restsOn := ["CP-27.005"] }

/-- How a suit relates to one communication. -/
structure Suit where
  /-- The petition asserts that the communication is itself the tort (*Minns*
  applies *Weldon* to this). -/
  assertsItIsTortious : Bool := false
  /-- The suit seeks to enjoin the activity (*Weldon*). -/
  seeksToEnjoinIt : Bool := false
  /-- Any other way the action is factually predicated on it. -/
  otherwiseInResponse : Bool := false
  deriving DecidableEq, Repr

/-- § 27.005(b), "based on or is in response to". -/
def basedOn (s : Suit) : Bool :=
  s.assertsItIsTortious || s.seeksToEnjoinIt || s.otherwiseInResponse

/-- § 27.005(b)(1): the suit is based on or in response to the activity, the
exercise is "the party's" (`byMovant`), and it is within one of the three
rights. The other route, (b)(2), "the act of a party described by Section
27.010(b)", is not modelled, so `false` here does not rule it out. -/
def pleadingsShowCovered (c : Communication) (s : Suit) : Bool :=
  basedOn s && c.byMovant && (s001_2 c || s001_3 c || s001_4 c)

/-- *Hersh*: step one is met if the plaintiff's own pleadings show coverage;
otherwise the movant needs competent evidence that does. -/
def applicabilityShown (pleadingsShow affidavitsShow affidavitsCompetent : Bool) : Bool :=
  pleadingsShow || (affidavitsShow && affidavitsCompetent)

/-- **A challenge to the movant's affidavits cannot help** a plaintiff whose own
pleadings show coverage. -/
theorem affidavit_challenge_immaterial (a c : Bool) : applicabilityShown true a c = true := rfl

/-- **Without covering pleadings, incompetent affidavits show nothing.** -/
theorem incompetent_affidavits_alone (a : Bool) : applicabilityShown false a false = false := by
  cases a <;> rfl

/-- A suit over a communication that is in none of the three rights is not
covered by § 27.005(b)(1), however it is pleaded. -/
theorem unprotected_not_covered (c : Communication) (s : Suit)
    (h2 : s001_2 c = false) (h3 : s001_3 c = false) (h4 : s001_4 c = false) :
    pleadingsShowCovered c s = false := by
  simp [pleadingsShowCovered, h2, h3, h4]

/-- Another's exercise is not covered by § 27.005(b)(1), however the suit is
pleaded. -/
theorem anothers_exercise_not_covered (c : Communication) (s : Suit)
    (h : c.byMovant = false) : pleadingsShowCovered c s = false := by
  simp [pleadingsShowCovered, h]

end TxLaw.Precedent.TcpaApplicability
