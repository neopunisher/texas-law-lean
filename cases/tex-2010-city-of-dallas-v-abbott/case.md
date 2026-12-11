# City of Dallas v. Abbott

- Court: Supreme Court of Texas
- Docket: 07-0931
- Date: 19 February 2010
- CourtListener cluster: 895200
- Citation: 304 S.W.3d 380 (Tex. 2010)

## Facts (from the opinion)

On 16 May 2002 (a Thursday) the City of Dallas received James Hill's Public
Information Act request about the "Assessment Center Process". On 22 May the
City asked him to clarify (§ 552.222(b)). Hill's clarifying letter was
received on 28 May. On 10 June 2002 the City asked the Attorney General for
a decision on withholding exhibits F and G under the attorney-client
privilege. The Attorney General treated the clock as running from 16 May,
tolled while clarification was pending (ORD-663). On that count the deadline
was 6 June and the request was untimely. The court of appeals agreed.

## Holding

"We hold that the timeliness of a request for an attorney general opinion is
measured from the date a party seeking public information responds to a
governmental body's good-faith request for clarification or narrowing of an
unclear or overbroad information request." The City's request was timely.
The court reversed and rendered that exhibits F and G were excepted from
disclosure. Dissent (Wainwright, J.): measured with tolling, the request went
out on the 13th business day and was untimely.

## Formalization notes

- Block: `GV.PublicInformationDeadlines` (§ 552.301(b): "not later than the
  10th business day after the date of receiving the written request").
- Governing date: receipt of the clarified request, 28 May 2002.
- Business days: weekdays except Memorial Day (27 May 2002), per
  § 552.0031(a). No other closures are mentioned.
- The block takes the receipt date as an input and has no rule for
  clarification (§ 552.222) or tolling. The Court's holding is a choice of
  that input: the clarified request received 28 May. On that input,
  10 June is the 9th business day after receipt, which is timely.
- The reversed result (untimely) is claimed on the Court's input and should
  fail. Measured from 16 May with no tolling, 10 June is late (third claim).
  The Attorney General's tolling arithmetic (deadline 6 June) is not modelled.

## Analysis

The Supreme Court's result holds and the reversed result fails, as expected.
The block computes the deadline faithfully, but it cannot decide the actual
dispute: which day counts as "receiving the written request" after a
clarification. All claims are stale because § 552.301 was amended after 2002
(S.B. 727 in 2005, H.B. 2248 in 2007, S.B. 1182 in 2009, S.B. 602 in 2011,
and later acts). The 10-business-day period in (b) has not changed, so a
dated rule should agree. Not checked here: § 552.222(d)–(e), added after this
case, which may now codify the clarification rule.
