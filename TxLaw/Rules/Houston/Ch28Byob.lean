import TxLaw.Rules.Core
import TxLaw.Houston.Gen
import TxLaw.Rules.Houston.Common

/-!
# Houston Code of Ordinances, Chapter 28, Article XXII: BYOB establishments

Written from the printed code (Supplement No. 92), §§ 28-681 to 28-710
(Ord. No. 2023-376): which late-night establishments without a TABC license
that let patrons bring alcohol need a permit, the permit's grounds for denial
and revocation, the renewal window, the security minimums (metal detectors,
0.7 foot-candles, one officer per 100 patrons, 90 days of video), the hours
for bringing and drinking alcohol, and the hourly fine.

What the text leaves open, each stated as a theorem:

* **The hours match state law.** § 28-708's hours are the Alcoholic Beverage
  Code § 105.06(c) extended-hours consumption ban, and § 28-696 makes a BYOB
  establishment a public place, so the two prohibitions coincide minute for
  minute (`hours_match_state`).
* **Fines by the hour.** § 28-710(a) makes "each hour or portion thereof" a
  separate offense; at § 1-6's $500, a violation that runs a full day can
  reach $12,000 (`one_day_by_the_hour`).
* **"Chapter" for "article".** §§ 28-681, 28-683(b), 28-687 and 28-688 to
  28-690 say "this chapter" where they mean this article; read literally,
  § 28-683(b) would exempt residences, churches and the rest from all of
  chapter 28 (`CaseLaw.chapterOrArticle`).
* **Covered only if open after midnight.** An establishment that closes by
  midnight is outside the article whatever it allows (`midnight_closer_outside`).

Not modelled: application contents (§ 28-685), the criminal-history list of
§ 1-10(b)(10), the duty to supplement the application (§ 28-691), display of the
permit (§ 28-695(a)), the trespass affidavit (§ 28-702), consent to entry
(§ 28-704), the lighting's effect on neighbors (§ 28-700(2)), and the police
official's further requirements (§ 28-700(5)).
A reading aid, not legal advice.
-/

namespace TxLaw.Rules.Houston.Ch28Byob

open TxLaw.Rules TxLaw.Rules.Houston.Common

/-- State law the article tracks. -/
def cites : List (Code × String) := [(.AL, "105.06"), (.AL, "1.04"), (.OC, "2001.002")]

#guard citesExist cites

/-- The Houston sections this file writes out. -/
def houstonCites : List String :=
  ["28-683", "28-684", "28-687", "28-688", "28-690", "28-692", "28-693", "28-695", "28-696",
   "28-697", "28-698", "28-699", "28-700", "28-701", "28-703", "28-705", "28-706", "28-707",
   "28-708", "28-710"]

#guard houstonCites.all fun l =>
  TxLaw.Houston.Gen.code.any fun ch => ch.sections.any fun s => s.label == l

/-! ## 1. Applicability: § 28-683 -/

/-- § 28-683(b) exclusions. -/
inductive Excluded where
  | residence | fraternalOrVeteran | university | church | farmersMarket | bingo | banquetHall
  | largeTheater
  deriving DecidableEq, Repr

/-- § 28-683(a): not TABC-licensed, "open to the public between 12:01 a.m. and
7:00 a.m.", and allows patrons to bring alcohol. Opening and closing in
minutes after midnight of the late-night span. -/
def openLateNight (opensAt closesAt : Nat) : Bool := opensAt < 420 && 1 < closesAt

def isByob (tabcLicensed allowsBringing : Bool) (opensAt closesAt : Nat) (excl : List Excluded) : Bool :=
  !tabcLicensed && openLateNight opensAt closesAt && allowsBringing && excl.isEmpty

/-- § 28-684: operating without a permit. -/
def permitOffense (byob permit : Bool) : Bool := byob && !permit

/-! ## 2. Permits: §§ 28-687 to 28-693 -/

/-- § 28-687(b): mandatory denials. -/
def mustDeny (applicantAge : Nat) (complies : Bool) (monthsSinceRevocation monthsSinceTabcLoss : Option Nat) : Bool :=
  applicantAge < 21 || !complies ||
    (match monthsSinceRevocation with | some m => m < 12 | none => false) ||
    (match monthsSinceTabcLoss with | some m => m < 12 | none => false)

/-- § 28-687(c): the director "may deny" if "(1) The applicant provided
incorrect or incomplete information on the application; or (2) The owner or
operator ... has been convicted of a criminal offense listed in section
1-10(b)(10)". -/
def mayDeny (incorrectOrIncomplete listedConviction : Bool) : Bool :=
  incorrectOrIncomplete || listedConviction

example : mayDeny true false = true ∧ mayDeny false false = false := by decide

/-- § 28-690(b): renewal "not sooner than the 90th day and not later than the
20th day before the permit expires"; otherwise a new application. -/
def renewalWindow (daysBefore : Nat) : Bool := 20 ≤ daysBefore && daysBefore ≤ 90

/-- § 28-692(b): selling alcohol (§ 28-706) requires revocation. -/
def mustRevoke (sold : Bool) : Bool := sold

/-- § 28-692(a)(1), second prong: convicted "within the 24-month period
immediately preceding the date of application" (calendar months, § 1-2). -/
def convictedBeforeApplication (conviction applied : Day) : Bool :=
  conviction.n < applied.n && applied.n ≤ (plusMonths conviction 24).n

/-- § 28-692(a): the director "may revoke" for (1) two or more convictions
"within the term of the permit", or one in the 24 months before the
application; (2) noncompliance; (3) "The owner does not qualify for a permit
under this article"; (4) a permit obtained or issued by error.
`priorConvictions`: days of convictions of violating this article. -/
def mayRevoke (convictionsInTerm : Nat) (priorConvictions : List Day) (applied : Day)
    (noncompliant unqualified error : Bool) : Bool :=
  2 ≤ convictionsInTerm || priorConvictions.any (convictedBeforeApplication · applied) ||
    noncompliant || unqualified || error

/-- One conviction ten months before the application is enough, as is an
unqualified owner; a conviction 25 months before is not. -/
example :
    mayRevoke 0 [date 2026 3 1] (date 2027 1 1) false false false = true ∧
    mayRevoke 0 [] (date 2027 1 1) false true false = true ∧
    mayRevoke 1 [date 2024 12 1] (date 2027 1 1) false false false = false := by decide

/-- §§ 28-692(c), 28-693(a): hearing request "not later than the 10th business
day"; otherwise final on the eleventh business day. -/
def hearingRequestTimely (businessDays : Nat) : Bool := businessDays ≤ 10

/-- § 28-693(b): a hearing within 20 business days, at most eight hours;
(d) decision within 30 business days. -/
def hearingOk (businessDays hours : Nat) : Bool := businessDays ≤ 20 && hours ≤ 8

/-! ## 3. Operations: §§ 28-695 to 28-707 -/

/-- § 28-695(b): entrance sign "in four inch or larger block letters". -/
def signOk (letterInches : Nat) (legibleAt25 : Bool) : Bool := 4 ≤ letterInches && legibleAt25

/-- § 28-698: no one under 18 on the premises, no one under 21 drinking; at a
sexually oriented BYOB, no one under 21 at all. -/
def ageOk (sob : Bool) (age : Nat) (drinking : Bool) : Bool :=
  18 ≤ age && (!drinking || 21 ≤ age) && (!sob || 21 ≤ age)

/-- § 28-700(3): "at least one security officer per 100 patrons". -/
def officersRequired (patrons : Nat) : Nat := (patrons + 99) / 100

/-- § 28-700. -/
structure Security where
  metalDetectors : Bool
  parkingFootcandlesTenths : Nat
  officers : Nat
  levelII : Bool
  videoDays : Nat
  /-- (4) "a working security video system with low light recording capabilities" -/
  workingLowLightVideo : Bool
  /-- (4) records open areas and all entrances and exits, inside and outside,
  restrooms excluded -/
  recordsAllAreasAndExits : Bool
  /-- (4) high-resolution cameras with an overall view out to the property line -/
  exteriorCamerasToPropertyLine : Bool
  /-- (4) someone on site can access the system for law enforcement -/
  onSiteAccess : Bool
  /-- (4) cameras and footage open to city inspection at any time -/
  cityMayInspect : Bool

def securityOk (patrons : Nat) (s : Security) : Bool :=
  s.metalDetectors && 7 ≤ s.parkingFootcandlesTenths && officersRequired patrons ≤ s.officers &&
    s.levelII && 90 ≤ s.videoDays && s.workingLowLightVideo && s.recordsAllAreasAndExits &&
    s.exteriorCamerasToPropertyLine && s.onSiteAccess && s.cityMayInspect

/-- Everything met for 100 patrons; without on-site access, not. -/
example : securityOk 100 ⟨true, 7, 1, true, 90, true, true, true, true, true⟩ = true ∧
    securityOk 100 ⟨true, 7, 1, true, 90, true, true, true, false, true⟩ = false := by decide

/-- § 28-696: "A BYOB establishment is a public place." -/
def isPublicPlace : Bool := true

/-- Operating facts for §§ 28-688, 28-697, 28-699, 28-701, 28-705 to 28-707. -/
structure Conduct where
  ownershipChangedWithoutApplication : Bool
  operatorPresent : Bool
  approvedSecurityPlan : Bool
  patronDoorLocked : Bool
  parkingLoiteringOrDrinking : Bool
  parkingSignsPosted : Bool
  alcoholSold : Bool
  staffDrankOnDutyOrSuppliedPatron : Bool
  /-- § 28-701: an exterior or interior patron door obstructed "during the hours of operation" -/
  patronDoorObstructed : Bool
  /-- § 28-699(b): security provided "in accordance with the security plan" -/
  securityPerPlan : Bool

def conductOk (c : Conduct) : Bool :=
  !c.ownershipChangedWithoutApplication && c.operatorPresent && c.approvedSecurityPlan &&
    !c.patronDoorLocked && !c.parkingLoiteringOrDrinking && c.parkingSignsPosted && !c.alcoholSold &&
    !c.staffDrankOnDutyOrSuppliedPatron && !c.patronDoorObstructed && c.securityPerPlan

/-- All in order; a blocked but unlocked door, or a plan not followed, is not. -/
example :
    conductOk ⟨false, true, true, false, false, true, false, false, false, true⟩ = true ∧
    conductOk ⟨false, true, true, false, false, true, false, false, true, true⟩ = false ∧
    conductOk ⟨false, true, true, false, false, true, false, false, false, false⟩ = false := by decide

/-- § 28-703(c): 60 days to cure after inspection. -/
def cureTimely (days : Nat) : Bool := days ≤ 60

/-! ## 4. Hours: § 28-708 -/

/-- § 28-708: no bringing or drinking "between 2:15 a.m. and 7:00 a.m. each day
except Sunday, or between 2:15 a.m. and noon on Sunday". Minutes after
midnight. -/
def byobBanned (sunday : Bool) (minute : Nat) : Bool :=
  inWindow (hm 2 15) (if sunday then hm 12 0 else hm 7 0) minute

/-- Alcoholic Beverage Code § 105.06(c), extended hours: "on Sunday between
2:15 a.m. and 12 noon and on any other day between 2:15 a.m. and 7 a.m." -/
def stateBanned (sunday : Bool) (minute : Nat) : Bool :=
  if sunday then 135 ≤ minute && minute ≤ 720 else 135 ≤ minute && minute ≤ 420

/-! ## 5. Fines: § 28-710 -/

/-- § 28-710(a): § 1-6 ($500, `Common.generalFineCap`), each hour or part a
separate offense. In cents. -/
def maxFine (minutes : Nat) : Cents := generalFineCap * ((minutes + 59) / 60)

/-! ## 6. Statements and proofs -/

theorem hours_match_state : ∀ s : Bool, ∀ m, m < 1440 → byobBanned s m = stateBanned s m := by
  intro s m _; cases s <;> rfl

/-- Selling alcohol both breaks § 28-706 and requires revocation (§ 28-692(b)). -/
theorem sale_breaks_and_revokes (c : Conduct) (h : c.alcoholSold = true) :
    conductOk c = false ∧ mustRevoke c.alcoholSold = true := by
  simp [conductOk, mustRevoke, h]

theorem one_day_by_the_hour : maxFine 1440 = dollars 12_000 ∧ maxFine 61 = dollars 1_000 := by decide

theorem midnight_closer_outside (t a : Bool) (o : Nat) (e : List Excluded) :
    isByob t a o 0 e = false := by
  simp [isByob, openLateNight]

/-- 250 patrons need three officers. -/
example : officersRequired 250 = 3 ∧ officersRequired 100 = 1 ∧ officersRequired 0 = 0 := by decide

/-- Sunday 11 a.m.: banned; Monday 11 a.m.: not. -/
example : byobBanned true 660 = true ∧ byobBanned false 660 = false := by decide

example : renewalWindow 90 = true ∧ renewalWindow 91 = false ∧ renewalWindow 19 = false := by decide

/-- A 20-year-old applicant is always denied. -/
theorem under_21_denied (c : Bool) (r t : Option Nat) : mustDeny 20 c r t = true := by
  simp [mustDeny]

example : ageOk false 19 false = true ∧ ageOk true 19 false = false ∧ ageOk false 20 true = false := by
  decide

namespace CaseLaw

def chapterOrArticle : OpenQuestion where
  sections := [(.AL, "105.06")]
  question := "Houston Code §§ 28-681 and 28-683(b) say 'this chapter' within article XXII. \
    Do the § 28-683(b) exclusions reach only article XXII, or all of chapter 28?"
  assumed := "Read as 'this article'."

theorem chapterOrArticle_settled : Settled chapterOrArticle := sorry

end CaseLaw

end TxLaw.Rules.Houston.Ch28Byob
