import TxLaw.Rules.Core

/-!
# Tax Code §§ 25.25, 41.41, 42.01, 42.08, 42.09, 42.21: correcting the appraisal roll and judicial review

Written from the official text as downloaded (current through the 89th
Legislature, 2025): the facts asked about, the text clause by clause, what follows.

**Modelled.** § 25.25(a)–(p): the corrections the chief appraiser may make, the
motions to the appraisal review board, their deadlines and bars, the
late-correction penalty, the hearing dates and notices, the suit to compel, and
the payment rule of § 25.26(b) and (d) that § 25.25(e) imports, with the
determination of compliance and 30-day cure that § 25.26(d) takes from
§ 41.4115(d). § 41.41: what
may be protested. § 42.01: what the owner may appeal and what the court then
decides. § 42.08: what must be paid during an appeal, forfeiture, excuse and
cure. § 42.09: exclusive remedies and the two affirmative defenses. § 42.21:
the petition for review (deadline, defendant, later years, service,
amendment, joinder, jurisdiction).

**Versions.** § 41.41(a) is printed twice: the text in force until January 1,
2027 has paragraph (4-a), the circuit breaker; the text in force from that day
does not. Both are modelled, chosen by the day (`hasCircuitBreakerGround`;
(4-a) began January 1, 2024). § 42.08(c)'s reference to the later split-payment
date of § 31.03(a-1) was added effective January 1, 2026 (`firstHalfBefore`).
The source lines record 2025 changes to § 41.41 without saying which words;
(d) is modelled as it reads now. No other earlier text is modelled. Older
opinions quote earlier wording (§ 25.25(c) once ran "before the end of five
years after January 1 of the tax year"; § 42.21(a) once gave 45 days): do not
use this file for a motion or appeal that wording governs.

**Deadlines.** "Within N days" and "not later than" include the day named;
"before" is strictly earlier. § 1.06 (a last day on a weekend or legal holiday,
or for a tax payment a day the collector's office is closed) is applied by
`lastDay`; `closed` marks the holidays and closures. Delinquency dates are
taken as given (§§ 31.02–31.04; see `TX.DelinquentTaxPenalty`), as is the
date under § 42.42(c).

**Not modelled.** § 25.25(m) (hearings follow Chapter 41, Subchapter C) and the
conduct of hearings; the lien and collection sentences of § 25.25(d-1) and the
rounding of its penalty (fractions of a cent are dropped); the notice deadlines
of § 41.44 (see `TX.PropertyTaxProtestDeadline`); the protest payment rule of
§ 41.4115 except its (d) as § 25.26(d) borrows it; § 25.26(a) and (c); appeals by the chief appraiser, a county or a
taxing unit except as § 42.21(b) names their defendants; the last sentence of
§ 42.21(b) (the district may hire counsel to have the board dismissed) and of
(d) (citation as in civil suits); § 1.08 (timely mailing); venue, scope of
review, remedies and fees (§§ 42.22–42.29). What is "erroneous", "in dispute",
"substantial compliance", "good cause" and the like stay findings. This is a
reading aid, not legal advice.
-/

namespace TxLaw.Rules.TX.RollCorrectionAndJudicialReview

/-! ## 1. Days -/

/-- § 1.06: the last day for an act whose last day is `d`. When `d` is "a
Saturday, Sunday, or legal state or national holiday" (or, for a tax payment,
the collector's office is closed), the next regular business day. -/
def lastDay (closed : Holidays) (d : Day) : Day :=
  d.rollPast fun x => isWeekend x || closed x

/-- "Before" day `d`: the last day is the day before, carried forward by § 1.06.
**A choice:** § 1.06 reaches an act that must be done before a day; see
`CaseLaw.beforeDeadlinesRoll`. -/
def lastDayBefore (closed : Holidays) (d : Day) : Day := lastDay closed (d.minus 1)

-- January 31, 2027 is a Sunday: "before February 1" reaches Monday the 1st.
#guard lastDayBefore noHolidays (date 2027 2 1) == date 2027 2 1
#guard lastDay noHolidays (date 2027 3 3) == date 2027 3 3

/-- § 1.06 never shortens a period. -/
theorem le_lastDay (closed : Holidays) (d : Day) : d ≤ lastDay closed d :=
  Day.le_rollPast _ _ _

/-! ## 2. § 25.25: correcting the appraisal roll -/

/-! ### (a) -/

/-- What is invoked to change the roll. -/
inductive Authority where
  | chapter41 | chapter42 | section2525 | other
  deriving DecidableEq, Repr

/-- (a): "Except as provided by Chapters 41 and 42 of this code and by this
section, the appraisal roll may not be changed." -/
def s2525_a (a : Authority) : Bool := a != .other

#guard s2525_a .chapter42 && !s2525_a .other

/-! ### (b): the chief appraiser's corrections -/

/-- The exemption whose denial or cancellation is to be corrected. -/
inductive Exemption where
  /-- A § 11.13 exemption other than (q). -/
  | s11_13
  | s11_13q
  | s11_131
  | s11_22
  | other
  deriving DecidableEq, Repr

/-- What the chief appraiser corrects under (b). -/
inductive BError where
  | nameOrAddress
  /-- "a determination of ownership" -/
  | ownership
  /-- "a description of property" -/
  | description
  | multipleAppraisals
  /-- "an erroneous denial or cancellation" of an exemption; `age` in completed years. -/
  | exemptionDenial (e : Exemption) (disabled : Bool) (age : Nat)
  /-- "a clerical error or other inaccuracy"; whether board rule prescribes it. -/
  | clericalOrOther (prescribedByBoardRule : Bool)
  /-- A disagreement with the appraised value itself: not in (b)'s list. -/
  | appraisedValue
  deriving DecidableEq, Repr

structure BChange where
  error : BError
  /-- The tax liability attached to the property before the change. -/
  liabilityBefore : Cents := 0
  /-- The tax liability attached to the property after it. It is the property's,
  not any one person's bill (`CaseLaw.bLiabilityIsThePropertys_ruling`). -/
  liabilityAfter : Cents := 0
  deriving DecidableEq, Repr

/-- "that does not increase the amount of tax liability". -/
def noIncrease (c : BChange) : Bool := decide (c.liabilityAfter ≤ c.liabilityBefore)

/-- The items of (b) apart from the limit on increases. -/
def bListed : BError → Bool
  | .nameOrAddress | .ownership | .description | .multipleAppraisals => true
  | .exemptionDenial e disabled age =>
    match e with
    -- "any exemption authorized by Section 11.13 if the applicant or recipient
    -- is disabled or is 65 or older"
    | .s11_13 => disabled || isElderly age
    -- "or an exemption authorized by Section 11.13(q), 11.131, or 11.22"
    | .s11_13q | .s11_131 | .s11_22 => true
    | .other => false
  | .clericalOrOther byRule => byRule
  | .appraisedValue => false

/-- (b): "The chief appraiser may change the appraisal roll at any time to
correct ..." **A choice:** "that does not increase the amount of tax
liability" limits only the last item, "a clerical error or other inaccuracy as
prescribed by board rule", and the board rule must reach a clerical error too;
see `CaseLaw.bRestrictionReach`. -/
def s2525_b (c : BChange) : Bool :=
  bListed c.error &&
    match c.error with
    | .clericalOrOther _ => noIncrease c
    | _ => true

/-- The other reading: the limit qualifies every item of the series. -/
def s2525_bBroad (c : BChange) : Bool := bListed c.error && noIncrease c

#guard s2525_b { error := .exemptionDenial .s11_13 false 65 }
#guard !s2525_b { error := .exemptionDenial .s11_13 false 64 }
#guard s2525_b { error := .exemptionDenial .s11_13 true 40 }
#guard s2525_b { error := .exemptionDenial .s11_13q false 55 }
#guard s2525_b { error := .clericalOrOther true, liabilityBefore := 500_00, liabilityAfter := 500_00 }
#guard !s2525_b { error := .clericalOrOther true, liabilityBefore := 500_00, liabilityAfter := 500_01 }
#guard !s2525_b { error := .appraisedValue }

/-- (b), second sentence: a report covers "each change made under this
subsection that decreases the tax liability of the owner of the property". -/
def b_mustReport (ownerTaxBefore ownerTaxAfter : Cents) : Bool :=
  decide (ownerTaxAfter < ownerTaxBefore)

/-- The written report of (b). -/
structure Report where
  /-- Day submitted to the appraisal review board. -/
  toBoard : Day
  /-- Day submitted to the district's board of directors. -/
  toDirectors : Day
  /-- (b)(1) -/
  describesEachProperty : Bool
  /-- (b)(2) -/
  namesEachOwner : Bool
  deriving DecidableEq, Repr

/-- "Before the 10th day after the end of each calendar quarter, the chief
appraiser shall submit to" both boards a report with (1) and (2). -/
def b_reportSufficient (closed : Holidays) (quarterEnd : Day) (r : Report) : Bool :=
  let last := lastDayBefore closed (quarterEnd.plus 10)
  decide (r.toBoard ≤ last) && decide (r.toDirectors ≤ last)
    && r.describesEachProperty && r.namesEachOwner

#guard b_mustReport 100_00 99_99 && !b_mustReport 100_00 100_00
-- Quarter ends March 31, 2027: April 9 (Friday) is the last day; April 12 is late.
#guard b_reportSufficient noHolidays (date 2027 3 31) ⟨date 2027 4 9, date 2027 4 9, true, true⟩
#guard !b_reportSufficient noHolidays (date 2027 3 31) ⟨date 2027 4 12, date 2027 4 9, true, true⟩

/-! ### (c): the five preceding years -/

/-- Who moves or sues. -/
inductive Movant where
  | propertyOwner | chiefAppraiser | taxingUnit
  deriving DecidableEq, Repr

/-- (c), (c-1) and (d): "on motion of the chief appraiser or of a property owner";
"a property owner or the chief appraiser may file a motion". -/
def mayMove (who : Movant) : Bool := who != .taxingUnit

#guard mayMove .chiefAppraiser && !mayMove .taxingUnit

/-- The words of § 1.04(18), "Clerical error". -/
structure Mistake where
  /-- (A): from "writing, copying, transcribing, entering or retrieving computer
  data, computing, or calculating". -/
  mechanical : Bool := false
  /-- (B): "prevents an appraisal roll or a tax roll from accurately reflecting a
  finding or determination". -/
  preventsReflection : Bool := false
  /-- "results from a mistake in judgment or reasoning in the making of the
  finding or determination". -/
  judgment : Bool := false
  deriving DecidableEq, Repr

/-- § 1.04(18). -/
def isClericalError (m : Mistake) : Bool :=
  (m.mechanical || m.preventsReflection) && !m.judgment

#guard isClericalError { mechanical := true } && !isClericalError { mechanical := true, judgment := true }

/-- What a (c) motion seeks to correct. -/
inductive CError where
  /-- (c)(1): "clerical errors that affect a property owner's liability for a tax
  imposed in that tax year". -/
  | clerical (m : Mistake) (affectsLiability : Bool)
  /-- (c)(2) -/
  | multipleAppraisals
  /-- (c)(3): "property that does not exist in the form or at the location
  described in the appraisal roll". -/
  | notInFormOrLocation
  /-- (c)(4): "shown as owned by a person who did not own the property on January 1
  of that tax year". -/
  | wrongOwnerOnJan1
  /-- Anything else, such as a judgment of value. -/
  | other
  deriving DecidableEq, Repr

def cGround : CError → Bool
  | .clerical m affects => isClericalError m && affects
  | .multipleAppraisals | .notInFormOrLocation | .wrongOwnerOnJan1 => true
  | .other => false

/-- "for any of the five preceding years". **A choice:** the years before the
calendar year in which the motion is filed, so not that year itself; see
`CaseLaw.cReachesCurrentYear`. -/
def withinFivePreceding (motionYear taxYear : Nat) : Bool :=
  decide (taxYear < motionYear) && decide (motionYear ≤ taxYear + 5)

/-- (c): on motion of the chief appraiser or a property owner. -/
def s2525_c (motionYear taxYear : Nat) (e : CError) : Bool :=
  withinFivePreceding motionYear taxYear && cGround e

#guard s2525_c 2027 2022 .multipleAppraisals && !s2525_c 2027 2021 .multipleAppraisals
#guard !s2525_c 2027 2027 .wrongOwnerOnJan1
#guard !s2525_c 2027 2026 (.clerical { mechanical := true } false)
#guard !s2525_c 2027 2026 .other

/-! ### (c-1) and (d-1)(1): the bars -/

/-- A Chapter 41 protest of the property for the tax year. -/
structure Protest where
  /-- "a protest brought by the property owner under Chapter 41". -/
  broughtByOwner : Bool := false
  /-- "a hearing on the protest was conducted in which the owner offered evidence
  or argument". -/
  ownerOfferedAtHearing : Bool := false
  /-- "the appraisal review board made a determination of the protest on the merits". -/
  decidedOnMerits : Bool := false
  deriving DecidableEq, Repr

/-- All three parts are needed. (c-1)(2), (d-1)(1). -/
def Protest.bars (p : Protest) : Bool :=
  p.broughtByOwner && p.ownerOfferedAtHearing && p.decidedOnMerits

#guard ({ broughtByOwner := true, ownerOfferedAtHearing := true, decidedOnMerits := true } : Protest).bars
#guard !({ broughtByOwner := true, decidedOnMerits := true } : Protest).bars

/-- What became of an earlier § 25.25 motion by the owner on the property. -/
inductive PriorMotion where
  | none
  /-- "the chief appraiser and the owner agreed to the correction". -/
  | agreed
  /-- "the appraisal review board determined the motion". -/
  | determined
  /-- The board determined the owner forfeited for failing to prepay. -/
  | forfeitureDetermined
  /-- Withdrawn, pending or otherwise none of the three. -/
  | unresolved
  deriving DecidableEq, Repr

structure C1Motion where
  motionYear : Nat
  taxYear : Nat
  /-- The owner's property is tangible personal property. -/
  tangiblePersonalProperty : Bool
  /-- The inaccuracy in value results from "an error or omission in a rendition
  statement or property report filed under Chapter 22 for the applicable tax year". -/
  fromRenditionError : Bool
  /-- (c-1)(1): filed timely under § 22.23. -/
  renditionTimely : Bool := true
  /-- (c-1)(1): "was assessed a penalty under Section 22.28". -/
  penalty2228 : Bool := false
  /-- (c-1)(2) -/
  protest : Protest := {}
  /-- (c-1)(3) -/
  prior : PriorMotion := .none
  /-- (c-1)(4): value "established as a result of a written agreement". -/
  writtenAgreement : Bool := false
  deriving DecidableEq, Repr

/-- "for the current tax year and for either of the two preceding tax years". -/
def currentOrTwoPreceding (motionYear taxYear : Nat) : Bool :=
  decide (taxYear ≤ motionYear) && decide (motionYear ≤ taxYear + 2)

/-- (c-1)(3) -/
def c1_priorBars : PriorMotion → Bool
  | .agreed | .determined | .forfeitureDetermined => true
  | .none | .unresolved => false

/-- (c-1), with its four bars. (1) needs both the late filing and the penalty. -/
def s2525_c1 (m : C1Motion) : Bool :=
  currentOrTwoPreceding m.motionYear m.taxYear
    && m.tangiblePersonalProperty && m.fromRenditionError
    && !(!m.renditionTimely && m.penalty2228)
    && !m.protest.bars
    && !c1_priorBars m.prior
    && !m.writtenAgreement

def rendition : C1Motion :=
  { motionYear := 2027, taxYear := 2025, tangiblePersonalProperty := true, fromRenditionError := true }

#guard s2525_c1 rendition && !s2525_c1 { rendition with taxYear := 2024 }
#guard s2525_c1 { rendition with renditionTimely := false }
#guard !s2525_c1 { rendition with renditionTimely := false, penalty2228 := true }
#guard !s2525_c1 { rendition with prior := .agreed }
#guard s2525_c1 { rendition with prior := .unresolved }

/-! ### (d) and (d-1): a value too high -/

structure DMotion where
  filed : Day
  /-- The day the taxes become delinquent. -/
  delinquency : Day
  /-- The appraised value on the roll. -/
  appraised : Cents
  /-- The correct appraised value. -/
  correct : Cents
  /-- "qualifies as the owner's residence homestead under Section 11.13". -/
  residenceHomestead : Bool := false
  protest : Protest := {}
  writtenAgreement : Bool := false
  deriving DecidableEq, Repr

/-- (d)(1)–(2): the appraised value "exceeds by more than" one-fourth (residence
homestead) or one-third (other property) "the correct appraised value". -/
def d_exceedsEnough (m : DMotion) : Bool :=
  if m.residenceHomestead then decide (5 * m.correct < 4 * m.appraised)
  else decide (4 * m.correct < 3 * m.appraised)

/-- (d-1)(1)–(2): "The roll may not be changed under Subsection (d) if". -/
def d1_barred (m : DMotion) : Bool := m.protest.bars || m.writtenAgreement

/-- (d), filed "prior to the date the taxes become delinquent". -/
def s2525_d (closed : Holidays) (m : DMotion) : Bool :=
  decide (m.filed ≤ lastDayBefore closed m.delinquency) && d_exceedsEnough m && !d1_barred m

/-- (d-1): "a late-correction penalty equal to 10 percent of the amount of taxes
as calculated on the basis of the corrected appraised value", to each affected
taxing unit, whoever filed the motion. -/
def d1_penalty (taxesOnCorrectedValue : Cents) : Cents := taxesOnCorrectedValue / 10

def overvalued : DMotion :=
  { filed := date 2027 1 15, delinquency := date 2027 2 1, appraised := 125_000_00,
    correct := 100_000_00, residenceHomestead := true }

-- Exactly one-fourth over is not "more than"; one cent more is.
#guard !s2525_d noHolidays overvalued
#guard s2525_d noHolidays { overvalued with appraised := 125_000_01 }
-- Not a homestead: one-third is needed.
#guard !s2525_d noHolidays { overvalued with appraised := 133_000_00, residenceHomestead := false }
#guard s2525_d noHolidays { overvalued with appraised := 134_000_00, residenceHomestead := false }
#guard !s2525_d noHolidays { overvalued with appraised := 150_000_00, filed := date 2027 2 2 }
#guard d1_penalty 2_000_00 == 200_00

/-! ### (e): hearing, notice and prepayment -/

/-- Which motion is before the board. -/
inductive Motion where
  | c | c1 | d | jointH
  deriving DecidableEq, Repr

/-- (e), first sentence: if the chief appraiser and owner "do not agree to the
correction before the 15th day after the date the motion is filed", a party
bringing a (c), (c-1) or (d) motion "is entitled on request to a hearing". The
15 days are a waiting period, not a last day for an act. -/
def e_entitledToHearing (motion : Motion) (filed : Day) (agreed : Option Day) (requested : Bool) :
    Bool :=
  motion != .jointH && requested && !agreed.any (fun a => decide (a < filed.plus 15))

#guard e_entitledToHearing .d (date 2027 1 1) none true
#guard !e_entitledToHearing .d (date 2027 1 1) (some (date 2027 1 15)) true
#guard e_entitledToHearing .d (date 2027 1 1) (some (date 2027 1 16)) true
#guard !e_entitledToHearing .c (date 2027 1 1) none false

/-- (e): "A party bringing a motion under this section must describe the error
or errors that the motion is seeking to correct." -/
def e_motionSufficient (describesErrors : Bool) : Bool := describesErrors

#guard !e_motionSufficient false

/-- (e): the last day for the hearing. A request "on or after January 1 but
before September 1": the 90th day after the board approves that year's records
(§ 41.12). On or after September 1: the 90th day after the request. Either 90th
day is carried past a weekend or holiday by § 1.06. -/
def e_hearingBy (closed : Holidays) (requested approved : Day) : Day :=
  lastDay closed
    (if requested < date requested.ymd.1 9 1 then approved.plus 90 else requested.plus 90)

#guard e_hearingBy noHolidays (date 2027 8 31) (date 2027 7 20) == date 2027 10 18
#guard e_hearingBy noHolidays (date 2027 9 1) (date 2027 7 20) == date 2027 11 30
-- The 90th day after October 4, 2027 is Sunday, January 2, 2028.
#guard e_hearingBy noHolidays (date 2027 10 4) (date 2027 7 20) == date 2028 1 3

/-- Who is at a § 25.25(e) hearing. -/
inductive Party where
  | chiefAppraiser | propertyOwner
  /-- A taxing unit in which the property is located; notice goes to the
  presiding officer of its governing body. -/
  | taxingUnit
  | other
  deriving DecidableEq, Repr

/-- (e): these three "are entitled to present evidence and argument at the
hearing and to receive written notice of the board's determination", and get
written notice of the hearing. -/
def e_isParticipant (p : Party) : Bool := p != .other

#guard e_isParticipant .taxingUnit && !e_isParticipant .other

/-- Where the owner puts the owner's case. -/
inductive Slot where
  | before | after | between
  deriving DecidableEq, Repr

/-- (e): the property owner may elect to present "before, after, or between the
cases presented by the chief appraiser and each taxing unit". -/
def e_mayElectSlot (p : Party) (_ : Slot) : Bool := p == .propertyOwner

#guard e_mayElectSlot .propertyOwner .between && !e_mayElectSlot .taxingUnit .before

/-- (e): "Not later than 15 days before the date of the hearing, the board shall
deliver written notice". -/
def e_noticeTimely (closed : Holidays) (delivered hearing : Day) : Bool :=
  decide (delivered ≤ lastDay closed (hearing.minus 15))

#guard e_noticeTimely noHolidays (date 2027 6 1) (date 2027 6 16)
#guard !e_noticeTimely noHolidays (date 2027 6 2) (date 2027 6 16)

/-- A payment of taxes on the property. -/
structure Payment where
  amount : Cents
  day : Day
  deriving DecidableEq, Repr

/-- What was paid by the end of day `last`. -/
def paidBy (last : Day) (ps : List Payment) : Cents :=
  ((ps.filter fun p => decide (p.day ≤ last)).map (·.amount)).sum

#guard paidBy (date 2027 2 1) [⟨300, date 2027 1 5⟩, ⟨200, date 2027 2 1⟩, ⟨100, date 2027 2 2⟩] == 500

/-- The facts of an excuse for inability to pay. §§ 25.26(d), 42.08(d). -/
structure Inability where
  /-- "After filing an oath of inability to pay the taxes at issue". -/
  oathFiled : Bool := false
  noticeAndHearing : Bool := false
  /-- A finding that prepayment "would constitute an unreasonable restraint" on
  access to the board or the courts. -/
  unreasonableRestraint : Bool := false
  /-- The board or court did excuse the payment ("may be excused"). -/
  excusedByTribunal : Bool := false
  deriving DecidableEq, Repr

def Inability.excused (i : Inability) : Bool :=
  i.oathFiled && i.noticeAndHearing && i.unreasonableRestraint && i.excusedByTribunal

#guard ({ oathFiled := true, noticeAndHearing := true, unreasonableRestraint := true,
          excusedByTribunal := true } : Inability).excused
#guard !({ noticeAndHearing := true, unreasonableRestraint := true, excusedByTribunal := true } :
          Inability).excused

/-- What a determination of compliance finds. §§ 41.4115(d) and 42.08(d) use the
same three answers. -/
inductive Compliance where
  | full
  /-- "substantially but not fully complied". -/
  | substantialNotFull
  | notSubstantial
  deriving DecidableEq, Repr

/-- A determination of compliance made on the motion of a party. -/
structure Determination where
  found : Compliance
  /-- Day of the determination. -/
  day : Day
  /-- Day the owner "fully complies with" it; `none` if the owner does not. -/
  cured : Option Day := none
  deriving DecidableEq, Repr

/-- § 41.4115(d), which § 25.26(d) applies to motions "in the same manner and by
the same procedure": is the motion dismissed? Not substantially complied: "shall
dismiss". "substantially but not fully": dismissed "unless the property owner
fully complies with the board's determination within 30 days of the
determination". -/
def s41_4115_d_dismissed (closed : Holidays) (r : Determination) : Bool :=
  match r.found with
  | .full => false
  | .notSubstantial => true
  | .substantialNotFull => !r.cured.any (fun c => decide (c ≤ lastDay closed (r.day.plus 30)))

-- The 30th day after March 1, 2027 is Wednesday, March 31.
#guard !s41_4115_d_dismissed noHolidays ⟨.substantialNotFull, date 2027 3 1, some (date 2027 3 31)⟩
#guard s41_4115_d_dismissed noHolidays ⟨.substantialNotFull, date 2027 3 1, some (date 2027 4 1)⟩
#guard s41_4115_d_dismissed noHolidays ⟨.substantialNotFull, date 2027 3 1, none⟩
#guard s41_4115_d_dismissed noHolidays ⟨.notSubstantial, date 2027 3 1, some (date 2027 3 2)⟩

/-- (e), last sentence, with § 25.26(b) and (d): does the owner who files the
motion keep the right to a final determination of it? With no motion to determine
compliance, (b): the taxes on the undisputed portion of the taxable value were
paid before the delinquency date, or the owner is excused under (d). Once the
board has determined compliance on a party's motion (`review`), its
determination and the 30-day cure decide. -/
def e_paymentMet (closed : Holidays) (delinquency : Day) (undisputedTaxes : Cents)
    (ps : List Payment) (i : Inability) (review : Option Determination := none) : Bool :=
  match review with
  | none => decide (undisputedTaxes ≤ paidBy (lastDayBefore closed delinquency) ps) || i.excused
  | some r => !s41_4115_d_dismissed closed r

#guard e_paymentMet noHolidays (date 2027 2 1) 500 [⟨500, date 2027 2 1⟩] {}
#guard !e_paymentMet noHolidays (date 2027 2 1) 500 [⟨500, date 2027 2 2⟩] {}
-- One cent short on time, found substantial, paid within 30 days of the determination.
#guard e_paymentMet noHolidays (date 2027 2 1) 500
  [⟨499, date 2027 1 29⟩, ⟨1, date 2027 3 5⟩] {}
  (some ⟨.substantialNotFull, date 2027 2 10, some (date 2027 3 5)⟩)

/-! ### (f), (g), (g-1), (g-2) -/

/-- (f): certify each change "within five days after the date the change is entered". -/
def f_certifiedInTime (closed : Holidays) (entered certified : Day) : Bool :=
  decide (certified ≤ lastDay closed (entered.plus 5))

#guard f_certifiedInTime noHolidays (date 2027 3 1) (date 2027 3 8)  -- the 6th is a Saturday
#guard !f_certifiedInTime noHolidays (date 2027 3 1) (date 2027 3 9)

/-- (g): "Within 60 days after receiving notice of the appraisal review board's
determination of a motion" or of forfeiture, "the property owner or the chief
appraiser may file suit to compel". -/
def g_mayFileSuit (closed : Holidays) (who : Movant) (noticeReceived filed : Day) : Bool :=
  who != .taxingUnit && decide (filed ≤ lastDay closed (noticeReceived.plus 60))

/-- (g), last sentence: "A taxing unit may not be made a party". -/
def g_mayBeMadeParty (who : Movant) : Bool := who != .taxingUnit

#guard g_mayFileSuit noHolidays .chiefAppraiser (date 2027 3 2) (date 2027 5 3)  -- May 1 is a Saturday
#guard !g_mayFileSuit noHolidays .propertyOwner (date 2027 3 2) (date 2027 5 4)
#guard !g_mayFileSuit noHolidays .taxingUnit (date 2027 3 2) (date 2027 3 3)
#guard !g_mayBeMadeParty .taxingUnit

/-- A mailed notice of a hearing on compliance with the prepayment rule. -/
structure Mailing where
  collector : String
  mailed : Day
  certifiedMail : Bool
  returnReceipt : Bool
  deriving DecidableEq, Repr

/-- (g-1) and § 42.08(e): "by certified mail, return receipt requested, to the
collector for each taxing unit that imposes taxes on the property not later than
the 45th day before the date of the hearing". `collectors` are those collectors. -/
def complianceNoticeGiven (closed : Holidays) (hearing : Day) (collectors : List String)
    (mailings : List Mailing) : Bool :=
  collectors.all fun c => mailings.any fun m =>
    m.collector == c && m.certifiedMail && m.returnReceipt
      && decide (m.mailed ≤ lastDay closed (hearing.minus 45))

-- The 45th day before Thursday July 15, 2027 is Monday May 31.
#guard complianceNoticeGiven noHolidays (date 2027 7 15) ["county"]
  [⟨"county", date 2027 5 31, true, true⟩]
#guard !complianceNoticeGiven noHolidays (date 2027 7 15) ["county", "school"]
  [⟨"county", date 2027 5 31, true, true⟩]

/-- What an intervening taxing unit may litigate. -/
inductive Issue where
  | prepaymentCompliance | value | other
  deriving DecidableEq, Repr

/-- (g-2) and § 42.08(f): a taxing unit that imposes taxes on the property "may
intervene ... for the limited purpose of determining whether the property owner
has complied", "regardless of whether" its collector got the notice. -/
def mayIntervene (imposesTaxes : Bool) (on : Issue) : Bool :=
  imposesTaxes && on == .prepaymentCompliance

#guard mayIntervene true .prepaymentCompliance && !mayIntervene true .value

/-! ### (h) to (p) -/

/-- (h): on a joint motion "filed at any time prior to the date the taxes become
delinquent", the board "shall by written order correct an error that resulted in
an incorrect appraised value". No threshold and no bar is stated. **A choice:**
an error in either direction; see `CaseLaw.correctionMayRaiseValue`. -/
def s2525_h (closed : Holidays) (joint : Bool) (filed delinquency : Day)
    (appraised correct : Cents) : Bool :=
  joint && decide (filed ≤ lastDayBefore closed delinquency) && decide (appraised ≠ correct)

#guard s2525_h noHolidays true (date 2027 1 15) (date 2027 2 1) 101 100
#guard !s2525_h noHolidays false (date 2027 1 15) (date 2027 2 1) 150 100

/-- (i): a person who acquired "after January 1 of the tax year at issue" may
file any motion the January 1 owner could, "if the deadline for filing the
motion has not passed". `lastFiling` is that deadline's last day. -/
def s2525_i (taxYear : Nat) (acquired : Day) (januaryOwnerCould : Bool)
    (filed lastFiling : Day) : Bool :=
  decide (date taxYear 1 1 < acquired) && januaryOwnerCould && decide (filed ≤ lastFiling)

#guard s2525_i 2026 (date 2026 3 1) true (date 2027 1 4) (date 2027 2 1)
#guard !s2525_i 2026 (date 2026 3 1) true (date 2027 2 2) (date 2027 2 1)
#guard !s2525_i 2026 (date 2026 1 1) true (date 2027 1 4) (date 2027 2 1)

/-- (j): ownership changes while the motion is pending: "the new owner of the
property is entitled to proceed with the motion". -/
def s2525_j (motionPending isNewOwner : Bool) : Bool := motionPending && isNewOwner

#guard s2525_j true true && !s2525_j false true

/-- (k): the chief appraiser "shall" change the records "promptly" for a
detachment or annexation among school districts under Subchapter C or G of
Chapter 49, Education Code. -/
def s2525_k (underSubchapterCorG : Bool) : Bool := underSubchapterCorG

#guard s2525_k true

/-- (l): "A motion may be filed under Subsection (c) regardless of whether" the
owner protested under Chapter 41 for the tax year. Whatever the protest was
about (`CaseLaw.lAnyPriorProtest_ruling`), it is no bar. -/
def s2525_l (motionYear taxYear : Nat) (e : CError) (_priorProtest : Option Protest) : Bool :=
  s2525_c motionYear taxYear e

#guard s2525_l 2027 2025 .notInFormOrLocation
  (some { broughtByOwner := true, ownerOfferedAtHearing := true, decidedOnMerits := true })

/-- (n): after a (b) correction of multiple appraisals, a unit's refund liability
is limited to taxes for "the tax year in which the appraisal roll is changed and
the four tax years preceding that year". -/
def n_refundReaches (yearChanged taxYearPaid : Nat) : Bool :=
  decide (taxYearPaid ≤ yearChanged) && decide (yearChanged ≤ taxYearPaid + 4)

#guard n_refundReaches 2027 2023 && !n_refundReaches 2027 2022

/-- The ways a refusal might be challenged. -/
inductive RefusalRemedy where
  | boardDetermination | suitToCompel | protest | appeal
  deriving DecidableEq, Repr

/-- (o)(1)–(4): the chief appraiser's failure or refusal to change the roll
under (b) supports none of them. -/
def o_available : RefusalRemedy → Bool
  | .boardDetermination => false
  | .suitToCompel => false
  | .protest => false
  | .appeal => false

#guard !o_available .protest

/-- (p): after a boundary dispute under § 72.010(c), Local Government Code, is
resolved, correct the roll "Not later than the 45th day after the date". -/
def p_correctedInTime (closed : Holidays) (resolved corrected : Day) : Bool :=
  decide (corrected ≤ lastDay closed (resolved.plus 45))

#guard p_correctedInTime noHolidays (date 2027 3 1) (date 2027 4 15)
#guard !p_correctedInTime noHolidays (date 2027 3 1) (date 2027 4 16)

/-! ## 3. § 41.41: the right of protest -/

/-- The chief appraiser's actions about a § 11.35 disaster exemption. -/
inductive DisasterAction where
  | modifiedOrDeniedApplication
  | damageRating
  | other
  deriving DecidableEq, Repr

inductive Action where
  /-- (a)(1): determination of appraised value. -/
  | appraisedValue
  /-- (a)(1): of "appraised or market value" of Subchapter C, D, E or H land. -/
  | specialLandValue
  /-- (a)(2) -/
  | unequalAppraisal
  /-- (a)(3) -/
  | inclusionOnRecords
  /-- (a)(4): "denial to the property owner in whole or in part of a partial exemption". -/
  | partialExemptionDenial
  /-- (a)(4-a), in the text effective until January 1, 2027. -/
  | circuitBreakerDisqualification
  /-- (a)(5) -/
  | specialAppraisalDisqualification
  /-- (a)(6) -/
  | taxingUnitIdentification
  /-- (a)(7) -/
  | ownershipDetermination
  /-- (a)(8) -/
  | changeOfUse
  /-- (a)(9)(A)–(C): values of a § 11.24 structure or site, its access land, and
  the allocation between them. -/
  | historicSiteValues
  /-- A chief appraiser's action in relation to a § 11.35 exemption. -/
  | disaster (what : DisasterAction)
  /-- The chief appraiser's failure or refusal to change the roll under § 25.25(b). -/
  | refusalUnder2525b
  /-- Anything else. -/
  | other
  deriving DecidableEq, Repr

structure ActionFacts where
  action : Action
  /-- (a)(10): the action "applies to" the property owner. -/
  appliesToOwner : Bool := true
  /-- (a)(10): and "adversely affects" the owner. -/
  adverse : Bool := true
  deriving DecidableEq, Repr

/-- Whether the text in force on `d` has (a)(4-a). -/
def hasCircuitBreakerGround (d : Day) : Bool :=
  decide (date 2024 1 1 ≤ d) && decide (d < date 2027 1 1)

#guard hasCircuitBreakerGround (date 2026 12 31) && !hasCircuitBreakerGround (date 2027 1 1)

/-- (a)(1)–(9): the actions named. -/
def a_named (d : Day) : Action → Bool
  | .appraisedValue | .specialLandValue | .unequalAppraisal | .inclusionOnRecords
  | .partialExemptionDenial | .specialAppraisalDisqualification | .taxingUnitIdentification
  | .ownershipDetermination | .changeOfUse | .historicSiteValues => true
  | .circuitBreakerDisqualification => hasCircuitBreakerGround d
  | .disaster _ | .refusalUnder2525b | .other => false

/-- (a)(10): "any other action of the chief appraiser, appraisal district, or
appraisal review board that applies to and adversely affects the property owner". -/
def a_10 (f : ActionFacts) : Bool := f.appliesToOwner && f.adverse

/-- § 41.41 as a whole, with (c) ("only the following actions" about a § 11.35
exemption) and § 25.25(o)(3), on day `d`. -/
def protestable (d : Day) (f : ActionFacts) : Bool :=
  match f.action with
  | .disaster what => what == .modifiedOrDeniedApplication || what == .damageRating
  | .refusalUnder2525b => o_available .protest
  | act => a_named d act || a_10 f

#guard protestable (date 2027 5 1) { action := .unequalAppraisal, adverse := false }
#guard protestable (date 2027 5 1) { action := .other }
#guard !protestable (date 2027 5 1) { action := .other, adverse := false }
#guard !protestable (date 2027 5 1) { action := .disaster .other }
#guard !protestable (date 2027 5 1) { action := .refusalUnder2525b }

/-- (b): each year the chief appraiser publicizes, to notify all residents,
both the provisions of the section and the method of protesting. -/
def b_publicityMet (provisions method : Bool) : Bool := provisions && method

#guard !b_publicityMet true false

/-- (d): no fee may be required "in connection with a protest". -/
def d_mayRequireFee : Bool := false

#guard !d_mayRequireFee

/-! ## 4. § 42.01: what the owner may appeal -/

/-- The proceeding before the board. -/
inductive Proceeding where
  | motion2525
  /-- A protest under § 41.411 (failure to give notice). -/
  | protest41411
  /-- Any other protest under Subchapter C of Chapter 41. -/
  | otherProtest
  deriving DecidableEq, Repr

inductive Order where
  /-- (a)(1)(A)–(B): the board determined the protest or motion. -/
  | determination (p : Proceeding)
  /-- (a)(1)(C): the board determined the owner forfeited for not prepaying. -/
  | forfeiture (p : Proceeding)
  /-- (a)(1)(D): eligibility for a refund requested under § 23.1243. -/
  | refund231243
  /-- (a)(1)(E): the board lacks jurisdiction, and whether the stated reason is the
  owner's failure to comply with a requirement of Subchapter C or § 25.25. -/
  | noJurisdiction (p : Proceeding) (forOwnersFailure : Bool)
  /-- (a)(2): the comptroller's apportionment of railroad rolling stock, and
  whether the appellant owns the stock. -/
  | comptrollerRollingStock (ownsStock : Bool)
  | other
  deriving DecidableEq, Repr

/-- (a): may the property owner appeal the order? -/
def s4201_a : Order → Bool
  | .determination _ => true
  | .forfeiture p => p != .otherProtest
  | .refund231243 => true
  | .noJurisdiction _ forOwnersFailure => forOwnersFailure
  | .comptrollerRollingStock owns => owns
  | .other => false

#guard s4201_a (.forfeiture .protest41411) && !s4201_a (.forfeiture .otherProtest)
#guard s4201_a (.noJurisdiction .motion2525 true) && !s4201_a (.noJurisdiction .motion2525 false)

/-- What the court goes on to determine. -/
inductive Decides where
  | theMotion
  | theNoticeProtest
  /-- (b)(2): protests "on any other grounds of protest authorized by this title
  relating to the property to which the notice applies". -/
  | otherGrounds
  deriving DecidableEq, Repr

/-- (b): in an appeal under (a)(1)(C) where the owner establishes there was no
forfeiture. -/
def s4201_b (p : Proceeding) (noForfeiture noticeFailureEstablished : Bool) : List Decides :=
  if !noForfeiture then []
  else match p with
    | .motion2525 => [.theMotion]
    | .protest41411 =>
      .theNoticeProtest :: (if noticeFailureEstablished then [.otherGrounds] else [])
    | .otherProtest => []

#guard s4201_b .protest41411 true false == [.theNoticeProtest]
#guard s4201_b .protest41411 true true == [.theNoticeProtest, .otherGrounds]

/-- (c), first sentence: an owner who establishes in an appeal under (a)(1)(E)
that the board had jurisdiction gets the court's determination of the protest
or motion. -/
def s4201_c (hadJurisdiction : Bool) : Bool := hadJurisdiction

/-- (c), second sentence: the court may determine a protest on any ground
applicable to the property, "regardless of whether the property owner included
the ground in the property owner's notice of protest". -/
def s4201_c_groundOpen (hadJurisdiction applicable _inNotice : Bool) : Bool :=
  s4201_c hadJurisdiction && applicable

#guard s4201_c_groundOpen true true false && !s4201_c_groundOpen false true true

/-! ## 5. § 42.08: paying while the appeal is pending -/

structure Amounts where
  /-- (b)(1): taxes on the portion of the taxable value not in dispute. -/
  undisputed : Cents
  /-- (b)(2): taxes due under the order appealed from. -/
  underOrder : Cents
  /-- (b)(3): taxes imposed on the property in the preceding tax year. -/
  precedingYear : Cents
  deriving DecidableEq, Repr

/-- (b): "the lesser of" (1), (2) and (3). **A choice:** a property on which no
tax was imposed the year before has (3) equal to zero; see
`CaseLaw.noPrecedingYearTax`. -/
def b_required (a : Amounts) : Cents := min a.undisputed (min a.underOrder a.precedingYear)

#guard b_required ⟨800, 1_000, 900⟩ == 800 && b_required ⟨800, 1_000, 0⟩ == 0

/-- The split-payment terms the taxes are subject to (§ 31.03). -/
structure Split where
  taxYear : Nat
  /-- The date § 31.03(a-1) gives when bills were mailed after November 30. -/
  lateBillDate : Option Day := none
  deriving DecidableEq, Repr

/-- (c): the first half is paid "before December 1 or, if applicable, the date
provided by Section 31.03(a-1)". **A choice:** the later date, added effective
January 1, 2026, applies from tax year 2026; see `CaseLaw.lateBillSplitTransition`. -/
def firstHalfBefore (s : Split) : Day :=
  match s.lateBillDate with
  | some d => if 2026 ≤ s.taxYear then d else date s.taxYear 12 1
  | none => date s.taxYear 12 1

#guard firstHalfBefore ⟨2026, some (date 2027 2 1)⟩ == date 2027 2 1
#guard firstHalfBefore ⟨2025, some (date 2026 2 1)⟩ == date 2025 12 1

/-- (d): is the action dismissed? `cured` is the day the owner fully complied
with the court's determination; it must be "within 30 days of the determination". -/
def d_dismissed (closed : Holidays) (found : Compliance) (determined : Day)
    (cured : Option Day) : Bool :=
  match found with
  | .full => false
  | .notSubstantial => true
  | .substantialNotFull => !cured.any (fun c => decide (c ≤ lastDay closed (determined.plus 30)))

#guard !d_dismissed noHolidays .substantialNotFull (date 2027 3 1) (some (date 2027 3 31))
#guard d_dismissed noHolidays .substantialNotFull (date 2027 3 1) (some (date 2027 4 1))
#guard d_dismissed noHolidays .notSubstantial (date 2027 3 1) (some (date 2027 3 2))

structure Prepayment where
  amounts : Amounts
  delinquency : Day
  payments : List Payment
  /-- `some` if the taxes are subject to the split-payment option. -/
  split : Option Split := none
  /-- (d) -/
  inability : Inability := {}
  /-- (d): the court's determination of compliance, if a party has moved for one. -/
  review : Option Determination := none
  deriving DecidableEq, Repr

/-- (b): the required amount paid "before the delinquency date". -/
def s4208_b (closed : Holidays) (p : Prepayment) : Bool :=
  decide (b_required p.amounts ≤ paidBy (lastDayBefore closed p.delinquency) p.payments)

/-- (c), last sentence: half before the first date and "the remaining one-half
... before July 1 of the following year". -/
def s4208_cSplit (closed : Holidays) (p : Prepayment) : Bool :=
  match p.split with
  | none => false
  | some s =>
    decide (b_required p.amounts
        ≤ 2 * paidBy (lastDayBefore closed (firstHalfBefore s)) p.payments)
      && decide (b_required p.amounts
        ≤ paidBy (lastDayBefore closed (date (s.taxYear + 1) 7 1)) p.payments)

/-- (b) "Except as provided in Subsection (d)", with (c)'s split route: the owner
keeps "the right to proceed to a final determination of the appeal". (d) is both
the excuse for inability and, once the court has determined compliance on a
party's motion, dismissal only as `d_dismissed` says. -/
def s4208_keepsAppeal (closed : Holidays) (p : Prepayment) : Bool :=
  match p.review with
  | none => s4208_b closed p || s4208_cSplit closed p || p.inability.excused
  | some r => !d_dismissed closed r.found r.day r.cured

/-- An appeal of an order for tax year 2026: $800 must be paid. -/
def appeal2026 : Prepayment :=
  { amounts := ⟨800_00, 1_000_00, 900_00⟩, delinquency := date 2027 2 1,
    payments := [⟨800_00, date 2027 1 29⟩] }

#guard s4208_keepsAppeal noHolidays appeal2026
#guard !s4208_keepsAppeal noHolidays { appeal2026 with payments := [⟨799_99, date 2027 1 29⟩] }
#guard !s4208_keepsAppeal noHolidays { appeal2026 with payments := [⟨800_00, date 2027 2 2⟩] }
#guard s4208_keepsAppeal noHolidays { appeal2026 with split := some ⟨2026, none⟩, payments :=
  [⟨400_00, date 2026 11 30⟩, ⟨400_00, date 2027 6 30⟩] }
#guard !s4208_keepsAppeal noHolidays { appeal2026 with split := some ⟨2026, none⟩, payments :=
  [⟨400_00, date 2026 11 30⟩, ⟨400_00, date 2027 7 1⟩] }
-- A cent short on time, found substantial on May 3, paid May 10.
#guard s4208_keepsAppeal noHolidays { appeal2026 with
  payments := [⟨799_99, date 2027 1 29⟩, ⟨1, date 2027 5 10⟩],
  review := some ⟨.substantialNotFull, date 2027 5 3, some (date 2027 5 10)⟩ }

/-- The owner cured, in time, a shortfall the court called substantial compliance. -/
def d_cured (closed : Holidays) (p : Prepayment) : Bool :=
  p.review.any fun r =>
    r.found == .substantialNotFull && !d_dismissed closed r.found r.day r.cured

#guard d_cured noHolidays { appeal2026 with
  review := some ⟨.substantialNotFull, date 2027 5 3, some (date 2027 5 10)⟩ }
#guard !d_cured noHolidays appeal2026

/-- (a): the pending appeal leaves the original delinquency date for the amount
required under (b). For "any additional amount", an owner who complies has the
date of § 42.42(c) (`d4242c`); the subsection gives none otherwise.
**A choice:** an owner who cures under (d) counts as complying with (b), and one
merely excused under (d) does not; see
`CaseLaw.additionalAmountAfterCureOrExcuse`. -/
def s4208_a_additionalDelinquency (closed : Holidays) (p : Prepayment) (d4242c : Day) :
    Option Day :=
  if s4208_b closed p || s4208_cSplit closed p || d_cured closed p then some d4242c else none

#guard s4208_a_additionalDelinquency noHolidays appeal2026 (date 2028 1 1) == some (date 2028 1 1)
-- An owner excused under (d) keeps the appeal but has not complied with (b).
#guard s4208_a_additionalDelinquency noHolidays { appeal2026 with
    payments := [], inability := ⟨true, true, true, true⟩ } (date 2028 1 1) == none
#guard s4208_a_additionalDelinquency noHolidays { appeal2026 with
    payments := [⟨799_99, date 2027 1 29⟩, ⟨1, date 2027 5 10⟩],
    review := some ⟨.substantialNotFull, date 2027 5 3, some (date 2027 5 10)⟩ }
  (date 2028 1 1) == some (date 2028 1 1)

/-- (b-1): an owner who elects to pay the (b)(1) amount files, with the appeal, a
written statement of the amount proposed. -/
def b1_statementRequired (electsUndisputed : Bool) : Bool := electsUndisputed

/-- (b-1): "The failure to provide the statement ... is not a jurisdictional error." -/
def b1_omissionIsJurisdictional : Bool := false

#guard b1_statementRequired true && !b1_omissionIsJurisdictional

/-- (c), third sentence: "If the property owner files a timely appeal under this
chapter, taxes paid on the property are considered paid under protest, even if
paid before the appeal is filed." -/
def c_paidUnderProtest (timelyAppeal : Bool) (_paid _appealed : Day) : Bool := timelyAppeal

#guard c_paidUnderProtest true (date 2026 11 1) (date 2026 12 1)

/-! ## 6. § 42.09: remedies exclusive -/

/-- Where a ground of protest is raised. By (c), a "suit" includes "a
counterclaim, cross-claim, or other claim filed in the course of a lawsuit". -/
inductive Forum where
  /-- A procedure "prescribed by this title for adjudication" of the ground. -/
  | titleProcedure
  /-- (a)(1): defense to a suit to collect delinquent taxes. -/
  | defenseToCollection
  /-- (a)(2): the owner's suit to arrest or prevent collection. -/
  | claimToStopCollection
  /-- (a)(2): the owner's suit for a refund. -/
  | claimForRefund
  /-- Any other proceeding outside the title's procedures. -/
  | otherForum
  deriving DecidableEq, Repr

/-- (a): "procedures prescribed by this title ... are exclusive". A matter that is
not a ground of protest is not reached. -/
def s4209_a_mayRaise (groundOfProtest : Bool) (f : Forum) : Bool :=
  !groundOfProtest || f == .titleProcedure

#guard !s4209_a_mayRaise true .claimForRefund && s4209_a_mayRaise false .claimForRefund

structure CollectionSuit where
  /-- The suit is "to enforce personal liability for the tax". -/
  personalLiability : Bool := false
  /-- The suit is "to foreclose a lien securing the payment of a tax". -/
  foreclosure : Bool := false
  realProperty : Bool := true
  /-- The defendant owned the property on January 1 of the tax year. -/
  ownedOnJan1 : Bool := true
  /-- The property was within the taxing unit's boundaries on January 1. -/
  insideUnitOnJan1 : Bool := true
  deriving DecidableEq, Repr

/-- (b)(1) -/
def b_1 (s : CollectionSuit) : Bool := s.personalLiability && !s.ownedOnJan1

/-- (b)(2) -/
def b_2 (s : CollectionSuit) : Bool := s.foreclosure && s.realProperty && !s.insideUnitOnJan1

inductive Defense where
  | notOwner
  | outsideBoundaries
  /-- Any other ground of protest. -/
  | otherGroundOfProtest
  /-- A defense that is not a ground of protest (such as payment). -/
  | notAGroundOfProtest
  deriving DecidableEq, Repr

/-- (a)(1) and (b): may the defendant in a collection suit plead it? -/
def mayPlead (s : CollectionSuit) : Defense → Bool
  | .notOwner => b_1 s
  | .outsideBoundaries => b_2 s
  | .otherGroundOfProtest => s4209_a_mayRaise true .defenseToCollection
  | .notAGroundOfProtest => s4209_a_mayRaise false .defenseToCollection

#guard mayPlead { personalLiability := true, ownedOnJan1 := false } .notOwner
#guard !mayPlead { foreclosure := true, ownedOnJan1 := false } .notOwner
#guard mayPlead { foreclosure := true, insideUnitOnJan1 := false } .outsideBoundaries
#guard !mayPlead { foreclosure := true, realProperty := false, insideUnitOnJan1 := false }
  .outsideBoundaries
#guard !mayPlead { personalLiability := true } .otherGroundOfProtest

/-! ## 7. § 42.21: the petition for review -/

structure Petition where
  /-- Day of the hearing. -/
  hearing : Day
  /-- Day the party "received notice that a final order has been entered";
  `none` if it has not yet. -/
  noticeReceived : Option Day
  filed : Day
  deriving DecidableEq, Repr

/-- (a): "within 60 days after the party received notice ... or at any time after
the hearing but before the 60-day deadline". **A choice:** a day cannot show
order within it, so a petition filed on the hearing day counts as after the
hearing; see `CaseLaw.filedOnHearingDay`. -/
def a_timely (closed : Holidays) (p : Petition) : Bool :=
  decide (p.hearing ≤ p.filed) &&
    p.noticeReceived.all (fun n => decide (p.filed ≤ lastDay closed (n.plus 60)))

def petition2027 : Petition :=
  { hearing := date 2027 6 1, noticeReceived := some (date 2027 7 1), filed := date 2027 8 30 }

#guard a_timely noHolidays petition2027
#guard !a_timely noHolidays { petition2027 with filed := date 2027 8 31 }
#guard a_timely noHolidays { petition2027 with noticeReceived := none, filed := date 2027 6 2 }
#guard !a_timely noHolidays { petition2027 with filed := date 2027 5 31 }

/-- The section the petition for review is brought under. -/
inductive AppealKind where
  /-- § 42.02, by the chief appraiser. -/
  | chiefAppraiser4202
  /-- § 42.031, by a taxing unit. -/
  | taxingUnit42031
  /-- § 42.01(a)(2), the owner of rolling stock. -/
  | rollingStock4201a2
  /-- § 42.03, a county. -/
  | county4203
  /-- "Any other petition for review under this chapter". -/
  | other
  deriving DecidableEq, Repr

inductive Defendant where
  | propertyOwner | appraisalDistrict | comptroller | appraisalReviewBoard
  deriving DecidableEq, Repr

/-- (b): against whom the petition "must be brought". -/
def b_defendants : AppealKind → List Defendant
  | .chiefAppraiser4202 => [.propertyOwner]
  | .taxingUnit42031 => [.appraisalDistrict, .propertyOwner]
  | .rollingStock4201a2 | .county4203 => [.comptroller]
  | .other => [.appraisalDistrict]

#guard b_defendants .taxingUnit42031 == [.appraisalDistrict, .propertyOwner]

structure LaterOrder where
  /-- "an appeal under this chapter is pending" when the later order issues. -/
  appealPending : Bool
  subsequentYear : Bool
  /-- On a protest "by the same property owner". -/
  sameOwner : Bool
  sameProperty : Bool
  /-- The amended petition: the later order's hearing and notice, and the day the
  amendment is filed. -/
  amendment : Petition
  deriving DecidableEq, Repr

/-- (c), first and second sentences: may the later order be appealed by
amending the pending petition? "The amended petition must be filed with the court
in the period provided by Subsection (a) for filing a petition for review of the
subsequent order", so `amendment` is timed against the later order. -/
def c_mayAmend (closed : Holidays) (o : LaterOrder) : Bool :=
  o.appealPending && o.subsequentYear && o.sameOwner && o.sameProperty
    && a_timely closed o.amendment

/-- (c): the owner may amend or appeal independently, "but may not do both". -/
def c_electionValid (closed : Holidays) (o : LaterOrder) (amends independent : Bool) : Bool :=
  (!amends || c_mayAmend closed o) && !(amends && independent)

/-- (c), last sentence: the election may be changed "at any time before the end of
the period" for filing on the later order. -/
def c_mayChangeElection (closed : Holidays) (noticeReceived today : Day) : Bool :=
  decide (today ≤ lastDay closed (noticeReceived.plus 60))

def later : LaterOrder := ⟨true, true, true, true, petition2027⟩

#guard c_electionValid noHolidays later true false && !c_electionValid noHolidays later true true
#guard !c_electionValid noHolidays { later with sameOwner := false } true false
#guard c_electionValid noHolidays { later with appealPending := false } false true
-- Notice July 1, 2027: August 30 is the 60th day; an amendment after it is late.
#guard !c_mayAmend noHolidays { later with
  amendment := { petition2027 with filed := date 2027 8 31 } }
#guard c_mayChangeElection noHolidays (date 2027 7 1) (date 2027 8 30)

/-- Who is handed the papers. -/
inductive Served where
  | chiefAppraiser
  /-- Any other officer or employee of the district. -/
  | otherStaff (presentAtOffice officeOpenToPublic : Bool)
  | boardChairman
  | other
  deriving DecidableEq, Repr

/-- (d): service on the appraisal district. -/
def d_servesDistrict : Served → Bool
  | .chiefAppraiser => true
  | .otherStaff present open_ => present && open_
  | .boardChairman | .other => false

/-- (d): the appraisal review board "is served by service on the chairman". -/
def d_servesBoard : Served → Bool
  | .boardChairman => true
  | _ => false

#guard d_servesDistrict (.otherStaff true true) && !d_servesDistrict (.otherStaff true false)
#guard d_servesBoard .boardChairman && !d_servesBoard .chiefAppraiser

inductive Amendment where
  /-- (e)(1): "correct or change the name of a party". -/
  | partyName
  /-- (e)(2): "identify or describe the property originally involved". -/
  | propertyDescription
  deriving DecidableEq, Repr

/-- (e): amending a petition "timely filed under Subsection (a) or amended under
Subsection (c)". Only (2) has a deadline: "not later than the 120th day before
the date of trial". -/
def e_mayAmend (closed : Holidays) (timelyPetition : Bool) (what : Amendment)
    (amended trial : Day) : Bool :=
  timelyPetition &&
    match what with
    | .partyName => true
    | .propertyDescription => decide (amended ≤ lastDay closed (trial.minus 120))

-- The 120th day before October 1, 2027 is Thursday June 3.
#guard e_mayAmend noHolidays true .propertyDescription (date 2027 6 3) (date 2027 10 1)
#guard !e_mayAmend noHolidays true .propertyDescription (date 2027 6 4) (date 2027 10 1)
#guard e_mayAmend noHolidays true .partyName (date 2027 9 30) (date 2027 10 1)

/-- The tests (f) and (g) put to several properties. -/
structure Kinship where
  /-- "owned or leased by the same person". -/
  samePerson : Bool
  similarType : Bool
  sameEconomicUnit : Bool
  /-- "would typically sell as a single property". -/
  sellAsOne : Bool
  deriving DecidableEq, Repr

/-- "are of a similar type or are part of the same economic unit and would
typically sell as a single property". **A choice:** "would typically sell as a
single property" qualifies only the economic unit, not properties of a similar
type, in (f) and (g) alike; see `CaseLaw.sellAsOneReach`. -/
def kindred (k : Kinship) : Bool := k.similarType || (k.sameEconomicUnit && k.sellAsOne)

/-- (f), first sentence: one petition may include them. -/
def f_mayInclude (k : Kinship) : Bool := k.samePerson && kindred k

/-- (f), second sentence: filed "by multiple plaintiffs or includes multiple
properties that are not of a similar type, are not part of the same economic
unit, or are part of the same economic unit but would not typically sell as a
single property". **A choice:** the three are alternatives, as written; see
`CaseLaw.severanceListIsDisjunctive`. -/
def f_severanceListed (multiplePlaintiffs multipleProperties : Bool) (k : Kinship) : Bool :=
  multiplePlaintiffs ||
    (multipleProperties &&
      (!k.similarType || !k.sameEconomicUnit || (k.sameEconomicUnit && !k.sellAsOne)))

/-- "the court may on motion and a showing of good cause sever". -/
def f_maySever (multiplePlaintiffs multipleProperties : Bool) (k : Kinship)
    (motion goodCause : Bool) : Bool :=
  f_severanceListed multiplePlaintiffs multipleProperties k && motion && goodCause

#guard f_mayInclude ⟨true, false, true, true⟩ && !f_mayInclude ⟨true, false, true, false⟩
#guard !f_mayInclude ⟨false, true, true, true⟩
#guard !f_maySever false true ⟨true, true, true, true⟩ true true
#guard f_maySever true false ⟨true, true, true, true⟩ true true
#guard !f_maySever true false ⟨true, true, true, true⟩ true false

structure AddProperty where
  /-- Measured against "the property originally involved in the appeal". -/
  kin : Kinship
  sameCounty : Bool
  /-- Year the order on the added property was issued. -/
  orderYear : Nat
  /-- Year of the order that is the subject of the original appeal. -/
  originalOrderYear : Nat
  /-- The amendment, timed against the added property's order. -/
  amendment : Petition
  deriving DecidableEq, Repr

/-- (g): amending to add properties. -/
def g_mayAdd (closed : Holidays) (a : AddProperty) : Bool :=
  a.sameCounty && f_mayInclude a.kin && a.orderYear == a.originalOrderYear
    && a_timely closed a.amendment

def addition : AddProperty :=
  { kin := ⟨true, true, false, false⟩, sameCounty := true, orderYear := 2027,
    originalOrderYear := 2027, amendment := petition2027 }

#guard g_mayAdd noHolidays addition && !g_mayAdd noHolidays { addition with orderYear := 2028 }

structure Filed where
  /-- "brought on behalf of a property owner or lessee". -/
  forOwnerOrLessee : Bool
  correctlyNamesPlaintiff : Bool
  correctlyDescribes : Bool
  /-- "the property was the subject of an appraisal review board order". -/
  subjectOfOrder : Bool
  petition : Petition
  /-- "provides sufficient information to identify the property". -/
  identifiesProperty : Bool
  deriving DecidableEq, Repr

/-- (h): "The court has jurisdiction ... and the owner or lessee is considered to
have exhausted ... administrative remedies regardless of" a wrong plaintiff or
description, "so long as" these hold. -/
def h_jurisdiction (closed : Holidays) (f : Filed) : Bool :=
  f.forOwnerOrLessee && f.subjectOfOrder && a_timely closed f.petition && f.identifiesProperty

inductive Vehicle where
  | specialExceptionAndAmendment
  | pleaToJurisdiction
  | exhaustionClaim
  deriving DecidableEq, Repr

/-- (h): how a wrong party or a thin description "must be addressed". -/
def h_mayRaiseBy (v : Vehicle) : Bool := v == .specialExceptionAndAmendment

/-- (h), last sentence: on an amendment adding a plaintiff, "the court on motion
shall enter a docket control order". -/
def h_mustEnterDocketOrder (addsPlaintiff motion : Bool) : Bool := addsPlaintiff && motion

def misnamed : Filed :=
  { forOwnerOrLessee := true, correctlyNamesPlaintiff := false, correctlyDescribes := false,
    subjectOfOrder := true, petition := petition2027, identifiesProperty := true }

#guard h_jurisdiction noHolidays misnamed
#guard !h_jurisdiction noHolidays { misnamed with subjectOfOrder := false }
#guard !h_mayRaiseBy .pleaToJurisdiction && h_mayRaiseBy .specialExceptionAndAmendment
#guard h_mustEnterDocketOrder true true && !h_mustEnterDocketOrder true false

/-! ## 8. Statements and proofs -/

/-- The sections this file reads. -/
def cites : List (Code × String) :=
  [(.TX, "25.25"), (.TX, "25.26"), (.TX, "41.41"), (.TX, "41.411"), (.TX, "41.4115"), (.TX, "41.44"),
   (.TX, "42.01"), (.TX, "42.02"), (.TX, "42.03"), (.TX, "42.031"), (.TX, "42.08"),
   (.TX, "42.09"), (.TX, "42.21"), (.TX, "42.42"), (.TX, "1.04"), (.TX, "1.06"),
   (.TX, "23.231"), (.TX, "31.02"), (.TX, "31.03"), (.LG, "72.010")]

#guard citesExist cites

/-! ### § 25.25 -/

/-- **Except for the last item, (b) does not look at the tax** on the reading
chosen: a listed item other than a clerical error may be corrected even if the
property's tax rises. -/
theorem named_items_ignore_increase (e : BError) (before after : Cents)
    (listed : bListed e = true) (notClerical : ∀ byRule, e ≠ .clericalOrOther byRule) :
    s2525_b { error := e, liabilityBefore := before, liabilityAfter := after } = true := by
  cases e with
  | clericalOrOther byRule => exact absurd rfl (notClerical byRule)
  | _ => simpa [s2525_b] using listed

/-- **The two readings of (b)'s limit differ** on a description correction that
raises the property's tax. -/
theorem b_readings_differ :
    ∃ c : BChange, s2525_b c = true ∧ s2525_bBroad c = false :=
  ⟨{ error := .description, liabilityBefore := 100, liabilityAfter := 200 }, by decide⟩

/-- **They agree whenever the property's tax does not rise**, which is the case
of moving a bill from one owner to another. -/
theorem b_readings_agree (c : BChange) (h : c.liabilityAfter ≤ c.liabilityBefore) :
    s2525_b c = s2525_bBroad c := by
  have hn : noIncrease c = true := by simp only [noIncrease, decide_eq_true_eq]; exact h
  cases he : c.error <;> simp [s2525_b, s2525_bBroad, he, hn]

/-- **(b) never revalues.** -/
theorem b_never_corrects_value (x y : Cents) :
    s2525_b { error := .appraisedValue, liabilityBefore := x, liabilityAfter := y } = false := rfl

/-- **A refusal under (b) is a dead end**: no protest under § 41.41, even though
it applies to and adversely affects the owner, whatever the day. -/
theorem refusal_not_protestable (d : Day) (applies adverse : Bool) :
    protestable d { action := .refusalUnder2525b, appliesToOwner := applies, adverse := adverse }
      = false := rfl

/-- **(c) never reaches the year of the motion; (c-1) does.** -/
theorem current_year (y : Nat) (e : CError) :
    s2525_c y y e = false ∧ currentOrTwoPreceding y y = true := by
  simp [s2525_c, withinFivePreceding, currentOrTwoPreceding]

/-- **(c) reaches exactly five years back.** -/
theorem c_five_years (m t : Nat) :
    withinFivePreceding m t = true ↔ t < m ∧ m ≤ t + 5 := by
  simp [withinFivePreceding]

/-- **A homestead's threshold is the easier one**: any value high enough for
other property is high enough for a homestead. -/
theorem homestead_threshold_lower (m : DMotion)
    (h : d_exceedsEnough { m with residenceHomestead := false } = true) :
    d_exceedsEnough { m with residenceHomestead := true } = true := by
  -- `omega` does not look through `Cents`, so the arithmetic is stated on `Nat`.
  have key : ∀ a c : Nat, 4 * c < 3 * a → 5 * c < 4 * a := by omega
  simp only [d_exceedsEnough, Bool.false_eq_true, ite_false, ite_true, decide_eq_true_eq] at h ⊢
  exact key _ _ h

/-- **(d) only lowers**: a value at or below the correct one is never reached. -/
theorem d_never_raises (closed : Holidays) (m : DMotion) (h : m.appraised ≤ m.correct) :
    s2525_d closed m = false := by
  have key : ∀ a c : Nat, a ≤ c → ¬ 5 * c < 4 * a ∧ ¬ 4 * c < 3 * a := by omega
  have : d_exceedsEnough m = false := by
    unfold d_exceedsEnough
    split
    · exact decide_eq_false (key _ _ h).1
    · exact decide_eq_false (key _ _ h).2
  simp [s2525_d, this]

/-- **A joint motion reaches errors (d) cannot**: a homestead 10 percent too high,
and any value too low. -/
theorem joint_motion_reaches_further :
    ∃ m : DMotion, s2525_d noHolidays m = false ∧
      s2525_h noHolidays true m.filed m.delinquency m.appraised m.correct = true ∧
      s2525_h noHolidays true m.filed m.delinquency m.correct m.appraised = true :=
  ⟨{ overvalued with appraised := 110_000_00 }, by decide⟩

/-- **A protest decided on the merits closes (d), not the joint motion or (c).** -/
theorem protest_closes_d (closed : Holidays) (m : DMotion) (h : m.protest.bars = true) :
    s2525_d closed m = false := by
  simp [s2525_d, d1_barred, h]

theorem protest_never_closes_c (m t : Nat) (e : CError) (p : Option Protest) :
    s2525_l m t e p = s2525_l m t e none := rfl

/-- **Every request date gets one hearing deadline**, and before September 1 it
turns only on when the records are approved. -/
theorem hearing_before_september (closed : Holidays) (r r' approved : Day)
    (h : r < date r.ymd.1 9 1) (h' : r' < date r'.ymd.1 9 1) :
    e_hearingBy closed r approved = e_hearingBy closed r' approved := by
  simp [e_hearingBy, h, h']

/-! ### § 41.41 -/

/-- **Losing (4-a) costs an adversely affected owner nothing**: on any day the
circuit breaker determination is protestable, by (4-a) or by (10). -/
theorem circuit_breaker_always_protestable (d : Day) :
    protestable d { action := .circuitBreakerDisqualification } = true := by
  simp [protestable, a_10]

/-- **(c) shuts (a)(10) out** for any other § 11.35 action, however adverse. -/
theorem disaster_only_two (d : Day) (applies adverse : Bool) :
    protestable d { action := .disaster .other, appliesToOwner := applies, adverse := adverse }
      = false := rfl

/-! ### § 42.08 -/

/-- **The required amount is no more than any of the three.** -/
theorem required_le (a : Amounts) :
    b_required a ≤ a.undisputed ∧ b_required a ≤ a.underOrder ∧ b_required a ≤ a.precedingYear := by
  unfold b_required
  exact ⟨Nat.min_le_left _ _, Nat.le_trans (Nat.min_le_right _ _) (Nat.min_le_left _ _),
    Nat.le_trans (Nat.min_le_right _ _) (Nat.min_le_right _ _)⟩

theorem paidBy_cons (last : Day) (x : Payment) (ps : List Payment) :
    paidBy last ps ≤ paidBy last (x :: ps) := by
  unfold paidBy
  rw [List.filter_cons]
  split
  · simp
  · exact Nat.le_refl _

/-- **(c): paying more never forfeits the appeal.** -/
theorem more_payment_never_forfeits (closed : Holidays) (p : Prepayment) (x : Payment)
    (h : s4208_keepsAppeal closed p = true) :
    s4208_keepsAppeal closed { p with payments := x :: p.payments } = true := by
  have mono : ∀ last, paidBy last p.payments ≤ paidBy last (x :: p.payments) :=
    fun last => paidBy_cons last x p.payments
  unfold s4208_keepsAppeal at h ⊢
  cases hr : p.review with
  | some r => simpa [hr] using h
  | none =>
  simp only [hr, s4208_b, s4208_cSplit, Bool.or_eq_true, decide_eq_true_eq] at h ⊢
  rcases h with (h | h) | h
  · exact Or.inl (Or.inl (Nat.le_trans h (mono _)))
  · left; right
    cases hs : p.split with
    | none => simp [hs] at h
    | some s =>
      simp only [hs, Bool.and_eq_true, decide_eq_true_eq] at h ⊢
      exact ⟨Nat.le_trans h.1 (Nat.mul_le_mul_left 2 (mono _)), Nat.le_trans h.2 (mono _)⟩
  · exact Or.inr h

/-- **A determination under (d) can save a late payment.** An owner who paid
after the delinquency date has not met (b) and, with nothing more, loses the
appeal; (b) yields to (d), so if the court calls it substantial compliance and
the owner cures within 30 days the appeal proceeds. -/
theorem determination_saves_late_payment :
    ∃ p : Prepayment, s4208_keepsAppeal noHolidays p = false ∧
      s4208_keepsAppeal noHolidays { p with
        review := some ⟨.substantialNotFull, date 2027 5 3, some (date 2027 5 10)⟩ } = true :=
  ⟨{ appeal2026 with payments := [⟨800_00, date 2027 2 10⟩] }, by decide⟩

/-- **Motions and appeals are dismissed on the same terms**: § 41.4115(d), which
§ 25.26(d) borrows, and § 42.08(d). -/
theorem motion_and_appeal_cure_alike (closed : Holidays) (r : Determination) :
    s41_4115_d_dismissed closed r = d_dismissed closed r.found r.day r.cured := rfl

/-! ### § 42.09 -/

/-- **(b) is a real exception to (a)**: non-ownership is a ground of protest that
(a) bars, yet a defendant sued for personal liability may plead it. -/
theorem non_ownership_pleadable (s : CollectionSuit) (h : s.personalLiability = true)
    (h' : s.ownedOnJan1 = false) :
    s4209_a_mayRaise true .defenseToCollection = false ∧ mayPlead s .notOwner = true := by
  exact ⟨rfl, by simp [mayPlead, b_1, h, h']⟩

/-- **No other ground of protest is ever a defense to collection.** -/
theorem no_other_ground (s : CollectionSuit) : mayPlead s .otherGroundOfProtest = false := rfl

/-! ### § 42.21 -/

/-- **The appraisal review board is never a proper defendant.** -/
theorem board_never_defendant (k : AppealKind) : Defendant.appraisalReviewBoard ∉ b_defendants k := by
  cases k <;> decide

/-- **The 60th day is in time.** -/
theorem sixtieth_day (closed : Holidays) (h n : Day) (hh : h ≤ n) :
    a_timely closed ⟨h, some n, n.plus 60⟩ = true := by
  have h1 : h ≤ n.plus 60 := by
    rw [Day.le_def] at hh ⊢; simp only [Day.plus]; omega
  simp [a_timely, h1, le_lastDay]

/-- **(f) can permit and list for severance the same petition**: properties of a
similar type that are not one economic unit. -/
theorem f_permits_and_severs :
    ∃ k : Kinship, f_mayInclude k = true ∧ f_severanceListed false true k = true :=
  ⟨⟨true, true, false, false⟩, by decide⟩

/-- **A wrong name or description does not affect jurisdiction under (h).** -/
theorem h_ignores_mistakes (closed : Holidays) (f : Filed) (name desc : Bool) :
    h_jurisdiction closed { f with correctlyNamesPlaintiff := name, correctlyDescribes := desc }
      = h_jurisdiction closed f := rfl

/-! ### Questions for case law

Proved by `sorry` on purpose where unanswered: see `OpenQuestion` in
`TxLaw.Rules.Core`. -/

namespace CaseLaw

/-- `BChange.liabilityAfter`, `noIncrease`, `s2525_b`. -/
def bLiabilityIsThePropertys : OpenQuestion where
  sections := [(.TX, "25.25")]
  question := "Is 'the amount of tax liability' that a § 25.25(b) correction may not increase \
    the tax liability attached to the property, or the amount of a particular person's tax bill?"
  assumed := "The property's: a correction that moves a bill to another owner without raising \
    the property's value does not increase it (`BChange.liabilityAfter`)."

def bLiabilityIsThePropertys_ruling : Ruling bLiabilityIsThePropertys where
  citation := "Willacy Cnty. Appraisal Dist. v. Sebastian Cotton & Grain, Ltd., 555 S.W.3d 29, \
    44-45 (Tex. 2018)"
  opinion := 4316999
  court := .highest
  words := "we read the restriction against increasing \"the amount of tax liability\" as \
    referring to an increase in the appraised value of that property that would increase the \
    corresponding tax liability attached to the property."
  holding := "The restriction looks to the tax liability attached to the property, so an \
    ownership correction that does not raise its value is within § 25.25(b). The Court assumed, \
    without deciding, that the restriction reaches every item in the series."
  changed := false
  currency := "The source line shows amendments to § 25.25 in 2019 and 2021, after the opinion; \
    the words 'that does not increase the amount of tax liability' are still in (b)."

/-- `s2525_l`. -/
def lAnyPriorProtest : OpenQuestion where
  sections := [(.TX, "25.25")]
  question := "§ 25.25(l) allows a (c) motion regardless of whether the owner protested 'an \
    action relating to the value of the property'. Does a prior Chapter 41 protest of something \
    else, such as taxable situs, still bar the motion?"
  assumed := "No: no prior protest of any kind bars a (c) motion (`s2525_l`)."

def lAnyPriorProtest_ruling : Ruling lAnyPriorProtest where
  citation := "J-W Power Co. v. Sterling Cnty. Appraisal Dist., No. 22-0974, slip op. at 4 \
    (Tex. June 7, 2024)"
  opinion := 9985320
  court := .highest
  words := "The effect of section 25.25(l) is to make section 25.25(c)’s remedies available to \
    taxpayers without regard to the existence or subject matter of prior Chapter 41 protests \
    about the property."
  holding := "A prior Chapter 41 protest, whatever its subject, does not preclude a § 25.25(c) \
    motion."
  changed := false
  currency := "The opinion reads the text now in force."

/-- `s2525_b`, `s2525_bBroad`, `b_readings_differ`. -/
def bRestrictionReach : OpenQuestion where
  sections := [(.TX, "25.25")]
  question := "In § 25.25(b), does 'that does not increase the amount of tax liability' limit \
    every listed correction or only 'a clerical error or other inaccuracy as prescribed by board \
    rule', and must a clerical error too be one the rule prescribes?"
  assumed := "Only the last item is limited, and the board rule reaches both halves of it \
    (`s2525_b`)."

theorem bRestrictionReach_settled : Settled bRestrictionReach := sorry

/-- `withinFivePreceding`, `current_year`. -/
def cReachesCurrentYear : OpenQuestion where
  sections := [(.TX, "25.25")]
  question := "§ 25.25(c) reaches 'any of the five preceding years'. Preceding what, and may a \
    (c) motion correct the roll for the year in which it is filed?"
  assumed := "The five calendar years before the year the motion is filed, not that year \
    (`withinFivePreceding`)."

theorem cReachesCurrentYear_settled : Settled cReachesCurrentYear := sorry

/-- `s2525_h`, `s2525_c1`. Willacy repeats, from MAG-T, L.P. v. Travis Central
Appraisal Dist. (Tex. App.—Austin 2005), that taxing authorities may not raise an
appraised value under § 25.25 after certification; neither decided a joint motion
under (h) or a (c-1) motion. -/
def correctionMayRaiseValue : OpenQuestion where
  sections := [(.TX, "25.25")]
  question := "May an order on a joint motion under § 25.25(h), which corrects 'an error that \
    resulted in an incorrect appraised value', raise the appraised value?"
  assumed := "Yes: the words reach an error in either direction (`s2525_h`)."

theorem correctionMayRaiseValue_settled : Settled correctionMayRaiseValue := sorry

/-- `lastDayBefore`, `b_reportSufficient`, `s2525_d`, `s2525_h`, `e_paymentMet`, `s4208_b`,
`s4208_cSplit`; and `e_noticeTimely`, `complianceNoticeGiven`, `e_mayAmend`, whose
periods are counted back. -/
def beforeDeadlinesRoll : OpenQuestion where
  sections := [(.TX, "1.06"), (.TX, "25.25"), (.TX, "42.08")]
  question := "When an act must be done before a date, or not later than a number of days \
    before a hearing or trial, and the last such day is a weekend or holiday, does § 1.06 \
    allow the act on the next business day?"
  assumed := "Yes, in both cases (`lastDay`, `lastDayBefore`)."

theorem beforeDeadlinesRoll_settled : Settled beforeDeadlinesRoll := sorry

/-- `b_required`. -/
def noPrecedingYearTax : OpenQuestion where
  sections := [(.TX, "42.08")]
  question := "Under § 42.08(b)(3), when no tax was imposed on the property in the preceding \
    tax year (new or then-exempt property), is the lesser amount zero, or does (3) drop out?"
  assumed := "It is zero, so nothing need be prepaid (`b_required`)."

theorem noPrecedingYearTax_settled : Settled noPrecedingYearTax := sorry

/-- `d_dismissed`, `s4208_keepsAppeal`, `determination_saves_late_payment`. -/
def latePaymentSubstantialCompliance : OpenQuestion where
  sections := [(.TX, "42.08")]
  question := "§ 42.08(b) forfeits the appeal of an owner who does not pay before delinquency \
    'Except as provided in Subsection (d)', and (d) lets an owner who 'substantially' complied \
    cure within 30 days. Can payment made late, or short, be substantial compliance?"
  assumed := "The court's finding governs dismissal, and what it may find substantial is not \
    decided here (`d_dismissed` takes the finding as a fact)."

theorem latePaymentSubstantialCompliance_settled :
    Settled latePaymentSubstantialCompliance := sorry

/-- `s4208_a_additionalDelinquency`, `d_cured`. -/
def additionalAmountAfterCureOrExcuse : OpenQuestion where
  sections := [(.TX, "42.08")]
  question := "§ 42.08(a) gives the § 42.42(c) delinquency date for additional taxes 'If the \
    property owner complies with Subsection (b)'. Does an owner who fully complies only within \
    the 30 days of § 42.08(d), or one excused from prepayment under (d), get that date?"
  assumed := "The owner who cures does; the owner merely excused does not \
    (`s4208_a_additionalDelinquency`)."

theorem additionalAmountAfterCureOrExcuse_settled :
    Settled additionalAmountAfterCureOrExcuse := sorry

/-- `a_timely`. -/
def filedOnHearingDay : OpenQuestion where
  sections := [(.TX, "42.21")]
  question := "§ 42.21(a) allows filing 'at any time after the hearing but before the 60-day \
    deadline'. Is a petition filed on the day of the hearing filed after the hearing, when no \
    notice of a final order has yet been received?"
  assumed := "Yes: any petition filed on the hearing day (`a_timely`)."

theorem filedOnHearingDay_settled : Settled filedOnHearingDay := sorry

/-- `kindred`, `f_mayInclude`, `g_mayAdd`. -/
def sellAsOneReach : OpenQuestion where
  sections := [(.TX, "42.21")]
  question := "In § 42.21(f) and (g), properties that 'are of a similar type or are part of the \
    same economic unit and would typically sell as a single property': must properties of a \
    similar type also typically sell as a single property?"
  assumed := "No: only those joined as one economic unit (`kindred`)."

theorem sellAsOneReach_settled : Settled sellAsOneReach := sorry

/-- `f_severanceListed`, `f_permits_and_severs`. -/
def severanceListIsDisjunctive : OpenQuestion where
  sections := [(.TX, "42.21")]
  question := "§ 42.21(f) permits one petition for properties of a similar type, then lists for \
    severance properties that 'are not part of the same economic unit'. May properties of a \
    similar type that are not one economic unit be severed on that ground alone?"
  assumed := "Yes: the three descriptions are alternatives (`f_severanceListed`)."

theorem severanceListIsDisjunctive_settled : Settled severanceListIsDisjunctive := sorry

/-- `firstHalfBefore`. -/
def lateBillSplitTransition : OpenQuestion where
  sections := [(.TX, "42.08"), (.TX, "31.03")]
  question := "§ 42.08(c)'s reference to the later first-half date of § 31.03(a-1) took effect \
    January 1, 2026. To which tax years' taxes does it apply?"
  assumed := "Tax year 2026 and later (`firstHalfBefore`)."

theorem lateBillSplitTransition_settled : Settled lateBillSplitTransition := sorry

end CaseLaw

end TxLaw.Rules.TX.RollCorrectionAndJudicialReview
