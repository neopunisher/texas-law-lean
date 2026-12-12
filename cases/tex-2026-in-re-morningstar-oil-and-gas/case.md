# In re MorningStar Oil & Gas

- Court: Supreme Court of Texas (petition for writ of mandamus)
- Docket: 25-0557
- Date: 4 December 2026
- Author: Busby, J.
- Opinion text: `data/raw/scotx/2026-12-04/txt/250557.txt`

## Facts (from the opinion)

TXO Partners, L.P. is a Delaware limited partnership operating in Fort Worth.
Its general partner, TXO Partners GP, LLC, received management power under the
partnership agreement and vests it in a board chosen by its sole member,
MorningStar, owned by Simpson (40%), Clum (20%) and five others. Vennerberg,
removed as president and director, brought derivative counterclaims for TXO LP
against Simpson and MorningStar without demand, pleading that demand on TXO GP
would be futile because of Simpson's and Clum's majority ownership of and
influence over MorningStar. The trial court overruled special exceptions to the
amended pleading; the court of appeals denied mandamus without reaching the
merits.

## What was decided

1. Delaware law supplies the demand requirement (Bus. Orgs. Code § 153.412(a)).
2. Delaware law is unsettled on entity versus director-by-director futility
   after delegation; the question is certified to the Delaware Supreme Court.
3. The mandamus proceeding is abated; jurisdiction is retained.

## Formalization notes

- Blocks: `Rules.BO.ForeignLimitedPartnershipDerivative` (§ 153.412(a)),
  `CourtRules.DelawareCertification` (Del. Sup. Ct. R. 41),
  `Precedent.Certification` (*Nishika*),
  `Precedent.DelawareDemandFutility`.
- Delaware's statutes, Rule 41 and the Chancery decisions are not in this
  project: their nodes quote this opinion's account of them.
- No result on the merits of the mandamus: whether the trial court clearly
  abused its discretion waits for Delaware's answer. No claim is made about it,
  and `Precedent.Mandamus` is not run. Adequacy of an appeal is not discussed.
- "Unsettled" and "urgent" are the Court's judgments (inputs). "Central" is
  computed from the two answers' results.
- The certified question also asks whether the answer varies with the entity's
  governance structure and delegated powers; the two-valued `Test` does not
  capture that.
- Three claims are close to their inputs: the two test results restate
  `entityFutility` (the parties' apparent agreement) and `boardMajorityFutility
  := none`, and Rule 41 authority follows from inputs all entered as true.
- Governing date: none is given for the pleading.

Not legal advice.
