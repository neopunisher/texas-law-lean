import TxLaw.Rules.Core

/-!
# Alcoholic Beverage Code §§ 106.06, 106.16, 2.01–2.03: furnishing alcohol to a minor

Written from the official text as downloaded (current through 2025), in three passes:

1. **Types** – one set of facts about a person who furnishes an alcoholic
   beverage and the person who receives it, read both criminally and civilly.
2. **The text, clause by clause** – § 106.01 (`minor`), § 106.06 (`a06`, `b1`,
   `b2`, `c06`, `cMinus1`, `d1A`), § 106.16 (`b1to4_16`, `b16`), § 2.01
   (`provider`), § 2.02 (`b02`, `c1_02`, `c2_02`, `c02`), § 2.03 (`c03`).
3. **Statements and proofs.**

The criminal and civil rules draw their lines in different places, and the
file shows each difference with a witness:
* the criminal parent/guardian/spouse exception needs the person to be "visibly
  present"; the civil exclusion in § 2.02(c)(1) has no such condition
  (`parent_absent_crime_but_no_civil_c`);
* § 106.06 protects everyone under 21; § 2.02(c) protects only minors under 18
  and binds only adults 21 or older (`furnisher_aged_20`, `recipient_aged_19`);
* § 2.02(c)(2)(B) names "allowing" a minor to be served on one's premises,
  which the words of § 106.06(a) do not (`allowing_outside_106_06a_words`);
  party liability under Penal Code § 7.02 is not modelled and can reach such a
  person;
* a provider can be liable under § 2.02(c) without the "obviously intoxicated"
  showing § 2.02(b) requires (`c_reaches_provider_b_does_not`);
* a sale is "sold, served, or provided" under § 2.02 but, on the choice made
  here, is not "gives" under § 106.06(a); sale to a minor is § 106.03's
  separate offense (`sale_is_not_106_06`).

"Adult" in § 106.06(b)(1) is undefined in the Alcoholic Beverage Code and is
read by the general age of majority, Civil Practice and Remedies Code
§ 129.001 (18).

Choices, each marked "**A choice:**" and recorded under `CaseLaw`: whether a
sale is "gives" in § 106.06(a); whether
§ 106.06(b)(2) turns on the minor actually only tasting; whether purchasing a
beverage for a minor is "served or provided" in § 2.02(c)(2)(A); whom
"another person" in § 106.06(c-1) covers; whether "himself and others" in
§ 2.02(b)(1) is conjunctive.

Not modelled: the culpable mental state for § 106.06(a) (the section names
none; Penal Code § 6.02 not read); party liability under Penal Code § 7.02;
§ 106.03, sale to a minor (criminal negligence, and the apparently valid proof
of identification of § 106.03(b), (d)), so `offense` and `c06` do not say
whether a seller committed it;
what "alcoholic beverage", "serious bodily injury" or "proximate cause" mean;
revocation under § 6.01(b); § 106.06(d) beyond the hour range in (d)(1)(A) —
its trigger (community supervision for an offense committed "at a gathering
where participants were involved in the abuse of alcohol"), the alcohol
awareness program in (d)(1)(B), and the 180-day licence suspension or denial in
(d)(2); § 106.06(e) (what kind of community service); § 106.16(c) (no licence
needed); § 2.02(a) and § 2.03(a)–(b) beyond their mention here, since they
preserve or displace other causes of action rather than state a test. Ages are
whole years. A reading aid, not legal advice.
-/

namespace TxLaw.Rules.AL.FurnishingAlcoholAndDramShop

open TxLaw.Rules

/-! ## 1. Types -/

/-- How the furnisher stands to the minor. § 106.06(b)(1), § 2.02(c)(1) -/
inductive Relation where
  | stranger
  | parent
  | guardian
  | spouse
  /-- "an adult in whose custody the minor has been committed by a court" -/
  | courtCustodian
  deriving DecidableEq, Repr

/-- Where a minor is "enrolled ... as a student". § 106.16(b)(1)(B)(i) -/
inductive School where
  /-- "a public or private institution of higher education" -/
  | higherEducation
  /-- "a career school or college", as Education Code § 132.001 defines it
  (§ 106.16(a)(1)); which schools are is given as a finding. -/
  | careerSchool
  /-- Any other school (a high school, a private academy, ...). -/
  | other
  deriving DecidableEq, Repr

/-- The programs § 106.16(b)(1)(B)(i) lists: "a program in culinary arts,
viticulture, enology or wine technology, brewing or malt beverage technology,
or distilled spirits production or technology". -/
inductive Program where
  | culinaryArts
  | viticulture
  | enologyOrWineTechnology
  | brewingOrMaltBeverageTechnology
  | distilledSpiritsProductionOrTechnology
  deriving DecidableEq, Repr

/-- How the actor held the place where he allowed a minor to be served.
§ 2.02(c)(2)(B) -/
inductive Premises where
  | owned
  | leased
  /-- Someone else's premises, held neither way (a friend's house, a park). -/
  | other
  deriving DecidableEq, Repr

/-- The two alternatives of § 2.01(1)'s "provider", and neither. "Otherwise"
makes them exclusive. -/
inductive Trade where
  /-- "sells or serves an alcoholic beverage under authority of a license or
  permit issued under the terms of this code" -/
  | licensee
  /-- "otherwise sells an alcoholic beverage to an individual" -/
  | otherSeller
  /-- Neither: a social host, say. -/
  | neither
  deriving DecidableEq, Repr

/-- The facts § 106.16(b) asks about a minor's tasting. -/
structure Tasting where
  /-- The school at which the minor is "enrolled ... as a student"; `none` if
  enrolled at none. § 106.16(b)(1)(B)(i) -/
  school : Option School := none
  /-- The listed program, offered by that school, of which the course the minor
  is enrolled in is "part"; `none` if the course is part of none of them (a
  hospitality or chemistry course, say). § 106.16(b)(1)(B)(i)–(ii) -/
  courseProgram : Option Program := none
  /-- Tasted "for educational purposes as part of the curriculum" for that course. § 106.16(b)(2) -/
  forCurriculum : Bool := false
  /-- The beverage was purchased by the minor. § 106.16(b)(3) -/
  purchasedByMinor : Bool := false
  /-- Age of the faculty or staff member supervising the service and tasting;
  `none` if unsupervised. § 106.16(b)(4) -/
  supervisorAge : Option Nat := none
  /-- The minor drew the beverage into the mouth "without swallowing or
  otherwise consuming" it. § 106.16(a)(2) -/
  onlyTasted : Bool := false
  deriving DecidableEq, Repr

/-- One act of furnishing: who furnished, who received, and what followed. -/
structure Facts where
  /-- Age of the person who furnished, in whole years. § 106.06(b)(1), § 2.02(c) -/
  actorAge : Nat
  /-- Age of the person who received the beverage. § 106.01, § 106.06(a), § 2.02(c), § 2.03(c) -/
  recipientAge : Nat
  /-- The actor "purchases an alcoholic beverage for" the recipient, whoever
  hands it over. § 106.06(a) -/
  purchasedFor : Bool := false
  /-- The actor himself handed the beverage over, by sale or otherwise: "gives"
  in § 106.06(a) unless `sold`; "sold, served, or provided" in § 2.02(b) and
  "served or provided" in § 2.02(c)(2)(A). **A choice:** purchasing alone
  (`purchasedFor`) is not read as "served or provided"; see
  `purchase_only_offense_not_c2A`. -/
  gave : Bool := true
  /-- That hand-over (`gave`) was a sale to the recipient. **A choice:** a sale
  is not "gives" in § 106.06(a): § 106.03(a) makes "sells ... to a minor" its
  own offense, naming a culpable mental state (criminal negligence) and an
  identification defense (§ 106.03(b)), neither of which § 106.06 names. See
  `sale_is_not_106_06`. -/
  sold : Bool := false
  /-- § 106.06(b)(1), § 2.02(c)(1) -/
  relation : Relation := .stranger
  /-- The actor "is visibly present when the minor possesses or consumes the
  alcoholic beverage". § 106.06(b)(1) -/
  visiblyPresent : Bool := false
  /-- § 106.16(b), through § 106.06(b)(2). -/
  tasting : Tasting := {}
  /-- The minor, "as a result of the consumption of the alcoholic beverage,
  caused another person to suffer serious bodily injury or death".
  § 106.06(c-1). **A choice:** "another person" is read as anyone other than
  the minor, the furnisher included; the text names no narrower class. -/
  injuredAnother : Bool := false
  /-- The actor acted "knowingly". § 2.02(c)(2) -/
  knowingly : Bool := true
  /-- The actor "allowed the minor to be served or provided" a beverage, and
  how the actor held the premises where it happened; `none` if he allowed no
  such thing. § 2.02(c)(2)(B) reaches only "the premises owned or leased by the
  adult". -/
  allowedServiceOn : Option Premises := none
  /-- The beverages furnished "contributed to the minor's intoxication". § 2.02(c)(2) -/
  contributed : Bool := true
  /-- The recipient's intoxication proximately caused the damages. § 2.02(b)(2), (c) -/
  intoxicationCausedDamages : Bool := true
  /-- Whether, and how, the actor sells or serves alcoholic beverages. § 2.01(1) -/
  trade : Trade := .neither
  /-- "it was apparent to the provider that the individual ... was obviously
  intoxicated". § 2.02(b)(1) -/
  apparentlyObviouslyIntoxicated : Bool := false
  /-- The recipient presented a clear danger to himself. § 2.02(b)(1) -/
  dangerToSelf : Bool := false
  /-- The recipient presented a clear danger to others. § 2.02(b)(1) -/
  dangerToOthers : Bool := false
  deriving DecidableEq, Repr

/-! ## 2. The text, clause by clause -/

/-- § 106.01: "'minor' means a person under 21 years of age". -/
def minor (age : Nat) : Bool := age < 21

/-- "Adult" in § 106.06(b)(1). The Alcoholic Beverage Code does not define it;
CP § 129.001: "The age of majority in this state is 18 years." § 2.02(c)'s
"An adult 21 years of age or older" points the same way: "adult" alone does
not already mean 21. -/
def adult (age : Nat) : Bool := 18 ≤ age

/-- § 106.16(b)(4): supervised "by a faculty or staff member who is at least 21". -/
def b4_16 (t : Tasting) : Bool :=
  match t.supervisorAge with
  | some a => 21 ≤ a
  | none => false

/-- § 106.16(b)(1)(B): "enrolled: (i) as a student at a public or private
institution of higher education or a career school or college that offers a
program in" a listed field, "and (ii) in a course that is part of a program
described by Subparagraph (i)". -/
def b1B_16 (t : Tasting) : Bool :=
  t.school.any (· != .other) && t.courseProgram.isSome

/-- § 106.16(b)(1)–(4), the conditions alone: (1)(A) "at least 18 years old",
(1)(B) enrolled at the school and in the course, (2) for the curriculum,
(3) "not purchased by the minor", (4) supervised by someone 21 or older. -/
def b1to4_16 (age : Nat) (t : Tasting) : Bool :=
  18 ≤ age && b1B_16 t && t.forCurriculum && !t.purchasedByMinor && b4_16 t

/-- § 106.16(b): "a minor may taste an alcoholic beverage if" (1)–(4).
"Taste" is § 106.16(a)(2): "without swallowing or otherwise consuming". -/
def b16 (age : Nat) (t : Tasting) : Bool := b1to4_16 age t && t.onlyTasted

/-- § 106.06(a): "purchases an alcoholic beverage for or gives an alcoholic
beverage to a minor". A sale is not giving (`Facts.sold`). -/
def a06 (f : Facts) : Bool :=
  (f.purchasedFor || (f.gave && !f.sold)) && minor f.recipientAge

/-- § 106.06(b)(1): the minor's "adult parent, guardian, or spouse, or an adult
in whose custody the minor has been committed by a court, and is visibly
present when the minor possesses or consumes the alcoholic beverage". -/
def b1 (f : Facts) : Bool :=
  adult f.actorAge && f.relation != .stranger && f.visiblyPresent

/-- § 106.06(b)(2): "a person lawfully providing an alcoholic beverage to a
minor under Section 106.16". **A choice:** lawful only when § 106.16(b) as a
whole holds for this recipient, including that the minor only tasted
(§ 106.16(a)(2)). See `tasting_readings_differ`. -/
def b2 (f : Facts) : Bool := b16 f.recipientAge f.tasting

/-- The other reading of § 106.06(b)(2): the provision is lawful when it is
made for a tasting meeting § 106.16(b)(1)–(4), whatever the minor then does. -/
def b2Provision (f : Facts) : Bool := b1to4_16 f.recipientAge f.tasting

/-- The offense, (a) "except as provided in Subsection (b)", with the reading
of (b)(2) given. -/
def offenseWith (b2r : Facts → Bool) (f : Facts) : Bool := a06 f && !(b1 f || b2r f)

/-- The offense, with `b2` as chosen. -/
def offense (f : Facts) : Bool := offenseWith b2 f

/-- § 106.06(c-1): "shown on the trial" that the minor, as a result of
consumption, "caused another person to suffer serious bodily injury or death". -/
def cMinus1 (f : Facts) : Bool := f.injuredAnother

/-- § 106.06(c), (c-1): Class A misdemeanor, "except as provided by Subsection
(c-1)", which makes it a state jail felony. `none` if there is no offense. -/
def c06 (f : Facts) : Option Grade :=
  if offense f then some (if cMinus1 f then .stateJail else .classA) else none

/-- § 106.06(d)(1)(A): community service "for not less than 20 or more than
40 hours" (only when (d) applies; its trigger is not modelled). -/
def d1A (hours : Nat) : Bool := 20 ≤ hours && hours ≤ 40

/-- § 2.01(1): a "provider" sells or serves "under authority of a license or
permit", or "otherwise sells an alcoholic beverage to an individual". A sale to
the recipient (`Facts.sold`) is such a sale, whatever `trade` says. -/
def provider (f : Facts) : Bool := f.trade != .neither || (f.gave && f.sold)

/-- § 2.02(b)(1), the danger clause, read literally: "a clear danger to himself
and others". **A choice:** both. See `danger_clause_readings_differ`. -/
def dangerAnd (f : Facts) : Bool := f.dangerToSelf && f.dangerToOthers

/-- The other reading of the danger clause: to himself or to others. -/
def dangerOr (f : Facts) : Bool := f.dangerToSelf || f.dangerToOthers

/-- § 2.02(b) with the danger clause given: a provider provided, (1) it was
apparent the individual was obviously intoxicated and dangerous, and (2) the
intoxication "was a proximate cause of the damages suffered". -/
def b02With (danger : Facts → Bool) (f : Facts) : Bool :=
  provider f && f.gave && f.apparentlyObviouslyIntoxicated && danger f
    && f.intoxicationCausedDamages

/-- § 2.02(b), as chosen. -/
def b02 (f : Facts) : Bool := b02With dangerAnd f

/-- § 2.02(c)(1): the adult is not "(A) the minor's parent, guardian, or
spouse; or (B) an adult in whose custody the minor has been committed by a
court". No presence condition. -/
def c1_02 (f : Facts) : Bool := f.relation == .stranger

/-- § 2.02(c)(2)(B)'s place: "the premises owned or leased by the adult". -/
def ownOrLeased (p : Premises) : Bool := p != .other

/-- § 2.02(c)(2): "knowingly (A) served or provided to the minor" a
contributing beverage, or "(B) allowed the minor to be served or provided" one
"on the premises owned or leased by the adult". -/
def c2_02 (f : Facts) : Bool :=
  f.knowingly && f.contributed && (f.gave || f.allowedServiceOn.any ownOrLeased)

/-- § 2.02(c): "An adult 21 years of age or older is liable for damages
proximately caused by the intoxication of a minor under the age of 18 if" (1)
and (2). -/
def c02 (f : Facts) : Bool :=
  21 ≤ f.actorAge && f.recipientAge < 18 && c1_02 f && c2_02 f && f.intoxicationCausedDamages

/-- A statutory cause of action under chapter 2, by (b) or (c). -/
def chapterClaim (f : Facts) : Bool := b02 f || c02 f

/-- § 2.03(c): chapter 2 "provides the exclusive cause of action for providing
an alcoholic beverage to a person 18 years of age or older". -/
def c03 (f : Facts) : Bool := 18 ≤ f.recipientAge

/-! ## 3. Statements and proofs -/

/-- The sections this file reads. -/
def cites : List (Code × String) :=
  [(.AL, "106.06"), (.AL, "106.16"), (.AL, "2.01"), (.AL, "2.02"), (.AL, "2.03"),
   (.AL, "106.01"), (.AL, "106.03"), (.AL, "1.04"), (.CP, "129.001"), (.PE, "7.02")]

-- Executable check, not a kernel proof: every section cited above is in the corpus.
#guard citesExist cites

/-! ### The 21 line -/

/-- No offense under § 106.06 if the recipient is 21 or older, under either
reading of (b)(2). -/
theorem no_offense_from_21 (b2r : Facts → Bool) (f : Facts) (h : 21 ≤ f.recipientAge) :
    offenseWith b2r f = false := by
  simp [offenseWith, a06, minor]
  omega

/-- Sanity check on the age bounds: everyone § 2.02(c) makes liable is 21 or
older, so outside § 106.01's "minor". -/
theorem c02_defendant_not_minor (f : Facts) (h : c02 f = true) : minor f.actorAge = false := by
  simp [c02, minor] at *
  omega

/-- **A 20-year-old who gives a 16-year-old beer commits the offense, but is
not liable under § 2.02(c)**; a 21-year-old doing the same is both. -/
theorem furnisher_aged_20 :
    c06 { actorAge := 20, recipientAge := 16 } = some .classA ∧
    c02 { actorAge := 20, recipientAge := 16 } = false ∧
    c06 { actorAge := 21, recipientAge := 16 } = some .classA ∧
    c02 { actorAge := 21, recipientAge := 16 } = true := by decide

/-! ### A sale is not a gift -/

/-- **On the reading chosen for `sold`, a sale is outside § 106.06(a).** A
seller who did not also purchase the beverage for the minor commits no offense
under this section. This says nothing about § 106.03, which is not modelled. -/
theorem sale_is_not_106_06 (f : Facts) (hs : f.sold = true) (hp : f.purchasedFor = false) :
    offense f = false ∧ c06 f = none := by
  have h : offense f = false := by simp [offense, offenseWith, a06, hs, hp]
  exact ⟨h, by simp [c06, h]⟩

-- A clerk sells beer to a 20-year-old: no § 106.06 offense. The same beer as a gift is one.
#guard c06 { actorAge := 30, recipientAge := 20, trade := .otherSeller, sold := true } == none
#guard c06 { actorAge := 30, recipientAge := 20, trade := .otherSeller } == some .classA

/-- The sale still counts in chapter 2: "sold" is in § 2.02(b) by name, and a
sale to a 17-year-old is "served or provided" under § 2.02(c)(2)(A). -/
example :
    let f : Facts :=
      { actorAge := 25, recipientAge := 17, trade := .licensee, sold := true,
        apparentlyObviouslyIntoxicated := true, dangerToSelf := true, dangerToOthers := true }
    a06 f = false ∧ b02 f = true ∧ c02 f = true := by decide

/-- "Purchases ... for" is its own limb: one who buys beer for a minor and is
paid back by the minor commits the offense. -/
example :
    c06 { actorAge := 30, recipientAge := 20, purchasedFor := true, sold := true }
      = some .classA := by decide

/-! ### The 18 line -/

/-- Sanity check on the age bounds: § 2.02(c) (under 18) and § 2.03(c)
(18 or older) never apply to the same recipient. -/
theorem c02_and_exclusivity_never_meet (f : Facts) : (c02 f && c03 f) = false := by
  simp only [c02, c03, Bool.and_eq_false_iff, decide_eq_false_iff_not]
  omega

/-- **A 19-year-old given beer by a 30-year-old social host:** an offense
under § 106.06, no chapter 2 claim against the host (he is not a provider and
the recipient is over 17), and § 2.03(c) makes chapter 2 exclusive. -/
theorem recipient_aged_19 :
    let f : Facts :=
      { actorAge := 30, recipientAge := 19,
        apparentlyObviouslyIntoxicated := true, dangerToSelf := true, dangerToOthers := true }
    c06 f = some .classA ∧ chapterClaim f = false ∧ c03 f = true := by decide

/-- The same host and a 17-year-old: § 2.02(c) applies and chapter 2 is not exclusive. -/
example : let f : Facts := { actorAge := 30, recipientAge := 17 }
    chapterClaim f = true ∧ c03 f = false := by decide

/-- § 106.16 tastings only reach minors 18 to 20, so the tasting conditions and
§ 2.02(c) (minors under 18) never meet, on either reading of § 106.06(b)(2). -/
theorem tasting_never_meets_c02 (f : Facts) (h : b2Provision f = true) : c02 f = false := by
  simp only [b2Provision, b1to4_16, c02, Bool.and_eq_true, decide_eq_true_eq] at *
  simp only [Bool.and_eq_false_iff, decide_eq_false_iff_not]
  omega

/-- A 19-year-old spouse who stays visibly present while the 20-year-old
spouse drinks commits no offense: 19 is past CP § 129.001's age of majority. -/
example :
    offense { actorAge := 19, recipientAge := 20, relation := .spouse,
              visiblyPresent := true } = false := by decide

/-! ### The exceptions differ -/

/-- The criminal family exception is never wider than the civil exclusion:
whoever § 106.06(b)(1) excuses, § 2.02(c)(1) excludes. -/
theorem b1_within_civil_exclusion (f : Facts) (h : b1 f = true) : c1_02 f = false := by
  simp only [b1, c1_02, Bool.and_eq_true] at *
  cases hr : f.relation <;> simp_all

/-- **And strictly narrower.** A 40-year-old parent gives a 17-year-old beer
and leaves before the child drinks: the offense is committed (no visible
presence), yet § 2.02(c)(1)(A) excludes the parent with no presence condition. -/
theorem parent_absent_crime_but_no_civil_c :
    let f : Facts := { actorAge := 40, recipientAge := 17, relation := .parent }
    c06 f = some .classA ∧ c1_02 f = false ∧ c02 f = false := by decide

/-- A parent who stays visibly present commits no offense, so (c-1) never
comes into play even if the 20-year-old child then kills someone: (c-1) grades
"an offense under this section", and there is none. -/
theorem present_parent_no_felony :
    c06 { actorAge := 45, recipientAge := 20, relation := .parent, visiblyPresent := true,
          injuredAnother := true } = none := by decide

/-- Without presence the same facts are a state jail felony under (c-1). -/
example :
    c06 { actorAge := 45, recipientAge := 20, relation := .parent,
          injuredAnother := true } = some .stateJail := by decide

/-- **§ 2.02(c)(2)(B) names allowing; the words of § 106.06(a) do not.** A
35-year-old who knowingly lets someone else serve a 16-year-old at his house,
but neither buys nor gives anything himself, is liable under (c)(2)(B) and is
not a principal under § 106.06(a)'s "purchases ... for or gives". This is not
a claim that he commits no crime: the server does commit the § 106.06 offense,
and Penal Code § 7.02(a)(2) makes one who "aids" it "with intent to promote or
assist" criminally responsible for it. Party liability is not modelled. -/
theorem allowing_outside_106_06a_words :
    let f : Facts :=
      { actorAge := 35, recipientAge := 16, gave := false,
        allowedServiceOn := some .owned }
    c02 f = true ∧ a06 f = false := by decide

/-- (c)(2)(B) reaches premises the adult owns or leases, not others: the same
host who lets the 16-year-old be served at a friend's house is not liable. -/
example :
    c02 { actorAge := 35, recipientAge := 16, gave := false, allowedServiceOn := some .leased }
      = true ∧
    c02 { actorAge := 35, recipientAge := 16, gave := false, allowedServiceOn := some .other }
      = false := by decide

/-- **On the reading chosen for `gave`:** a 30-year-old who buys a
16-year-old a beer that a bartender then hands over commits the § 106.06
offense, but has not "served or provided" it under § 2.02(c)(2)(A), so has no
§ 2.02(c) liability unless (c)(2)(B) applies. -/
theorem purchase_only_offense_not_c2A :
    let f : Facts := { actorAge := 30, recipientAge := 16, purchasedFor := true, gave := false }
    c06 f = some .classA ∧ c02 f = false := by decide

/-- **§ 2.02(c) reaches a provider § 2.02(b) does not.** A 25-year-old licensed
bartender knowingly serves a 17-year-old who does not appear obviously
intoxicated: no (b) claim, but a (c) claim. The two are separate grounds;
§ 2.03(b) limits providers to obligations "expressly stated in this chapter",
and (c) is one. -/
theorem c_reaches_provider_b_does_not :
    let f : Facts := { actorAge := 25, recipientAge := 17, trade := .licensee }
    b02 f = false ∧ c02 f = true := by decide

/-- § 2.02(b) is for providers only: someone who neither serves under a
license nor sells has no (b) liability, however intoxicated the recipient. -/
theorem b02_needs_provider (danger : Facts → Bool) (f : Facts) (h : provider f = false) :
    b02With danger f = false := by
  simp [b02With, h]

/-! ### Grade -/

/-- (c-1) only grades: whether there is an offense at all never turns on the
injury, and with an offense the grade is Class A or a state jail felony. -/
theorem cMinus1_grades_but_never_creates (f : Facts) (b : Bool) :
    (c06 f).isSome = (c06 { f with injuredAnother := b }).isSome ∧
    (c06 f = none ∨ c06 f = some .classA ∨ c06 f = some .stateJail) := by
  constructor
  · have : offense { f with injuredAnother := b } = offense f := rfl
    unfold c06
    rw [this]
    split <;> simp
  · unfold c06
    split
    · split <;> simp
    · simp

/-- Sanity check on Core's tables: (c-1) raises the ceiling from one year to
two, and adds a 180-day floor. -/
theorem cMinus1_raises_punishment :
    maxConfinement .classA = .years 1 ∧ maxConfinement .stateJail = .years 2 ∧
    minConfinement .classA = .none ∧ minConfinement .stateJail = .days 180 ∧
    maxFine .classA = 4_000 ∧ maxFine .stateJail = 10_000 := by decide

-- § 106.06(d)(1)(A): 20 and 40 hours are allowed, 19 and 41 are not.
example : d1A 20 = true ∧ d1A 40 = true ∧ d1A 19 = false ∧ d1A 41 = false := by decide

/-! ### What the text leaves open -/

/-- **The two readings of § 106.06(b)(2) differ.** The same supervised course
tasting for a 19-year-old student, provided the same way: if the student only
tastes, there is no offense on either reading; if the student swallows, there
is an offense on the reading chosen in `b2` ("taste" in § 106.16(a)(2) excludes
swallowing) and none on the reading `b2Provision`. -/
theorem tasting_readings_differ :
    let t : Tasting :=
      { school := some .higherEducation, courseProgram := some .enologyOrWineTechnology,
        forCurriculum := true, supervisorAge := some 40, onlyTasted := true }
    let f : Facts := { actorAge := 40, recipientAge := 19, tasting := t }
    let g : Facts := { f with tasting := { t with onlyTasted := false } }
    offenseWith b2 f = false ∧ offenseWith b2Provision f = false ∧
    offenseWith b2 g = true ∧ offenseWith b2Provision g = false := by
  decide

/-- The chosen reading of (b)(2) is never wider than the other: whatever
`b2` excuses, `b2Provision` excuses. -/
theorem b2_within_b2Provision (f : Facts) (h : b2 f = true) : b2Provision f = true := by
  simp only [b2, b16, b2Provision, Bool.and_eq_true] at *
  exact h.1

/-- A supervisor under 21 defeats the tasting exception on either reading
(§ 106.16(b)(4)). -/
example :
    let f : Facts :=
      { actorAge := 20, recipientAge := 19,
        tasting :=
          { school := some .careerSchool, courseProgram := some .culinaryArts,
            forCurriculum := true, supervisorAge := some 20, onlyTasted := true } }
    offenseWith b2 f = true ∧ offenseWith b2Provision f = true := by decide

/-- The tasting conditions turn on the numbers and lists the text gives: a
student of 18 qualifies and one of 17 does not; a supervisor of 21 qualifies
and one of 20 does not; a course in a listed program at a college or career
school qualifies, a course in no listed program, or one at another kind of
school, does not. -/
example :
    let t : Tasting :=
      { school := some .higherEducation, courseProgram := some .brewingOrMaltBeverageTechnology,
        forCurriculum := true, supervisorAge := some 21, onlyTasted := true }
    b16 18 t = true ∧ b16 17 t = false ∧
    b16 18 { t with supervisorAge := some 20 } = false ∧
    b16 18 { t with school := some .careerSchool } = true ∧
    b16 18 { t with school := some .other } = false ∧
    b16 18 { t with courseProgram := none } = false ∧
    b16 18 { t with purchasedByMinor := true } = false := by decide

/-- § 2.01(1): a licensee and an unlicensed seller are providers; a social
host is not, so § 2.02(b) cannot reach him. -/
example :
    let f : Facts :=
      { actorAge := 25, recipientAge := 30, apparentlyObviouslyIntoxicated := true,
        dangerToSelf := true, dangerToOthers := true }
    b02 { f with trade := .licensee } = true ∧ b02 { f with trade := .otherSeller } = true ∧
    b02 f = false := by decide

-- One who sells to an individual is a provider (§ 2.01(1)) with no license and no other trade.
#guard b02 { actorAge := 25, recipientAge := 30, sold := true,
             apparentlyObviouslyIntoxicated := true, dangerToSelf := true, dangerToOthers := true }

/-- **"Himself and others" changes the answer.** A licensed server serves an
obviously intoxicated 30-year-old who is a danger to others but not to
himself: no (b) claim on the literal "and", a claim on an "or" reading. -/
theorem danger_clause_readings_differ :
    let f : Facts :=
      { actorAge := 25, recipientAge := 30, trade := .licensee,
        apparentlyObviouslyIntoxicated := true, dangerToOthers := true }
    b02With dangerAnd f = false ∧ b02With dangerOr f = true := by decide

/-! ### Questions for case law

Each answer above that needed a choice, written as a question the courts
settle. Proved by `sorry` on purpose: see `OpenQuestion` in `TxLaw.Rules.Core`. -/

namespace CaseLaw

/-- `Facts.sold`, `a06`, `offense`, `c06` depend on this (`sale_is_not_106_06`). -/
def saleIsGiving : OpenQuestion where
  sections := [(.AL, "106.06"), (.AL, "106.03")]
  question := "Does a person who sells an alcoholic beverage to a minor also 'give' it to the \
    minor under § 106.06(a), or is a sale punishable only under § 106.03, with its criminal \
    negligence requirement and identification defense?"
  assumed := "A sale is not giving: `a06` does not reach a sale (`Facts.sold`), unless the \
    actor also purchased the beverage for the minor (`Facts.purchasedFor`)."

/-- `b2`, `offense`, `c06` depend on this (`tasting_readings_differ`). -/
def tastingJudgedByOutcome : OpenQuestion where
  sections := [(.AL, "106.06"), (.AL, "106.16")]
  question := "Is a person 'lawfully providing an alcoholic beverage to a minor under \
    Section 106.16' (§ 106.06(b)(2)) only when the minor in fact only tastes it without \
    swallowing (§ 106.16(a)(2)), or is the provision lawful if made for a tasting that meets \
    § 106.16(b)(1)-(4) whatever the minor then does?"
  assumed := "Every condition of § 106.16(b) must hold, including that the minor only \
    tasted (`b16`, `b2`), not merely (b)(1)-(4) (`b2Provision`)."

/-- `Facts.gave`, `c2_02`, `c02` depend on this (`purchase_only_offense_not_c2A`). -/
def purchaseIsProviding : OpenQuestion where
  sections := [(.AL, "2.02"), (.AL, "106.06")]
  question := "Has an adult who purchases an alcoholic beverage for a minor under 18, \
    which someone else then hands over, 'served or provided' it to the minor under \
    § 2.02(c)(2)(A)? § 106.06(a) names 'purchases ... for' separately from 'gives'."
  assumed := "No: only handing it over counts (`Facts.gave`, `c2_02`); purchasing alone \
    (`Facts.purchasedFor`) does not."

/-- `Facts.injuredAnother`, `cMinus1`, `c06` depend on this. -/
def anotherPerson : OpenQuestion where
  sections := [(.AL, "106.06")]
  question := "In § 106.06(c-1), does 'caused another person to suffer serious bodily \
    injury or death' cover any person other than the minor, including the person who \
    furnished the beverage?"
  assumed := "Yes: anyone other than the minor (`Facts.injuredAnother`, `cMinus1`)."

/-- `dangerAnd`, `b02`, `chapterClaim` depend on this (`danger_clause_readings_differ`). -/
def dangerConjunctive : OpenQuestion where
  sections := [(.AL, "2.02")]
  question := "Does § 2.02(b)(1)'s 'a clear danger to himself and others' require a danger \
    both to the intoxicated individual and to others, or is a danger to either enough?"
  assumed := "Both, as the words read (`dangerAnd`, `b02`)."

theorem saleIsGiving_settled : Settled saleIsGiving := sorry
theorem tastingJudgedByOutcome_settled : Settled tastingJudgedByOutcome := sorry
theorem purchaseIsProviding_settled : Settled purchaseIsProviding := sorry
theorem anotherPerson_settled : Settled anotherPerson := sorry
theorem dangerConjunctive_settled : Settled dangerConjunctive := sorry

end CaseLaw

end TxLaw.Rules.AL.FurnishingAlcoholAndDramShop
