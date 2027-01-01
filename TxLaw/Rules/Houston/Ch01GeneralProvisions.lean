import TxLaw.Rules.Core
import TxLaw.Houston.Gen
import TxLaw.Rules.Houston.Common

/-!
# Houston Code of Ordinances, Chapter 1: general provisions

Written from the printed code (Supplement No. 92). Chapter 1 holds the rules
every other chapter leans on: how time is counted and which of two limits
controls (§ 1-2), the general penalty and its per-day count (§ 1-6), aiding
(§ 1-7), the saving clause (§ 1-5), the criminal-history procedure and
look-back periods for licenses (§§ 1-9, 1-10), the sworn declaration (§ 1-11),
the 30-day grace period for late renewals (§ 1-12), the yearly CPI fee
increase (§ 1-13), the administrative fee (§ 1-14) and the fingerprint check
(§ 1-15).

The general machinery of §§ 1-2, 1-6 and 1-7 (the time computation, the
general fine and its per-day count, the knowledge rule, aiding, the stricter
provision controlling, "or" and "and") is defined once in
`TxLaw.Rules.Houston.Common`; this file states the readings of it. Days are
`Day`s (Sunday is weekday 6); elapsed time in § 1-10 is counted in whole
calendar months, as § 1-2 makes "month" a calendar month. Money is in cents.

What the text leaves open, each stated as a theorem:

* **The general penalty's proviso reads two ways.** § 1-6(a) caps the fine at
  $500 and adds that "no penalty shall be greater or less than the penalty
  provided for the same or a similar offense under the laws of the state".
  If "the penalty" is the state's highest fine, then where the state fine runs
  to $2,000 (a Class B misdemeanor) no fine meets both
  (`general_penalty_proviso_conflict`). If it is the state's range, every fine
  up to $500 lies inside a $0–$2,000 range and there is no conflict
  (`proviso_range_reading_no_conflict`). A Class B offense also carries jail,
  which no ordinance fine can match, which favours the range reading.

Not a finding: § 1-6(b)'s knowing rule applies only where "the offense is
punishable by a fine exceeding $500.00", so it never reaches the general
penalty (`knowing_rule_never_reaches_general_penalty`). That is by design: it
tracks Penal Code § 6.02(f), made applicable by § 1-2(b), which forbids an
ordinance punishable by more than the Class C fine from dispensing with a
culpable mental state.
* **Computation of time speaks only of time *before* proceedings.** § 1-2
  counts "a certain length of time before any proceedings"; the Code's
  deadlines that run *after* an event (§ 1-9's 30 days, § 1-12's 30-day grace)
  are outside its words. Read with or without the Sunday/holiday extension,
  the two differ when the 30th day is a Sunday (`after_event_readings_differ`).
* **The taxicab ten-day rule is measured from a date not yet set.** § 1-9(a)(2)
  requires taxicab applicants to file "at least ten days prior to the date on
  which the hearing is to be held", but the hearing is noticed only after the
  evidence arrives; whether the applicant can comply depends wholly on when
  the city sets the hearing (`taxicab_ten_days_set_by_city`).
* **Game rooms: seven years or two?** § 1-10(a)'s lead-in denies a license for
  a listed conviction "within the seven-year period", while item (3), for game
  rooms, adds "and ... less than two years have elapsed" for a misdemeanor.
  A misdemeanor three years old is a ground under one and not the other
  (`game_room_two_readings`).
* **§ 1-10(c)'s deferred adjudication has no end.** (a)(ii) bars an applicant
  on deferred adjudication only until five years after supervision ends; (c)(ii)
  says only "is subject to deferred adjudication". Read as "ever placed on" it
  bars forever on the ordinance's words (`deferred_adjudication_c_has_no_end`).
  Chapter 53, which §§ 1-9 and 1-10(c) bring in, closes most of this: after a
  dismissal and discharge, Occupations Code § 53.021(c)–(e) lets an old
  deferral count only in the cases `mayConsiderDeferred` lists.
* **A parking-lot fee is also a user fee.** § 1-13(b) defines "parking fee"
  (to park in a city-owned lot) and "user fee" (for the use of a city-owned
  facility), and excludes user fees from the CPI increase; every parking fee
  meets the user-fee definition (`parking_fee_is_user_fee`). A fee for the use
  of a city service likewise answers to both "service fee" and "user fee"
  (`service_fee_may_be_user_fee`).
* **A $50 fee crosses § 1-14's line after one CPI increase.** The $50.00
  threshold is not itself a fee and is not indexed; a 2% increase takes a
  $50.00 fee to $51.00 and brings on the administrative fee
  (`cpi_pushes_fee_over_admin_threshold`).

Choices, each marked "**A choice:**" where made.

Not modelled: § 1-1 (designation, adoption of the Construction Code by
reference), § 1-3 (catchlines), § 1-4 (amendment form), § 1-8 (severability),
§ 1-16 (non-substantive corrections); the definitions in § 1-2 that name an
officer or a code; the list of offenses in § 1-10 beyond the look-back
periods (each offense is a Bool input: "listed offense"); the Occupations
Code chapter 53 judgment, a Bool input apart from § 53.021(c)–(e) on deferred
adjudication. A reading aid, not legal advice.
-/

namespace TxLaw.Rules.Houston.Ch01GeneralProvisions

open TxLaw.Rules TxLaw.Rules.Houston.Common

/-- The state sections Chapter 1 itself cites: Occupations Code § 53.021
(§ 1-10), Civil Practice and Remedies Code § 132.001 (§ 1-11), Government
Code §§ 411.122 and 411.087 (§ 1-15), and Local Government Code § 54.001,
the state cap on fines for ordinance violations that § 1-6 sits under. -/
def cites : List (Code × String) :=
  [(.OC, "53.021"), (.CP, "132.001"), (.GV, "411.122"), (.GV, "411.087"), (.LG, "54.001"),
   (.GV, "406.101")]

#guard citesExist cites

/-- The Houston sections this file writes out. -/
def houstonCites : List String :=
  ["1-2", "1-5", "1-6", "1-7", "1-9", "1-10", "1-11", "1-12", "1-13", "1-14", "1-15"]

#guard houstonCites.all fun l =>
  TxLaw.Houston.Gen.code.any fun ch => ch.sections.any fun s => s.label == l

/-! ## § 1-2: rules of construction

The rules themselves (`controllingCeiling`, `readOr`, `rollPastSunday`,
`periodEnd`, `periodEndStrict`, `daysBefore`) are in `Common`; what follows
are the readings this chapter draws from them. -/

theorem controlling_is_stricter (a b : Nat) :
    controllingCeiling a b ≤ a ∧ controllingCeiling a b ≤ b := by
  simp only [controllingCeiling]; omega

/-- The swap matters only when exactly one of the two holds. -/
theorem or_and_differ_only_on_one (a b : Bool) :
    readOr true a b ≠ readOr false a b ↔ a ≠ b := by
  cases a <;> cases b <;> decide

/-- The extension never moves a day earlier. -/
theorem extension_never_earlier (h : Holidays) (d : Day) (k : Nat) :
    d.n ≤ (rollPastSunday h d k).n :=
  rollPastSunday_ge h d k

/-- With only Sundays closed, a deadline moves at most one day. -/
theorem sunday_moves_one_day (d : Day) (k : Nat) (hk : 2 ≤ k) :
    (rollPastSunday noHolidays d k).n ≤ d.n + 1 := by
  obtain ⟨j, rfl⟩ : ∃ j, k = j + 2 := ⟨k - 2, by omega⟩
  simp only [rollPastSunday, isSunday, noHolidays, Day.weekday, Day.plus, Bool.or_false]
  by_cases h : (d.n + 2) % 7 = 6
  · have h1 : (d.n + 1 + 2) % 7 ≠ 6 := by omega
    simp [h, h1]
  · simp [h]

/-- A deadline `n` days after an event, read with the § 1-2 extension, is
`periodEnd`; read strictly, because § 1-2 speaks only of time "before any
proceedings", it is `periodEndStrict`. Notice on Friday 6 November 2026: the
30th day after is Sunday 6 December. Read strictly the deadline is that Sunday;
with § 1-2's extension it is Monday the 7th. -/
theorem after_event_readings_differ :
    periodEndStrict (date 2026 11 6) 30 = date 2026 12 6 ∧ isSunday (date 2026 12 6) = true ∧
      periodEnd noHolidays (date 2026 11 6) 30 = date 2026 12 7 := by
  decide

/-! ## § 1-5: effect of repeal -/

/-- § 1-5: "Ordinances repealed remain in force for the trial and punishment
of all past violations of them". Punishable if the ordinance was in force when
the act was done, whatever has happened since. -/
def punishableAfterRepeal (inForceAtAct _repealedSince : Bool) : Bool := inForceAtAct

/-- § 1-5: "The repeal of any prior ordinance ... shall not operate to revive
the provisions of any ordinance which may have been repealed by such prior
ordinance, unless such revival shall be expressly provided for." -/
def revived (expresslyRevived : Bool) : Bool := expresslyRevived

theorem repeal_does_not_excuse : punishableAfterRepeal true true = true := rfl
theorem repealing_the_repealer_alone_revives_nothing : revived false = false := rfl

/-! ## § 1-6: general penalty; continuing violations

The $500 cap (`generalFineCap`), the per-day count (`perDay`,
`generalMaxFine`), the § 1-6(b) knowledge rule (`knowledgeRequired`) and
§ 1-6(c) (`licenseActionAndPenaltyBothAvailable`) are in `Common`. -/

/-- § 1-6(a) proviso: "no penalty shall be greater or less than the penalty
provided for the same or a similar offense under the laws of the state".
`state = some p`: the state's highest fine for the same offense. A fine `f`
meets the section when it is within $500 and, if the state sets a penalty,
neither greater nor less than it. **A choice:** penalties compared by their
highest fine. -/
def meetsGeneralPenalty (state : Option Cents) (f : Cents) : Prop :=
  f ≤ generalFineCap ∧ ∀ p, state = some p → f = p

/-- A Class B misdemeanor under state law carries a fine of up to $2,000; read
as comparing highest fines, no fine meets both the $500 cap and the proviso. -/
theorem general_penalty_proviso_conflict : ¬ ∃ f, meetsGeneralPenalty (some (dollars 2_000)) f := by
  rintro ⟨f, h1, h2⟩
  have h3 : f = dollars 2_000 := h2 _ rfl
  rw [h3] at h1
  exact absurd h1 (by decide)

/-- § 1-6(a) proviso, second reading: the city fine must lie within the state's
range for the same offense, here `0` to the state's highest fine `p`. -/
def meetsGeneralPenaltyRange (state : Option Cents) (f : Cents) : Prop :=
  f ≤ generalFineCap ∧ ∀ p, state = some p → f ≤ p

/-- On the range reading a $500 fine meets the section beside a $2,000 state fine. -/
theorem proviso_range_reading_no_conflict :
    meetsGeneralPenaltyRange (some (dollars 2_000)) (dollars 500) :=
  ⟨Nat.le_refl _, fun _ hp => by cases hp; decide⟩

/-- With no state counterpart, every fine up to $500 meets the section. -/
theorem general_penalty_without_state (f : Cents) (h : f ≤ dollars 500) :
    meetsGeneralPenalty none f :=
  ⟨h, fun _ hp => by cases hp⟩

/-- Ten days of a continuing violation: up to $5,000. -/
example : generalMaxFine 10 = dollars 5_000 := rfl

theorem knowing_rule_never_reaches_general_penalty (f : Cents) (h : f ≤ generalFineCap) :
    knowledgeRequired f false = false :=
  knowledge_never_for_general_fine f h false

/-- A specific penalty of $2,000 with no mental state stated (Chapter 30's
noise fine, for instance) requires knowledge. -/
example : knowledgeRequired (dollars 2_000) false = true := rfl

/-- § 1-6(c): license action and penalty are independent; neither bars the other.
Unlike `Common.licenseActionAndPenaltyBothAvailable` (a constant), this takes the
two actions and answers for each. -/
def bothAvailable (_licenseActionTaken _penaltyImposed : Bool) : Bool × Bool := (true, true)

example : licenseActionAndPenaltyBothAvailable = true := rfl

/-! ## § 1-7: aiding or abetting (`violatesWithAiding`, in `Common`) -/

theorem aider_violates : violatesWithAiding false true = true := rfl

/-! ## § 1-9: criminal-history procedure -/

/-- § 1-9(a)(2): "within 30 days of the date of the notice"; otherwise "the
application shall be rejected". Read with the § 1-2 count (notice day not
counted). The limit for applicants other than taxicab applicants
(`evidenceAccepted`). -/
def evidenceTimely (noticeDay evidenceDay : Day) : Bool := withinDaysStrict noticeDay evidenceDay 30

/-- § 1-9(a)(2): taxicab applicants "at least ten days prior to the date on
which the hearing is to be held". -/
def taxicabTimely (evidenceDay hearingDay : Day) : Bool := daysBefore 10 evidenceDay hearingDay

/-- § 1-9(a)(2): the 30-day limit, then "provided, however, applicants for
taxicab permits shall provide the director ... with the information required in
the notice at least ten days prior to the date on which the hearing is to be
held". **A choice:** the proviso replaces the 30-day limit for them; it is not
a second limit on top of it. -/
def evidenceAccepted (taxicab : Bool) (noticeDay evidenceDay hearingDay : Day) : Bool :=
  if taxicab then taxicabTimely evidenceDay hearingDay else evidenceTimely noticeDay evidenceDay

/-- Notice 1 June, evidence 6 July (day 35), hearing 1 August. -/
example : evidenceAccepted true (date 2026 6 1) (date 2026 7 6) (date 2026 8 1) = true ∧
    evidenceAccepted false (date 2026 6 1) (date 2026 7 6) (date 2026 8 1) = false := by decide

/-- § 1-9(a)(2): the hearing notice follows the evidence: "If the applicant
provides the city with evidence ... the applicant shall be given notice that a
hearing will be held". So the hearing day is set after `evidenceDay`. An
applicant who files on the 30th day complies or not as the city schedules. -/
theorem taxicab_ten_days_set_by_city (e : Day) :
    taxicabTimely e (e.plus 10) = true ∧ taxicabTimely e (e.plus 9) = false := by
  simp [taxicabTimely, daysBefore, Day.plus]

/-- § 1-9(c), an unlettered paragraph: the hearing official informs of the
"right to file an action in the district court in Harris County for review ...
within 30 days after the date the decision was rendered". § 1-9(d): "There
shall be no appeal to city council". -/
def reviewTimely (decisionDay filingDay : Day) : Bool := withinDaysStrict decisionDay filingDay 30

/-- § 1-9(c), an unlettered paragraph: an applicant who "fails to appear at the
hearing" is denied; on a revocation the city must still make "a prima facie
case". -/
inductive HearingKind where
  | application | revocation
  deriving DecidableEq, Repr

def deniedForNonAppearance (k : HearingKind) (appeared : Bool) : Bool :=
  k == .application && !appeared

theorem revocation_needs_proof_even_if_absent :
    deniedForNonAppearance .revocation false = false := rfl

/-! ## § 1-10: look-back periods -/

/-- The criminal history of one listed offense: periods in whole calendar
months before the application, and the state of the conviction. -/
structure History where
  /-- months since conviction -/
  convictedAgo : Option Nat := none
  /-- months since release from confinement for it -/
  releasedAgo : Option Nat := none
  /-- the conviction is of a felony (for § 1-10(a)(3)'s two- and five-year periods) -/
  felony : Bool := false
  /-- on deferred adjudication; `some m`: supervision completed `m` months ago;
  `none` inside: still under supervision -/
  deferred : Option (Option Nat) := none
  /-- sexual or violent felony (§ 1-10(a), wrecker driver licenses) -/
  sexualOrViolentFelony : Bool := false
  /-- set aside as invalid, or chapter 53 relief found -/
  relieved : Bool := false
  /-- convicted of it "since the application was filed" -/
  convictedSinceFiling : Bool := false
  /-- the judgment of conviction has been satisfied (§ 1-10(b)(8)) -/
  satisfied : Bool := false
  /-- a further appeal of the conviction is available (§ 1-10(b)(8)) -/
  appealAvailable : Bool := false
  deriving DecidableEq, Repr

/-- Within a period of `y` years "immediately preceding the date of the
filing", counted in months. **A choice:** a conviction exactly `12*y` months
old is outside. -/
def within (y : Nat) (ago : Option Nat) : Bool :=
  match ago with
  | some m => m < 12 * y
  | none => false

/-- § 1-10(a): denied if convicted "within the seven-year period", or jailed
within it for the conviction, or on deferred adjudication not completed "or
completed ... less than five years before". `wrecker`: item (2), where "the
seven-year limitation shall not apply to any felony conviction for any sexual
offense or offense involving violence". -/
def groundA (wrecker : Bool) (h : History) : Bool :=
  !h.relieved &&
  (within 7 h.convictedAgo || within 7 h.releasedAgo ||
   (wrecker && h.sexualOrViolentFelony && h.convictedAgo.isSome) ||
   match h.deferred with
   | some none => true
   | some (some m) => m < 60
   | none => false)

/-- § 1-10(a)(3), game rooms, read on its own words: a listed offense "and
[1] Less than two years have elapsed since the date of conviction or the date
of release ... whichever is the later date if ... a misdemeanor ...; or [2]
Less than five years ... if ... a felony". The later date is the smaller
number of months ago. -/
def gameRoomItem (h : History) : Bool :=
  let ago := match h.convictedAgo, h.releasedAgo with
    | some c, some r => some (min c r)
    | some c, none => some c
    | none, r => r
  !h.relieved && within (if h.felony then 5 else 2) ago

/-- § 1-10(a)(3), read through the lead-in's seven years. -/
def gameRoomLeadIn (h : History) : Bool := groundA false h

theorem game_room_two_readings :
    let h : History := { convictedAgo := some 36, releasedAgo := some 36 }
    gameRoomLeadIn h = true ∧ gameRoomItem h = false := by decide

/-- § 1-10(b): "within the five-year period". No deferred-adjudication clause.
Item (8) narrows what a conviction is (`groundB8`). -/
def groundB (h : History) : Bool :=
  !h.relieved && (within 5 h.convictedAgo || within 5 h.releasedAgo)

/-- The second ground in each of § 1-10(a), (b) and (c): a license or permit is
"subject to denial, revocation, or refusal for renewal" if its holder "has been
convicted of any of the designated offenses since the application was filed",
unless the conviction was set aside or chapter 53 relief is found. -/
def groundSinceFiling (h : History) : Bool := !h.relieved && h.convictedSinceFiling

/-- A conviction after filing is a ground though none preceded the application. -/
example : groundSinceFiling { convictedSinceFiling := true } = true ∧
    groundA false { convictedSinceFiling := true } = false ∧
    groundSinceFiling { convictedSinceFiling := true, relieved := true } = false := by decide

/-- § 1-10(b)(8), occupational licenses and permits: "conviction means that a
final adjudication of guilt ... has been entered that has not been satisfied
and for which no further appeal is available". -/
def itemEightConviction (h : History) : Bool := !h.satisfied && !h.appealAvailable

/-- § 1-10(b)(8): such a conviction is a ground "for a period of five years
following the date of such conviction". The same definition governs a
conviction since filing (`itemEightConviction` with `groundSinceFiling`).
**A choice:** the § 1-10(b) lead-in's clause on time in jail "for such a
conviction" also applies, although item (8) counts only from the conviction. -/
def groundB8 (h : History) : Bool := itemEightConviction h && groundB h

/-- A year-old theft-of-service conviction: a ground while unsatisfied and
final, not once the fine is paid or while an appeal lies. -/
example : groundB8 { convictedAgo := some 12 } = true ∧
    groundB8 { convictedAgo := some 12, satisfied := true } = false ∧
    groundB8 { convictedAgo := some 12, appealAvailable := true } = false := by decide

/-- § 1-10(c)(ii): "is subject to deferred adjudication", read as *currently
under* supervision. -/
def groundCCurrent (h : History) : Bool :=
  !h.relieved && (within 10 h.convictedAgo || within 10 h.releasedAgo || h.deferred == some none)

/-- § 1-10(c)(ii), read as *ever placed on* deferred adjudication. The
ordinance's words only; `mayConsiderDeferred` is the state's limit. -/
def groundCEver (h : History) : Bool :=
  !h.relieved && (within 10 h.convictedAgo || within 10 h.releasedAgo || h.deferred.isSome)

/-- Deferred adjudication completed 40 years ago: on the ordinance's words, no
ground under (a) or the "current" reading of (c), a permanent ground under the
"ever" reading. -/
theorem deferred_adjudication_c_has_no_end :
    let h : History := { deferred := some (some 480) }
    groundA false h = false ∧ groundCCurrent h = false ∧ groundCEver h = true := by decide

/-- Occupations Code § 53.021(c)–(e), for a deferred adjudication on a plea of
guilty or nolo contendere that ended `completedAgo` months before the
application in dismissal and discharge. The city "may not consider a person to
have been convicted" unless the offense is one "described by Article
62.001(5)", supervision ended "less than five years before", or a conviction
would make the person ineligible "by operation of law", and in each case the
city also finds a continued threat or a chance to repeat the conduct
(`threatOrRepeat`). `exemptLicense`: (e), a license to provide law enforcement
or public health, education, or safety services, or financial services in an
industry regulated by a person listed in Government Code § 411.0765(b)(18),
where (c) does not apply. -/
def mayConsiderDeferred (completedAgo : Nat)
    (art62Offense ineligibleByLaw threatOrRepeat exemptLicense : Bool) : Bool :=
  exemptLicense || ((art62Offense || completedAgo < 60 || ineligibleByLaw) && threatOrRepeat)

/-- The 40-year-old deferral for an offense outside art. 62.001(5) that would
not disqualify by law may not be counted, even with a threat finding. -/
example : mayConsiderDeferred 480 false false true false = false := by decide

/-- § 1-10(a)(2): a wrecker driver's felony sexual or violent conviction is a
ground however old; any other wrecker driver's conviction lapses at seven years. -/
example : groundA true { convictedAgo := some 240, sexualOrViolentFelony := true } = true := by
  decide
example : groundA false { convictedAgo := some 240, sexualOrViolentFelony := true } = false := by
  decide
/-- Relief under chapter 53 removes every ground. -/
theorem relief_removes_ground_a (w : Bool) (h : History) (hr : h.relieved = true) :
    groundA w h = false := by simp [groundA, hr]

/-- Each ground is longer than the last: (b)'s five years inside (a)'s seven
inside (c)'s ten. -/
theorem periods_nest (ago : Option Nat) :
    (within 5 ago → within 7 ago) ∧ (within 7 ago → within 10 ago) := by
  cases ago <;> simp [within] <;> omega

/-- § 1-10(a)(2)j: "Four or more moving violations ..., each of which arises
from a separate incident, occurring within any 12-month period during the
three years immediately preceding the application". `vs`: months ago of each
separate incident, one entry per incident (`wreckerMovingViolations`). -/
def wreckerMoving (vs : List Nat) : Bool :=
  (List.range 25).any fun w => decide (4 ≤ (vs.filter fun v => w ≤ v && v < w + 12 && v < 36).length)

/-- § 1-10(a)(2)j from the violations themselves, each as (months ago, incident):
those "which arises from a separate incident" count once per incident. -/
def wreckerMovingViolations (vs : List (Nat × Nat)) : Bool :=
  wreckerMoving <| Prod.fst <$>
    vs.foldr (fun v kept => if kept.any (·.2 == v.2) then kept else v :: kept) []

/-- Four violations written at one stop are one incident; at four stops, four. -/
example : wreckerMovingViolations [(1, 7), (1, 7), (1, 7), (1, 7)] = false ∧
    wreckerMovingViolations [(1, 7), (1, 8), (1, 9), (1, 10)] = true := by decide

/-- § 1-10(c)(1)i (chapter 46 and SGT licenses): "Three or more moving
violations ... within the two years immediately preceding the application". -/
def chauffeurMoving (vs : List Nat) : Bool := decide (3 ≤ (vs.filter fun v => v < 24).length)

/-- Three violations in one month: a ground for a taxicab or chapter 46
license, not for a wrecker driver. Four spread over 35 months, two in the last two years: neither. -/
example : chauffeurMoving [1, 1, 1] = true ∧ wreckerMoving [1, 1, 1] = false := by decide
example : chauffeurMoving [0, 10, 30, 35] = false ∧ wreckerMoving [0, 10, 30, 35] = false := by
  decide
example : wreckerMoving [24, 26, 30, 35] = true := by decide
/-- A violation 36 months old is outside the wrecker window. -/
example : wreckerMoving [26, 30, 35, 36] = false := by decide

/-! ## § 1-11: declaration -/

inductive Application where
  | original | renewal
  deriving DecidableEq, Repr

/-- § 1-11(a), (c): a license, permit or certificate "shall not be issued
unless the applicant submits ... the following declaration"; "applicable to
original applications and renewal applications". -/
def mayIssue (_kind : Application) (declarationSubmitted : Bool) : Bool := declarationSubmitted

theorem no_declaration_no_renewal : mayIssue .renewal false = false := rfl

/-! ## § 1-12: late renewals -/

/-- § 1-12(b): a director "shall accept and process a late filed application
... if ... filed or tendered for filing within the 30 day period following the
last day otherwise authorized" and the failure "was based upon an error or
misunderstanding and was not the result of a conscious indifference".
`barred`: § 1-12(e), a superseding state or federal law forbids the late
filing; it does not touch a timely one. -/
def mustAcceptRenewal (lastDay filedDay : Day) (errorNotIndifference barred : Bool) : Bool :=
  decide (filedDay ≤ lastDay) ||
    (!barred && withinDaysStrict lastDay filedDay 30 && errorNotIndifference)

/-- § 1-12(c): "A permit renewal issued under this section shall not be
retroactive". Business is lawful on `day` only while the old permit ran or
once the renewal issued. -/
def lawfulToOperate (lastDay renewedDay day : Day) : Bool := day ≤ lastDay || renewedDay ≤ day

/-- § 1-12(f): for proximity rules, "a lapsed permit shall be considered to
still exist during the grace period ... and until the resolution of any late
renewal application". `barred`: § 1-12(e), "The provisions of this section
shall not apply" where a superseding state or federal law prohibits the late
filing, so a lapsed permit is then not deemed to exist. -/
def deemedExisting (lastDay day : Day) (pendingLateApplication : Bool) (barred : Bool := false) :
    Bool :=
  decide (day ≤ lastDay) ||
    (!barred && (withinDaysStrict lastDay day 30 || pendingLateApplication))

/-- A permit whose last day is 30 June 2026. -/
theorem grace_day_thirty : mustAcceptRenewal (date 2026 6 30) (date 2026 7 30) true false = true := by
  decide
theorem grace_day_thirty_one :
    mustAcceptRenewal (date 2026 6 30) (date 2026 7 31) true false = false := by decide
theorem indifference_gets_no_grace :
    mustAcceptRenewal (date 2026 6 30) (date 2026 7 1) false false = false := by decide

/-- In the grace period the permit "exists" for a rival's proximity check, yet
its holder may not operate on it. -/
theorem exists_but_may_not_operate :
    deemedExisting (date 2026 6 30) (date 2026 7 10) false = true ∧
      lawfulToOperate (date 2026 6 30) (date 2026 7 20) (date 2026 7 10) = false := by decide

/-- Where the late filing is barred there is no grace existence; an unexpired
permit still exists. -/
example : deemedExisting (date 2026 6 30) (date 2026 7 10) false true = false ∧
    deemedExisting (date 2026 6 30) (date 2026 6 30) false true = true := by decide

/-! ## § 1-13: annual CPI increase -/

/-- § 1-13(b), (d): the kinds of fee. -/
inductive FeeKind where
  | contract | franchise | license | parking | parkingMeter | permit | service | user
  | otherAutomatic
  deriving DecidableEq, Repr

/-- § 1-13(d): the section "shall not apply to" a fee "subject to other
automatic increase provisions or to other limitations or provisions in this Code
or other applicable law" (`.otherAutomatic`, `otherLimitation`), "Contract
fees", "Franchise fees" and "User fees".
**A choice:** a fee is classed by the one kind named, so a parking or service
fee is increased although it may also meet the user-fee definition. -/
def cpiApplies (k : FeeKind) (otherLimitation : Bool := false) : Bool :=
  !otherLimitation &&
  match k with
  | .contract | .franchise | .user | .otherAutomatic => false
  | _ => true

/-- A permit fee fixed or capped by state law is not increased. -/
example : cpiApplies .permit true = false ∧ cpiApplies .permit = true := by decide

/-- § 1-13(b): "User fee means a fee paid to the city for the use of a
city-owned or controlled facility, structure, recreational or other area or for
the use of a transportation or other facility or service provided by the city";
"Parking fee means a fee paid to the city to park a vehicle in a city-owned
parking lot, garage or other structure". The facts of a fee. -/
structure FeeFacts where
  forUseOfCityFacility : Bool
  forParkingInCityLot : Bool
  /-- "for the use of a transportation or other facility or service provided by
  the city" -/
  forUseOfCityService : Bool := false

def meetsUserFee (f : FeeFacts) : Bool := f.forUseOfCityFacility || f.forUseOfCityService
def meetsParkingFee (f : FeeFacts) : Bool := f.forParkingInCityLot

/-- A fare for a city-provided shuttle is a user fee. -/
example : meetsUserFee
    { forUseOfCityFacility := false, forParkingInCityLot := false, forUseOfCityService := true } =
      true := by decide

/-- "Service fee means a fee paid to the city for the provision of a service
provided to a person by the city": paying to use that service also meets the
user-fee definition, yet a fee classed as a service fee is increased. -/
theorem service_fee_may_be_user_fee :
    meetsUserFee { forUseOfCityFacility := false, forParkingInCityLot := false,
                   forUseOfCityService := true } = true ∧
      cpiApplies .service = true ∧ cpiApplies .user = false := by decide

/-- A city lot is a city-owned facility, so parking in it is using one. -/
def consistent (f : FeeFacts) : Bool := !f.forParkingInCityLot || f.forUseOfCityFacility

/-- Every parking fee is also a user fee, which § 1-13(d)(4) excludes. -/
theorem parking_fee_is_user_fee (f : FeeFacts) (hc : consistent f = true)
    (hp : meetsParkingFee f = true) : meetsUserFee f = true ∧ cpiApplies .user = false := by
  simp [consistent, meetsParkingFee, meetsUserFee, cpiApplies] at *; simp_all

/-- § 1-13(a): increased "by a percentage equal to the percentage increase" in
the CPI; "If there is a decrease ... or ... no increase ..., the fees then
existing shall remain unchanged." Cents; `bp` the CPI change that this
January 1 applies (`januaryBp`), in basis points (signed). **A choice:**
rounding down, which § 1-13(g) leaves to the finance director. -/
def adjust (fee : Cents) (bp : Int) : Cents :=
  if 0 < bp then fee + fee * bp.toNat / 10000 else fee

theorem adjust_never_lowers (fee : Cents) (bp : Int) : fee ≤ adjust fee bp := by
  unfold adjust; split
  · exact Nat.le_add_right _ _
  · exact Nat.le_refl _

/-- § 1-13(e): for a new fee or adjustment effective "on a date other than
January 1, the next following January 1 increase will be prorated", to the CPI
increase "that has occurred between the fee effective date and that January 1".
`yearBp`: the 12-month figure; `sinceBp`: the change since `effective`. For the
first January 1 after `effective`; later ones take `yearBp`.
**A choice:** where the 12-month figure shows a decrease or no increase there is
no January 1 increase to prorate, and by § 1-13(a) "the fees then existing shall
remain unchanged", whatever the change since `effective`. -/
def januaryBp (effective : Day) (yearBp sinceBp : Int) : Int :=
  let (_, m, d) := effective.ymd
  if (m = 1 ∧ d = 1) ∨ yearBp ≤ 0 then yearBp else sinceBp

/-- A $100 fee effective 1 July 2026: $102, not $104, on 1 January 2027. -/
example : adjust (dollars 100) (januaryBp (date 2026 7 1) 400 200) = dollars 102 ∧
    adjust (dollars 100) (januaryBp (date 2026 1 1) 400 200) = dollars 104 := by decide

/-- The 12-month figure fell: no increase, though the CPI rose since July. -/
example : adjust (dollars 100) (januaryBp (date 2026 7 1) (-100) 200) = dollars 100 := by decide

/-- § 1-13(c): "each end of the range of such fee shall be subject to this
provision"; adjusting both ends keeps the range in order. -/
theorem adjust_keeps_range (lo hi : Cents) (bp : Int) (h : lo ≤ hi) :
    adjust lo bp ≤ adjust hi bp := by
  unfold adjust
  split
  · have : lo * bp.toNat / 10000 ≤ hi * bp.toNat / 10000 :=
      Nat.div_le_div_right (Nat.mul_le_mul_right _ h)
    exact Nat.add_le_add h this
  · exact h

/-- Applied year after year, fees only ratchet upward. -/
def adjustYears (fee : Cents) : List Int → Cents
  | [] => fee
  | b :: bs => adjustYears (adjust fee b) bs

theorem fees_ratchet (fee : Cents) (bs : List Int) : fee ≤ adjustYears fee bs := by
  induction bs generalizing fee with
  | nil => exact Nat.le_refl _
  | cons b bs ih => exact Nat.le_trans (adjust_never_lowers fee b) (ih _)

/-- A fall in the CPI after a rise does not undo the rise. -/
example : adjustYears (dollars 100) [300, -300] = dollars 103 := by decide

/-! ## § 1-14: administrative fee -/

/-- § 1-14: collected "for any license, permit or service for which the fee is
greater than $50.00". It "shall not apply to fees that are subject to other
administrative fee provisions" (`otherProvision`) "or to other limitations or
provisions in this Code or other applicable law" (`otherLimitation`). -/
def adminFeeDue (fee : Cents) (otherProvision : Bool) (otherLimitation : Bool := false) : Bool :=
  decide (dollars 50 < fee) && !otherProvision && !otherLimitation

/-- A $100 fee limited by state law draws no administrative fee. -/
example : adminFeeDue (dollars 100) false true = false ∧ adminFeeDue (dollars 100) false = true := by
  decide

theorem fifty_dollars_exactly_no_admin_fee : adminFeeDue (dollars 50) false = false := by decide

/-- A $50.00 fee, raised 2% under § 1-13, becomes $51.00 and now draws the
administrative fee, though the threshold did not move. -/
theorem cpi_pushes_fee_over_admin_threshold :
    adminFeeDue (dollars 50) false = false ∧ adjust (dollars 50) 200 = dollars 51 ∧
      adminFeeDue (adjust (dollars 50) 200) false = true := by
  decide

/-! ## § 1-15: national background checks -/

/-- § 1-15(a)(1)–(13): the authorizations that require fingerprints. Item (1)
is "All licenses issued pursuant to article II of Chapter 8 of this Code except
retail supply dealer licenses" (`fingerprintsRequired`). -/
inductive Checked where
  | ch8ArtII | wreckerDriver | gameRoom | privateStorageLot | sobEntertainerManager
  | valetParking | vehicleImmobilization | ch46OrSgt | preciousMetals | boardingHome
  | danceHall | metalRecycler | byob
  deriving DecidableEq, Repr

/-- A paragraph of § 1-10: subsection and item. -/
inductive Sub where
  | a | b | c
  deriving DecidableEq, Repr

/-- § 1-15(e): the results are "used to determine compliance with section
1-10". The § 1-10 paragraphs that give the grounds for each. The table in
(b)(8) of "Occupational licenses or permits" adds that item to the article II
automotive licenses, chapter 46 permits (not SGT licenses), valet parking,
vehicle immobilization, dance halls and metal recyclers; metal recyclers also
have (b)(9) for misdemeanors "greater than a Class C" and (c)(2) for felonies.
**A choice:** the table's "Precious Metals Dealers" and "Sexually Oriented
Businesses" lines cite §§ 7-16 to 7-50 and 28-81 to 28-150, not the articles for
crafted precious metals dealers or for entertainers and managers, so (b)(8) is
not added to those two. -/
def groundsIn : Checked → List (Sub × Nat)
  | .ch8ArtII => [(.a, 1), (.b, 8)] | .wreckerDriver => [(.a, 2)] | .gameRoom => [(.a, 3)]
  | .preciousMetals => [(.a, 5)] | .privateStorageLot => [(.b, 1)]
  | .sobEntertainerManager => [(.b, 2)] | .valetParking => [(.b, 4), (.b, 8)]
  | .vehicleImmobilization => [(.b, 5), (.b, 8)] | .boardingHome => [(.b, 6)]
  | .danceHall => [(.b, 7), (.b, 8)] | .byob => [(.b, 10)] | .ch46OrSgt => [(.c, 1), (.b, 8)]
  | .metalRecycler => [(.b, 8), (.b, 9), (.c, 2)]

/-- § 1-15(a), (c): each applicant for these "shall be required to provide a
complete set of fingerprints"; a retail supply dealer license, though issued
under article II of Chapter 8, is excepted by (a)(1). -/
def fingerprintsRequired (c : Checked) (retailSupplyDealer : Bool := false) : Bool :=
  !(c == .ch8ArtII && retailSupplyDealer)

example : fingerprintsRequired .ch8ArtII true = false ∧ fingerprintsRequired .ch8ArtII = true := by
  decide

/-- Dance halls and valet parking share item (b)(8). -/
example : (Sub.b, 8) ∈ groundsIn .danceHall ∧ (Sub.b, 8) ∈ groundsIn .valetParking := by decide

/-- No two of the thirteen authorizations checked under § 1-15 have the same
list of § 1-10 paragraphs, though several share item (b)(8). -/
theorem checks_match_grounds_one_to_one (c d : Checked) (h : groundsIn c = groundsIn d) :
    c = d := by
  cases c <;> cases d <;> simp_all [groundsIn]

/-- A metal recycler's license is checked against two look-back periods:
five years for (b)(8) and (b)(9), ten for (c)(2). -/
example : groundsIn .metalRecycler = [(.b, 8), (.b, 9), (.c, 2)] := rfl

/-! ### Questions for case law -/

namespace CaseLaw

def provisoDirection : OpenQuestion where
  sections := [(.LG, "54.001")]
  question := "Houston Code § 1-6(a): when the state penalty for the same offense exceeds \
    $500, is the proviso that no penalty be 'greater or less' than the state's a comparison \
    of highest fines (which no fine within the $500 cap can meet) or a requirement that the \
    city fine fall within the state's range?"
  assumed := "Both stated (`meetsGeneralPenalty`, `meetsGeneralPenaltyRange`); they part \
    where the state fine is higher (`general_penalty_proviso_conflict`, \
    `proviso_range_reading_no_conflict`)."

def computationAfterEvent : OpenQuestion where
  sections := [(.OC, "53.021")]
  question := "Houston Code § 1-2: does the computation-of-time rule, written for time \
    'before any proceedings', extend deadlines running after an event (§§ 1-9, 1-12) past \
    a Sunday or holiday?"
  assumed := "Both readings modelled (`Common.periodEndStrict`, `Common.periodEnd`)."

def gameRoomPeriod : OpenQuestion where
  sections := [(.OC, "53.021")]
  question := "Houston Code § 1-10(a)(3): for a game-room license, is a misdemeanor \
    conviction two to seven years old a ground for denial under the lead-in's seven years?"
  assumed := "Both readings modelled (`gameRoomLeadIn`, `gameRoomItem`)."

def deferredInC : OpenQuestion where
  sections := [(.OC, "53.021")]
  question := "Houston Code § 1-10(c)(ii): is an applicant who completed deferred \
    adjudication long ago still one who 'is subject to deferred adjudication'?"
  assumed := "Both readings modelled (`groundCCurrent`, `groundCEver`); on either, \
    Occupations Code § 53.021(c)-(e) limits what may be counted (`mayConsiderDeferred`)."

def taxicabProviso : OpenQuestion where
  sections := [(.OC, "53.021")]
  question := "Houston Code § 1-9(a)(2): does the taxicab proviso, ten days before the \
    hearing, replace the 30-day limit for evidence or add to it?"
  assumed := "It replaces it (`evidenceAccepted`)."

def itemEightJail : OpenQuestion where
  sections := [(.OC, "53.021")]
  question := "Houston Code § 1-10(b)(8): does the lead-in's five years after release from \
    jail apply to item (8), which counts five years from the date of conviction?"
  assumed := "It applies (`groundB8`)."

def itemEightReach : OpenQuestion where
  sections := [(.OC, "53.021")]
  question := "Houston Code § 1-10(b)(8): do the table's 'Precious Metals Dealers' and \
    'Sexually Oriented Businesses' lines, which cite §§ 7-16 to 7-50 and 28-81 to 28-150, \
    reach crafted precious metals dealers and entertainer and manager permits?"
  assumed := "They do not (`groundsIn`)."

def userFeeOverlap : OpenQuestion where
  sections := [(.LG, "54.001")]
  question := "Houston Code § 1-13(b), (d)(4): is a parking or service fee that also meets \
    the user-fee definition excluded from the CPI increase?"
  assumed := "No: a fee is classed by the one kind named (`cpiApplies`)."

def prorationAfterDecrease : OpenQuestion where
  sections := [(.LG, "54.001")]
  question := "Houston Code § 1-13(a), (e): when the 12-month CPI figure shows no increase, \
    is a fee set mid-year still increased by the CPI rise since its effective date?"
  assumed := "No: it remains unchanged (`januaryBp`)."

theorem provisoDirection_settled : Settled provisoDirection := sorry
theorem computationAfterEvent_settled : Settled computationAfterEvent := sorry
theorem gameRoomPeriod_settled : Settled gameRoomPeriod := sorry
theorem deferredInC_settled : Settled deferredInC := sorry
theorem taxicabProviso_settled : Settled taxicabProviso := sorry
theorem itemEightJail_settled : Settled itemEightJail := sorry
theorem itemEightReach_settled : Settled itemEightReach := sorry
theorem userFeeOverlap_settled : Settled userFeeOverlap := sorry
theorem prorationAfterDecrease_settled : Settled prorationAfterDecrease := sorry

end CaseLaw

end TxLaw.Rules.Houston.Ch01GeneralProvisions
