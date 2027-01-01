import TxLaw.Rules.Core
import TxLaw.Houston.Gen
import TxLaw.Rules.Houston.Common

/-!
# Houston Code of Ordinances, Chapter 9, Article VI: airport land use

Written from the printed code (Supplement No. 92; Chapter 9, Article VI as set
out by Ord. No. 08-1052 and amended through Ord. No. 2018-225), in three passes:

1. **Types** – the three airports and three tiers, a kind of use, a kind of
   project, and the facts a tier rule asks about.
2. **The text, clause by clause** – the § 9-352 envelope and definitions, the
   § 9-356 penalty, § 9-360's prohibited uses, the nonconforming-use rules of
   §§ 9-361 to 9-364, the § 9-373 board votes and notices, the § 9-381 permit
   triggers and § 9-385 exceptions, the § 9-384 completeness deadlines, § 9-386
   expiration, the § 9-387 revocation appeal, the § 9-391 appeal window, the
   § 9-393 variance tests and 30-day decision, the § 9-395 notices; and the tier
   rules of §§ 9-402 to 9-405, 9-502 to 9-505 and 9-602 to 9-605, which are word
   for word the same at the three airports except that HOU and EFD bar new
   residential uses in the 70 DNL contour.
3. **Statements and proofs.**

What the text leaves open, each stated as a theorem:

* **Discontinued is not abandoned.** § 9-362 presumes a nonconforming use
  abandoned after it "ceases for a period of 12 months or more" and lets the
  board extend that by up to six months; but § 9-363(c) says a nonconforming
  use "when discontinued for any reason, shall not be resumed". Read literally,
  a use that stops for one month is not abandoned under § 9-362 and still may
  not resume under § 9-363(c), which leaves the twelve months and the variance
  nothing to do (`discontinued_swallows_twelve_months`). The usual harmonizing
  reading takes "discontinued" to mean abandoned in § 9-362's sense
  (`mayResumeHarmonized`, `harmonized_keeps_twelve_months`); both are modelled.
* **Tier two is stricter than tier one for a master plan.** In tier one, an
  existing public assembly or sensitive use (a school, a hospital) may build new
  structures within its master plan if they meet 45 dBA (§ 9-403(a)(1)c.); the
  tier two list (§ 9-404(a)(1)) has no such clause, and "land uses not
  specifically allowed shall not be permitted" (§ 9-402). So the quieter tier
  forbids what the louder allows (`master_plan_only_in_tier_one`). It is the only
  such case (`tier_one_implies_tier_two_otherwise`). The gap closes if the new
  building is read as "a new public assembly use or sensitive land use ...
  located in a structure that meets a 45 dBA interior sound level"
  (§ 9-404(a)(1)a.), which tier two allows on the same condition
  (`master_plan_as_new_use`).
* **"Meet or exceed a 45 dBA interior sound level."** Tier two's new single
  family and multifamily uses (§ 9-404(b)(4), (8)) must "meet or exceed" 45 dBA.
  Read literally, a louder interior "exceeds" the level; the sense of the
  article (and the usual sense of "meet or exceed" a standard) is a quieter one
  (`meet_or_exceed_reads_backwards`). A drafting slip with one sensible reading.
* **IAH has no 70 DNL ban.** HOU and EFD bar new residential uses in the 70 DNL
  contour "notwithstanding any other provision" (§§ 9-502, 9-602); IAH's § 9-402
  has no such sentence (`seventy_dnl_only_at_hou_efd`).

Choices, each marked "**A choice:**" where made: the 45 dBA standard is read as
"no more than 45 dBA"; a sign posted "before the tenth business day before" a
meeting is posted more than ten business days before it; "replacement" of a
public assembly or hotel use, which the tier lists do not name, is not allowed
by them (§ 9-402), though § 9-364 still saves the livable area of a structure
containing a nonconforming use; a house replaced after a casualty is a "new
residential ... structure" for the 70 DNL ban; the utility services whose
absence is evidence of abandonment are electric, or water and wastewater
together, and that evidence, unrebutted, shows abandonment with no minimum
period of cessation. "Two years" (§ 9-386) is two calendar years (§ 1-2 "Year, month").

Not modelled: the maps and the director's boundary calls (§§ 9-357, 9-358,
9-401, 9-501, 9-601); the airport commission (§ 9-371) and the director's
office (§ 9-372); the interlocal agreements (§ 9-354); whether a use "may
adversely impact airport operations" (§ 9-360, an input). A reading aid, not
legal advice.
-/

namespace TxLaw.Rules.Houston.Ch09LandUse

open TxLaw.Rules TxLaw.Rules.Houston.Common

/-- Local Government Code ch. 241 (airport zoning), under which the article and
its board are made, and Government Code ch. 791 (interlocal agreements, § 9-354). -/
def cites : List (Code × String) := [(.LG, "241.001"), (.LG, "241.003"), (.GV, "791.001")]

#guard citesExist cites

/-- The Houston sections this file writes out. -/
def houstonCites : List String :=
  ["9-352", "9-356", "9-359", "9-360", "9-361", "9-362", "9-363", "9-364",
   "9-373", "9-381", "9-382", "9-384", "9-385", "9-386", "9-387", "9-391", "9-393",
   "9-395", "9-402", "9-403", "9-404", "9-405", "9-502", "9-503", "9-504", "9-505", "9-602",
   "9-603", "9-604", "9-605"]

#guard houstonCites.all fun l =>
  TxLaw.Houston.Gen.code.any fun ch => ch.sections.any fun s => s.label == l

/-! ## 1. Types -/

inductive Airport where
  | IAH | HOU | EFD
  deriving DecidableEq, Repr

inductive Tier where
  | one | two | three
  deriving DecidableEq, Repr

/-- The kinds of use the tier sections name. -/
inductive UseKind where
  /-- § 9-352 "public assembly use" or "sensitive land use" -/
  | assemblyOrSensitive
  | hotel
  | commercial
  | singleFamily
  | multifamily
  | mobileHomePark
  deriving DecidableEq, Repr

/-- What is proposed. -/
inductive Project where
  | continueUnmodified
  | newUse
  /-- renovate or enlarge entirely within the existing structure or livable area -/
  | renovateWithin
  /-- enlarge outside the existing structure -/
  | enlarge
  /-- convert non-livable area wholly within the structure -/
  | convertNonLivable
  /-- a new structure within the land area of the entity's master plan -/
  | masterPlanStructure
  | replaceAfterCasualty
  deriving DecidableEq, Repr

/-- The facts the tier rules ask about. -/
structure Facts where
  /-- interior sound level in dBA of the new or enlarged part -/
  interiorDb : Nat
  /-- hotel: central HVAC is used (else through-wall, under "all other sound
  insulation requirements") -/
  centralHvac : Bool
  otherInsulationMet : Bool
  avigationEasement : Bool
  /-- on a residential lot in a platted subdivision, or deed-restricted to residential -/
  plattedOrDeedRestricted : Bool
  subdivides : Bool
  increasesDensity : Bool
  /-- within the FAA 70 DNL contour -/
  within70Dnl : Bool
  /-- raises the intensity of the use, apart from density -/
  increasesIntensity : Bool
  deriving DecidableEq, Repr

/-! ## 2. The text -/

/-! ### § 9-352: the envelope and the 45 dBA standard -/

/-- § 9-352 "Airport land use envelope": "no farther than 1.5 miles either side
of a runway center line and no more than five miles from each runway end". Feet. -/
def inEnvelope (feetFromCenterline feetBeyondRunwayEnd : Nat) : Bool :=
  feetFromCenterline ≤ 7_920 && feetBeyondRunwayEnd ≤ 26_400

/-- "meets a 45 dBA interior sound level". **A choice:** no louder than 45. -/
def meets45 (db : Nat) : Bool := db ≤ 45

/-- § 9-404(b)(4), (8) as printed: "meet or exceed a 45 dBA interior sound level". -/
def meetsOrExceedsLiteral (db : Nat) : Bool := 45 ≤ db

/-- §§ 9-403(a)(2), 9-404(a)(2): a hotel meets 45 dBA "where central HVAC is
used. For hotels and motels wishing to utilize through wall systems, all other
sound insulation requirements will apply." -/
def hotelSoundOk (f : Facts) : Bool :=
  if f.centralHvac then meets45 f.interiorDb else f.otherInsulationMet

/-! ### §§ 9-402 to 9-405 (and 9-502 to 9-505, 9-602 to 9-605): the tiers -/

/-- §§ 9-403(b), 9-404(b): "Enlargement, replacement, or reconstruction of an
existing residential use shall not increase the density or the intensity of the
use." -/
def noDenserOrMoreIntense (f : Facts) : Bool := !f.increasesDensity && !f.increasesIntensity

/-- Tier one, § 9-403. -/
def tierOne (u : UseKind) (p : Project) (f : Facts) : Bool :=
  let q := meets45 f.interiorDb
  match u, p with
  -- (a)(1): a. no new use except under d.; b. enlarge within or renovate; c. master plan
  | .assemblyOrSensitive, .continueUnmodified => true
  | .assemblyOrSensitive, .newUse => q && f.avigationEasement
  | .assemblyOrSensitive, .renovateWithin => true
  | .assemblyOrSensitive, .enlarge => q
  | .assemblyOrSensitive, .masterPlanStructure => q
  -- (a)(2)
  | .hotel, .continueUnmodified => true
  | .hotel, .newUse => hotelSoundOk f
  | .hotel, .renovateWithin => true
  | .hotel, .enlarge => hotelSoundOk f
  -- (a)(3) "All uses shall be permitted unless otherwise proscribed above."
  | .commercial, _ => true
  -- (b)(1)–(5)
  | .singleFamily, .continueUnmodified => true
  | .singleFamily, .renovateWithin => !f.subdivides
  | .singleFamily, .enlarge =>
      f.plattedOrDeedRestricted && !f.subdivides && q && noDenserOrMoreIntense f
  | .singleFamily, .convertNonLivable => !f.subdivides
  | .singleFamily, .replaceAfterCasualty => q && !f.subdivides && noDenserOrMoreIntense f
  | .singleFamily, .newUse => f.plattedOrDeedRestricted && q && !f.subdivides
  -- (b)(6)–(9)
  | .multifamily, .continueUnmodified => true
  | .multifamily, .renovateWithin => !f.increasesDensity
  | .multifamily, .enlarge => noDenserOrMoreIntense f && q
  | .multifamily, .replaceAfterCasualty => q && !f.subdivides && noDenserOrMoreIntense f
  | .multifamily, .newUse => false
  -- (b)(10) and "An existing, unmodified residential use shall be allowed to continue."
  | .mobileHomePark, .continueUnmodified => true
  | .mobileHomePark, _ => false
  -- § 9-402: "Land uses not specifically allowed shall not be permitted."
  | _, _ => false

/-- Tier two, § 9-404. **A choice:** "meet or exceed" read as `meets45`. -/
def tierTwo (u : UseKind) (p : Project) (f : Facts) : Bool :=
  let q := meets45 f.interiorDb
  match u, p with
  | .assemblyOrSensitive, .continueUnmodified => true
  | .assemblyOrSensitive, .newUse => q
  | .assemblyOrSensitive, .renovateWithin => true
  | .assemblyOrSensitive, .enlarge => q
  | .hotel, .continueUnmodified => true
  | .hotel, .newUse => hotelSoundOk f
  | .hotel, .renovateWithin => true
  | .hotel, .enlarge => hotelSoundOk f
  | .commercial, _ => true
  | .singleFamily, .continueUnmodified => true
  | .singleFamily, .renovateWithin => !f.subdivides
  | .singleFamily, .convertNonLivable => !f.subdivides
  | .singleFamily, .enlarge => !f.subdivides && noDenserOrMoreIntense f
  | .singleFamily, .replaceAfterCasualty => q && !f.subdivides && noDenserOrMoreIntense f
  | .singleFamily, .newUse => q
  | .multifamily, .continueUnmodified => true
  | .multifamily, .renovateWithin => !f.increasesDensity
  | .multifamily, .enlarge => noDenserOrMoreIntense f && q
  | .multifamily, .replaceAfterCasualty => q && !f.subdivides && noDenserOrMoreIntense f
  | .multifamily, .newUse => q
  | .mobileHomePark, .continueUnmodified => true
  | .mobileHomePark, _ => false
  | _, _ => false

/-- §§ 9-502, 9-602: at HOU and EFD, "Notwithstanding any other provision of
this article, no new residential use or structure shall be permitted within the
present or any future 70 DNL or higher noise contour". **A choice:** the house
or apartments that replace ones lost to a casualty are a new residential
structure. The other way: § 9-381(a)(2) lists "replacement after demolition"
apart from "New construction". -/
def seventyDnlBan (a : Airport) (u : UseKind) (p : Project) (f : Facts) : Bool :=
  a != .IAH && f.within70Dnl && (p == .newUse || p == .replaceAfterCasualty) &&
    (u == .singleFamily || u == .multifamily || u == .mobileHomePark)

/-- Whether a proposal is allowed at an airport and tier. Tier three, §§ 9-405,
9-505, 9-605: new and enlarged uses are permitted, "not subject to additional
restrictions". -/
def permitted (a : Airport) (t : Tier) (u : UseKind) (p : Project) (f : Facts) : Bool :=
  !seventyDnlBan a u p f &&
  match t with
  | .one => tierOne u p f
  | .two => tierTwo u p f
  | .three => true

/-! ### §§ 9-360 to 9-364: prohibited uses and nonconforming uses -/

/-- § 9-360: prohibited anywhere in an envelope "where they may adversely impact
airport operations or safety": (1) steam, smoke or vision-obscuring emissions;
(2) glare or highly reflective surfaces; (3) bird attractants; (4) electrical or
electromagnetic interference; (5) others the director so deems. -/
def prohibitedUse (emissions glare birds interference other adverseImpact : Bool) : Bool :=
  adverseImpact && (emissions || glare || birds || interference || other)

/-- § 9-361: "A nonconforming use may be continued or, if it meets the
requirements of this article, may be enlarged." -/
def nonconformingMay (enlarging meetsArticle : Bool) : Bool := !enlarging || meetsArticle

/-- § 9-362: "A nonconforming use that ceases for a period of 12 months or more
shall be presumed to be abandoned", with a board variance "not to exceed six
months". -/
def presumedAbandoned (monthsCeased varianceMonths : Nat) : Bool :=
  12 + min varianceMonths 6 ≤ monthsCeased

/-- § 9-363(c): "A nonconforming use, when discontinued for any reason, shall
not be resumed." Read literally: any cessation. -/
def mayResume (monthsCeased : Nat) : Bool := monthsCeased == 0

/-- § 9-362: "The absence of electric or water and wastewater utility services
shall be prima facie evidence of abandonment." **A choice:** electric service,
or water and wastewater together. -/
def utilityEvidence (noElectric noWater noWastewater : Bool) : Bool :=
  noElectric || (noWater && noWastewater)

/-- § 9-363(c) read with § 9-362: "discontinued" means abandoned, so a use may
resume until the presumption of abandonment arises, unless `utilityEvidence`
stands unrebutted. **A choice:** unrebutted prima facie evidence establishes
abandonment however short the stop, since the utility sentence names no period;
it could instead be read as going only to whether the 12 months have run. -/
def mayResumeHarmonized (monthsCeased varianceMonths : Nat)
    (unrebuttedUtilityEvidence : Bool := false) : Bool :=
  !presumedAbandoned monthsCeased varianceMonths && !unrebuttedUtilityEvidence

/-- § 9-363(a)–(b): no change to another nonconforming use; no reversion after a
change to a conforming one. -/
def changeAllowed (fromNonconforming toConforming revertingAfterConforming : Bool) : Bool :=
  !revertingAfterConforming && (!fromNonconforming || toConforming)

/-- § 9-364: nothing prevents repair or restoration of "the livable area of any
structure containing a nonconforming use destroyed to the extent of not more
than 51 percent of its appraised market value". `false` means only that this
saving does not apply. -/
def mayRestore (percentDestroyed : Nat) (livableArea : Bool := true) : Bool :=
  livableArea && percentDestroyed ≤ 51

/-- § 9-359(a): a recorded plat of land in an envelope must carry the printed
notice; (b) before a permit in tier one or two on land platted before the article
or not required to be platted, the owners must execute the notice affidavit. -/
def platNoticeRequired (inEnvelope recordingPlat : Bool) : Bool := inEnvelope && recordingPlat
def affidavitRequired (t : Tier) (prePlattedOrNoPlat : Bool) : Bool :=
  t != .three && prePlattedOrNoPlat

/-! ### §§ 9-381 to 9-386: the permit -/

/-- § 9-381(a): a permit is required in tier one or two for (1) a plat
application, (2) new construction, replacement after demolition or rebuilding,
or (3) enlargement of livable area "the value of which is 51 percent or more of
the appraised market value of the existing structure". § 9-385: not for property
"owned or leased by the city, its tenants, or the federal government". -/
def permitRequired (t : Tier) (plat construction : Bool) (enlargementPercent : Nat)
    (cityTenantOrFederal : Bool) : Bool :=
  t != .three && !cityTenantOrFederal && (plat || construction || 51 ≤ enlargementPercent)

/-- § 9-384(b): completeness "no later than the tenth business day"; an
incomplete application's expiry date "on or after 45 days from the date of the
letter". -/
def completenessTimely (businessDays : Nat) : Bool := businessDays ≤ 10
def expiryDateOk (daysAfterLetter : Nat) : Bool := 45 ≤ daysAfterLetter

/-- § 9-386: the permit expires "if development has not commenced within two
years of issuance or upon completion ... whichever occurs first". Two calendar
years (§ 1-2). `today` is the day asked about; `commenced` the day development
began, `none` if it has not. -/
def permitLive (issued today : Day) (commenced : Option Day) (completed : Bool) : Bool :=
  !completed && match commenced with
    | some c => c.n ≤ (plusYears issued 2).n
    | none => today.n ≤ (plusYears issued 2).n

/-- § 9-382: a variance gives no authority to begin work without the permit. -/
def mayBeginWork (permitIssued _varianceGranted : Bool) : Bool := permitIssued

/-! ### §§ 9-373, 9-387 to 9-395: board, appeals, variances, notices -/

/-- § 9-373(c): "Four members of the board shall constitute a quorum. The
concurring vote of four members ... shall be necessary" to reverse the director,
decide for an applicant, or grant a variance. Five members. -/
def boardActs (present concurring : Nat) : Bool := 4 ≤ present && 4 ≤ concurring && concurring ≤ present

/-- § 9-373(c): a new meeting schedule's effective date "shall not be less than ten
days after publication ... for three consecutive days". Days after the last publication. -/
def scheduleEffective (publicationDays daysAfter : Nat) : Bool := 3 ≤ publicationDays && 10 ≤ daysAfter

/-- § 9-387(g): appeal to council "within ten days from the date the written
order is signed". -/
def revocationAppealTimely (days : Nat) : Bool := days ≤ 10

/-- § 9-391(2): "within seven business days of the director's decision or prior
to commencement of construction, whichever occurs first". Business days after
the decision; `none` if construction has not begun, else the business day it did. -/
def boardAppealTimely (filedBusinessDay : Nat) (constructionBusinessDay : Option Nat) : Bool :=
  filedBusinessDay ≤ 7 && match constructionBusinessDay with
    | some c => filedBusinessDay < c
    | none => true

/-- § 9-393(2): a variance "shall" be allowed if hardship and the three-part
public-interest test are met (each a judgment, input); (4) decided "not to
exceed 30 days from the date of the close of the hearing". -/
def varianceAllowed (hardship justice publicInterest spirit : Bool) : Bool :=
  hardship && justice && publicInterest && spirit
def varianceDecisionTimely (days : Nat) : Bool := days ≤ 30

/-- § 9-395(a)(1)a.: letters to owners "within 250 feet" mailed "not less than
the seventh day before the first meeting" (one of two ways, `ownerNoticeOk`); (b) a sign "before the tenth business
day before the date of the meeting", at least four by eight feet, "no more than 15
feet from the public right-of-way". -/
def mailedNoticeOk (daysBefore : Nat) : Bool := 7 ≤ daysBefore
/-- § 9-395(a)(1): "Either: a. Mailing a letter ...; or b. By causing the
information to be readily available to the public in an electronic format".
`mailedDaysBefore` is `none` if no letters were mailed. -/
def ownerNoticeOk (mailedDaysBefore : Option Nat) (availableElectronically : Bool) : Bool :=
  availableElectronically || mailedDaysBefore.any mailedNoticeOk
def ownerEntitled (feetFromBoundary : Nat) : Bool := feetFromBoundary ≤ 250
def signOk (businessDaysBefore widthFt heightFt feetFromRow : Nat) : Bool :=
  10 < businessDaysBefore && ((4 ≤ widthFt && 8 ≤ heightFt) || (8 ≤ widthFt && 4 ≤ heightFt)) &&
    feetFromRow ≤ 15

/- § 9-356: "up to $500.00 for each day of violation". The same figure and
per-day count as § 1-6(a): Common's `generalMaxFine`. -/

/-! ## 3. Statements and proofs -/

/-- A use stopped for one month is not presumed abandoned, yet may not resume. -/
theorem discontinued_swallows_twelve_months :
    presumedAbandoned 1 0 = false ∧ mayResume 1 = false := by decide

/-- Under the harmonizing reading a one-month stop may resume; a twelve-month
one may not without a variance, and eighteen months is final. -/
theorem harmonized_keeps_twelve_months :
    mayResumeHarmonized 1 0 = true ∧ mayResumeHarmonized 12 0 = false ∧
    mayResumeHarmonized 12 6 = true ∧ mayResumeHarmonized 18 6 = false := by decide

/-- For every cessation, however short, § 9-363(c) read literally bars resumption. -/
theorem any_cessation_bars (m : Nat) (h : 0 < m) : mayResume m = false := by
  simp [mayResume]; omega

/-- The § 9-362 variance can push the presumption to 18 months at most. -/
theorem variance_caps_at_eighteen (v : Nat) : presumedAbandoned 18 v = true := by
  simp [presumedAbandoned]; omega

/-- An existing school's new 40 dBA building on its master-plan land is allowed in
tier one and not in tier two. -/
theorem master_plan_only_in_tier_one :
    let f : Facts := ⟨40, true, false, false, false, false, false, false, false⟩
    permitted .IAH .one .assemblyOrSensitive .masterPlanStructure f = true ∧
    permitted .IAH .two .assemblyOrSensitive .masterPlanStructure f = false := by decide

/-- Read as a new use under § 9-404(a)(1)a., the master-plan building is allowed
in tier two on exactly tier one's condition. -/
theorem master_plan_as_new_use (f : Facts) :
    tierTwo .assemblyOrSensitive .newUse f = tierOne .assemblyOrSensitive .masterPlanStructure f := by
  rfl

/-- Apart from that case, whatever tier one allows, tier two allows. -/
theorem tier_one_implies_tier_two_otherwise (u : UseKind) (p : Project) (f : Facts)
    (h : ¬ (u = .assemblyOrSensitive ∧ p = .masterPlanStructure))
    (h1 : tierOne u p f = true) : tierTwo u p f = true := by
  cases u <;> cases p <;> simp_all [tierOne, tierTwo]

/-- Read literally, a 60 dBA interior "exceeds" 45 dBA and qualifies; read as
intended it does not. -/
theorem meet_or_exceed_reads_backwards :
    meetsOrExceedsLiteral 60 = true ∧ meets45 60 = false ∧
    meetsOrExceedsLiteral 40 = false ∧ meets45 40 = true := by decide

/-- A new 40 dBA house in tier two inside the 70 DNL contour: allowed at IAH,
barred at HOU and EFD. -/
theorem seventy_dnl_only_at_hou_efd :
    let f : Facts := ⟨40, true, false, false, true, false, false, true, false⟩
    permitted .IAH .two .singleFamily .newUse f = true ∧
    permitted .HOU .two .singleFamily .newUse f = false ∧
    permitted .EFD .two .singleFamily .newUse f = false := by decide

/-- A destroyed house inside 70 DNL at HOU is not replaced, though the same
replacement is allowed at IAH. -/
example : permitted .HOU .one .singleFamily .replaceAfterCasualty
      ⟨40, true, false, false, false, false, false, true, false⟩ = false ∧
    permitted .IAH .one .singleFamily .replaceAfterCasualty
      ⟨40, true, false, false, false, false, false, true, false⟩ = true := by decide

/-- An enlargement that makes the use more intense, without adding density, is
not permitted. -/
example : tierTwo .singleFamily .enlarge
    ⟨40, true, false, false, true, false, false, false, true⟩ = false := by decide

/-- One month stopped with the electricity off, and that evidence of abandonment
unrebutted: the use may not resume. -/
example : mayResumeHarmonized 1 0 (utilityEvidence true false false) = false := by decide

/-- No new apartments in tier one, however quiet. -/
theorem no_new_multifamily_tier_one (a : Airport) (f : Facts) :
    permitted a .one .multifamily .newUse f = false := by
  simp [permitted, tierOne]

/-- At IAH tier three allows everything; the 70 DNL ban on new and replacement
homes is HOU's and EFD's only. -/
theorem tier_three_open (u : UseKind) (p : Project) (f : Facts) :
    permitted .IAH .three u p f = true := by
  simp [permitted, seventyDnlBan]

/-- A hotel with through-wall units depends on "all other sound insulation
requirements", which the article does not state. -/
example : hotelSoundOk ⟨60, false, true, false, false, false, false, false, false⟩ = true := by
  decide

/-- An enlargement worth 50 percent of the structure needs no permit; 51 percent does. -/
example : permitRequired .one false false 50 false = false ∧
    permitRequired .one false false 51 false = true := by decide

/-- A livable area 51 percent destroyed may be restored; 52 percent may not; a
space that is not livable area is not saved. -/
example : mayRestore 51 = true ∧ mayRestore 52 = false ∧ mayRestore 30 false = false := by
  decide

/-- An appeal filed on business day 5 is late if construction began on day 3. -/
example : boardAppealTimely 5 (some 3) = false ∧ boardAppealTimely 5 none = true := by decide

/-- Three concurring votes of five cannot reverse the director. -/
example : boardActs 5 3 = false ∧ boardActs 4 4 = true := by decide

/-- A permit unused for two years and a day has expired. A start on the second
anniversary is in time, though 731 days after issuance. -/
example : permitLive (date 2023 6 1) (date 2025 6 2) none false = false ∧
    permitLive (date 2023 6 1) (date 2025 8 1) (some (date 2025 6 1)) false = true := by decide

/-- Electronic posting satisfies § 9-395(a)(1) with no letters mailed. -/
example : ownerNoticeOk none true = true ∧ ownerNoticeOk none false = false := by decide

/-- A variance alone does not let work begin. -/
example : mayBeginWork false true = false := by decide

/-- The envelope: 1.5 miles is 7,920 feet; 7,921 feet off the centerline is outside. -/
example : inEnvelope 7_920 0 = true ∧ inEnvelope 7_921 0 = false := by decide

/-- Ten days of a violation: up to $5,000. -/
example : generalMaxFine 10 = dollars 5_000 := by decide

/-! ### Questions for case law -/

namespace CaseLaw

def discontinuance : OpenQuestion where
  sections := [(.LG, "241.001")]
  question := "Houston Code §§ 9-362, 9-363(c): may a nonconforming use that stops for less \
    than twelve months resume, or does any discontinuance end it?"
  assumed := "Both readings are modelled (`mayResume`, `mayResumeHarmonized`); the literal \
    conflict is stated in `discontinued_swallows_twelve_months`."

def meetOrExceed : OpenQuestion where
  sections := [(.LG, "241.001")]
  question := "Houston Code § 9-404(b)(4), (8): does 'meet or exceed a 45 dBA interior sound \
    level' mean an interior level of at most 45 dBA?"
  assumed := "Yes (`meets45`); the literal reading is `meetsOrExceedsLiteral`."

def masterPlanTierTwo : OpenQuestion where
  sections := [(.LG, "241.001")]
  question := "Houston Code §§ 9-402, 9-404(a)(1): may an existing public assembly or \
    sensitive use in tier two build a new structure within its master plan, as tier one \
    expressly allows?"
  assumed := "Not as a master-plan structure (`master_plan_only_in_tier_one`), but likely \
    yes as a new use in a 45 dBA structure under § 9-404(a)(1)a. (`master_plan_as_new_use`)."

def seventyDnlReplacement : OpenQuestion where
  sections := [(.LG, "241.001")]
  question := "Houston Code §§ 9-502, 9-602: does the bar on any 'new residential use or \
    structure' in the 70 DNL contour reach a home rebuilt after a casualty?"
  assumed := "Yes (`seventyDnlBan`)."

def utilityAbsence : OpenQuestion where
  sections := [(.LG, "241.001")]
  question := "Houston Code § 9-362: is the absence of water alone, or of wastewater \
    service alone, evidence of abandonment?"
  assumed := "No; electric, or water and wastewater together (`utilityEvidence`)."

def utilityAbsenceEffect : OpenQuestion where
  sections := [(.LG, "241.001")]
  question := "Houston Code § 9-362: does the unrebutted absence of utility services show \
    abandonment by itself, before the use has ceased for 12 months?"
  assumed := "Yes (`mayResumeHarmonized`)."

theorem seventyDnlReplacement_settled : Settled seventyDnlReplacement := sorry
theorem utilityAbsence_settled : Settled utilityAbsence := sorry
theorem utilityAbsenceEffect_settled : Settled utilityAbsenceEffect := sorry
theorem discontinuance_settled : Settled discontinuance := sorry
theorem meetOrExceed_settled : Settled meetOrExceed := sorry
theorem masterPlanTierTwo_settled : Settled masterPlanTierTwo := sorry

end CaseLaw

end TxLaw.Rules.Houston.Ch09LandUse
