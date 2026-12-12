# In re Ford Motor Co.

- Court: Supreme Court of Texas (original proceeding, mandamus); Justice Bland;
  no separate opinion
- Docket: 25-0865
- Date: 4 December 2026
- Opinion: `data/raw/scotx/2026-12-04/txt/250865.txt`

## Facts (first amended petition)

After seeing Ford's advertisements, Cweren visited the Russell & Smith Ford
dealer in 2024 about his 2012 Expedition. Quoted $11,632.42, he was charged
$4,990.45, including $713.43 for a clock spring. The noise came back; an advisor
then told him a technician had asked Ford, which suggested the clock spring. He
does not plead that Ford sold the part. Dealer employees shouted at and
threatened him. About Ford he pleads six things: advertisements of the benefits
of a Ford dealership; advertised pickup and delivery; advice to the mechanic;
failure to act against the dealership; "luring" customers; and a website
recommendation of an unconnected "Chase Smith", plus boilerplate that all acts
were with "full authorization or ratification". Claims: vicarious liability,
breach of contract, fraud, fraudulent nondisclosure, DTPA, assault. He did not
amend after Ford's motion. The trial court denied it and the court of appeals
denied mandamus.

## What the Court held

> "Without facts alleging an employment relationship or other indicia of
> vicarious liability, we hold the vicarious liability claim has no basis in
> law."

No claim has a basis in law against Ford. Mandamus conditionally granted: the
theory is untested and inconsistent with the Occupations Code.

Results checked: in `Case.lean`.

## Formalization notes

- Governing date: 2024; no day is pleaded and 1 January is a placeholder.
- Each allegation is one `Tie`; which kind it is follows the Court's
  characterization. That advertising, advice on request, inaction and referral
  show no vicarious liability is this decision's holding, built into
  `VicariousLiability.showsVicarious`: the vicarious result restates it rather
  than testing it.
- The Occupations Code claims show what § 2301.476(c) forbids. No dismissal
  claim depends on them.
- The boilerplate ratification paragraph is treated as a conclusion that Rule
  91a does not credit.
- "No offer" turns on one input: the advertisements show no intention that Ford
  itself would act.
- "No reliance" turns on what Cweren pleads about why he chose the dealer and
  when he learned of Ford's advice.
- DTPA: in the statute's words Cweren is a consumer. The Court's "consumer
  status with respect to Ford" is *Amstadt*'s connection requirement. The
  Court's DTPA discussion addresses Ford's advice and upstream liability
  generally, not the advertisements; that they were unconnected to the
  transaction is inferred from the holding and entered as an input.
- Assault: the threats are an assault by the employees under Penal Code
  § 22.01(a); the claim fails against Ford only for want of vicarious liability.
  The threat's intent is taken as pleaded ("intentional").
- Note 4: with no amended pleading there was no amended motion under Rule
  91a.5(b).

## Doubts about the opinion

- Note 48 cites § 2301.476(c)(2)(a)(i) with a lower-case "a" (elsewhere
  (A)(i)).
- It cites *City of Houston v. Williams* for "Offers must show an intent to act
  in a specific way upon completion of the offeree's performance". *Williams*
  quotes the Restatement's definition of a promise (an intention to act or
  refrain in a specified way) and applies it to a unilateral contract; the
  quoted sentence is a gloss on that.

Not legal advice.
