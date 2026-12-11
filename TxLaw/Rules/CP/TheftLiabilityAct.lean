import TxLaw.Rules.Core

/-!
# Civil Practice and Remedies Code §§ 134.002, 134.003, 134.005: the Texas Theft Liability Act

Who is liable for theft in a civil suit, how much may be recovered, and who is
awarded fees. Written from the official text as downloaded (current through
2025), in three passes:

1. **Types** – the facts the sections ask about: which Penal Code sections
   describe the conduct, whether the defendant had the duty of control of a
   child, the damages found, and the fees each side incurred.
2. **The text, clause by clause** – § 134.002(2), § 134.003(a) and (b),
   § 134.005(a) (its lead-in, (1) and (2)) and (b).
3. **Statements and proofs** – recovery from the thief exceeds actual damages
   by at most $1,000, and nothing is recovered under (a) without damages
   sustained; the parental route is capped at $5,000 of actual damages while
   the thief route has no cap; on the same damages the thief owes at least what
   the parent owes; fees go to whichever side prevails and are outside both
   caps.

Money is in cents: `1_000_00` is $1,000.

Points the words leave open are stated, not settled quietly (see "Questions for
case law" at the end). What "prevails" means is answered there from Texas case
law: a plaintiff who establishes theft but recovers no damages has not
prevailed (`liable_with_nothing_recovered`). Readings the text supports but that
had to be fixed to compute are marked "**A choice:**".

Not modelled: whether conduct really is "described by" a Penal Code section
(taken as a fact: the list of sections that describe it; one act can be
described by several); who is a "child" and who has "the duty of control and
reasonable discipline" (ch. 134 defines neither; taken as facts); how "actual
damages" and "reasonable and necessary" fees are measured (taken as findings);
venue under § 134.004; the short title, § 134.001; collection and joint
liability, which come from outside these sections. This is a reading aid, not
legal advice.
-/

namespace TxLaw.Rules.CP.TheftLiabilityAct

/-! ## 1. Types -/

/-- The Penal Code sections § 134.002(2) lists: "Section 31.03, 31.04, 31.06,
31.07, 31.11, 31.12, 31.13, or 31.14, Penal Code". -/
def listedSections : List String :=
  ["31.03", "31.04", "31.06", "31.07", "31.11", "31.12", "31.13", "31.14"]

/-- The facts of one suit by an injured person against a thief, a person with
the duty of control of a child who stole, or a person who is both. -/
structure Facts where
  /-- The Penal Code sections that describe the defendant's own conduct (empty
  if none). One act may be described by several sections; § 134.002(2) asks
  only whether it is "described by" a listed one. § 134.003(a). -/
  defendantConduct : List String := []
  /-- The Penal Code sections that describe the child's conduct (empty if none).
  § 134.002(2), § 134.003(b). -/
  childConduct : List String := []
  /-- The defendant is "a parent or other person who has the duty of control
  and reasonable discipline of" the child. § 134.003(b), § 134.005(a)(2). -/
  dutyOfControl : Bool := false
  /-- "The amount of actual damages found by the trier of fact", in cents, for
  the theft sued on. One finding: the plaintiff's loss from that theft.
  § 134.005(a) lead-in, (a)(1), (a)(2). -/
  actual : Cents := 0
  /-- The additional damages "awarded by the trier of fact", in cents, before
  the $1,000 limit of § 134.005(a)(1) is applied. -/
  additional : Cents := 0
  deriving DecidableEq, Repr

/-- The two sides of a suit. § 134.005(b) speaks of "each person who prevails". -/
inductive Side where
  | plaintiff | defendant
  deriving DecidableEq, Repr

/-! ## 2. The text, clause by clause -/

/-- § 134.002(2): "Theft" means unlawfully appropriating property or obtaining
services "as described by Section 31.03, 31.04, 31.06, 31.07, 31.11, 31.12,
31.13, or 31.14, Penal Code". Tested on one section label. -/
def s2_2 (penalSection : String) : Bool := listedSections.contains penalSection

/-- Conduct is theft for this chapter when any section that describes it is a
listed one. Which section was charged, or what a section's heading calls
itself, does not matter. § 134.002(2). -/
def isTheft (describedBy : List String) : Bool := describedBy.any s2_2

/-- § 134.003(a): "A person who commits theft is liable for the damages
resulting from the theft." -/
def s3a (f : Facts) : Bool := isTheft f.defendantConduct

/-- § 134.003(b): "A parent or other person who has the duty of control and
reasonable discipline of a child is liable for theft committed by the child."
No fault of the parent is asked about. -/
def s3b (f : Facts) : Bool := f.dutyOfControl && isTheft f.childConduct

/-- § 134.005(a), lead-in: "a person who has sustained damages resulting from
theft may recover". Every recovery under (a), additional damages included,
needs this. **A choice:** "has sustained damages" is tested as a positive
finding of actual damages; the file has no separate measure of damages
sustained. That the damages result from theft is checked in (1) and (2), which
require liability under § 134.003(a) or (b). -/
def s5a (f : Facts) : Bool := f.actual > 0

/-- § 134.005(a)(1): "under Section 134.003(a), from a person who commits
theft, the amount of actual damages found by the trier of fact and, in addition
to actual damages, damages awarded by the trier of fact in a sum not to exceed
$1,000". Gated on the lead-in `s5a`.
**A choice:** an award above $1,000 is reduced to $1,000; the text says only
that it may "not exceed" that sum, and does not say what happens to an award
that does. -/
def s5a1 (f : Facts) : Cents :=
  if s5a f && s3a f then f.actual + min f.additional 1_000_00 else 0

/-- § 134.005(a)(2): "from a parent or other person who has the duty of
control and reasonable discipline of a child, for an action brought under
Section 134.003(b), the amount of actual damages found by the trier of fact,
not to exceed $5,000". Gated on the lead-in `s5a`. No additional damages. -/
def s5a2 (f : Facts) : Cents :=
  if s5a f && s3b f then min f.actual 5_000_00 else 0

/-- (a) "may recover: (1) ...; or (2) ...". The paragraphs are joined by "or",
and the lead-in ties recovery to the damages the plaintiff "has sustained";
§ 134.003(a) makes the thief liable "for the damages resulting from the
theft". **A choice:** for one defendant who answers under both paragraphs for
one theft, the plaintiff takes the larger paragraph, not the sum of the two,
since that would recover the one finding of actual damages twice. -/
def recoveryEither (f : Facts) : Cents := max (s5a1 f) (s5a2 f)

/-- Whether a side "prevails". Ch. 134 does not define the word. Following
Glattly v. Air Starter Components (see `CaseLaw.whoPrevails_ruling`), the
plaintiff prevails only when liability under § 134.003(a) or (b) is established
*and* damages are found (the (a) lead-in, `s5a`): a liability finding with $0
in damages is not prevailing. **A choice:** the defendant prevails when
liability is not established; when liability is established but no damages are
found, this file counts neither side as prevailing, a case the ruling does not
decide for the defendant. See `liable_with_nothing_recovered`. -/
def prevails (f : Facts) : Side → Bool
  | .plaintiff => (s3a f || s3b f) && s5a f
  | .defendant => !(s3a f || s3b f)

/-- § 134.005(b): "Each person who prevails in a suit under this chapter shall
be awarded court costs and reasonable and necessary attorney's fees." `found`
is the amount of costs and reasonable and necessary fees found for that side.
"Shall": no discretion, and no word limits it to the injured person. -/
def s5b (f : Facts) (side : Side) (found : Cents) : Cents :=
  if prevails f side then found else 0

/-- What the plaintiff ends up with, in cents, after damages under (a) and fees
under (b). `pFees` and `dFees` are the costs and fees found for each side.
**A choice:** (b) says to whom fees "shall be awarded", not against whom; this
file charges a prevailing defendant's award against the plaintiff, so a
negative result means the plaintiff pays. -/
def netToPlaintiff (f : Facts) (pFees dFees : Cents) : Int :=
  (recoveryEither f : Int) + s5b f .plaintiff pFees - s5b f .defendant dFees

/-- What a defendant who is liable only under § 134.003(b) pays: (a)(2)
damages plus the plaintiff's fees under (b) (charged against that defendant,
the same choice as in `netToPlaintiff`). -/
def parentPays (f : Facts) (pFees : Cents) : Cents := s5a2 f + s5b f .plaintiff pFees

/-! ## 3. Statements and proofs -/

/-- The sections this file reads. -/
def cites : List (Code × String) :=
  [(.CP, "134.001"), (.CP, "134.002"), (.CP, "134.003"), (.CP, "134.004"),
   (.CP, "134.005"),
   (.PE, "31.03"), (.PE, "31.04"), (.PE, "31.06"), (.PE, "31.07"), (.PE, "31.11"),
   (.PE, "31.12"), (.PE, "31.13"), (.PE, "31.14"), (.PE, "31.05"), (.PE, "31.20")]

-- Executable check, not a kernel proof: every section cited above is in the corpus.
#guard citesExist cites

-- Every section § 134.002(2) lists is in the Penal Code.
#guard citesExist (listedSections.map fun l => (.PE, l))

/-- Penal Code sections whose own headings use the word "theft" but which
§ 134.002(2) does not list. -/
def theftHeadedButUnlisted : List String := ["31.05", "31.16", "31.18", "31.19", "31.20", "31.23"]

-- Each of them is in the Penal Code with "THEFT" in its heading.
#guard theftHeadedButUnlisted.all fun l =>
  (corpus .PE).any fun ch => ch.sections.any fun s =>
    s.label == l && (s.heading.splitOn "THEFT").length > 1

/-- **An unlisted label alone does not establish theft, but it does not exclude
it either.** For each section above, conduct described by that section and no
other is not "theft" under § 134.002(2); the same conduct, if it is also
described by § 31.03, is. The test is what the conduct is described by, not
which section names it, so whether a given act falls in the chapter depends on
whether a listed section also describes it — a question of fact this file does
not decide. -/
theorem unlisted_label_alone_not_theft :
    ∀ l ∈ theftHeadedButUnlisted, isTheft [l] = false ∧ isTheft [l, "31.03"] = true := by
  decide

/-- Adding a section that describes the conduct never takes it out of the
chapter. § 134.002(2) is a test of "any listed section", not "only listed
sections". -/
theorem theft_monotone_in_sections (l m : List String) (h : isTheft l = true) :
    isTheft (l ++ m) = true := by
  unfold isTheft at *
  simp [List.any_append, h]

/-- (a)(1): whatever the trier of fact awards, recovery from the thief exceeds
actual damages by at most $1,000. -/
theorem additional_at_most_1000 (f : Facts) : s5a1 f ≤ f.actual + 1_000_00 := by
  unfold s5a1
  simp only [Cents] at *
  split <;> omega

/-- The (a) lead-in: with no actual damages found, nothing is recovered under
(a) — in particular no additional damages, whatever the trier of fact awards. -/
theorem no_damages_no_recovery (f : Facts) (h : f.actual = 0) : recoveryEither f = 0 := by
  simp [recoveryEither, s5a1, s5a2, s5a, h]

/-- (a)(2): recovery from a parent is at most $5,000, whatever the damages and
whatever additional damages are found. -/
theorem parent_cap (f : Facts) : s5a2 f ≤ 5_000_00 := by
  unfold s5a2
  simp only [Cents] at *
  split <;> omega

/-- (a)(1) has no cap on actual damages: for any amount, a thief can be liable
for at least that much. -/
theorem thief_route_uncapped (n : Cents) :
    ∃ f : Facts, s3a f = true ∧ n ≤ s5a1 f := by
  refine ⟨{ defendantConduct := ["31.03"], actual := n },
    by simp [s3a, isTheft, s2_2, listedSections], ?_⟩
  have hs : s3a { defendantConduct := ["31.03"], actual := n } = true := by
    simp [s3a, isTheft, s2_2, listedSections]
  unfold s5a1 s5a
  rw [hs]
  by_cases hn : n > 0
  · simp [hn]
  · have : n = 0 := Nat.eq_zero_of_not_pos hn
    subst this
    simp

/-- **The parental cap binds while the thief route does not.** A child steals
property causing $20,000 in actual damages and the trier of fact awards $1,500
additional. From the child: $21,000 ($20,000 plus the $1,000 limit). From the
parent: $5,000. -/
theorem parent_cap_binds :
    let child : Facts := { defendantConduct := ["31.03"], actual := 20_000_00,
                           additional := 1_500_00 }
    let parent : Facts := { childConduct := ["31.03"], dutyOfControl := true,
                            actual := 20_000_00, additional := 1_500_00 }
    s5a1 child = 21_000_00 ∧ s5a2 parent = 5_000_00 := by
  simp [s5a1, s5a2, s5a, s3a, s3b, isTheft, s2_2, listedSections]

/-- On the same actual damages, the child who stole owes at least what the
parent owes: (a)(2) never yields more than (a)(1) against the thief, whatever
the additional damages found in either suit. -/
theorem thief_owes_at_least_parent (thief parent : Facts)
    (hs : thief.actual = parent.actual) (h : s3a thief = true) :
    s5a2 parent ≤ s5a1 thief := by
  unfold s5a1 s5a2 s5a
  simp only [h, Bool.and_true, Cents] at *
  split <;> split <;> simp_all <;> omega

/-- More actual damages never mean less recovery, on either route. -/
theorem monotone_in_actual (f : Facts) (n : Cents) (h : f.actual ≤ n) :
    s5a1 f ≤ s5a1 { f with actual := n } ∧ s5a2 f ≤ s5a2 { f with actual := n } := by
  simp only [s5a1, s5a2, s5a, s3a, s3b, Cents] at *
  constructor
  · by_cases hc : isTheft f.defendantConduct = true <;> simp [hc] <;>
      split <;> split <;> omega
  · by_cases hc : (f.dutyOfControl && isTheft f.childConduct) = true <;> simp [hc] <;>
      split <;> split <;> omega

/-- When the defendant is liable as a thief, the larger-paragraph reading gives
exactly the (a)(1) amount: (a)(2) adds nothing for the same defendant. -/
theorem either_is_thief_route (f : Facts) (h : s3a f = true) :
    recoveryEither f = s5a1 f := by
  have := thief_owes_at_least_parent f f rfl h
  unfold recoveryEither
  simp only [Cents] at *
  omega

/-- **Fees go to both sides.** (b): if the plaintiff fails to establish
liability, the plaintiff recovers nothing and the defendant is awarded costs
and fees in full. With the file's choice that the award is charged against the
plaintiff (`netToPlaintiff`), the plaintiff is out exactly that amount. -/
theorem prevailing_defendant_recovers_fees (f : Facts) (pFees dFees : Cents)
    (h₁ : s3a f = false) (h₂ : s3b f = false) :
    netToPlaintiff f pFees dFees = -(dFees : Int) := by
  simp [netToPlaintiff, recoveryEither, s5a1, s5a2, s5b, prevails, h₁, h₂]

/-- The mirror image: a plaintiff who establishes the thief's liability and
some actual damages takes damages plus the plaintiff's own costs and fees, and
owes the defendant nothing. -/
theorem prevailing_plaintiff_recovers_fees (f : Facts) (pFees dFees : Cents)
    (h : s3a f = true) (hd : f.actual > 0) :
    netToPlaintiff f pFees dFees = (s5a1 f : Int) + pFees := by
  have := either_is_thief_route f h
  simp [netToPlaintiff, s5b, prevails, s5a, h, hd, this]

/-- Fees are outside the $5,000 cap: what a parent pays can exceed $5,000.
$10,000 in actual damages and $3,000 in the plaintiff's fees and costs: the
parent pays $8,000. -/
theorem parent_pays_more_than_cap :
    parentPays { childConduct := ["31.03"], dutyOfControl := true,
                 actual := 10_000_00 } 3_000_00 = 8_000_00 := by
  simp [parentPays, s5a2, s5a, s5b, prevails, s3a, s3b, isTheft, s2_2, listedSections]

/-- The plaintiff's fee exposure on the parental route is not tied to the
$5,000 cap. Against a defendant not liable as a thief, the plaintiff can win at
most $5,000 in damages; but a plaintiff who loses (here, the child's conduct is
not shown to be described by any section) is charged the defendant's award of
costs and fees in any amount `n`. Those fees must be "reasonable and
necessary", but no figure limits them. -/
theorem fee_exposure_not_tied_to_parental_cap (n : Cents) :
    (∀ f : Facts, s3a f = false → recoveryEither f ≤ 5_000_00) ∧
    ∃ f : Facts, s3a f = false ∧ netToPlaintiff f 0 n = -(n : Int) := by
  refine ⟨fun f h => ?_, ⟨{ dutyOfControl := true }, ?_⟩⟩
  · have := parent_cap f
    simp [recoveryEither, s5a1, h]
    omega
  · simp [netToPlaintiff, recoveryEither, s5a1, s5a2, s5b, prevails, s3a, s3b, isTheft]

/-- **Liability without damages is not prevailing** (`CaseLaw.whoPrevails_ruling`).
Whatever the liability findings, a plaintiff for whom no actual damages are
found recovers nothing under (a), does not prevail, and is awarded no fees
under (b). -/
theorem liable_with_nothing_recovered (f : Facts) (h : f.actual = 0) (found : Cents) :
    recoveryEither f = 0 ∧ prevails f .plaintiff = false ∧ s5b f .plaintiff found = 0 := by
  have hs : s5a f = false := by simp [s5a, h]
  refine ⟨no_damages_no_recovery f h, ?_, ?_⟩
  · simp [prevails, hs]
  · simp [s5b, prevails, hs]

/-- The witness: theft (§ 31.07) is established, nothing is found in damages,
and the plaintiff does not prevail. -/
example : s3a { defendantConduct := ["31.07"] } = true ∧
    prevails { defendantConduct := ["31.07"] } .plaintiff = false := by decide

/-! ### Worked cases -/

-- A $600 shoplifting (§ 31.03), $600 actual, $2,000 additional found: $1,600.
example : s5a1 { defendantConduct := ["31.03"], actual := 600_00,
                 additional := 2_000_00 } = 1_600_00 := by
  simp [s5a1, s5a, s3a, isTheft, s2_2, listedSections]
-- Theft of service (§ 31.04), $250 actual, $300 additional: $550.
example : s5a1 { defendantConduct := ["31.04"], actual := 250_00,
                 additional := 300_00 } = 550_00 := by
  simp [s5a1, s5a, s3a, isTheft, s2_2, listedSections]
-- A parent of a child who took $3,000: the cap does not bind, $3,000.
example : s5a2 { childConduct := ["31.03"], dutyOfControl := true,
                 actual := 3_000_00, additional := 1_000_00 } = 3_000_00 := by
  simp [s5a2, s5a, s3b, isTheft, s2_2, listedSections]
-- Conduct found described by an unlisted section and also by § 31.03: inside
-- the chapter, $5,000 actual and $500 additional give $5,500.
example : s5a1 { defendantConduct := ["31.20", "31.03"], actual := 5_000_00,
                 additional := 500_00 } = 5_500_00 := by
  simp [s5a1, s5a, s3a, isTheft, s2_2, listedSections]
-- Theft proved, $0 actual found, $1,000 additional awarded: nothing under (a).
example : s5a1 { defendantConduct := ["31.03"], additional := 1_000_00 } = 0 := by
  simp [s5a1, s5a]

/-! ### Questions for case law

Each answer above that needed a choice the text does not settle, written as a
question the courts settle (see `OpenQuestion` in `TxLaw.Rules.Core`). Each
`Settled` stub is proved by `sorry` on purpose; nothing else in this file uses
them, so nothing proved above rests on an unproved answer. Questions a Texas
court has answered carry a `Ruling` instead of a stub: `whoPrevails` (the
definitions were changed to follow the court) and `excessAdditional`. -/

namespace CaseLaw

/-- "Prevails" in (b) (`liable_with_nothing_recovered`). -/
def whoPrevails : OpenQuestion where
  sections := [(.CP, "134.005")]
  question := "When does a person 'prevail' in a suit under ch. 134, in particular when \
    theft is established but nothing is recovered?"
  assumed := "The plaintiff prevails only when liability under § 134.003 is established \
    and actual damages are found (`prevails` requires `s5a`); a liability finding with $0 \
    in damages is not prevailing (`liable_with_nothing_recovered`). The defendant prevails \
    when liability is not established; in the liability-without-damages case neither side \
    prevails."

/-- The (a) lead-in, "has sustained damages" (`s5a`, gating `s5a1`, `s5a2`,
`no_damages_no_recovery`). -/
def sustainedDamages : OpenQuestion where
  sections := [(.CP, "134.005")]
  question := "Under the § 134.005(a) lead-in, has a person 'sustained damages resulting \
    from theft' only when the trier of fact finds actual damages above zero, so that the \
    additional damages of (a)(1) cannot be recovered without actual damages?"
  assumed := "Yes: the lead-in is met only by a positive finding of actual damages \
    (`s5a`), and both (a)(1) and (a)(2) are gated on it (`s5a1`, `s5a2`)."

/-- The $1,000 limit of (a)(1) (`s5a1`, `additional_at_most_1000`). -/
def excessAdditional : OpenQuestion where
  sections := [(.CP, "134.005")]
  question := "When the trier of fact awards additional damages above the $1,000 that \
    § 134.005(a)(1) allows, is the award reduced to $1,000, or is some other result \
    required (for example, setting the award aside)?"
  assumed := "The award is reduced to $1,000 (`s5a1` takes `min additional 1_000_00`)."

/-- One defendant liable under both (a)(1) and (a)(2) (`recoveryEither`,
`either_is_thief_route`). -/
def oneRecoveryForBoth : OpenQuestion where
  sections := [(.CP, "134.003"), (.CP, "134.005")]
  question := "When one defendant answers for one theft both as the thief under \
    § 134.005(a)(1) and as a person with the duty of control under (a)(2), does the \
    plaintiff recover under one paragraph or the sum of both?"
  assumed := "One paragraph, the larger (`recoveryEither` is the max of `s5a1` and `s5a2`)."

/-- Against whom a fee award under (b) runs (`netToPlaintiff`, `parentPays`,
`prevailing_defendant_recovers_fees`, `fee_exposure_not_tied_to_parental_cap`). -/
def feesChargedAgainst : OpenQuestion where
  sections := [(.CP, "134.005")]
  question := "§ 134.005(b) says to whom costs and fees 'shall be awarded' but not against \
    whom. Is the award charged against the losing party (a prevailing defendant's fees \
    against the plaintiff; a prevailing plaintiff's fees against the defendant sued, \
    including a parent sued under § 134.003(b))?"
  assumed := "Yes: the award runs against the losing side (`netToPlaintiff`, `parentPays`)."

/-- Glattly: a jury finding of theft with "0" damages does not make the plaintiff
a prevailing party under § 134.005(b). The same court's earlier contrary holding
in Johns v. Ram-Forwarding, 29 S.W.3d 635 (Tex. App.—Houston [1st Dist.] 2000)
was disavowed in Glattly as implicitly overruled by the Supreme Court's
Intercontinental decision, and Kellmann (14th Dist. 2010) follows Glattly. -/
def whoPrevails_ruling : Ruling whoPrevails where
  citation := "Glattly v. Air Starter Components, Inc., 332 S.W.3d 620, 641–42 \
    (Tex. App.—Houston [1st Dist.] 2010, pet. denied)"
  opinion := 2843248
  court := .appeals
  words := "Because the jury found no damages for the violations of the Texas Theft \
    Liability Act, we hold that Air Starter was not a prevailing party ... Given the \
    supreme court’s holding in Intercontinental that a party who does not receive any \
    relief on its claim cannot be the prevailing party under the ordinary meaning of that \
    term, this Court’s prior opinion is no longer a correct statement of the law \
    concerning “prevailing party.”"
  holding := "A plaintiff who obtains a finding that the defendant committed theft but \
    is awarded $0 in damages has not 'prevailed' under § 134.005(b) and recovers no \
    attorney's fees; prevailing requires liability plus relief (damages). Followed by \
    Kellmann v. Workstation Integrations, Inc., 332 S.W.3d 679, 686–87 (Tex. App.—Houston \
    [14th Dist.] 2010) (opinion 2286005)."
  changed := true
  currency := "§ 134.005 has not been amended since it was enacted in 1989 (Acts 1989, \
    71st Leg., ch. 2); the opinion (2010) read the current text of subsection (b)."

theorem sustainedDamages_settled : Settled sustainedDamages := sorry

/-- Beaumont: the jury awarded $10,000 in additional damages; the court of
appeals rendered judgment for $1,000 rather than setting the award aside. -/
def excessAdditional_ruling : Ruling excessAdditional where
  citation := "Beaumont v. Basham, 205 S.W.3d 608, 620, 625 (Tex. App.—Waco 2006, \
    pet. denied)"
  opinion := 2173413
  court := .appeals
  words := "We agree with Appellants that, under the plain language of section \
    134.005(a)(1), a prevailing plaintiff may recover no more than $1,000 in additional \
    damages under the Act ... We reverse that portion of the judgment awarding additional \
    damages of $10,000 under the Theft Liability Act and render judgment that Basham \
    recover $1,000 in additional damages under the Act."
  holding := "An additional-damages award above $1,000 under § 134.005(a)(1) is reduced \
    to $1,000: the court reversed the $10,000 award and rendered judgment for $1,000."
  changed := false
  currency := "§ 134.005 has not been amended since it was enacted in 1989 (Acts 1989, \
    71st Leg., ch. 2); the opinion (2006) read the current text of (a)(1)."

theorem oneRecoveryForBoth_settled : Settled oneRecoveryForBoth := sorry
theorem feesChargedAgainst_settled : Settled feesChargedAgainst := sorry

end CaseLaw

end TxLaw.Rules.CP.TheftLiabilityAct
