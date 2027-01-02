import TxLaw.Rules.Core

/-!
# Penal Code §§ 19.02, 19.03, 19.06, 12.31 and 8.07(c): murder, capital murder and the penalty

From the official text, with the earlier texts of § 19.03 read from the enrolled
bills in `data/raw/session-laws` (and HB 11 of 2003 from the Legislature's FTP
site).

**§ 19.03 has changed which killings are capital**, so it is dated by the day of
the offense (`versionOn`). Modelled from 1 September 1994:

| Version | In force from | Act | What changed |
|---|---|---|---|
| `v1994` | 1994-09-01 | recodification | (a)(8): a child "under six years of age" |
| `v2003` | 2003-09-01 | HB 11 | (a)(2) adds terroristic threat |
| `v2005` | 2005-09-01 | SB 1791 | adds retaliation against a judge |
| `v2011` | 2011-09-01 | SB 377 | (a)(8): "under 10 years of age" |
| `v2019` | 2019-09-01 | SB 719 | (a)(9): 10 to 14; the judge clause becomes (a)(10) |
| `v2023` | 2023-09-01 | SB 386 | (d): presumption for a uniform or badge |

**The penalty** (§ 12.31) is dated too: the alternative to death was "life" until
1 September 2005 (SB 60) and is life without parole after, except for those under
18 (SB 2 of 2013, and SB 839 of 2009 for transferred juveniles).

**The unborn child** (Acts 2003, ch. 822, from 1 September 2003). "Individual"
includes "an unborn child at every stage of gestation" (§ 1.07(a)(26)), so an
unborn child's death can be murder; before, an individual was "a human being who has been born and is alive" (as *Gribble v.
State*, 808 S.W.2d 65 (1990), quotes § 1.07; the 2003 act itself is not among the
downloaded bills). § 19.06 takes the chapter away from four kinds of conduct.

**Modelled.** § 19.02(b)(1)–(3), (d); § 19.03(a) and (d); § 19.06; "individual"
as to the unborn (§ 1.07(a)(26)); § 12.31(a); § 8.07(c);
Code of Criminal Procedure art. 37.071 § 1(b) (no death on § 19.03(a)(9) alone).
**Not modelled.** § 19.02(b)(4) and (e) (fentanyl); causation (§ 6.04); parties
(ch. 7); § 19.03(c) beyond `grade` falling back to murder; the elements of the
felonies named in (a)(2) and (a)(6)(B); the juvenile transfer rules; convictions
of juveniles that were final before 22 July 2013; offenses before 1 September
1994; what the Constitution adds to the death penalty rules (for example *Roper
v. Simmons*, 2005, which bars death for an offense committed under 18 even
where the Texas words of the day said 17; *Atkins v. Virginia* on intellectual
disability). This is a reading aid, not legal advice.

**Increases not computed here.** § 12.47 (bias) and § 12.49 (a controlled
substance) can raise the second degree grade for sudden passion. For an
offense on or after February 6, 2024, apply
`TxLaw.Rules.PE.PunishmentIncreases.punishment` to the grade.
-/

namespace TxLaw.Rules.PE.CapitalMurder

/-! ## 1. Types -/

/-- The felonies § 19.03(a)(2) lists. -/
inductive Felony where
  | kidnapping | burglary | robbery | aggravatedSexualAssault | arson
  | obstructionOrRetaliation
  /-- "terroristic threat under Section 22.07(a)(n)". -/
  | terroristicThreat (subdivision : Nat)
  deriving DecidableEq, Repr

/-- The conduct § 19.06(1)–(4) names. -/
inductive ExceptedConduct where
  /-- (1) "conduct committed by the mother of the unborn child". -/
  | mother
  /-- (2) "a lawful medical procedure performed by a physician or other licensed
  health care provider with the requisite consent, if the death of the unborn
  child was the intended result of the procedure". -/
  | procedureIntendingDeath
  /-- (3) such a procedure "as part of an assisted reproduction as defined by
  Section 160.102, Family Code". -/
  | assistedReproduction
  /-- (4) "the dispensation of a drug in accordance with law or administration of
  a drug prescribed in accordance with law". -/
  | lawfulDrug
  deriving DecidableEq, Repr

/-- One person whose death the actor caused, and what the actor was doing and
knew when causing it. -/
structure Death where
  /-- Age of the person killed, in whole years, at the time of the conduct. -/
  age : Nat
  /-- The actor "intentionally" caused the death: it was his conscious object. A
  finding of fact. -/
  intentionally : Bool
  /-- The actor "knowingly" caused the death: he was aware his conduct was
  reasonably certain to cause it. A finding of fact. -/
  knowingly : Bool := intentionally
  /-- § 19.02(b)(2): intended serious bodily injury and committed an act clearly
  dangerous to human life that caused the death. -/
  intendedSeriousInjury : Bool := false
  /-- § 19.02(b)(3): an act clearly dangerous to human life, in the course of a
  felony other than manslaughter. -/
  dangerousActInFelony : Bool := false
  /-- The listed felony the actor was committing or attempting at the time. -/
  inCourseOf : Option Felony := none
  /-- The person killed was a peace officer or fireman. -/
  officerOrFireman : Bool := false
  /-- He was "acting in the lawful discharge of an official duty". -/
  lawfulDischarge : Bool := false
  /-- What was found about the actor knowing that; `none` if nothing but the
  uniform bears on it. -/
  actorKnewOfficer : Option Bool := none
  /-- The officer "was wearing a distinctive uniform or badge". (d) -/
  uniformOrBadge : Bool := false
  /-- The person was employed in the operation of the penal institution. (a)(5)(A) -/
  institutionEmployee : Bool := false
  /-- Killed "in retaliation for or on account of the service or status of" a judge. -/
  judgeRetaliation : Bool := false
  /-- The one killed was an unborn child (`age` is then 0). § 1.07(a)(26) -/
  unbornChild : Bool := false
  /-- The § 19.06 kind of the conduct charged, if it is one. Read only for an
  unborn child. -/
  excepted : Option ExceptedConduct := none
  deriving DecidableEq, Repr

/-- The deaths one charge alleges, and the facts about the actor. -/
structure Charge where
  deaths : List Death
  /-- The deaths were caused "during the same criminal transaction". -/
  sameTransaction : Bool := false
  /-- Different transactions, "pursuant to the same scheme or course of conduct". -/
  sameScheme : Bool := false
  /-- For remuneration or its promise, or employing another for it. (a)(3) -/
  remuneration : Bool := false
  /-- While escaping or attempting to escape from a penal institution. (a)(4) -/
  escaping : Bool := false
  /-- The actor was incarcerated in a penal institution. (a)(5) -/
  incarcerated : Bool := false
  /-- Intent to establish, maintain or participate in a combination. (a)(5)(B) -/
  combination : Bool := false
  /-- Incarcerated for an offense under § 19.02 or § 19.03. (a)(6)(A) -/
  incarceratedForMurder : Bool := false
  /-- Serving life or 99 years under § 20.04, 22.021 or 29.03. (a)(6)(B) -/
  servingLifeForListed : Bool := false
  /-- The actor's age in whole years when the offense was committed. -/
  actorAge : Nat
  deriving DecidableEq, Repr

/-! ## 2. Which text -/

inductive Version where
  | v1994 | v2003 | v2005 | v2011 | v2019 | v2023
  deriving DecidableEq, Repr

def Version.rank : Version → Nat
  | .v1994 => 0 | .v2003 => 1 | .v2005 => 2 | .v2011 => 3 | .v2019 => 4 | .v2023 => 5

def Version.since : Version → Day
  | .v1994 => date 1994 9 1 | .v2003 => date 2003 9 1 | .v2005 => date 2005 9 1
  | .v2011 => date 2011 9 1 | .v2019 => date 2019 9 1 | .v2023 => date 2023 9 1

def Version.all : List Version := [.v1994, .v2003, .v2005, .v2011, .v2019, .v2023]

/-- The version in force on day `d`: the latest that took effect on or before it. -/
def versionOn (d : Day) : Option Version := inForceOn Version.since Version.all d

def Version.atLeast (v w : Version) : Bool := w.rank ≤ v.rank

/-! ## 3. The text, clause by clause -/

/-- § 19.06: "This chapter does not apply to the death of an unborn child if the
conduct charged is" one of (1)–(4). -/
def s19_06 (d : Death) : Bool := d.unbornChild && d.excepted.isSome

/-- Is the one killed an "individual" in version `v`? An unborn child is one from
1 September 2003 (§ 1.07(a)(26)), the day `v2003` begins. -/
def individual (v : Version) (d : Death) : Bool := !d.unbornChild || v.atLeast .v2003

/-- The charge without the deaths that were not of an "individual" in version `v`. -/
def Charge.ofIndividuals (v : Version) (c : Charge) : Charge :=
  { c with deaths := c.deaths.filter (individual v) }

/-- § 19.02(b)(1): "intentionally or knowingly causes the death of an
individual", unless § 19.06 takes the chapter away. Only this kind of murder can
be capital (§ 19.03(a)). -/
def b1 (d : Death) : Bool := !s19_06 d && (d.intentionally || d.knowingly)

/-- § 19.02(b)(1)–(3): murder, unless § 19.06 takes the chapter away. -/
def murder (d : Death) : Bool :=
  !s19_06 d && (b1 d || d.intendedSeriousInjury || d.dangerousActInFelony)

/-- "who the person knows is a peace officer or fireman", with the presumption of
(d) from 2023: a distinctive uniform or badge counts where nothing else was
found. (The presumption can be rebutted, § 2.05.) -/
def knewOfficer (v : Version) (d : Death) : Bool :=
  d.actorKnewOfficer.getD (v.atLeast .v2023 && d.uniformOrBadge)

/-- (a)(1) -/
def a1 (v : Version) (d : Death) : Bool :=
  d.officerOrFireman && d.lawfulDischarge && knewOfficer v d

/-- Is the felony on the (a)(2) list in version `v`? -/
def listed (v : Version) : Felony → Bool
  | .terroristicThreat n => v.atLeast .v2003 && [1, 3, 4, 5, 6].contains n
  | _ => true

/-- (a)(2): "the person intentionally commits the murder in the course of
committing or attempting to commit" a listed felony. -/
def a2 (v : Version) (d : Death) : Bool :=
  d.intentionally && (d.inCourseOf.map (listed v)).getD false

/-- (a)(3) -/
def a3 (c : Charge) : Bool := c.remuneration

/-- (a)(4) -/
def a4 (c : Charge) : Bool := c.escaping

/-- (a)(5) -/
def a5 (c : Charge) (d : Death) : Bool :=
  c.incarcerated && (d.institutionEmployee || c.combination)

/-- (a)(6) -/
def a6 (c : Charge) : Bool := c.incarceratedForMurder || c.servingLifeForListed

/-- (a)(7): "the person murders more than one person" in the same transaction, or
under the same scheme or course of conduct. -/
def a7 (c : Charge) : Bool :=
  2 ≤ (c.deaths.filter b1).length && (c.sameTransaction || c.sameScheme)

/-- The other way to read (a)(7): the further killings need only be murder of
any kind under § 19.02(b) (the opening words of (a) still require one (b)(1)
murder). -/
def a7AnyMurder (c : Charge) : Bool :=
  c.deaths.any b1 && 2 ≤ (c.deaths.filter murder).length && (c.sameTransaction || c.sameScheme)

/-- The age under which (a)(8) reaches: "under six years of age" until
1 September 2011, "under 10 years of age" since. -/
def childAge (v : Version) : Nat := if v.atLeast .v2011 then 10 else 6

/-- (a)(8) -/
def a8 (v : Version) (d : Death) : Bool := d.age < childAge v

/-- (a)(9), from 2019: "10 years of age or older but younger than 15". -/
def a9 (v : Version) (d : Death) : Bool := v.atLeast .v2019 && 10 ≤ d.age && d.age < 15

/-- (a)(10) today, (a)(9) from 2005 to 2019: retaliation against a judge. -/
def aJudge (v : Version) (d : Death) : Bool := v.atLeast .v2005 && d.judgeRetaliation

/-- The grounds of (a) that attach to one death, other than (a)(9). -/
def groundBesidesNine (v : Version) (c : Charge) (d : Death) : Bool :=
  a1 v d || a2 v d || a3 c || a4 c || a5 c d || a6 c || a8 v d || aJudge v d

/-- § 19.03(a) under version `v`: a § 19.02(b)(1) murder with one of the listed
circumstances. -/
def capitalIn (charge : Charge) (v : Version) : Bool :=
  let c := charge.ofIndividuals v
  (c.deaths.any fun d => b1 d && (groundBesidesNine v c d || a9 v d)) || a7 c

/-- The grade under version `v`: capital, else murder in the first degree, or in
the second if the defendant proves sudden passion at punishment (§ 19.02(d));
`none` if no death charged is murder. -/
def gradeIn (c : Charge) (v : Version) (suddenPassion : Bool := false) : Option Grade :=
  if capitalIn c v then some .capital
  else if (c.ofIndividuals v).deaths.any murder then
    some (if suddenPassion then .second else .first)
  else none

/-- Capital murder as the text stood on the day of the offense. -/
def capitalOn (committed : Day) (c : Charge) : Option Bool :=
  (versionOn committed).map (capitalIn c)

/-- The grade as the text stood on the day of the offense. -/
def gradeOn (committed : Day) (c : Charge) : Option Grade :=
  (versionOn committed).bind (gradeIn c ·)

/-- The grade under today's text. -/
def grade (c : Charge) : Option Grade := gradeIn c .v2023

/-! ## 4. The penalty for a capital felony -/

/-- What § 12.31(a) imposes. -/
inductive CapitalSentence where
  | death | life | lifeWithoutParole
  deriving DecidableEq, Repr

/-- The sentence that is not death, by the day of the offense: "life" before
1 September 2005; after, "life without parole", or "life" for one younger than 18
when the offense was committed. The under-18 rule is that of SB 2 (2013), which
reaches back to any case not final on 22 July 2013. The words of 2005 (SB 60)
gave a juvenile life without parole, and those of 2009 (SB 839) did too unless
the juvenile court had transferred the case; a conviction that was already final
keeps them, and is not modelled. -/
def alternativeOn (committed : Day) (c : Charge) : CapitalSentence :=
  if committed < date 2005 9 1 then .life
  else if c.actorAge < 18 then .life
  else .lifeWithoutParole

/-- May death be imposed at all? The offense must be capital; the actor not
"younger than 18 years" (§ 8.07(c); 17 before 1 September 2005); and the case not
based solely on (a)(9) (CCP art. 37.071 § 1(b)). -/
def deathAvailableOn (committed : Day) (c : Charge) : Option Bool :=
  (versionOn committed).map fun v =>
    let k := c.ofIndividuals v
    capitalIn c v
      && (if committed < date 2005 9 1 then 17 else 18) ≤ c.actorAge
      && ((k.deaths.any fun d => b1 d && groundBesidesNine v k d) || a7 k)

/-- The other way to read art. 37.071 § 1(b): its first clause ("A defendant who
is found guilty of an offense under Section 19.03(a)(9) … may not be sentenced
to death") bars death whenever (a)(9) is proved, whatever else is. -/
def deathAvailableIfNineAlwaysBars (committed : Day) (c : Charge) : Option Bool :=
  (versionOn committed).bind fun v =>
    (deathAvailableOn committed c).map fun b => b && !c.deaths.any fun d => b1 d && a9 v d

/-! ## 5. What follows from the words -/

/-- **(a)(2) asks more than (b)(1).** A knowing, not intentional, killing of an
adult in the course of a robbery is murder but not capital. -/
theorem knowing_killing_in_robbery :
    grade { deaths := [{ age := 40, intentionally := false, knowingly := true,
                         inCourseOf := some .robbery }], actorAge := 30 } = some .first ∧
    grade { deaths := [{ age := 40, intentionally := true,
                         inCourseOf := some .robbery }], actorAge := 30 } = some .capital := by decide

/-- A killing that is murder only under (b)(2) is never capital by any ground
attached to that death. -/
example : grade { deaths := [{ age := 3, intentionally := false, intendedSeriousInjury := true }],
                  actorAge := 30 } = some .first := by decide

/-- **The same killing, two grades.** Causing the death of a seven-year-old was
not capital under (a)(8) as written until 1 September 2011, and is since. -/
theorem seven_year_old_dated :
    gradeOn (date 2011 8 31) { deaths := [{ age := 7, intentionally := true }], actorAge := 30 }
      = some .first ∧
    gradeOn (date 2011 9 1) { deaths := [{ age := 7, intentionally := true }], actorAge := 30 }
      = some .capital := by decide

/-- (d) supplies knowledge from a uniform only for offenses from 2023. -/
theorem uniform_presumption_dated :
    let d : Death := { age := 40, intentionally := true, officerOrFireman := true,
                       lawfulDischarge := true, uniformOrBadge := true }
    a1 .v2019 d = false ∧ a1 .v2023 d = true := by decide

/-- A case resting only on (a)(9) is capital, but death is not available. -/
theorem nine_only_no_death :
    let c : Charge := { deaths := [{ age := 12, intentionally := true }], actorAge := 30 }
    capitalOn (date 2020 1 1) c = some true ∧ deathAvailableOn (date 2020 1 1) c = some false := by
  decide

/-- **Art. 37.071 § 1(b) read two ways**: two twelve-year-olds killed in one
transaction is capital under (a)(7) and (a)(9) both. -/
theorem nine_with_another_ground :
    let c : Charge := { deaths := [{ age := 12, intentionally := true },
                                   { age := 12, intentionally := true }],
                        sameTransaction := true, actorAge := 30 }
    deathAvailableOn (date 2020 1 1) c = some true ∧
    deathAvailableIfNineAlwaysBars (date 2020 1 1) c = some false := by decide

/-- The age for the death penalty moved from 17 to 18 on 1 September 2005. -/
theorem death_age_dated :
    let c : Charge := { deaths := [{ age := 3, intentionally := true }], actorAge := 17 }
    deathAvailableOn (date 2005 8 31) c = some true ∧
    deathAvailableOn (date 2005 9 1) c = some false := by decide

/-- **(a)(7), "murders", read two ways**: one intentional killing and one by an
act intended only to injure seriously, in the same transaction. -/
theorem a7_readings_differ :
    let c : Charge :=
      { deaths := [{ age := 40, intentionally := true },
                   { age := 40, intentionally := false, intendedSeriousInjury := true }],
        sameTransaction := true, actorAge := 30 }
    a7 c = false ∧ a7AnyMurder c = true := by decide

/-- **§ 19.06.** An intentional killing of an unborn child is capital under
(a)(8), but no offense under this chapter if it is the mother's conduct or any
other of the four kinds. -/
theorem unborn_child_exception :
    let d : Death := { age := 0, intentionally := true, unbornChild := true }
    let c (e : Option ExceptedConduct) : Charge :=
      { deaths := [{ d with excepted := e }], actorAge := 30 }
    gradeOn (date 2025 1 1) (c none) = some .capital ∧
    ([.mother, .procedureIntendingDeath, .assistedReproduction, .lawfulDrug].all fun e =>
      gradeOn (date 2025 1 1) (c (some e)) == none &&
      deathAvailableOn (date 2025 1 1) (c (some e)) == some false) = true := by decide

/-- An excepted death does not count toward "more than one person" (a)(7): the
woman and her unborn child, the drug being given lawfully as to the child. -/
example : grade { deaths := [{ age := 30, intentionally := true },
                             { age := 0, intentionally := true, unbornChild := true,
                               excepted := some .lawfulDrug }],
                  sameTransaction := true, actorAge := 30 } = some .first := by decide

/-- **The unborn child, dated.** Not an "individual" before 1 September 2003. -/
theorem unborn_child_dated :
    let c : Charge := { deaths := [{ age := 0, intentionally := true, unbornChild := true }],
                        actorAge := 30 }
    gradeOn (date 2003 8 31) c = none ∧ gradeOn (date 2003 9 1) c = some .capital ∧
    deathAvailableOn (date 2003 8 31) c = some false := by decide

/-- Before 1 September 1994 no version is modelled. -/
example : gradeOn (date 1992 9 1) { deaths := [{ age := 3, intentionally := true }], actorAge := 30 }
    = none := by decide

def cites : List (Code × String) :=
  [(.PE, "19.02"), (.PE, "19.03"), (.PE, "19.06"), (.PE, "1.07"), (.PE, "12.31"), (.PE, "8.07"),
   (.CR, "37.071")]

#guard citesExist cites

/-- The sections whose amendments since 1 September 1994 the dated rules
(`gradeOn`, `capitalOn`, `alternativeOn`, `deathAvailableOn`) account for. The
one act amending § 19.02 since then (2023) added (b)(4) and (e), which are not
modelled; (b)(1)–(3) read as they did. § 19.06 has not been amended since it was
added in 2003. Of § 1.07 only (a)(26) as to the unborn child (2003) is accounted
for, so it is not listed. Of art. 37.071 only § 1(b) (added 2019
with (a)(9)) is read here; its sentencing issues are in `CR.CapitalSentencing`. -/
def versioned : List (Code × String) :=
  [(.PE, "19.02"), (.PE, "19.03"), (.PE, "19.06"), (.PE, "12.31"), (.PE, "8.07"), (.CR, "37.071")]

/-! ### Questions for case law -/

namespace CaseLaw

/-- (a)(8) and (a)(9) turn on the age of the person killed and do not say when
it is measured. -/
def childAgeMeasuredWhen : OpenQuestion where
  sections := [(.PE, "19.03")]
  question := "For § 19.03(a)(8) and (a)(9), is the age of the person murdered the age at the \
    time of the actor's conduct or at the time of death?"
  assumed := "At the time of the conduct (`Death.age`)."

theorem childAgeMeasuredWhen_settled : Settled childAgeMeasuredWhen := sorry

/-- Art. 37.071 § 1(b) has two clauses (`nine_with_another_ground`). -/
def nineBarsDeath : OpenQuestion where
  sections := [(.CR, "37.071"), (.PE, "19.03")]
  question := "Under art. 37.071 § 1(b), may death be imposed for a killing that is capital \
    under § 19.03(a)(9) and also under another subdivision?"
  assumed := "Yes: the bar is for a case based solely on (a)(9) (`deathAvailableOn`); the other \
    reading is `deathAvailableIfNineAlwaysBars`."

theorem nineBarsDeath_settled : Settled nineBarsDeath := sorry

/-- "murders more than one person" (`a7_readings_differ`). -/
def multipleMurders : OpenQuestion where
  sections := [(.PE, "19.03"), (.PE, "19.02")]
  question := "For § 19.03(a)(7), must each of the killings be a murder under § 19.02(b)(1), \
    or is it enough that one is and the others are murder under § 19.02(b) at all?"
  assumed := "Each must be (b)(1) (`a7`); the other reading is `a7AnyMurder`."

def multipleMurders_ruling : Ruling multipleMurders where
  citation := "Roberts v. State, 273 S.W.3d 322, 331 (Tex. Crim. App. 2008)"
  opinion := 2190790
  court := .highest
  words := "Lacking knowledge of the embryo’s existence, appellant could not form a separate specific \
    intent to kill the embryo, as is required by statute ... but not as murder pursuant to § \
    19.02(b)(1), because that section requires a separate and specific intent to kill. It \
    therefore cannot be used support capital murder, which requires a intentional and knowing \
    murder for each victim."
  holding := "Each killing counted toward capital murder of more than one person must itself be an \
    intentional or knowing murder under 19.02(b)(1). A death that is murder only under another \
    part of 19.02(b) does not count."
  changed := false
  currency := "PE 19.03 has been amended since 2008 (2011, 2019, 2023), but (a)(7) still reads 'murders \
    more than one person', and (a) still begins from murder as defined in 19.02(b)(1)."

end CaseLaw

end TxLaw.Rules.PE.CapitalMurder
