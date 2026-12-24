import TxLaw.Rules.Core
import TxLaw.Rules.Houston.Common
import TxLaw.Houston.Gen

/-!
# Houston Code of Ordinances, Chapter 22: street vendors

Written from the printed code (Supplement No. 92; Chapter 22 as set out by
Ord. No. 09-953), in three passes:

1. **Types** – a vendor (where it is based, how long its premises are let),
   a sale (place, hour, permit papers on display), the vendor's permit history.
2. **The text, clause by clause** – the § 22-1 definitions of "temporary",
   "transient" and "street vendor", the § 22-2 defenses and § 22-3 exception,
   the § 22-14 permit and display duties, the § 22-15 application deadlines,
   the § 22-16 bond, § 22-18 hours, the § 22-19 term and the three caps on the
   number of permits, § 22-20 transfer, § 22-21 display, § 22-22 public
   property, § 22-23 display of goods, and the § 22-91 fines.
3. **Statements and proofs.**

What the text leaves open, each stated as a theorem:

* **Article II does not exist.** § 22-91 fines a violation of "article I"
  $250 to $500 and a violation of "article II" $50 to $500, but the chapter has
  only Article I (§§ 22-1 to 22-24) and Article III (§ 22-91); §§ 22-25 to 22-50
  are reserved. The $50 floor reaches nothing (`article_two_is_empty`), so every
  offense in the chapter carries the $250 floor.
* **The commercial-traveler defense has no limit.** § 22-2(1) excuses "an
  ordinary commercial traveler who sells or exhibits for sale goods or
  merchandise to parties", and the sentence ends there. Unless "ordinary
  commercial traveler" is read as a term of art (one who sells to dealers for
  resale), every vendor who sells to anyone is a "traveler who sells ... to
  parties" (`traveler_defense_reads_broadly`). Recorded as an open question.
* **Ten a year cannot be reached at one place.** § 22-19 caps a specific
  location at three sales a year and a vendor at ten, and a vendor at two
  permits in any rolling thirty days. Ten sales need at least four locations
  (`ten_sales_need_four_locations`); and the rolling cap alone would allow up to
  twenty-six, so the yearly ten is the one that binds (`rolling_cap_allows_more`).
* **How old the consent is at the sale.** § 22-15(1) requires the owner's
  consent to be signed "not more than two weeks prior to the application date",
  and the application must come "not less than ten days prior" to the sale; so
  the consent is at least ten days old at the sale (`consent_age_at_sale`). The
  text sets no latest sale date, but this is not a gap: the consent's
  "expiration date [is] to coincide with the expiration date of the permit",
  which lasts at most seven days (§ 22-19). A worked consequence, not a defect.

Choices, each marked "**A choice:**" where made: days are counted under § 1-2
(the day of the act not counted, the day of the event counted); "8:00 a.m.
until 8:00 p.m." includes both ends; "7 consecutive days from the date of
issuance" counts the day of issuance as the first. "Two years" of bond is two
calendar years (§ 1-2 "Year, month").

Not modelled: whether a business is "interstate commerce" (§ 22-1), a "fair"
conducted "primarily for amusement and entertainment" (§ 22-3), or a display
that causes "visual problems" (§ 22-23), each a Bool input; the fee, which is
in the city fee schedule (§ 22-17); enforcement by any officer (§ 22-4); the
director's discretion to revoke (§ 22-24). A reading aid, not legal advice.
-/

namespace TxLaw.Rules.Houston.Ch22StreetVendors

open TxLaw.Rules TxLaw.Rules.Houston.Common

/-- Chapter 22 cites no state statute; the state authority for enforcing a
municipal ordinance by fine. -/
def cites : List (Code × String) := [(.LG, "54.001")]

#guard citesExist cites

/-- The Houston sections this file writes out. -/
def houstonCites : List String :=
  ["22-1", "22-2", "22-3", "22-14", "22-15", "22-16", "22-18", "22-19", "22-20", "22-21",
   "22-22", "22-23", "22-24", "22-91"]

#guard houstonCites.all fun l =>
  TxLaw.Houston.Gen.code.any fun ch => ch.sections.any fun s => s.label == l

/-! ## 1. Types and definitions (§ 22-1) -/

/-! Clock times are seconds since midnight (`Common.hms`). -/

/-- The facts about a business that § 22-1 asks about. -/
structure Business where
  /-- months of premises definitely arranged for hire, rental or lease -/
  leasedMonths : Nat
  residesAway : Bool
  fixedPlaceElsewhere : Bool
  noFixedPlace : Bool
  headquartersElsewhere : Bool
  /-- (2)a. stock moved in to be removed "before the expiration of one month" -/
  removesWithinMonth : Bool
  /-- (2)b. sells while upon the property of another -/
  onAnothersProperty : Bool
  /-- (2)c. away from its fixed place of business, if any -/
  awayFromFixedPlace : Bool
  needsCertificateOfOccupancy : Bool
  interstateCommerce : Bool
  /-- sells, offers or displays goods "upon or from a truck, a cart, or other
  vehicle on non-residential property located in the city" -/
  sellsFromVehicleOnNonResidential : Bool
  /-- "hires, rents, leases or occupies any room or space" in any property that
  "does not require a certificate of occupancy", through or from which goods may
  be sold or exhibited -/
  occupiesSpaceWithoutCertificate : Bool
  deriving DecidableEq, Repr

/-- § 22-1 "Temporary refers to any business ... for which definite arrangements
have not been made for the hire, rental or lease for at least one month of
premises". -/
def Business.temporary (b : Business) : Bool := b.leasedMonths < 1

/-- § 22-1 "Transient": one of (1)a.–d. "and" all of (2)a.–c. -/
def Business.transient (b : Business) : Bool :=
  (b.residesAway || b.fixedPlaceElsewhere || b.noFixedPlace || b.headquartersElsewhere) &&
  (b.removesWithinMonth && b.onAnothersProperty && b.awayFromFixedPlace)

/-- § 22-1 "Street vendor": a person "who is not required to have a certificate
of occupancy and who engages in the temporary or transient business" of selling
goods, "and who, for the purpose of carrying on such business", sells "upon or
from a truck, a cart, or other vehicle on non-residential property", "or who
hires, rents, leases or occupies any room or space ... that does not require a
certificate of occupancy"; except "anyone engaged in interstate commerce". -/
def Business.streetVendor (b : Business) : Bool :=
  !b.needsCertificateOfOccupancy && (b.temporary || b.transient) &&
  (b.sellsFromVehicleOnNonResidential || b.occupiesSpaceWithoutCertificate) &&
  !b.interstateCommerce

/-- A transient seller with no vehicle on non-residential property and no room or
space is not a street vendor; with either one, a street vendor. -/
example :
    let b : Business := ⟨0, true, false, false, false, true, true, true, false, false, false, false⟩
    b.transient = true ∧ b.streetVendor = false ∧
    Business.streetVendor { b with sellsFromVehicleOnNonResidential := true } = true ∧
    Business.streetVendor { b with occupiesSpaceWithoutCertificate := true } = true := by decide

/-! ## 2. The text -/

/-- § 22-2: the affirmative defenses. (1) "an ordinary commercial traveler who
sells or exhibits for sale goods or merchandise to parties"; (2) an activity
needing a Chapter 20 permit, which the defendant holds. -/
def defense (commercialTraveler chapter20Permit : Bool) : Bool :=
  commercialTraveler || chapter20Permit

/-- § 22-2(1) as its words run: anyone who travels and "sells ... to parties".
`sellsToSomeone` is true of every vendor that sells at all. -/
def travelerLiteral (travels sellsToSomeone : Bool) : Bool := travels && sellsToSomeone

/-- § 22-3: the article does "not apply to wholesale trade shows, conventions or
fairs where the vendors' activities are conducted primarily for amusement and
entertainment." **A choice:** the amusement clause qualifies all three. -/
def excepted (showConventionOrFair primarilyAmusement : Bool) : Bool :=
  showConventionOrFair && primarilyAmusement

/-- A sale by a street vendor, for §§ 22-14, 22-18, 22-21 to 22-23. -/
structure Sale where
  hasPermit : Bool
  onAnothersProperty : Bool
  ownerConsent : Bool
  permitDisplayed : Bool
  consentDisplayed : Bool
  taxPermitDisplayed : Bool
  /-- second of the day -/
  sec : Nat
  onPublicProperty : Bool
  /-- § 22-22(b) franchise, or a transaction to which the city is a party -/
  publicPropertyExcepted : Bool
  hangingDisplay : Bool
  /-- § 22-23 "visual problems" at an intersection or driveway: a judgment, input -/
  visualProblem : Bool
  deriving DecidableEq, Repr

/-- § 22-18(b): a permit "shall limit the hours of operation from 8:00 a.m.
until 8:00 p.m." **A choice:** both ends included. -/
def inHours (s : Nat) : Bool := inWindow (hms 8 0 0) (hms 20 0 0) s

/-- The violations a sale commits.
§ 22-14: no permit; on another's property without the owner's notarized
consent; failing "to prominently display the city permit, the affidavit of the
property owner and the street vendor's Texas sales tax permit".
§ 22-18(b): outside the hours. § 22-22: on or to public property, unless excepted.
§ 22-23: "from clotheslines, wires or other hanging mechanisms", or causing
visual problems. -/
def violations (x : Sale) : List String :=
  (if !x.hasPermit then ["22-14 permit"] else []) ++
  (if x.onAnothersProperty && !x.ownerConsent then ["22-14 consent"] else []) ++
  (if !(x.permitDisplayed && x.consentDisplayed && x.taxPermitDisplayed)
    then ["22-14/22-21 display"] else []) ++
  (if !inHours x.sec then ["22-18 hours"] else []) ++
  (if x.onPublicProperty && !x.publicPropertyExcepted then ["22-22 public property"] else []) ++
  (if x.hangingDisplay || x.visualProblem then ["22-23 display of goods"] else [])

/-- An offense: a street vendor, not excepted, without a defense, commits a violation. -/
def offense (b : Business) (x : Sale) (exc dfn : Bool) : Bool :=
  b.streetVendor && !exc && !dfn && !(violations x).isEmpty

/-! ### § 22-15: application deadlines (days numbered on a calendar) -/

/-- § 22-15: apply "not less than ten days prior to the date of the contemplated
sale". Under § 1-2 the day of filing is not counted and the day of the sale is,
so the gap is `sale - application`. -/
def timelyApplication (application sale : Nat) : Bool := application + 10 ≤ sale

/-- § 22-15(1): the owner's consent "must be signed not more than two weeks
prior to the application date". -/
def freshConsent (signed application : Nat) : Bool := signed ≤ application && application ≤ signed + 14

/-! ### § 22-16: the bond -/

/-- § 22-16: "a bond in the sum of not less than $10,000.00". -/
def bondOk (amount : Cents) : Bool := 10_000_00 ≤ amount

/-- § 22-16: "The bond shall remain in full force and effect for the entire
duration of the permit and for two years thereafter." The last day the bond must
cover, from the permit's last day. A year is "a calendar year" (§ 1-2 "Year,
month"), so two years that take in a 29 February are 731 days. -/
def bondThrough (permitLastDay : Day) : Day := plusYears permitLastDay 2

/-! ### § 22-19: term and number of permits -/

/-- § 22-19: "in no event shall the permit continue in effect for more than 7
consecutive days from the date of issuance." **A choice:** the day of issuance is
the first of the seven. -/
def permitInEffect (issued today : Nat) (continuouslyHeld : Bool) : Bool :=
  issued ≤ today && today < issued + 7 && continuouslyHeld

/-- § 22-19: "not ... more than three sales or exhibits per calendar year for
each specific location or ... more than ten sales or exhibits for each street
vendor per calendar year". -/
def yearlyCapsOk (atThisLocation byThisVendor : Nat) : Bool :=
  atThisLocation ≤ 3 && byThisVendor ≤ 10

/-- § 22-19: "No more than two permits per rolling 30 day period shall be issued
to the same street vendor." Issue days, and a window of 30 days starting at `d`. -/
def rollingOk (issues : List Nat) : Bool :=
  issues.all fun d => (issues.filter fun e => d ≤ e && e < d + 30).length ≤ 2

/-- § 22-20: a permit is "not ... transferable nor give authority to more than
one person", though the holder "may have the assistance of one or more persons".
-/
def authorizedSeller (isHolder assistingHolder : Bool) : Bool := isHolder || assistingHolder

/-- § 22-24: on a failure "to comply with the provisions of this article", "the
director may revoke the street vendor permit and may refuse to issue permits to
that street vendor in the future". Cleaning up "at the end of each permit period"
is one of those provisions (§ 22-16: "Each permit holder is required to clean
up"); § 22-16 adds a claim on the bond and names refusal of future permits,
which does not take away the § 22-24 power to revoke. What the director may do. -/
def directorMay (failedToComply failedCleanup : Bool) : Bool × Bool :=
  let failed := failedToComply || failedCleanup
  (failed, failed)  -- (revoke, refuse future permits)

#guard directorMay false true == (true, true)
#guard directorMay false false == (false, false)

/-! ### § 22-91: fines -/

/-- The articles of Chapter 22 as printed: Article I (§§ 22-1 to 22-24),
§§ 22-25 to 22-50 reserved, Article III (§ 22-91). The sections each article
holds, by number. -/
def articleSections : Nat → List Nat
  | 1 => [1, 2, 3, 4, 14, 15, 16, 17, 18, 19, 20, 21, 22, 23, 24]
  | 3 => [91]
  | _ => []

/-- § 22-91: "upon conviction of a violation of any provision of article I ...
a fine of not less than $250.00 nor more than $500.00, and ... of article II ...
not less than $50.00 nor more than $500.00". `none`: the article states no range. -/
def fineRange : Nat → Option (Cents × Cents)
  | 1 => some (dollars 250, dollars 500)
  | 2 => some (dollars 50, dollars 500)
  | _ => none

/-- § 22-91: "Each violation shall constitute and be punishable as a separate
offense." The range for a number of Article I violations. -/
def fineRangeFor (violations : Nat) : Cents × Cents := (dollars 250 * violations, dollars 500 * violations)

/-! ## 3. Statements and proofs -/

/-- Article II holds no section, so its $50 floor applies to nothing. -/
theorem article_two_is_empty : articleSections 2 = [] ∧ fineRange 2 = some (dollars 50, dollars 500) := by
  decide

/-- Every live section of Chapter 22 that states a duty is in Article I. -/
theorem duties_are_article_one :
    [14, 15, 16, 18, 19, 21, 22, 23].all (fun n => (articleSections 1).contains n) = true := by
  decide

/-- The § 22-91 fines are at most $500, so § 1-6(b)'s knowledge rule (for fines
above $500) does not reach them, and § 1-6(a)'s $500 default is not exceeded. -/
theorem fines_within_general_penalty : (fineRange 1).map Prod.snd = some generalFineCap := by decide

/-- Read literally, § 22-2(1) excuses every vendor who travels and sells. -/
theorem traveler_defense_reads_broadly :
    travelerLiteral true true = true ∧ defense (travelerLiteral true true) false = true := by decide

/-- A business with a one-month lease is not "temporary"; a street vendor then
needs the transient test. -/
example : Business.temporary
    ⟨1, false, false, false, false, false, false, false, false, false, false, false⟩ = false := by
  decide

/-- Interstate commerce is never a street vendor, whatever else is true. -/
theorem interstate_never_vendor (b : Business) (h : b.interstateCommerce = true) :
    b.streetVendor = false := by
  simp [Business.streetVendor, h]

/-- 8:00 p.m. is within the hours; 8:00:01 p.m. is not; 7:59 a.m. is not. -/
example : inHours (hms 20 0 0) = true ∧ inHours (hms 20 0 1) = false ∧
    inHours (hms 7 59 0) = false := by decide

/-- An application on day 0 for a sale on day 10 is timely; on day 9 it is not. -/
example : timelyApplication 0 10 = true ∧ timelyApplication 0 9 = false := by decide

/-- With a fresh consent and a timely application, the consent is at least ten
days old at the sale. -/
theorem consent_age_at_sale (signed application sale : Nat)
    (hc : freshConsent signed application = true) (ha : timelyApplication application sale = true) :
    signed + 10 ≤ sale := by
  simp [freshConsent, timelyApplication] at hc ha; omega

example : freshConsent 0 400 = false ∧ freshConsent 0 14 = true ∧
    timelyApplication 14 1000 = true := by decide

/-- A permit issued on day 0 is in effect on days 0 to 6, not on day 7. -/
example : permitInEffect 0 6 true = true ∧ permitInEffect 0 7 true = false := by decide

/-- With at most three sales at any one location, ten sales by one vendor need
at least four locations. -/
theorem ten_sales_need_four_locations (perLocation : List Nat)
    (hcap : perLocation.all (· ≤ 3) = true) (hten : 10 ≤ perLocation.sum) :
    4 ≤ perLocation.length := by
  have key : ∀ l : List Nat, l.all (· ≤ 3) = true → l.sum ≤ 3 * l.length := by
    intro l; induction l with
    | nil => simp
    | cons a t ih =>
      intro h; simp only [List.all_cons, Bool.and_eq_true, decide_eq_true_eq] at h
      simp only [List.sum_cons, List.length_cons]; have := ih h.2; omega
  have := key perLocation hcap; omega

/-- Two permits every thirty days, starting thirteen times in a 365-day year
(days 0 and 1 through days 360 and 361), is twenty-six permits that meet the
rolling cap; the ten-a-year cap is the one that binds. -/
theorem rolling_cap_allows_more :
    let issues := (List.range 13).flatMap fun k => [30 * k, 30 * k + 1]
    rollingOk issues = true ∧ issues.all (· < 365) = true ∧ issues.length = 26 ∧
    yearlyCapsOk 3 26 = false := by decide

/-- Three permits within thirty days break the rolling cap. -/
example : rollingOk [0, 10, 29] = false ∧ rollingOk [0, 10, 30] = true := by decide

/-- A $10,000 bond is enough; $9,999.99 is not. -/
example : bondOk 10_000_00 = true ∧ bondOk 9_999_99 = false := by decide

/-- A permit whose last day is 7 March 2027: the bond runs through 7 March 2029,
731 days later, because 29 February 2028 falls between. -/
example : bondThrough (date 2027 3 7) = date 2029 3 7 ∧
    (bondThrough (date 2027 3 7)).n = (date 2027 3 7).n + 731 := by decide

/-- A sale at 9 p.m. on the sidewalk with everything displayed is two violations. -/
example : violations ⟨true, true, true, true, true, true, hms 21 0 0, true, false, false, false⟩ =
    ["22-18 hours", "22-22 public property"] := by decide

/-- A sale under a city franchise on public property breaks no § 22-22 rule. -/
example : violations ⟨true, true, true, true, true, true, hms 12 0 0, true, true, false, false⟩ =
    [] := by decide

/-- Three Article I violations: $750 to $1,500. -/
example : fineRangeFor 3 = (dollars 750, dollars 1_500) := by decide

/-- An assistant may sell under the holder's permit; a stranger may not. -/
example : authorizedSeller false true = true ∧ authorizedSeller false false = false := by decide

/-! ### Questions for case law -/

namespace CaseLaw

def commercialTraveler : OpenQuestion where
  sections := [(.LG, "54.001")]
  question := "Houston Code § 22-2(1): who is 'an ordinary commercial traveler who sells or \
    exhibits for sale goods or merchandise to parties'? The sentence names no class of parties."
  assumed := "The defense is an input (`defense`); its literal breadth is stated in \
    `traveler_defense_reads_broadly`, not adopted."

def articleTwo : OpenQuestion where
  sections := [(.LG, "54.001")]
  question := "Houston Code § 22-91: Chapter 22 has no Article II. Does the $50 floor for \
    'article II' apply to anything, or does every offense carry the $250 Article I floor?"
  assumed := "Every offense is in Article I and carries $250 to $500 (`article_two_is_empty`)."

theorem commercialTraveler_settled : Settled commercialTraveler := sorry
theorem articleTwo_settled : Settled articleTwo := sorry

end CaseLaw

end TxLaw.Rules.Houston.Ch22StreetVendors
