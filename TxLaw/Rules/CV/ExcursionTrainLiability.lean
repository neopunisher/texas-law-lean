import TxLaw.Rules.Core

/-!
# Vernon's Civil Statutes art. 9030: excursion trains

Article 9030 (Acts 1995, 74th Leg., ch. 910) lets the comptroller certify an
operator of an excursion train, and caps the liability of a certified,
insured operator (and of the owners of its equipment and track and its host
carrier) at $5,000,000 for a single occurrence. Written from the official
text on disk, Sections 1–5, every subdivision.

Modelled:
* Sec. 1: the findings the comptroller makes, the $5,000,000 insurance
  requirement, and the bar on applicants tied to an interstate scheduled
  passenger service through any owner.
* Sec. 2: when the cap applies, to whom, and what is recovered.
* Sec. 3: what an application must include, including every owner of an
  interest of 10 percent or more.
* Sec. 4: the ticket and boarding-area notices.
* Sec. 5: the three things a certified operator may not carry.

Not modelled: how damages are proved or apportioned among several claimants
of one occurrence; what makes events "a single occurrence"; whether the
insurance amount in Sec. 1(b) is per occurrence or aggregate (the text gives
one figure, and it is taken as stated on the evidence); revocation of
certification; other trains of the same operator than the one in question.

Money is in cents (`100_00` is $100), as plain `Nat` like `Cents` in
`TxLaw.Rules.Core`, so that `omega` can reason about `min`.

Five points the text leaves open are recorded as choices and as questions
for case law at the end of the file. This is a reading aid, not legal advice.
-/

namespace TxLaw.Rules.CV.ExcursionTrainLiability

/-! ## 1. Types -/

/-- $5,000,000, the figure Sections 1(b), 2(a), 3(4) and 4 all use. -/
def fiveMillion : Nat := 5_000_000_00

/-- A person that owns an interest in the applicant. -/
structure Owner where
  /-- Size of the interest in basis points (10 percent is `1000`). Sec. 1(c), 3(1).
  An entry with `0` is not an owner. -/
  interestBp : Nat := 0
  /-- The application gives this person's name and address. Sec. 3(1) -/
  listed : Bool := false
  /-- This person "owns or operates a regularly scheduled passenger train
  service with interstate connections". Sec. 1(c) -/
  interstateService : Bool := false
  deriving DecidableEq, Repr

/-- An application for certification, and what the comptroller determines about it. -/
structure Application where
  /-- The comptroller determines the train "is primarily used for tourism or
  public service". Sec. 1(a)(1) -/
  tourismOrPublicService : Bool := false
  /-- The comptroller determines the train "leads to the promotion of the
  tourist industry in Texas". Sec. 1(a)(2) -/
  promotesTourism : Bool := false
  /-- Insurance coverage shown by the evidence filed, in cents, for liability
  for injury to persons or damage to property in operating the train.
  Sec. 1(b), 3(4) -/
  insuranceEvidence : Nat := 0
  /-- The applicant itself owns or operates an interstate scheduled passenger
  service. Sec. 1(c) -/
  applicantInterstate : Bool := false
  /-- Persons owning an interest in the applicant. Sec. 1(c), 3(1) -/
  owners : List Owner := []
  /-- An address in this state at which the train is based. Sec. 3(2) -/
  texasBaseAddress : Bool := false
  /-- An operations plan with the route, a schedule of operations and stops. Sec. 3(3) -/
  operationsPlan : Bool := false
  deriving DecidableEq, Repr

/-- What a train carries, for Sec. 5(1). -/
inductive Cargo where
  /-- Personal luggage of the passengers or crew. -/
  | luggage
  /-- Supplies and equipment necessary to serve the needs of passengers and crew. -/
  | supplies
  /-- Any other freight. -/
  | otherFreight
  deriving DecidableEq, Repr

/-- A passenger, for Sec. 5(2)–(3). -/
structure Passenger where
  /-- "Commuting to work". Sec. 5(2) -/
  commuting : Bool := false
  /-- Travelling to the final destination for a business or commercial purpose. Sec. 5(3) -/
  businessPurpose : Bool := false
  /-- Travelling also for some other purpose. Sec. 5(3)'s "solely" -/
  otherPurpose : Bool := false
  deriving DecidableEq, Repr

/-- What the train carried at the time of the injury or damages. Sec. 2(c)(2)(B), 5. -/
structure Trip where
  /-- Everything carried other than passengers. Sec. 5(1) -/
  cargo : List Cargo := []
  /-- The passengers carried. Sec. 5(2)–(3) -/
  passengers : List Passenger := []
  deriving DecidableEq, Repr

/-- Who is sued. Sec. 2(a)–(b). -/
inductive Role where
  | operator | equipmentOwner | trackOwner | hostCarrier
  /-- Anyone else: a manufacturer, an employee, a passenger. -/
  | other
  deriving DecidableEq, Repr

/-- One occurrence and one defendant. -/
structure Occurrence where
  /-- The defendant's role. Sec. 2(b) -/
  role : Role
  /-- The operator is certified under Sec. 1(a). Sec. 2(a) -/
  operatorCertified : Bool := false
  /-- Insurance the operator has in force at the time of the injury or
  damages, in cents. Sec. 2(a), 2(c)(2)(A) -/
  insuranceAtTime : Nat := 0
  /-- The injury or damages result from intentional, malicious or grossly
  negligent conduct of the defendant. Sec. 2(c)(1) -/
  culpableByDefendant : Bool := false
  /-- ... of someone else (a vandal, another defendant). Sec. 2(c)(1) -/
  culpableByOther : Bool := false
  /-- What the train carried at the time. Sec. 2(c)(2)(B) -/
  trip : Trip := {}
  /-- Damages from this single occurrence for which the defendant would be
  liable but for the cap, in cents. Sec. 2(a) -/
  damages : Nat := 0
  deriving Repr

/-! ## 2. The text, clause by clause -/

/-- Sec. 1(a)(1): the train "is primarily used for tourism or public service" -/
def s1a1 (a : Application) : Bool := a.tourismOrPublicService

/-- Sec. 1(a)(2): it "leads to the promotion of the tourist industry in Texas" -/
def s1a2 (a : Application) : Bool := a.promotesTourism

/-- Sec. 1(b): evidence of insurance "in the amount of at least $5,000,000" -/
def s1b (a : Application) : Bool := fiveMillion ≤ a.insuranceEvidence

/-- Sec. 1(c), read as a bar: "the applicant or any person that owns an
interest in the applicant also owns or operates a regularly scheduled
passenger train service with interstate connections". Any interest, of any size. -/
def s1cBarred (a : Application) : Bool :=
  a.applicantInterstate || a.owners.any (fun o => 0 < o.interestBp && o.interstateService)

/-- Sec. 3(1): "the name and address of each person who owns an interest of
at least 10 percent in the applicant" -/
def s3_1 (a : Application) : Bool := a.owners.all (fun o => o.interestBp < 1000 || o.listed)

/-- Sec. 3(2): "an address in this state at which the excursion train is based" -/
def s3_2 (a : Application) : Bool := a.texasBaseAddress

/-- Sec. 3(3): "an operations plan including the route ... and a schedule of
operations and stops along the route" -/
def s3_3 (a : Application) : Bool := a.operationsPlan

/-- Sec. 3(4): "evidence of insurance in an amount that meets the requirements
of Section 1(b)" -/
def s3_4 (a : Application) : Bool := fiveMillion ≤ a.insuranceEvidence

/-- Sec. 3: the application includes everything it "must include". -/
def s3 (a : Application) : Bool := s3_1 a && s3_2 a && s3_3 a && s3_4 a

/-- Sec. 1(a), read alone: "The comptroller shall certify an applicant if"
(1) and (2) are determined. -/
def s1aShall (a : Application) : Bool := s1a1 a && s1a2 a

/-- Whether the comptroller certifies. (b) says the comptroller "may not
certify a person under Subsection (a)" and (c) that the comptroller "may not
certify an applicant under Subsection (a)", so both qualify (a)'s "shall" by
their own words.
**A choice:** the "if" of Sec. 1(a) is read as exhaustive (no certification
without the (a) findings), and an application missing a Sec. 3 item is not
certified. The text says neither; see `CaseLaw`. -/
def certifies (a : Application) : Bool := s1aShall a && s1b a && !s1cBarred a && s3 a

/-- Sec. 4(1): a ticket for each passenger with the statement in 12-point boldface type. -/
def s4_1 (ticketsWithStatement twelvePointBold : Bool) : Bool :=
  ticketsWithStatement && twelvePointBold

/-- Sec. 4(2): the same statement posted near a boarding area "in letters that
are at least two inches high". Height in hundredths of an inch. -/
def s4_2 (posted : Bool) (letterHeight : Nat) : Bool := posted && 200 ≤ letterHeight

/-- Sec. 5(1): no "freight other than the personal luggage of the passengers
or crew or supplies and equipment necessary to serve the needs" of them. -/
def s5_1 (t : Trip) : Bool := t.cargo.all (· != .otherFreight)

/-- Sec. 5(2): no "passengers who are commuting to work". -/
def s5_2 (t : Trip) : Bool := t.passengers.all (fun p => !p.commuting)

/-- Sec. 5(3): no passengers "traveling to their final destination solely for
business or commercial purposes". -/
def s5_3 (t : Trip) : Bool := t.passengers.all (fun p => !(p.businessPurpose && !p.otherPurpose))

/-- Sec. 5: the operator complies. -/
def s5 (t : Trip) : Bool := s5_1 t && s5_2 t && s5_3 t

/-- Sec. 2(a): the operator "is certified ... and maintains insurance in the
minimum amount required under Section 1(b)".
**A choice:** "maintains" is tested at the time of the injury or damages, the
time (c)(2)(A) names. Under that reading (c)(2)(A) repeats this condition
(`c2A_adds_nothing`). -/
def s2a (o : Occurrence) : Bool := o.operatorCertified && fiveMillion ≤ o.insuranceAtTime

/-- Sec. 2(b): the cap "applies to the person certified as an operator ..., the
owner of equipment ..., the owner of track ..., and the host carrier". -/
def s2b (r : Role) : Bool := r != .other

/-- Sec. 2(c)(1): "the injury or damages result from intentional, malicious, or
grossly negligent conduct".
**A choice:** read as written, with no actor named, so another person's
conduct also counts. -/
def s2c1 (o : Occurrence) : Bool := o.culpableByDefendant || o.culpableByOther

/-- Sec. 2(c)(2)(A): the operator "failed to maintain insurance as required under Section 1(b)" -/
def s2c2A (o : Occurrence) : Bool := o.insuranceAtTime < fiveMillion

/-- Sec. 2(c)(2)(B): the operator "failed to comply with Section 5" -/
def s2c2B (o : Occurrence) : Bool := !s5 o.trip

/-- Sec. 2(c): the cap "does not apply". -/
def s2c (o : Occurrence) : Bool := s2c1 o || s2c2A o || s2c2B o

/-- The cap applies to this defendant for this occurrence. -/
def capApplies (o : Occurrence) : Bool := s2a o && s2b o.role && !s2c o

/-- What this defendant is liable for: "not liable for injury or damages over
$5,000,000 resulting from a single occurrence" when the cap applies.
**A choice:** the cap is applied to each covered defendant separately, as
2(b) lists them one by one; see `caps_can_differ`. -/
def recovery (o : Occurrence) : Nat :=
  if capApplies o then min o.damages fiveMillion else o.damages

/-- Total from several defendants of one occurrence, each capped separately. -/
def totalSeparate (os : List Occurrence) : Nat := (os.map recovery).foldl (· + ·) 0

/-- The other reading: one $5,000,000 shared by the defendants, for a list
in which the cap applies to every one of them. -/
def totalShared (os : List Occurrence) : Nat :=
  min ((os.map (·.damages)).foldl (· + ·) 0) fiveMillion

/-! ## 3. Statements and proofs -/

/-- The sections this file reads. -/
def cites : List (Code × String) := [(.CV, "9030")]

-- Executable check, not a kernel proof: every section cited above is in the corpus.
#guard citesExist cites

/-- **The cap bites only when every condition holds.** A defendant recovers
less than the full damages exactly when the operator is certified and insured,
the defendant is one 2(b) names, no 2(c) exception applies, and the damages
exceed $5,000,000. -/
theorem recovery_lt_damages_iff (o : Occurrence) :
    recovery o < o.damages ↔ capApplies o = true ∧ fiveMillion < o.damages := by
  unfold recovery
  cases capApplies o <;> simp <;> omega

/-- Recovery never exceeds the damages. -/
theorem recovery_le_damages (o : Occurrence) : recovery o ≤ o.damages := by
  unfold recovery; split <;> simp [Nat.min_le_left]

/-- When the cap applies, recovery is at most $5,000,000. -/
theorem recovery_le_cap (o : Occurrence) (h : capApplies o = true) :
    recovery o ≤ fiveMillion := by
  simp [recovery, h, Nat.min_le_right]

/-- The capped amount is monotone: more damages never mean less recovery, all else equal. -/
theorem recovery_monotone (o : Occurrence) (d₁ d₂ : Nat) (h : d₁ ≤ d₂) :
    recovery { o with damages := d₁ } ≤ recovery { o with damages := d₂ } := by
  have same : ∀ d, capApplies { o with damages := d } = capApplies o := fun _ => rfl
  simp only [recovery, same]
  cases capApplies o <;> simp <;> omega

/-- Under the reading of 2(a) taken here, the exception in 2(c)(2)(A) never
changes the outcome: an operator under $5,000,000 at the time already fails
2(a). It would matter only if "maintains" in 2(a) were tested at another time. -/
theorem c2A_adds_nothing (o : Occurrence) :
    capApplies o = (s2a o && s2b o.role && !(s2c1 o || s2c2B o)) := by
  simp only [capApplies, s2a, s2c, s2c2A]
  cases o.operatorCertified <;> cases o.role <;> cases s2c1 o <;> cases s2c2B o <;>
    simp [s2b] <;> omega

/-- Exactly $5,000,000 of insurance meets Sec. 1(b); one cent less does not. -/
theorem five_million_exactly :
    s1b { insuranceEvidence := 5_000_000_00 } = true ∧
    s1b { insuranceEvidence := 4_999_999_99 } = false := by
  simp [s1b, fiveMillion]

/-- **Sec. 1(c) reaches owners Sec. 3(1) does not require to be named.** An
applicant whose 5 percent owner runs an interstate scheduled passenger service
is barred by 1(c), though an application that leaves that owner out is
complete under Sec. 3. -/
theorem small_owner_bars_but_need_not_be_listed :
    ∃ a : Application, s3 a = true ∧ s1cBarred a = true ∧ certifies a = false :=
  ⟨{ tourismOrPublicService := true, promotesTourism := true,
     insuranceEvidence := 5_000_000_00, texasBaseAddress := true, operationsPlan := true,
     owners := [{ interestBp := 500, interstateService := true }] },
   by simp [s3, s3_1, s3_2, s3_3, s3_4, s1cBarred, certifies, fiveMillion]⟩

/-- An owner of exactly 10 percent must be named; 9.99 percent need not. Sec. 3(1). -/
theorem ten_percent_line :
    s3_1 { owners := [{ interestBp := 1000 }] } = false ∧
    s3_1 { owners := [{ interestBp := 999 }] } = true := by decide

/-- **Sec. 1(a)'s "shall" and 1(b)'s "may not" meet.** An applicant with both
(a) findings but no insurance is one (a) says the comptroller "shall certify"
and (b) says the comptroller "may not certify". (b) is written as a limit on
certification "under Subsection (a)", so it governs; `certifies` follows it. -/
theorem shall_meets_may_not :
    ∃ a : Application, s1aShall a = true ∧ s1b a = false ∧ certifies a = false :=
  ⟨{ tourismOrPublicService := true, promotesTourism := true }, by decide⟩

/-- Sec. 1 is silent on an incomplete application: an applicant can meet every
test of Sec. 1 while its application lacks a Sec. 3 item (here, a Texas base
address). `certifies` refuses it; that is the choice recorded below. -/
theorem sec1_met_sec3_not :
    ∃ a : Application, (s1aShall a && s1b a && !s1cBarred a) = true ∧ s3 a = false :=
  ⟨{ tourismOrPublicService := true, promotesTourism := true,
     insuranceEvidence := 5_000_000_00, operationsPlan := true },
   by simp [s1aShall, s1a1, s1a2, s1b, s1cBarred, s3, s3_1, s3_2, fiveMillion]⟩

/-- **5(2) and 5(3) are drawn differently.** A passenger travelling for
business and for pleasure is allowed (5(3) bars only travel "solely" for
business); a commuter is barred whatever else the trip is for. -/
theorem solely_only_in_5_3 :
    s5_3 { passengers := [{ businessPurpose := true, otherPurpose := true }] } = true ∧
    s5_2 { passengers := [{ commuting := true, otherPurpose := true }] } = false := by decide

/-- **The Sec. 4 statement is not true in every case.** Sec. 4 requires every
certified operator to tell passengers it "IS NOT LIABLE ... IN EXCESS OF
$5,000,000", but under 2(c) a certified, insured operator can be liable for
more: here, $8,000,000 when the operator's own gross negligence caused the
injury. This does not depend on any choice made in this file. -/
theorem notice_can_overstate :
    ∃ o : Occurrence, o.role = .operator ∧ o.operatorCertified = true ∧
      fiveMillion ≤ o.insuranceAtTime ∧ fiveMillion < recovery o :=
  ⟨{ role := .operator, operatorCertified := true, insuranceAtTime := 5_000_000_00,
     culpableByDefendant := true, damages := 8_000_000_00 },
   by simp [recovery, capApplies, s2a, s2b, s2c, s2c1, fiveMillion]⟩

/-- **The text does not say whether the cap is per defendant or shared.**
A $10,000,000 loss from one occurrence, for which a certified, insured
operator and the track owner are each liable for $5,000,000: capped
separately, $10,000,000 is recovered; sharing one cap, $5,000,000. -/
theorem caps_can_differ :
    ∃ os : List Occurrence, totalSeparate os = 10_000_000_00 ∧ totalShared os = 5_000_000_00 :=
  ⟨[{ role := .operator, operatorCertified := true, insuranceAtTime := 5_000_000_00,
      damages := 5_000_000_00 },
    { role := .trackOwner, operatorCertified := true, insuranceAtTime := 5_000_000_00,
      damages := 5_000_000_00 }],
   by simp [totalSeparate, totalShared, recovery, capApplies, s2a, s2b, s2c, s2c1,
     s2c2A, s2c2B, s5, s5_1, s5_2, s5_3, fiveMillion]⟩

/-! ### Worked cases -/

/-- A certified, insured operator; a passenger train carrying only luggage. -/
def baseCase : Occurrence :=
  { role := .operator, operatorCertified := true, insuranceAtTime := 5_000_000_00,
    trip := { cargo := [.luggage, .supplies], passengers := [{}] },
    damages := 12_000_000_00 }

-- $12,000,000 of damages: the operator pays $5,000,000.
example : recovery baseCase = 5_000_000_00 := by
  simp [baseCase, recovery, capApplies, s2a, s2b, s2c, s2c1, s2c2A, s2c2B, s5, s5_1, s5_2,
    s5_3, fiveMillion]
-- The host carrier has the same cap.
example : recovery { baseCase with role := .hostCarrier } = 5_000_000_00 := by
  simp [baseCase, recovery, capApplies, s2a, s2b, s2c, s2c1, s2c2A, s2c2B, s5, s5_1, s5_2,
    s5_3, fiveMillion]
-- A manufacturer of the cars is not named in 2(b): full damages.
example : recovery { baseCase with role := .other } = 12_000_000_00 := by
  simp [baseCase, recovery, capApplies, s2b]
-- One pallet of other freight on board loses the cap under 2(c)(2)(B).
example : recovery { baseCase with trip := { cargo := [.otherFreight] } } = 12_000_000_00 := by
  simp [baseCase, recovery, capApplies, s2c, s2c2B, s5, s5_1]
-- Grossly negligent conduct of the track owner: no cap for the operator either.
example : recovery { baseCase with culpableByOther := true } = 12_000_000_00 := by
  simp [baseCase, recovery, capApplies, s2c, s2c1]
-- Insurance lapsed to $4,000,000 at the time: no cap.
example : recovery { baseCase with insuranceAtTime := 4_000_000_00 } = 12_000_000_00 := by
  simp [baseCase, recovery, capApplies, s2a, fiveMillion]
-- Notice compliance is not a condition of the cap: Sec. 2 does not mention Sec. 4.
-- A ticket in 10-point type fails 4(1); a 2-inch sign meets 4(2).
example : s4_1 true false = false ∧ s4_2 true 200 = true := by decide

/-! ### Questions for case law

Each answer above that needed a choice, written as a question the courts
settle. Proved by `sorry` on purpose: see `OpenQuestion` in `TxLaw.Rules.Core`. -/

namespace CaseLaw

/-- `certifies` requires the Sec. 1(a) findings (`shall_meets_may_not`). -/
def certifyIfExhaustive : OpenQuestion where
  sections := [(.CV, "9030")]
  question := "Art. 9030 Sec. 1(a) says the comptroller 'shall certify' if the train is \
    primarily for tourism or public service and promotes Texas tourism. May the comptroller \
    certify an applicant without those findings, or is the 'if' exhaustive?"
  assumed := "Exhaustive: no certification without both findings (`certifies`, `s1aShall`)."

/-- `certifies` requires a complete Sec. 3 application (`sec1_met_sec3_not`). -/
def incompleteApplication : OpenQuestion where
  sections := [(.CV, "9030")]
  question := "Art. 9030 Sec. 3 says what an application 'must include' but Sec. 1 does not \
    make that a condition of certification. Must the comptroller refuse an applicant that \
    meets Sec. 1 but whose application lacks a Sec. 3 item?"
  assumed := "Yes: `certifies` requires `s3`."

/-- `s2c1` counts anyone's culpable conduct (the track-owner worked case). -/
def whoseConduct : OpenQuestion where
  sections := [(.CV, "9030")]
  question := "Art. 9030 Sec. 2(c)(1) lifts the cap when the injury results from \
    'intentional, malicious, or grossly negligent conduct' without naming whose. Does the \
    conduct of a third person, or of another defendant, lift the cap for every defendant?"
  assumed := "Yes, read as written: `s2c1` counts the defendant's or anyone else's conduct."

/-- `s2a` tests insurance at the time of injury (`c2A_adds_nothing`). -/
def maintainsWhen : OpenQuestion where
  sections := [(.CV, "9030")]
  question := "Art. 9030 Sec. 2(a) gives the cap to an operator that 'maintains' the \
    Sec. 1(b) insurance, without saying when; Sec. 2(c)(2)(A) looks to 'the time of the \
    injury or damages'. Is 2(a) tested at that same time?"
  assumed := "Yes: `s2a` uses insurance at the time of the injury, so 2(c)(2)(A) repeats it."

/-- `recovery` caps each defendant separately (`caps_can_differ`). -/
def capPerDefendant : OpenQuestion where
  sections := [(.CV, "9030")]
  question := "Art. 9030 Sec. 2(b) applies the $5,000,000 limit to the operator, the \
    equipment owner, the track owner and the host carrier. Is it $5,000,000 for each, or one \
    $5,000,000 for the occurrence shared among them?"
  assumed := "For each: `recovery` and `totalSeparate`, not `totalShared`."

theorem certifyIfExhaustive_settled : Settled certifyIfExhaustive := sorry
theorem incompleteApplication_settled : Settled incompleteApplication := sorry
theorem whoseConduct_settled : Settled whoseConduct := sorry
theorem maintainsWhen_settled : Settled maintainsWhen := sorry
theorem capPerDefendant_settled : Settled capPerDefendant := sorry

end CaseLaw

end TxLaw.Rules.CV.ExcursionTrainLiability
