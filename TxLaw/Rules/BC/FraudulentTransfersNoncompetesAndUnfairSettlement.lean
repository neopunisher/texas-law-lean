import TxLaw.Rules.Core

/-!
# Business & Commerce Code §§ 24.005 and 15.51, Insurance Code § 541.060

Transfers fraudulent as to creditors, remedies for covenants not to compete, and
unfair claim settlement practices. Written from the official text as downloaded
(current through the 89th Legislature, 2025).

**Modelled.**

* § 24.005(a)(1), (a)(2)(A)–(B) and the eleven factors of (b). With them, what
  they turn on: value and reasonably equivalent value (§ 24.004(a), (b), (d)),
  what is an "asset" and a "transfer" (§ 24.002(2), (12)), the defenses of
  § 24.009(a) and (e), and when the claim is extinguished (§ 24.010(a)–(c)),
  with Gov't Code § 311.014(b) for a last day on a weekend or holiday.
* § 15.51(a)–(c): the remedies, the burden of establishing, reformation and the
  promisor's fees; the preemption of § 15.52; and the "criteria specified by
  Section 15.50" that (b) refers to, including § 15.50(b)–(d) and § 15.501.
* § 541.060(a)(1)–(9) and (b), and who may sue for actual damages
  (§ 541.151(1)).

**Dates.** § 15.50 is chosen by the date of the covenant. S.B. 1318 (89th Leg.,
2025, §§ 4–5) applies "only to a covenant not to compete entered into or renewed
on or after" September 1, 2025; an older one keeps the former law. H.B. 3623
(81st Leg., 2009, §§ 2–3), which added § 15.50(c), applies to "a covenant
entered into on or after" September 1, 2009. §§ 24.005, 24.010 and 15.51 are
read as amended effective September 1, 1993, and § 541.060 as codified
effective April 1, 2005; their earlier texts (for § 541.060, former art. 21.21,
§ 4(10)) are not modelled, nor is § 15.50 as it stood before its 1999 amendment.

**Not modelled.** When a transfer is made or an obligation incurred (§ 24.007,
the day is a fact); insolvency (§ 24.003, factor (b)(9) is a finding);
fraudulent transfers under § 24.006, except where § 24.010 limits the claim;
present value (§ 24.004(c)); remedies and the judgment against a transferee
(§§ 24.008, 24.009(b)–(d), (f)); costs and fees (§ 24.013); restraint of trade
under § 15.05; what the Texas Medical Board's record fee is; the other unfair
practices of chapter 541, knowing violations and treble damages (§ 541.152),
notice, abatement, offers and limitations (§§ 541.153–.162); the separate list
of § 542.003; the tie to the DTPA. Reasonableness, necessity, good faith,
materiality, actual intent and "a reasonable time" are findings.

This is a reading aid, not legal advice.
-/

namespace TxLaw.Rules.BC.FraudulentTransfersNoncompetesAndUnfairSettlement

open TxLaw.Rules

def cites : List (Code × String) :=
  [(.BC, "15.05"), (.BC, "15.50"), (.BC, "15.501"), (.BC, "15.51"), (.BC, "15.52"),
   (.BC, "24.001"), (.BC, "24.002"), (.BC, "24.003"), (.BC, "24.004"), (.BC, "24.005"),
   (.BC, "24.006"), (.BC, "24.007"), (.BC, "24.008"), (.BC, "24.009"), (.BC, "24.010"),
   (.BC, "24.011"), (.BC, "24.012"), (.BC, "24.013"),
   (.IN, "541.002"), (.IN, "541.003"), (.IN, "541.060"), (.IN, "541.061"), (.IN, "541.151"),
   (.IN, "541.152"), (.IN, "541.162"), (.IN, "542.003"),
   (.GV, "311.002"), (.GV, "311.014")]

#guard citesExist cites

/-! ## 1. § 24.004: value -/

/-- What was given in exchange for the transfer or obligation. -/
inductive Given where
  /-- "property is transferred" -/
  | property
  /-- "an antecedent debt is secured or satisfied" -/
  | antecedentDebt
  /-- "an unperformed promise ... to furnish support to the debtor or another
  person", made in the ordinary course of the promisor's business or not. -/
  | supportPromise (ordinaryCourse : Bool)
  | nothing
  deriving DecidableEq, Repr

/-- § 24.004(a): "Value is given ... if, in exchange ..., property is transferred
or an antecedent debt is secured or satisfied, but value does not include an
unperformed promise made otherwise than in the ordinary course of the promisor's
business to furnish support".

**A choice:** a support promise made in the ordinary course counts, by
implication from the exclusion (`CaseLaw.ordinaryCourseSupportPromise`). -/
def isValue : Given → Bool
  | .property | .antecedentDebt => true
  | .supportPromise ordinaryCourse => ordinaryCourse
  | .nothing => false

/-- The sale § 24.004(b) describes, element by element. -/
structure ForcedSale where
  regularlyConducted : Bool := true
  noncollusive : Bool := true
  /-- "upon default under a mortgage, deed of trust, or security agreement" -/
  uponDefaultUnderSecurity : Bool := true
  deriving DecidableEq, Repr

structure Exchange where
  /-- What the debtor got in exchange. -/
  given : List Given := []
  /-- § 24.004(d): "within the range of values for which the transferor would
  have sold the assets in an arm's length transaction". -/
  withinArmsLengthRange : Bool := false
  /-- Found reasonably equivalent otherwise: (d) "includes without limitation". -/
  foundEquivalent : Bool := false
  /-- The interest was acquired at this foreclosure sale or execution of a power
  of sale. § 24.004(b) -/
  sale : Option ForcedSale := none
  deriving DecidableEq, Repr

/-- § 24.004(b): an interest acquired "pursuant to a regularly conducted,
noncollusive foreclosure sale or execution of a power of sale". -/
def s24_004b (s : ForcedSale) : Bool :=
  s.regularlyConducted && s.noncollusive && s.uponDefaultUnderSecurity

/-- Did the debtor receive "a reasonably equivalent value in exchange"?
§ 24.004(b) answers yes for the forced sale; (d) for a value in the arm's length
range. -/
def reasonablyEquivalent (e : Exchange) : Bool :=
  e.sale.any s24_004b || (e.given.any isValue && (e.withinArmsLengthRange || e.foundEquivalent))

#guard reasonablyEquivalent { given := [.property], withinArmsLengthRange := true }
#guard reasonablyEquivalent { sale := some {} }
#guard !reasonablyEquivalent { sale := some { noncollusive := false } }
#guard !reasonablyEquivalent { given := [.supportPromise false], foundEquivalent := true }
#guard reasonablyEquivalent { given := [.supportPromise true], foundEquivalent := true }

/-! ## 2. § 24.002(2), (12): asset and transfer -/

/-- The property a transfer parts with, in money terms. -/
structure Property where
  value : Cents
  /-- (2)(A): "property to the extent it is encumbered by a valid lien". -/
  validLien : Cents := 0
  /-- (2)(B): the part, over the lien, "generally exempt under nonbankruptcy law". -/
  exempt : Cents := 0
  /-- (2)(C): an interest held in tenancy by the entireties, to the extent a
  creditor of one tenant cannot reach it. -/
  entireties : Cents := 0
  deriving DecidableEq, Repr

/-- § 24.002(2): how much of the property is an "asset". -/
def assetPortion (p : Property) : Cents := p.value - p.validLien - p.exempt - p.entireties

/-- What § 24.005 speaks of: "A transfer made or obligation incurred". -/
inductive Conveyance where
  /-- A transfer of property. `underDisclaimer`: "a transfer under a disclaimer
  filed under Chapter 240, Property Code". -/
  | transfer (property : Property) (underDisclaimer : Bool)
  | obligation
  deriving DecidableEq, Repr

/-- § 24.002(12): a "transfer" disposes of an asset or an interest in one, and
does not include one under a disclaimer. An obligation needs no asset. -/
def reaches : Conveyance → Bool
  | .transfer p underDisclaimer => !underDisclaimer && decide (0 < assetPortion p)
  | .obligation => true

#guard reaches (.transfer { value := 100_000_00, validLien := 60_000_00 } false)
#guard !reaches (.transfer { value := 100_000_00, validLien := 100_000_00 } false)
#guard !reaches (.transfer { value := 100_000_00, exempt := 100_000_00 } false)
#guard !reaches (.transfer { value := 100_000_00 } true)

/-! ## 3. § 24.005(a): the two ways -/

/-- "actual intent to hinder, delay, or defraud": any one of the three. -/
inductive Aim where
  | hinder | delay | defraud
  deriving DecidableEq, Repr

/-- (a)(2)(B): what the debtor intended or believed about "debts beyond the
debtor's ability to pay as they became due". -/
inductive DebtOutlook where
  | intendedToIncur
  | believedWouldIncur
  | reasonablyShouldHaveBelieved
  | noneOfThese
  deriving DecidableEq, Repr

/-- § 24.009(e)(1)–(2): what a transfer may "result from". -/
inductive Enforcement where
  /-- "termination of a lease upon default by the debtor when the termination is
  pursuant to the lease and applicable law" -/
  | leaseTerminationOnDefault
  /-- "enforcement of a security interest in compliance with Chapter 9" -/
  | securityInterestChapter9
  deriving DecidableEq, Repr

/-- The facts of a transfer or obligation and one creditor's claim. -/
structure Dealing where
  conveyance : Conveyance := .transfer { value := 100_000_00 } false
  /-- When the transfer was made or the obligation incurred (§ 24.007). -/
  made : Day := date 2024 6 3
  /-- When this creditor's claim arose. -/
  claimArose : Day := date 2024 1 1
  /-- A claim arising afterward arose "within a reasonable time after". -/
  withinReasonableTime : Bool := false
  /-- The actual intent found, toward "any creditor of the debtor". -/
  intent : List Aim := []
  /-- What came back to the debtor. -/
  exchange : Exchange := {}
  /-- "was engaged or was about to engage in a business or a transaction" -/
  engagedOrAboutTo : Bool := false
  /-- For that business or transaction "the remaining assets of the debtor were
  unreasonably small". -/
  remainingAssetsUnreasonablySmall : Bool := false
  debts : DebtOutlook := .noneOfThese
  /-- What the transfer resulted from, if § 24.009(e) names it. Without effect on
  an obligation (`s24_009e`). -/
  resultedFrom : Option Enforcement := none
  deriving DecidableEq, Repr

/-- (a): "whether the creditor's claim arose before or within a reasonable time
after the transfer was made or the obligation was incurred". A claim arising
the same day is counted. -/
def claimCovered (d : Dealing) : Bool :=
  decide (d.claimArose ≤ d.made) || d.withinReasonableTime

/-- § 24.005(a)(1): "with actual intent to hinder, delay, or defraud any
creditor of the debtor". -/
def s24_005a1 (d : Dealing) : Bool :=
  reaches d.conveyance && claimCovered d && !d.intent.isEmpty

/-- § 24.005(a)(2)(A): a business or transaction, and remaining assets
unreasonably small for it. -/
def s24_005a2A (d : Dealing) : Bool := d.engagedOrAboutTo && d.remainingAssetsUnreasonablySmall

/-- § 24.005(a)(2)(B): "intended to incur, or believed or reasonably should have
believed that the debtor would incur" such debts. -/
def s24_005a2B (d : Dealing) : Bool := d.debts != .noneOfThese

/-- § 24.005(a)(2): "without receiving a reasonably equivalent value ..., and the
debtor" falls under (A) or (B). -/
def s24_005a2 (d : Dealing) : Bool :=
  reaches d.conveyance && claimCovered d && !reasonablyEquivalent d.exchange &&
    (s24_005a2A d || s24_005a2B d)

/-- § 24.005(a): "fraudulent as to a creditor". -/
def s24_005a (d : Dealing) : Bool := s24_005a1 d || s24_005a2 d

#guard s24_005a1 { intent := [.delay] }
#guard s24_005a2 { debts := .reasonablyShouldHaveBelieved }
#guard s24_005a2 { engagedOrAboutTo := true, remainingAssetsUnreasonablySmall := true }
#guard !s24_005a2 { engagedOrAboutTo := true }
#guard !s24_005a2
  { debts := .intendedToIncur, exchange := { given := [.property], foundEquivalent := true } }
#guard !s24_005a {}
#guard !s24_005a { intent := [.defraud], claimArose := date 2025 1 1 }
#guard s24_005a { intent := [.defraud], claimArose := date 2025 1 1, withinReasonableTime := true }

/-! ## 4. § 24.005(b): the factors

"In determining actual intent under Subsection (a)(1) of this section,
consideration may be given, among other factors, to whether:". Nothing is
counted and nothing is required: intent stays a finding. -/

structure Factors where
  /-- (1) "to an insider" -/
  toInsider : Bool := false
  /-- (2) "retained possession or control of the property" -/
  retainedControl : Bool := false
  /-- (3) "concealed" -/
  concealed : Bool := false
  /-- (4) "before the transfer was made ..., the debtor had been sued or
  threatened with suit" -/
  suedOrThreatenedBefore : Bool := false
  /-- (5) "substantially all the debtor's assets" -/
  substantiallyAllAssets : Bool := false
  /-- (6) "the debtor absconded" -/
  absconded : Bool := false
  /-- (7) "removed or concealed assets" -/
  removedOrConcealedAssets : Bool := false
  /-- (8) the consideration "was reasonably equivalent to the value of the asset
  transferred or the amount of the obligation incurred" -/
  considerationReasonablyEquivalent : Bool := true
  /-- (9) "was insolvent or became insolvent shortly after" -/
  insolventThenOrShortlyAfter : Bool := false
  /-- (10) "shortly before or shortly after a substantial debt was incurred" -/
  nearSubstantialDebt : Bool := false
  /-- (11) "the essential assets of the business to a lienor who transferred the
  assets to an insider" -/
  essentialAssetsViaLienor : Bool := false
  deriving DecidableEq, Repr

/-- The numbers of the factors whose answer points toward intent. For (8) that
is consideration which was *not* reasonably equivalent. -/
def pointing (f : Factors) : List Nat :=
  ([(1, f.toInsider), (2, f.retainedControl), (3, f.concealed), (4, f.suedOrThreatenedBefore),
    (5, f.substantiallyAllAssets), (6, f.absconded), (7, f.removedOrConcealedAssets),
    (8, !f.considerationReasonablyEquivalent), (9, f.insolventThenOrShortlyAfter),
    (10, f.nearSubstantialDebt), (11, f.essentialAssetsViaLienor)].filter (·.2)).map (·.1)

/-- Is there something besides insider status? `otherEvidence`: evidence of
intent outside the list ("among other factors"). Insider status alone does not
support the conclusion (`CaseLaw.insiderAloneNotEnough_ruling`). `true` does not
say the evidence suffices, only that it is not that. -/
def notOnInsiderAlone (f : Factors) (otherEvidence : Bool) : Bool :=
  otherEvidence || (pointing f).any (· != 1)

/-- A (a)(1) finding that stands as far as this file goes. -/
def intentFindingStands (d : Dealing) (f : Factors) (otherEvidence : Bool) : Bool :=
  s24_005a1 d && notOnInsiderAlone f otherEvidence

#guard pointing { toInsider := true, considerationReasonablyEquivalent := false } == [1, 8]
#guard !intentFindingStands { intent := [.hinder] } { toInsider := true } false
#guard intentFindingStands { intent := [.hinder] } { toInsider := true, concealed := true } false
#guard intentFindingStands { intent := [.hinder] } {} true

/-- **No listed factor is required**: the list is "among other factors". -/
theorem no_factor_required :
    ∃ d : Dealing, pointing {} = [] ∧ intentFindingStands d {} true = true :=
  ⟨{ intent := [.hinder] }, by decide, by decide⟩

/-- **Constructive fraud asks nothing about intent.** -/
theorem a2_ignores_intent (d : Dealing) (i : List Aim) :
    s24_005a2 { d with intent := i } = s24_005a2 d := rfl

/-- **Actual intent asks nothing about value**: a full price does not answer
(a)(1). (§ 24.009(a) protects the taker, not the transfer.) -/
theorem a1_ignores_value (d : Dealing) (e : Exchange) :
    s24_005a1 { d with exchange := e } = s24_005a1 d := rfl

/-- **Reasonably equivalent value defeats (a)(2).** -/
theorem equivalent_value_defeats_a2 (d : Dealing) (h : reasonablyEquivalent d.exchange = true) :
    s24_005a2 d = false := by simp [s24_005a2, h]

/-! ## 5. § 24.009(a), (e): against whom the transfer can be avoided -/

/-- Who holds under the transfer. -/
inductive Holder where
  /-- The one who took from the debtor. -/
  | first (goodFaith equivalentValue : Bool)
  /-- A subsequent transferee or obligee: how the first took, and how this one did. -/
  | later (firstGoodFaith firstEquivalentValue goodFaith equivalentValue : Bool)
  deriving DecidableEq, Repr

/-- § 24.009(a): not voidable under (a)(1) "against a person who took in good
faith and for a reasonably equivalent value or against any subsequent transferee
or obligee". Both good faith and value.

**A choice:** "any subsequent transferee" means one after such a taker
(`CaseLaw.subsequentAfterWhom`). -/
def s24_009a : Holder → Bool
  | .first goodFaith value => goodFaith && value
  | .later g v goodFaith value => (g && v) || (goodFaith && value)

/-- § 24.009(e): "A transfer is not voidable ... if the transfer results from"
(1) the lease termination or (2) the Chapter 9 enforcement. It speaks of a
transfer only, where § 24.005(a) and § 24.009(a) say "transfer or obligation",
so it saves no obligation. -/
def s24_009e (d : Dealing) : Bool :=
  (d.conveyance matches .transfer _ _) && d.resultedFrom.isSome

/-- § 24.005(a) with § 24.009(a) and (e). (e) reaches "Section 24.005(a)(2) or
Section 24.006", not (a)(1). -/
def voidableAgainst (d : Dealing) (h : Holder) : Bool :=
  (s24_005a1 d && !s24_009a h) || (s24_005a2 d && !s24_009e d)

#guard voidableAgainst { intent := [.defraud] } (.first false true)
#guard voidableAgainst { intent := [.defraud] } (.first true false)
#guard !voidableAgainst { intent := [.defraud] } (.first true true)
#guard !voidableAgainst { intent := [.defraud] } (.later true true false false)
#guard !voidableAgainst
  { debts := .intendedToIncur, resultedFrom := some .securityInterestChapter9 } (.first true false)
#guard s24_009e { resultedFrom := some .leaseTerminationOnDefault }
#guard !s24_009e { conveyance := .obligation, resultedFrom := some .leaseTerminationOnDefault }
-- An obligation is not a transfer: (e) does not reach it.
#guard voidableAgainst
  { conveyance := .obligation, debts := .intendedToIncur,
    resultedFrom := some .leaseTerminationOnDefault } (.first true false)

/-- **§ 24.009(e) saves no obligation.** -/
theorem e_leaves_obligations (d : Dealing) (h : d.conveyance = .obligation) :
    s24_009e d = false := by simp [s24_009e, h]

/-- **§ 24.009(e) does not save an intentional fraud.** -/
theorem e_leaves_a1 (d : Dealing) (h : Holder) (h₁ : s24_005a1 d = true) (h₂ : s24_009a h = false) :
    voidableAgainst d h = true := by simp [voidableAgainst, h₁, h₂]

/-! ## 6. § 24.010: extinguishment -/

/-- The section the claim is under. -/
inductive Ground where
  | actualIntent      -- § 24.005(a)(1)
  | constructive      -- § 24.005(a)(2)
  | insolventDebtor   -- § 24.006(a)
  | insiderPreference -- § 24.006(b)
  deriving DecidableEq, Repr

/-- (b) treats "a spouse, minor, or ward" apart from every other claimant. -/
inductive Claimant where
  | spouseMinorOrWard
  | other
  deriving DecidableEq, Repr

/-- (c): a legal disability, "younger than 18 years of age" or "of unsound mind":
its first day, and the first day free of it (`none`: it has not ended). -/
structure Disability where
  starts : Day
  ends : Option Day
  deriving DecidableEq, Repr

/-- (c)(1): the disability of one born on `born` ends on the 18th birthday,
"regardless of whether the person is married". -/
def minority (born : Day) : Disability := { starts := born, ends := some (plusYears born 18) }

structure Repose where
  ground : Ground
  claimant : Claimant := .other
  /-- When the transfer was made or the obligation incurred. -/
  made : Day
  /-- When the cause of action accrued, for (b)(1). -/
  accrued : Day := made
  /-- The day the claimant knew, or with reasonable diligence should have known,
  the facts showing the fraudulent transfer, those giving rise to the claim: the
  earlier of the two; `none` while neither has happened. It is a finding.

  The "transfer" that "was or could reasonably have been discovered by the
  claimant" is the fraudulent transfer (Cadle Co. v. Wilson, 136 S.W.3d 345,
  350-53 (Tex. App.—Austin 2004, no pet.), on (a)(1)). The day does not wait for
  actual suspicion. Nor is learning of the transfer of itself that day: it is
  where diligence would then have led the claimant to those facts. On Cadle's
  record, a debt collector's, the year ran from the day it first learned of the
  transaction. Cadle did not decide (b)(1), which has the same words: reading it
  the same way is by parity (`CaseLaw.discoveryForSpouseMinorOrWard`). -/
  discovery : Option Day := some made
  disabilities : List Disability := []
  /-- Legal holidays. -/
  holiday : Holidays := noHolidays

/-- (c): the day a period due to start on `s` does start. A disability present
at `s` is not counted; one "that arises after the period starts does not suspend"
it, so a later one cannot be tacked on. Two present at `s` both run out first.

**A choice:** the period is then counted from the first day free of disability,
as it would be from the transfer (`CaseLaw.periodAfterDisability`). -/
def periodStart (ds : List Disability) (s : Day) : Option Day :=
  ds.foldl (fun acc d =>
    if d.starts ≤ s && d.ends.all (fun e => decide (s < e)) then
      match acc, d.ends with
      | some a, some e => some (a.later e)
      | _, _ => none
    else acc) (some s)

/-- The last day of a `years`-year period from `s`; `none`: it has not begun. -/
def periodEnd (r : Repose) (s : Day) (years : Nat) : Option Day :=
  (periodStart r.disabilities s).map (plusYears · years)

/-- "Within ... or, if later, within ...": the later end; open if either is. -/
def laterEnd : Option Day → Option Day → Option Day
  | some a, some b => some (a.later b)
  | _, _ => none

/-- "within one year after the transfer or obligation was or could reasonably
have been discovered", counted from `Repose.discovery` -/
def discoveryEnd (r : Repose) : Option Day := r.discovery.bind (periodEnd r · 1)

/-- § 24.010(a)–(b), before any extension for a weekend or holiday. -/
def statutoryEnd (r : Repose) : Option Day :=
  match r.claimant, r.ground with
  | .other, .actualIntent => laterEnd (periodEnd r r.made 4) (discoveryEnd r)       -- (a)(1)
  | .other, .constructive | .other, .insolventDebtor => periodEnd r r.made 4         -- (a)(2)
  | .other, .insiderPreference => periodEnd r r.made 1                              -- (a)(3)
  | .spouseMinorOrWard, .insiderPreference => periodEnd r r.made 1                  -- (b)(2)
  | .spouseMinorOrWard, _ => laterEnd (periodEnd r r.accrued 2) (discoveryEnd r)    -- (b)(1)

def closedDay (r : Repose) (d : Day) : Bool := isWeekend d || r.holiday d

/-- The last day to bring the action, with Gov't Code § 311.014(b)
(`CaseLaw.weekendExtendsRepose`). `none`: no period has run out. -/
def lastDay (r : Repose) : Option Day := (statutoryEnd r).map (·.rollPast (closedDay r))

/-- Is the cause of action still there for a suit brought on `filed`? -/
def broughtInTime (r : Repose) (filed : Day) : Bool := (lastDay r).all (fun e => decide (filed ≤ e))

/-- Made 15 March 2020, found at once: 15 March 2024 is in time, the Saturday
after is not (the last day was a Friday). -/
def constructive2020 : Repose := { ground := .constructive, made := date 2020 3 15 }
#guard lastDay constructive2020 == some (date 2024 3 15)
#guard broughtInTime constructive2020 (date 2024 3 15)
#guard !broughtInTime constructive2020 (date 2024 3 16)
/-- The fourth anniversary of 2 May 2022 is a Saturday: Monday the 4th. -/
example : lastDay { ground := .constructive, made := date 2022 5 2 } = some (date 2026 5 4) := by
  decide
/-- Found in year six: one year from then, for (a)(1) only. -/
def foundLate : Repose :=
  { ground := .actualIntent, made := date 2018 6 1, discovery := some (date 2024 6 3) }
#guard lastDay foundLate == some (date 2025 6 3)
#guard lastDay { foundLate with ground := .constructive } == some (date 2022 6 1)
#guard lastDay { foundLate with discovery := none } == none
#guard lastDay { ground := .insiderPreference, made := date 2025 1 7 } == some (date 2026 1 7)
/-- After Cadle (days of the month assumed): a transfer of 1996, learned of by a
debt collector in April 1997, its allegedly fraudulent details in February 2002,
suit in September 2002. `discovery` is the day in 1997, so the year was over in
1998 and the four years, ending in 2000, govern. -/
def cadle : Repose :=
  { ground := .actualIntent, made := date 1996 6 5, discovery := some (date 1997 4 15) }
#guard discoveryEnd cadle == some (date 1998 4 15)
#guard lastDay cadle == some (date 2000 6 5)
#guard !broughtInTime cadle (date 2002 9 16)
/-- Entering the day the details came out instead would wrongly save the suit. -/
example : broughtInTime { cadle with discovery := some (date 2002 2 15) } (date 2002 9 16) = true := by
  decide
/-- A creditor who is 16 when the transfer is made: four years from age 18. -/
def teenCreditor : Repose :=
  { ground := .constructive, made := date 2020 1 6, disabilities := [minority (date 2004 1 6)] }
#guard lastDay teenCreditor == some (date 2026 1 6)
/-- A disability arising afterward changes nothing. -/
def laterIncapacity : Repose :=
  { constructive2020 with disabilities := [{ starts := date 2021 1 1, ends := none }] }
#guard lastDay laterIncapacity == lastDay constructive2020
/-- Nor can it be tacked onto minority. -/
def tacked : Repose :=
  { teenCreditor with disabilities :=
      teenCreditor.disabilities ++ [{ starts := date 2021 6 1, ends := none }] }
#guard lastDay tacked == lastDay teenCreditor

/-- **Only (a)(1) and (b)(1) wait for discovery**: for any other claimant and
ground the day of discovery changes nothing. `ha` excludes (a)(1), `hb`
excludes (b)(1). -/
theorem only_a1_b1_wait_for_discovery (r : Repose) (x : Option Day)
    (ha : ¬(r.claimant = .other ∧ r.ground = .actualIntent))
    (hb : ¬(r.claimant = .spouseMinorOrWard ∧ r.ground ≠ .insiderPreference)) :
    statutoryEnd { r with discovery := x } = statutoryEnd r := by
  cases hc : r.claimant <;> cases hg : r.ground <;> simp_all [statutoryEnd, periodEnd]

/-- **Discovery can only lengthen (a)(1)**: its end is never before the four
years' end. -/
theorem discovery_never_shortens (r : Repose) (x y : Day)
    (hc : r.claimant = .other) (hg : r.ground = .actualIntent)
    (h : statutoryEnd r = some x) (h4 : periodEnd r r.made 4 = some y) : y ≤ x := by
  simp only [statutoryEnd, hc, hg, h4] at h
  cases hd : discoveryEnd r with
  | none => simp [hd, laterEnd] at h
  | some z =>
    simp only [hd, laterEnd, Option.some.injEq] at h
    rw [← h]; exact Day.le_later y z

/-- **A spouse, minor or ward can have less time than anyone else**: two years
from accrual under (b)(1), against four from the transfer under (a). -/
theorem spouse_can_have_less_time :
    statutoryEnd { ground := .constructive, claimant := .spouseMinorOrWard, made := date 2020 3 16 }
        = some (date 2022 3 16) ∧
    statutoryEnd { ground := .constructive, made := date 2020 3 16 } = some (date 2024 3 16) := by
  decide

/-! ## 7. §§ 15.50 and 15.501: the criteria -/

/-- Whom the covenant restrains. § 15.501(a) names the three "health care
practitioner" licenses. -/
inductive Occupation where
  /-- "a person licensed as a physician by the Texas Medical Board", for a
  covenant "relating to the practice of medicine" -/
  | physician
  | dentist
  | nurse
  | physicianAssistant
  | other
  deriving DecidableEq, Repr

def isHealthCarePractitioner : Occupation → Bool
  | .dentist | .nurse | .physicianAssistant => true
  | _ => false

/-- The buyout the covenant provides for. -/
structure Buyout where
  /-- The price the covenant fixes, if any. -/
  amount : Option Cents := none
  /-- It is "a reasonable price" (text before September 1, 2025). -/
  reasonable : Bool := false
  /-- "at the option of either party, as determined by" an arbitrator (same). -/
  arbitratorAtEitherOption : Bool := false
  deriving DecidableEq, Repr

structure Covenant where
  entered : Day
  renewed : Option Day := none
  /-- "ancillary to or part of an otherwise enforceable agreement at the time the
  agreement is made" (§ 15.50(a)) -/
  ancillary : Bool := true
  /-- Its limitations as to time, geographical area, or scope are "not reasonable". -/
  unreasonableLimits : Bool := false
  /-- They "impose a greater restraint than is necessary to protect the goodwill
  or other business interest of the promisee". -/
  greaterThanNecessary : Bool := false
  /-- "the primary purpose of the agreement to which the covenant is ancillary is
  to obligate the promisor to render personal services, for a term or at will" -/
  personalServices : Bool := true
  occupation : Occupation := .other
  /-- "managing or directing medical services in an administrative capacity"
  (§ 15.50(b-1)) -/
  administrativeMedicineOnly : Bool := false
  /-- It restrains "a physician's business ownership interest in a licensed
  hospital or licensed ambulatory surgical center" (§ 15.50(c)). -/
  hospitalOwnershipInterest : Bool := false
  /-- (b)(1)(A): does not deny a list of patients seen or treated within one year
  of termination. -/
  patientListAccess : Bool := false
  /-- (b)(1)(B): records on the patient's authorization, copies for the Board's fee. -/
  recordsAccess : Bool := false
  /-- (b)(1)(C): no other format required except by mutual consent. -/
  recordFormatKept : Bool := false
  buyout : Option Buyout := none
  /-- (b)(3): continuing care "during the course of an acute illness" is not barred. -/
  continuingCare : Bool := false
  /-- The day the covenant expires. -/
  expires : Option Day := none
  /-- Radius from the location where the person "primarily practiced before" the
  end of the job, in feet. -/
  radiusFeet : Option Nat := none
  /-- "terms and conditions clearly and conspicuously stated in writing" -/
  conspicuousWriting : Bool := false
  deriving DecidableEq, Repr

/-- The end of the contract or employment. -/
structure Separation where
  terminated : Day
  /-- "total annual salary and wages at the time of termination" -/
  annualPay : Cents
  involuntary : Bool := false
  /-- "good cause", as § 15.50(d) defines it: a reasonable basis directly related
  to conduct, job performance and record. -/
  goodCause : Bool := false
  deriving DecidableEq, Repr

/-- S.B. 1318 § 4: "entered into or renewed on or after" September 1, 2025. -/
def since2025 (c : Covenant) : Bool := decide (date 2025 9 1 ≤ c.renewed.getD c.entered)

/-- H.B. 3623 § 2: "entered into on or after" September 1, 2009. -/
def enteredSince2009 (c : Covenant) : Bool := decide (date 2009 9 1 ≤ c.entered)

/-- § 15.50(b) with (b-1) and (c): does the physician list apply? -/
def physicianListApplies (c : Covenant) : Bool :=
  c.occupation == .physician
    && !(since2025 c && c.administrativeMedicineOnly)
    && !(enteredSince2009 c && c.hospitalOwnershipInterest)

/-- § 15.50(b)(2), and § 15.501(b)(1), since 2025: "a buyout ... in an amount
that is not greater than the ... total annual salary and wages". -/
def buyoutCapped (b : Option Buyout) (pay : Cents) : Bool :=
  b.any fun x => x.amount.any fun a => decide (a ≤ pay)

/-- § 15.50(b)(2) before 2025: "at a reasonable price or, at the option of either
party, as determined by a mutually agreed upon arbitrator" or one of the court. -/
def buyoutPre2025 (b : Option Buyout) : Bool :=
  b.any fun x => x.reasonable || x.arbitratorAtEitherOption

/-- "no more than a five-mile radius" -/
def fiveMilesFeet : Nat := 5 * 5280

/-- (b)(4) and § 15.501(b)(2)–(4): expires "not later than the one-year
anniversary" of termination, within five miles, conspicuously in writing. The
expiry is a limit on the covenant, not a time to act: no weekend extension. -/
def healthLimits (c : Covenant) (s : Separation) : Bool :=
  c.expires.any (fun e => decide (e ≤ plusYears s.terminated 1))
    && c.radiusFeet.any (fun r => decide (r ≤ fiveMilesFeet))
    && c.conspicuousWriting

/-- § 15.50(b)(1)–(4), in the version for the covenant's date. (4) is from 2025. -/
def s15_50b (c : Covenant) (s : Separation) : Bool :=
  c.patientListAccess && c.recordsAccess && c.recordFormatKept && c.continuingCare &&
    (if since2025 c then buyoutCapped c.buyout s.annualPay && healthLimits c s
     else buyoutPre2025 c.buyout)

/-- § 15.501(b)(1)–(4). -/
def s15_501b (c : Covenant) (s : Separation) : Bool :=
  buyoutCapped c.buyout s.annualPay && healthLimits c s

/-- The occupation's own requirements, where there are any. § 15.501 was added
in 2025. -/
def occupationRequirements (c : Covenant) (s : Separation) : Bool :=
  (!physicianListApplies c || s15_50b c s) &&
    (!(since2025 c && isHealthCarePractitioner c.occupation) || s15_501b c s)

/-- § 15.50(d): "a covenant not to compete relating to the practice of medicine
is void and unenforceable against a person licensed as a physician ... if the
physician is involuntarily discharged ... without good cause". (c) disapplies
Subsection (b) only. (b-1) says what "practice of medicine" leaves out "For the
purposes of Subsection (b)" and is silent on (d). A choice: administrative work
is still the practice of medicine for (d)
(`CaseLaw.administrativeMedicineUnderD`). -/
def s15_50d (c : Covenant) (s : Separation) : Bool :=
  since2025 c && c.occupation == .physician && s.involuntary && !s.goodCause

/-- The "criteria specified by Section 15.50": (a)'s agreement and limitations,
"subject to any applicable provision of Subsection (b) and Section 15.501",
and (d). -/
def meetsCriteria (c : Covenant) (s : Separation) : Bool :=
  c.ancillary && !c.unreasonableLimits && !c.greaterThanNecessary &&
    occupationRequirements c s && !s15_50d c s

def separation : Separation := { terminated := date 2026 3 2, annualPay := 250_000_00 }

def physicianCovenant : Covenant :=
  { entered := date 2025 9 1, occupation := .physician, patientListAccess := true,
    recordsAccess := true, recordFormatKept := true, continuingCare := true,
    buyout := some { amount := some 250_000_00 }, expires := some (date 2027 3 2),
    radiusFeet := some 26_400, conspicuousWriting := true }

#guard meetsCriteria physicianCovenant separation
#guard !meetsCriteria
  { physicianCovenant with buyout := some { amount := some 250_000_01 } } separation
#guard !meetsCriteria { physicianCovenant with expires := some (date 2027 3 3) } separation
#guard !meetsCriteria { physicianCovenant with radiusFeet := some 26_401 } separation
#guard !meetsCriteria physicianCovenant { separation with involuntary := true }
/-- The day before S.B. 1318 took effect: no cap, no five miles, no good cause. -/
def physician2024 : Covenant :=
  { physicianCovenant with
    entered := date 2025 8 31, buyout := some { arbitratorAtEitherOption := true },
    expires := some (date 2030 1 1), radiusFeet := some 200_000 }
#guard meetsCriteria physician2024 { separation with involuntary := true }
#guard !meetsCriteria { physician2024 with renewed := some (date 2025 9 1) } separation
def nurseCovenant : Covenant :=
  { entered := date 2026 1 5, occupation := .nurse,
    buyout := some { amount := some 60_000_00 }, expires := some (date 2026 12 31),
    radiusFeet := some 10_000, conspicuousWriting := true }
#guard meetsCriteria nurseCovenant { terminated := date 2026 2 2, annualPay := 70_000_00 }
#guard !meetsCriteria { entered := date 2026 1 5, occupation := .dentist } separation
#guard meetsCriteria { entered := date 2024 1 5, occupation := .dentist } separation

/-- **An administrator-physician is outside (b)**, by (b-1), **and inside (d)**
on the choice in `CaseLaw.administrativeMedicineUnderD`. -/
theorem admin_physician :
    physicianListApplies { physicianCovenant with administrativeMedicineOnly := true } = false ∧
    s15_50d { physicianCovenant with administrativeMedicineOnly := true }
      { separation with involuntary := true } = true := by decide

/-! ## 8. § 15.51(b): who must establish what -/

inductive Party where
  | promisee | promisor
  deriving DecidableEq, Repr

/-- (b): personal services as the primary purpose puts it on the promisee, who
must establish that the covenant meets the criteria; otherwise the promisor must
establish that it "does not meet those criteria". -/
def burdenOn (c : Covenant) : Party := if c.personalServices then .promisee else .promisor

/-- What the triers of fact think of the proposition "the covenant meets the
criteria", against its nonexistence. -/
inductive Persuasion where
  | moreProbable | evenlyBalanced | lessProbable
  deriving DecidableEq, Repr

/-- (b): the "burden of establishing" is persuading "that the existence of the
fact is more probable than its nonexistence". Does the covenant come out as
meeting the criteria? -/
def heldToMeet (c : Covenant) (p : Persuasion) : Bool :=
  match burdenOn c with
  | .promisee => p == .moreProbable
  | .promisor => p != .lessProbable

#guard !heldToMeet { entered := date 2026 1 1 } .evenlyBalanced
#guard heldToMeet { entered := date 2026 1 1, personalServices := false } .evenlyBalanced

/-- **Only a tie turns on the burden**, and it goes against whoever bears it. -/
theorem burden_matters_only_on_a_tie (c d : Covenant) (p : Persuasion) (h : p ≠ .evenlyBalanced) :
    heldToMeet c p = heldToMeet d p := by
  cases p <;> simp [heldToMeet] at h ⊢ <;> cases burdenOn c <;> cases burdenOn d <;> rfl

/-! ## 9. § 15.51(a), (c): remedies -/

inductive Posture where
  /-- Meets § 15.50: the remedies of (a). -/
  | asWritten
  /-- (c): "the court shall reform the covenant" and enforce it as reformed. -/
  | reform
  /-- Ancillary, with limitations that have one of (c)'s two defects but not the
  other: not enforceable as written under § 15.50(a), and (c) by its words asks
  for both. -/
  | oneDefectOnly
  /-- Not ancillary, void under § 15.50(d), or missing an occupation's terms. -/
  | unenforceable
  deriving DecidableEq, Repr

/-- (c) asks for an ancillary covenant with limitations "that are not reasonable
and impose a greater restraint than is necessary": both.

**A choice:** the "and" is read as written (`CaseLaw.oneDefectOnly`), and (c)
does not supply the terms §§ 15.50(b) and 15.501 require
(`CaseLaw.reformOccupationTerms`). -/
def posture (c : Covenant) (s : Separation) : Posture :=
  if !c.ancillary || s15_50d c s || !occupationRequirements c s then .unenforceable
  else match c.unreasonableLimits, c.greaterThanNecessary with
    | false, false => .asWritten
    | true, true => .reform
    | _, _ => .oneDefectOnly

inductive Remedy where
  | damages | injunctiveRelief
  deriving DecidableEq, Repr

/-- What a court "may award". (a): damages, injunctive relief, or both, "Except as
provided in Subsection (c)". (c): "the relief granted to the promisee shall be
limited to injunctive relief". `none`: the text gives no answer.

**A choice:** under (c) no damages at all, on the second clause
(`CaseLaw.damagesAfterReformation`). -/
def remedies : Posture → Option (List Remedy)
  | .asWritten => some [.damages, .injunctiveRelief]
  | .reform => some [.injunctiveRelief]
  | .unenforceable => some []
  | .oneDefectOnly => none

/-- (c), first clause alone: "may not award the promisee damages for a breach of
the covenant before its reformation". -/
def damagesByFirstClause (beforeReformation : Bool) : Bool := !beforeReformation

/-- (c), second clause alone: relief "limited to injunctive relief". -/
def damagesBySecondClause (_beforeReformation : Bool) : Bool := false

/-- **The two clauses differ exactly on a breach after reformation**: the first
leaves damages for it, the second does not. -/
theorem clauses_differ_after_reformation (before : Bool) :
    damagesByFirstClause before ≠ damagesBySecondClause before ↔ before = false := by
  cases before <;> decide

#guard remedies (posture physicianCovenant separation) == some [.damages, .injunctiveRelief]
#guard remedies (posture
  { entered := date 2026 1 1, unreasonableLimits := true, greaterThanNecessary := true }
  separation) == some [.injunctiveRelief]
#guard posture { entered := date 2026 1 1, unreasonableLimits := true } separation == .oneDefectOnly
#guard remedies (posture { entered := date 2026 1 1, ancillary := false } separation) == some []

/-- **A covenant that meets the criteria is enforced as written**, and conversely. -/
theorem asWritten_iff_meets (c : Covenant) (s : Separation) :
    posture c s = .asWritten ↔ meetsCriteria c s = true := by
  unfold posture meetsCriteria
  cases c.ancillary <;> cases s15_50d c s <;> cases occupationRequirements c s <;>
    cases c.unreasonableLimits <;> cases c.greaterThanNecessary <;> simp

/-- **Damages only for a covenant that needs no reformation.** -/
theorem damages_only_as_written (p : Posture) (l : List Remedy) (h : remedies p = some l)
    (hd : Remedy.damages ∈ l) : p = .asWritten := by
  cases p <;> simp [remedies] at h ⊢ <;> subst h <;> simp at hd

/-! ### The promisor's fees, § 15.51(c), second sentence -/

structure FeeFacts where
  /-- The promisee "knew at the time of the execution of the agreement that the
  covenant did not contain limitations ... that were reasonable". -/
  knewUnreasonable : Bool := false
  /-- ... "and the limitations imposed a greater restraint than necessary".
  **A choice:** this too is something the promisee knew
  (`CaseLaw.knowledgeOfOverbreadth`). -/
  knewOverbroad : Bool := false
  /-- "the promisee sought to enforce the covenant to a greater extent than was
  necessary" -/
  soughtTooMuch : Bool := false
  deriving DecidableEq, Repr

/-- May the court award the promisor costs and reasonable fees "actually and
reasonably incurred by the promisor in defending the action"? All conditions,
and then "may". -/
def mayAwardPromisorFees (c : Covenant) (f : FeeFacts) : Bool :=
  c.personalServices && f.knewUnreasonable && f.knewOverbroad && f.soughtTooMuch

#guard mayAwardPromisorFees { entered := date 2026 1 1 } ⟨true, true, true⟩
#guard !mayAwardPromisorFees { entered := date 2026 1 1 } ⟨true, true, false⟩
#guard !mayAwardPromisorFees { entered := date 2026 1 1 } ⟨false, true, true⟩

/-- **No promisor fees outside a personal-services agreement.** -/
theorem no_fees_other_purpose (c : Covenant) (f : FeeFacts) (h : c.personalServices = false) :
    mayAwardPromisorFees c f = false := by simp [mayAwardPromisorFees, h]

/-- Where else the promisee might look for attorney's fees. -/
inductive FeeSource where
  | contractClause | commonLaw | otherStatute
  deriving DecidableEq, Repr

/-- § 15.52: the "procedures and remedies ... provided by Section 15.51 are
exclusive and preempt other law, including common law", and § 15.51 gives the
promisee no fees (`CaseLaw.promiseeFees_ruling`). -/
def promiseeMayRecoverFees (_ : FeeSource) : Bool := false

/-! ## 10. Insurance Code § 541.060(a) -/

/-- Whose claim it is. -/
inductive ClaimBy where
  /-- Including an insured's claim to be protected against someone else's claim
  (`CaseLaw.thirdPartyClaimAgainstInsured`). -/
  | insured
  | beneficiary
  /-- (b): "a third party asserting one or more claims against an insured covered
  under a liability insurance policy". -/
  | thirdPartyAgainstInsured
  | anotherPerson
  deriving DecidableEq, Repr

/-- (a)(1): what was misrepresented. -/
structure Misrepresentation where
  /-- A "policy provision" rather than a "fact". -/
  policyProvision : Bool := false
  material : Bool := true
  /-- "relating to coverage at issue" -/
  relatesToCoverageAtIssue : Bool := true
  deriving DecidableEq, Repr

/-- What became of a settlement offer or settlement. -/
inductive OfferConduct where
  | timely
  | refused
  | failed
  | delayed (unreasonably : Bool)
  deriving DecidableEq, Repr

/-- Why settlement was held back. -/
inductive Basis where
  /-- "other coverage may be available" (a)(5) -/
  | otherCoverageMayBeAvailable
  /-- "other insurance of a different kind available to satisfy all or part of
  the loss" (a)(8), which is also other coverage for (a)(5) -/
  | otherInsuranceOfDifferentKind
  /-- "third parties are responsible for the damages suffered" (a)(5) -/
  | thirdPartiesResponsible
  | anotherReason
  deriving DecidableEq, Repr

/-- How a claim was handled. -/
structure Handling where
  claimBy : ClaimBy := .insured
  policyholder : Bool := true
  misrepresentation : Option Misrepresentation := none
  liabilityReasonablyClear : Bool := false
  /-- "attempt in good faith to effectuate a prompt, fair, and equitable settlement" -/
  goodFaithAttempt : Bool := true
  /-- The claim on one portion was handled so as "to influence the claimant to
  settle another claim under another portion of the coverage". -/
  toInfluenceOtherPortion : Bool := false
  /-- "payment under one portion of the coverage constitutes evidence of
  liability under another portion" -/
  paymentIsEvidenceOfLiability : Bool := false
  /-- The claim was denied, or a compromise settlement offered. -/
  deniedOrCompromiseOffered : Bool := false
  /-- A "reasonable explanation of the basis in the policy, in relation to the
  facts or applicable law" was given, and promptly. -/
  explanationReasonable : Bool := true
  explanationPrompt : Bool := true
  /-- Coverage was affirmed or denied within a reasonable time. -/
  coverageAnsweredInTime : Bool := true
  /-- A reservation of rights was submitted within a reasonable time. -/
  reservationInTime : Bool := false
  firstParty : Bool := true
  offer : OfferConduct := .timely
  bases : List Basis := []
  /-- "except as may be specifically provided in the policy" -/
  policySpecificallyProvides : Bool := false
  /-- "undertaking to enforce a full and final release" -/
  enforcingFullRelease : Bool := false
  onlyPartialPayment : Bool := false
  /-- "the payment is a compromise settlement of a doubtful or disputed claim" -/
  compromiseOfDoubtfulClaim : Bool := false
  refusedToPay : Bool := false
  reasonableInvestigation : Bool := true
  texasPersonalAuto : Bool := false
  /-- A claimant was required to produce federal income tax returns "as a
  condition of settling a claim". -/
  taxReturnsRequired : Bool := false
  courtOrderedReturns : Bool := false
  fireLoss : Bool := false
  lostProfitsOrIncome : Bool := false
  deriving DecidableEq, Repr

/-- (a)(1): "misrepresenting to a claimant a material fact or policy provision
relating to coverage at issue".

**A choice:** "material" and "relating to coverage at issue" both reach a policy
provision too (`CaseLaw.materialPolicyProvision`). -/
def s541_060a1 (h : Handling) : Bool :=
  h.misrepresentation.any fun m => m.material && m.relatesToCoverageAtIssue

/-- (a)(2)(A): no good-faith attempt on "a claim with respect to which the
insurer's liability has become reasonably clear". -/
def s541_060a2A (h : Handling) : Bool := h.liabilityReasonablyClear && !h.goodFaithAttempt

/-- (a)(2)(B): the same for a claim under one portion, "to influence the claimant
to settle another claim", "unless payment under one portion of the coverage
constitutes evidence of liability under another portion". -/
def s541_060a2B (h : Handling) : Bool :=
  h.liabilityReasonablyClear && !h.goodFaithAttempt && h.toInfluenceOtherPortion &&
    !h.paymentIsEvidenceOfLiability

/-- (a)(3): "failing to promptly provide to a policyholder a reasonable
explanation ... for the insurer's denial of a claim or offer of a compromise
settlement". -/
def s541_060a3 (h : Handling) : Bool :=
  h.policyholder && h.deniedOrCompromiseOffered &&
    !(h.explanationReasonable && h.explanationPrompt)

/-- (a)(4): "failing within a reasonable time to: (A) affirm or deny coverage
...; or (B) submit a reservation of rights".

**A choice:** either one in time is enough (`CaseLaw.affirmOrReserve`). -/
def s541_060a4 (h : Handling) : Bool :=
  h.policyholder && !(h.coverageAnsweredInTime || h.reservationInTime)

/-- "refusing, failing, or unreasonably delaying" -/
def offerWithheld : OfferConduct → Bool
  | .refused | .failed => true
  | .delayed unreasonably => unreasonably
  | .timely => false

/-- (a)(5): an offer under first-party coverage withheld "on the basis that other
coverage may be available or that third parties are responsible ..., except as
may be specifically provided in the policy". -/
def s541_060a5 (h : Handling) : Bool :=
  h.firstParty && offerWithheld h.offer && h.bases.any (· != .anotherReason) &&
    !h.policySpecificallyProvides

/-- (a)(6): enforcing a full release "when only a partial payment has been made,
unless the payment is a compromise settlement of a doubtful or disputed claim". -/
def s541_060a6 (h : Handling) : Bool :=
  h.policyholder && h.enforcingFullRelease && h.onlyPartialPayment && !h.compromiseOfDoubtfulClaim

/-- (a)(7): "refusing to pay a claim without conducting a reasonable
investigation". -/
def s541_060a7 (h : Handling) : Bool := h.refusedToPay && !h.reasonableInvestigation

/-- (a)(8): a Texas personal automobile policy, "delaying or refusing settlement
of a claim solely because there is other insurance of a different kind". Any
delay, not only an unreasonable one. -/
def s541_060a8 (h : Handling) : Bool :=
  h.texasPersonalAuto && (h.offer == .refused || h.offer matches .delayed _) &&
    !h.bases.isEmpty && h.bases.all (· == .otherInsuranceOfDifferentKind)

/-- (a)(9): tax returns as a condition of settling, unless (A) a court orders
them, (B) a fire loss, or (C) lost profits or income. -/
def s541_060a9 (h : Handling) : Bool :=
  h.taxReturnsRequired && !(h.courtOrderedReturns || h.fireLoss || h.lostProfitsOrIncome)

/-- (a): "unfair settlement practices with respect to a claim by an insured or
beneficiary".

A choice: (a)(2)(A) and (B), joined by "or", are read each on its own, so the
"unless" of (B) limits (B) alone and facts it excuses are still reached by (A)
(`CaseLaw.portionProviso`). -/
def unfairSettlementPractice (h : Handling) : Bool :=
  (h.claimBy == .insured || h.claimBy == .beneficiary) &&
    (s541_060a1 h || s541_060a2A h || s541_060a2B h || s541_060a3 h || s541_060a4 h ||
     s541_060a5 h || s541_060a6 h || s541_060a7 h || s541_060a8 h || s541_060a9 h)

/-- § 541.060(b) with § 541.151(1): may this claimant sue for actual damages
caused by the practice? (a) "does not provide a cause of action to a third party"
claiming against an insured under a liability policy. `damages`: actual damages
the practice caused. -/
def causeOfAction (h : Handling) (damages : Cents) : Bool :=
  h.claimBy != .thirdPartyAgainstInsured && unfairSettlementPractice h && decide (0 < damages)

def lowball : Handling := { liabilityReasonablyClear := true, goodFaithAttempt := false }

#guard unfairSettlementPractice lowball
#guard causeOfAction lowball 1 && !causeOfAction lowball 0
#guard !causeOfAction { lowball with claimBy := .thirdPartyAgainstInsured } 10_000_00
#guard !unfairSettlementPractice {}
#guard s541_060a1 { misrepresentation := some {} }
#guard !s541_060a1 { misrepresentation := some { material := false } }
#guard !s541_060a1 { misrepresentation := some { relatesToCoverageAtIssue := false } }
#guard s541_060a2B { lowball with toInfluenceOtherPortion := true }
#guard !s541_060a2B
  { lowball with toInfluenceOtherPortion := true, paymentIsEvidenceOfLiability := true }
-- What (B) excuses, (A) still reaches (`CaseLaw.portionProviso`).
#guard unfairSettlementPractice
  { lowball with toInfluenceOtherPortion := true, paymentIsEvidenceOfLiability := true }
#guard s541_060a3 { deniedOrCompromiseOffered := true, explanationPrompt := false }
#guard !s541_060a4 { coverageAnsweredInTime := false, reservationInTime := true }
#guard s541_060a4 { coverageAnsweredInTime := false }
#guard s541_060a5 { offer := .refused, bases := [.thirdPartiesResponsible] }
#guard !s541_060a5 { offer := .delayed false, bases := [.otherCoverageMayBeAvailable] }
#guard s541_060a6 { enforcingFullRelease := true, onlyPartialPayment := true }
#guard !s541_060a6
  { enforcingFullRelease := true, onlyPartialPayment := true, compromiseOfDoubtfulClaim := true }
#guard s541_060a7 { refusedToPay := true, reasonableInvestigation := false }
#guard s541_060a8
  { texasPersonalAuto := true, offer := .delayed false, bases := [.otherInsuranceOfDifferentKind] }
#guard !s541_060a8
  { texasPersonalAuto := true, offer := .refused,
    bases := [.otherInsuranceOfDifferentKind, .anotherReason] }
#guard s541_060a9 { taxReturnsRequired := true }
#guard !s541_060a9 { taxReturnsRequired := true, fireLoss := true }

/-- **Whatever (a)(2)(B) reaches, (a)(2)(A) reaches**: the same facts are a
failure on a claim whose liability is reasonably clear. Whether (B)'s "unless"
therefore saves no one turns on `CaseLaw.portionProviso`. -/
theorem a2B_within_a2A (h : Handling) (hb : s541_060a2B h = true) : s541_060a2A h = true := by
  simp only [s541_060a2B, Bool.and_eq_true] at hb
  simp only [s541_060a2A, Bool.and_eq_true]
  exact ⟨hb.1.1.1, hb.1.1.2⟩

/-- **A policy clause excuses (a)(5) and not (a)(8)**: on an auto policy that
specifically provides for other insurance, one delay is excused by the first and
reached by the second. -/
theorem policy_clause_does_not_reach_a8 :
    let h : Handling :=
      { texasPersonalAuto := true, offer := .refused, bases := [.otherInsuranceOfDifferentKind],
        policySpecificallyProvides := true }
    s541_060a5 h = false ∧ s541_060a8 h = true := by decide

/-- **(3), (4) and (6) protect policyholders only.** -/
theorem policyholder_only (h : Handling) (hp : h.policyholder = false) :
    s541_060a3 h = false ∧ s541_060a4 h = false ∧ s541_060a6 h = false := by
  simp [s541_060a3, s541_060a4, s541_060a6, hp]

/-- **A third party has no action**, whatever was done to it. -/
theorem no_third_party_action (h : Handling) (d : Cents)
    (ht : h.claimBy = .thirdPartyAgainstInsured) : causeOfAction h d = false := by
  simp [causeOfAction, ht]

/-! ## 11. Questions for case law -/

namespace CaseLaw

/-- `isValue`. -/
def ordinaryCourseSupportPromise : OpenQuestion where
  sections := [(.BC, "24.004")]
  question := "§ 24.004(a) excludes from value an unperformed support promise made otherwise \
    than in the ordinary course. Is one made in the ordinary course value?"
  assumed := "Yes, by implication from the exclusion (`isValue`)."

theorem ordinaryCourseSupportPromise_settled : Settled ordinaryCourseSupportPromise := sorry

/-- `notOnInsiderAlone`. -/
def insiderAloneNotEnough : OpenQuestion where
  sections := [(.BC, "24.005")]
  question := "Is the fact that a transfer went to an insider, without more, enough to \
    conclude that it was made with actual intent under § 24.005(a)(1)?"
  assumed := "No (`notOnInsiderAlone`)."

def insiderAloneNotEnough_ruling : Ruling insiderAloneNotEnough where
  citation := "G.M. Houser, Inc. v. Rodgers, 204 S.W.3d 836, 843-44 (Tex. App.—Dallas 2006, \
    no pet.)"
  opinion := 1397387
  court := .appeals
  words := "Gerald Houser’s insider status, alone, is insufficient to support the trial \
    court’s numerous fraudulent transfer conclusions."
  holding := "An individual badge of fraud is not conclusive; that the transferee was an \
    insider does not by itself support a fraudulent-transfer conclusion."
  changed := false
  currency := "§ 24.005 was last amended by Acts 1993, 73rd Leg., ch. 570, so the court read \
    the current text of (b). The definition of insider (§ 24.002(7)) was not in issue."

/-- `s24_009a`. -/
def subsequentAfterWhom : OpenQuestion where
  sections := [(.BC, "24.009")]
  question := "§ 24.009(a) protects a good-faith taker for reasonably equivalent value \"or \
    against any subsequent transferee or obligee\". Does that reach a later transferee from a \
    first taker who was not protected?"
  assumed := "No: only those who take after a protected taker, or who meet the test \
    themselves (`s24_009a`)."

theorem subsequentAfterWhom_settled : Settled subsequentAfterWhom := sorry

/-- `Repose.discovery`. -/
def discoveryOfFraudulentNature : OpenQuestion where
  sections := [(.BC, "24.010")]
  question := "Does the year of § 24.010(a)(1) run from discovery of the transfer, or from \
    discovery of its fraudulent nature?"
  assumed := "From when the claimant knew, or with reasonable diligence should have known, the facts \
    showing the fraudulent transfer (`Repose.discovery`); first written as discovery of the \
    transfer or obligation."

def discoveryOfFraudulentNature_ruling : Ruling discoveryOfFraudulentNature where
  citation := "Cadle Co. v. Wilson, 136 S.W.3d 345, 350-53 (Tex. App.—Austin 2004, no pet.)"
  opinion := 1878442
  court := .appeals
  words := "The discovery rule preserved in section 24.010(a)(1) defers the accrual of a plaintiffs \
    cause of action until its discovery of the “transfer,” which clearly refers to the \
    “fraudulent transfer” in subsection (a) ... But, we disagree with Ca-dle that its one-year \
    limitations period did not begin to run until it suspected that the transfer was \
    fraudulent in 2002. The discovery rule defers the accrual of a cause of action until the \
    plaintiff knew or, through the exercise of reasonable diligence, should have known of the \
    facts giving rise to the cause of action"
  holding := "'Transfer' in § 24.010(a)(1) means the fraudulent transfer. The year does not wait for \
    actual suspicion: it runs from when the claimant knew or, with reasonable diligence, \
    should have known the facts giving rise to the claim. On this record Cadle, a debt \
    collector, had to sue within a year after it first learned of the transaction, not after \
    it learned the allegedly fraudulent details."
  changed := true
  currency := "BC 24.010 was last amended in 1993. The 2004 opinion reads the current text."

/-- `Repose.discovery`, as (b)(1) uses it. -/
def discoveryForSpouseMinorOrWard : OpenQuestion where
  sections := [(.BC, "24.010")]
  question := "Does the year of § 24.010(b)(1), for a spouse, minor or ward, run from the same \
    day as that of (a)(1): when the claimant knew, or with reasonable diligence should have \
    known, the facts showing the fraudulent transfer?"
  assumed := "Yes, by parity, the two having the same words (`Repose.discovery`). Cadle Co. v. \
    Wilson decided the point for (a)(1) only."

theorem discoveryForSpouseMinorOrWard_settled : Settled discoveryForSpouseMinorOrWard := sorry

/-- `lastDay`. -/
def weekendExtendsRepose : OpenQuestion where
  sections := [(.BC, "24.010"), (.GV, "311.014")]
  question := "When the last day to sue under § 24.010 is a Saturday, Sunday or legal \
    holiday, is it extended, though the section extinguishes the cause of action?"
  assumed := "Yes, by Gov't Code § 311.014(b) (`lastDay`)."

theorem weekendExtendsRepose_settled : Settled weekendExtendsRepose := sorry

/-- `periodStart`. -/
def periodAfterDisability : OpenQuestion where
  sections := [(.BC, "24.010")]
  question := "When a disability under § 24.010(c) ends on a given day, from which day is the \
    period counted?"
  assumed := "From that day: the first anniversary counted is its anniversary (`periodStart`)."

theorem periodAfterDisability_settled : Settled periodAfterDisability := sorry

/-- `posture`. -/
def oneDefectOnly : OpenQuestion where
  sections := [(.BC, "15.51"), (.BC, "15.50")]
  question := "§ 15.51(c) requires reformation when limitations are \"not reasonable and \
    impose a greater restraint than is necessary\". What if they have one defect and not the \
    other?"
  assumed := "The words give no duty to reform and § 15.50(a) does not make the covenant \
    enforceable as written: no answer (`Posture.oneDefectOnly`)."

theorem oneDefectOnly_settled : Settled oneDefectOnly := sorry

/-- `posture`. -/
def reformOccupationTerms : OpenQuestion where
  sections := [(.BC, "15.51"), (.BC, "15.50"), (.BC, "15.501")]
  question := "Can a court reforming under § 15.51(c) supply or repair what §§ 15.50(b) \
    and 15.501 require of a health care covenant, such as the buyout, or an expiry or radius \
    beyond one year or five miles?"
  assumed := "No: (c) speaks of limitations found unreasonable and greater than necessary, \
    not of these requirements, and a covenant that misses one is unenforceable (`posture`)."

theorem reformOccupationTerms_settled : Settled reformOccupationTerms := sorry

/-- `s15_50d`, `admin_physician`. -/
def administrativeMedicineUnderD : OpenQuestion where
  sections := [(.BC, "15.50")]
  question := "§ 15.50(b-1) takes administrative work out of 'the practice of medicine' \
    'For the purposes of Subsection (b)'. Is a covenant relating only to such work one \
    'relating to the practice of medicine' under Subsection (d)?"
  assumed := "Yes: (b-1) does not reach (d), so a physician discharged without good cause is \
    free of it (`s15_50d`)."

theorem administrativeMedicineUnderD_settled : Settled administrativeMedicineUnderD := sorry

/-- `remedies`. -/
def damagesAfterReformation : OpenQuestion where
  sections := [(.BC, "15.51")]
  question := "After a covenant is reformed under § 15.51(c), may the promisee have damages \
    for a breach committed after the reformation?"
  assumed := "No: the relief is limited to injunctive relief (`remedies`)."

theorem damagesAfterReformation_settled : Settled damagesAfterReformation := sorry

/-- `FeeFacts.knewOverbroad`. -/
def knowledgeOfOverbreadth : OpenQuestion where
  sections := [(.BC, "15.51")]
  question := "For the promisor's fees under § 15.51(c), must the promisee have known that the \
    limitations imposed a greater restraint than necessary, or is it enough that they did?"
  assumed := "The promisee must have known it (`mayAwardPromisorFees`)."

def knowledgeOfOverbreadth_statute : StatuteAnswer knowledgeOfOverbreadth where
  citation := "Tex. Bus. & Com. Code § 15.51(c)"
  code := .BC
  sect := "15.51"
  words := "the promisee knew at the time of the execution of the agreement that the covenant did not \
    contain limitations as to time, geographical area, and scope of activity to be restrained \
    that were reasonable and the limitations imposed a greater restraint than necessary"
  holding := "The promisee must have known it. The greater-restraint clause follows 'and' with no second \
    'that' or 'establishes that' and no comma, so it stays within 'the promisee knew ... \
    that'. The next element the promisor must establish is set off separately (', and the \
    promisee sought to enforce')."
  changed := false

/-- `promiseeMayRecoverFees`. -/
def promiseeFees : OpenQuestion where
  sections := [(.BC, "15.51"), (.BC, "15.52")]
  question := "May a promisee who enforces a covenant not to compete recover attorney's fees \
    under a contract, the common law or another statute?"
  assumed := "No: § 15.51 gives fees only to the promisor, and § 15.52 preempts other law \
    (`promiseeMayRecoverFees`)."

def promiseeFees_ruling : Ruling promiseeFees where
  citation := "Glattly v. Air Starter Components, Inc., 332 S.W.3d 620 (Tex. App.—Houston \
    [1st Dist.] 2010, pet. denied)"
  opinion := 2843248
  court := .appeals
  words := "Section 15.51(c) only provides for an award of attorney’s fees to an employee in \
    limited circumstances; it makes no provision for an award of fees to an employer."
  holding := "An employer may not recover attorney's fees in a suit to enforce a covenant not \
    to compete, under the contract or otherwise: § 15.52 preempts fees under any other law."
  changed := false
  currency := "§ 15.51 was last amended in 1993. § 15.52 was reworded by S.B. 1318 (2025), \
    for covenants entered into or renewed from September 1, 2025; it still makes the remedies \
    of § 15.51 exclusive and preempts other law, including common law."

/-- `s541_060a1`. -/
def materialPolicyProvision : OpenQuestion where
  sections := [(.IN, "541.060")]
  question := "In \"a material fact or policy provision\" (§ 541.060(a)(1)), must a \
    misrepresented policy provision be material too?"
  assumed := "Yes (`s541_060a1`)."

theorem materialPolicyProvision_settled : Settled materialPolicyProvision := sorry

/-- `s541_060a4`. -/
def affirmOrReserve : OpenQuestion where
  sections := [(.IN, "541.060")]
  question := "Under § 541.060(a)(4), does a timely reservation of rights excuse the failure \
    to affirm or deny coverage, and the reverse?"
  assumed := "Yes: either in time is enough (`s541_060a4`)."

theorem affirmOrReserve_settled : Settled affirmOrReserve := sorry

/-- `unfairSettlementPractice`, `a2B_within_a2A`. -/
def portionProviso : OpenQuestion where
  sections := [(.IN, "541.060")]
  question := "When payment under one portion of the coverage is evidence of liability under \
    another, so that the 'unless' of § 541.060(a)(2)(B) applies, may the same failure to settle \
    still be a practice under (a)(2)(A)?"
  assumed := "Yes: (A) and (B) are alternatives, and the 'unless' limits (B) alone \
    (`unfairSettlementPractice`). The other reading, that the specific (B) with its exception \
    governs the situation, would give the 'unless' an effect."

theorem portionProviso_settled : Settled portionProviso := sorry

/-- `ClaimBy.insured`. The Supreme Court is understood to have reached this under
former art. 21.21 (*Rocor Int'l v. National Union*, 77 S.W.3d 253 (Tex. 2002)),
but that opinion is not on disk here, so it is not relied on. -/
def thirdPartyClaimAgainstInsured : OpenQuestion where
  sections := [(.IN, "541.060")]
  question := "Does § 541.060(a)(2)(A) reach a liability insurer's failure to settle, when \
    liability is reasonably clear, a third party's claim against its insured, on the \
    insured's complaint?"
  assumed := "Yes: it is the insured's claim for protection (`ClaimBy.insured`)."

theorem thirdPartyClaimAgainstInsured_settled : Settled thirdPartyClaimAgainstInsured := sorry

end CaseLaw

end TxLaw.Rules.BC.FraudulentTransfersNoncompetesAndUnfairSettlement
