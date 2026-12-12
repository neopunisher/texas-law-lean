# Canada v. Sherman

- Court: Supreme Court of Texas (question certified by the Fifth Circuit)
- Docket: 26-0127
- Date: 4 December 2026
- Author: Lehrmann, J.; Sullivan, J., dissented
- Opinion text: `data/raw/scotx/2026-12-04/txt/260127.txt` (dissent
  `260127d.txt`)

## Facts (from the opinion)

William Canada filed under Chapter 7 and claimed his 70% membership interest in
DAD Drilling, LLC as exempt under Bus. Orgs. Code § 101.112. The company has one
other member, holds only stock in an Irish semiconductor company and has never
made a distribution. The trustee objected; the bankruptcy and district courts
held the interest not exempt. The Fifth Circuit certified the question.

## What was decided

Section 101.112 does not make an LLC membership interest exempt property in a
federal bankruptcy proceeding. How the trustee may use the interest is left to
the federal courts. The dissent would not answer: it regards the answer as an
advisory opinion and says nothing on the merits.

## Formalization notes

- Blocks: `Rules.BO.ChargingOrder` (§§ 101.106, 101.112),
  `Precedent.BankruptcyExemption` (11 U.S.C. §§ 541, 522; Prop. Code §§ 42.001
  and 42.002; *Jim Ross Tires*; *Klinek*), and
  `Rules.PR.PersonalPropertyExemption` for the list in § 42.002.
- The interest is put under `Kind.other`: that no paragraph of § 42.002(a)
  describes it is the Court's reading, and it is what the block's kind says.
  The claim then only confirms that `other` is outside the list.
- That § 101.112 adds no exemption is how `ChargingOrder.exempt` is defined,
  from § 101.112(e) and this decision: the Lean records the holding, it does not
  derive it. `ChargingOrder.exemptByExclusivity` states Canada's reading; that
  it exempts every LLC membership interest whatever other law says is that
  definition unfolded, not an argument against it. Likewise `permits` is
  defined to give no answer for a trustee.
- 11 U.S.C. and *Jim Ross Tires* are not in this project: their nodes quote the
  opinion.
- The holding is only about § 101.112. Another exemption law could still reach
  an interest, and Texas courts of appeals have allowed turnover in cases where
  the charging order's purpose was not engaged (*Heckert*), which the Court does
  not pass on.
- *Klinek* presumed Texas law for California and North Carolina companies. The
  opinion does not say where DAD Drilling was formed.
- Governing date: the petition was filed in 2023 (No. 23-30568); the day used
  is nominal. § 101.112(g) took effect on 1 September 2023, after that day; the
  Act (S.B. 2314) says it only clarifies existing law, and the Court quotes the
  section with it. The checker's amendment list does not show it.

Not legal advice.
