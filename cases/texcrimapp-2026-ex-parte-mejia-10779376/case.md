# Ex parte Mejia

- Court: Court of Criminal Appeals of Texas (per curiam, not designated for publication; Finley, J., concurring and dissenting)
- Docket: WR-82,126-02
- Decided: 22 January 2026
- CourtListener cluster: 10779376
- Block: `TxLaw.Rules.CR.HabeasCorpus`

## Facts (from the opinion)

Mejia was convicted of felony murder and two counts of injury to a child and
sentenced to life on each. The Third Court of Appeals affirmed (2008) and
review was refused. Her first art. 11.07 application, filed September 2014
(withheld evidence, coercive interview, ineffective counsel), was denied on
8 October 2014. In September 2025 she filed a second, claiming false testimony,
new scientific evidence (art. 11.073), actual innocence and ineffective
assistance. All parties agreed she should have relief.

## What the court held

> "We agree that Applicant has established that she is actually innocent. Relief is granted."

The dissent said the innocence claim was barred as subsequent under art. 11.07
§ 4(a)(1), since its factual basis was available at trial. The court granted
relief on it anyway, without discussing § 4.

Results checked:

1. The innocence claim in the second application may be decided on the merits.
2. Rejected: that it is barred as subsequent.

## Formalization notes

- Governing date: the second filing, September 2025; 1 September 2025 stands in.
  The first filing: 1 September 2014 stands in for "September 2014".
- `pleadsViolation := true` (the same application alleges due process violations
  by false testimony) and `pleadsInnocence := true` (it alleges actual
  innocence). These are pleadings, and they meet § 4(a)(2) as *Brooks* reads it.
- `factAscertainable := none`: no new factual basis is assumed, which is the
  dissent's premise. So the result rests on § 4(a)(2) alone. The majority does
  not say which exception it used; the habeas court's new-science findings could
  also support § 4(a)(1) through art. 11.073(c).
- The dissent discusses § 4(a)(1), not (a)(2).
- `inCustody := true`: serving life.
- Not modelled: the ineffective assistance claim, which the court did not reach.
- Not legal advice.
