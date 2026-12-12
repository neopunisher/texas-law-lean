import TxLaw.Rules.Core
import TxLaw.Authority

/-!
# Business Organizations Code §§ 101.106, 101.112: reaching a member's LLC interest

The charging order against a membership interest. Written from the text in
`data/derived/text/BO.jsonl`.

§ 101.112 speaks of a judgment creditor (and, in (f), of "a creditor"). It says
nothing of a trustee in bankruptcy, so `permits` gives no answer for one.
§ 101.112(e) keeps whatever exemption law applies and supplies none
(*Canada v. Sherman*, No. 26-0127).

Some courts of appeals have allowed turnover of an interest where the charging
order's purpose was not engaged (*Heckert*); the text has no such exception and
none is modelled. Not modelled either: turnover of distributions already paid
to the member. A reading aid, not legal advice.
-/

namespace TxLaw.Rules.BO.ChargingOrder

open TxLaw.Rules TxLaw.Authority

def s101_106 : Node :=
  { key := "BO-101.106", kind := .statute
    cite := "Tex. Bus. Orgs. Code § 101.106(a), (b)"
    supplies := "A membership interest is personal property, and gives no interest in any specific property of the company."
    source := "data/derived/text/BO.jsonl"
    words := "A membership interest in a limited liability company is personal property." }

def s101_112 : Node :=
  { key := "BO-101.112", kind := .statute
    cite := "Tex. Bus. Orgs. Code § 101.112"
    supplies := "A judgment creditor's exclusive remedy against a membership interest is a charging order, a lien that cannot be foreclosed; the section deprives no one of an exemption law."
    source := "data/derived/text/BO.jsonl"
    words := "The entry of a charging order is the exclusive remedy by which a judgment creditor of a member or of any other owner of a membership interest may satisfy a judgment out of the judgment debtor's membership interest."
    restsOn := ["BO-101.106"] }

/-- Who is reaching for the interest. -/
inductive Collector where
  | judgmentCreditor | bankruptcyTrustee
  deriving DecidableEq, Repr

/-- What is asked for. -/
inductive Process where
  /-- § 101.112(a): charge the interest. -/
  | chargingOrder
  /-- Turnover, receivership or execution sale of the interest itself. -/
  | turnoverOrSale
  /-- Foreclosure of the charging lien. -/
  | foreclosure
  /-- Possession of, or remedies against, the company's own property. -/
  | companyProperty
  deriving DecidableEq, Repr

/-- § 101.112(a)–(d), (f): whether the collector may have the process; `none`
where the section does not speak. -/
def permits : Collector → Process → Option Bool
  | .judgmentCreditor, .chargingOrder => some true
  | .judgmentCreditor, .turnoverOrSale => some false
  | .judgmentCreditor, .foreclosure => some false
  | .judgmentCreditor, .companyProperty => some false
  | .bankruptcyTrustee, _ => none

/-- § 101.112(e) and the rest of the section: whether the interest is exempt is
whatever other law makes it. -/
def exempt (otherLawExempts : Bool) : Bool := otherLawExempts

/-- For contrast only, the debtor's reading in *Canada v. Sherman*: the
exclusive remedy exempts the interest "as a practical matter". -/
def exemptByExclusivity (otherLawExempts : Bool) : Bool :=
  otherLawExempts || permits .judgmentCreditor .turnoverOrSale == some false

/-- The debtor's reading exempts every LLC membership interest, whatever other
law says: its definition unfolded, since the charging order is exclusive for all. -/
theorem exclusivity_reading_exempts_all (b : Bool) : exemptByExclusivity b = true := by
  cases b <;> rfl

/-- A judgment creditor gets the charging order and nothing else listed. -/
theorem only_the_charging_order (p : Process) :
    permits .judgmentCreditor p = some true ↔ p = .chargingOrder := by
  cases p <;> simp [permits]

def cites : List (Code × String) := [(.BO, "101.106"), (.BO, "101.112")]

#guard citesExist cites

end TxLaw.Rules.BO.ChargingOrder
