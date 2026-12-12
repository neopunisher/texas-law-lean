# Minns v. Hettinger; Hettinger v. Hettinger

- Court: Supreme Court of Texas
- Docket: 25-0897, 25-0948
- Date: 4 December 2026 (per curiam, without oral argument)
- Opinion: `data/raw/scotx/2026-12-04/txt/250897_250948pc.txt`

## Facts (from the opinion)

During the COVID-19 pandemic the SBA made emergency business loans. Kelly
Hettinger alleges that her ex-husband Andrew used her identifying information
without her knowledge to obtain loans against several of her businesses. She
says she retained attorney Michael Minns, who contacted the SBA for her. Andrew sued
both for defamation, alleging that they made false statements to an SBA
employee indicating he was filing false or fraudulent loan applications, and
that the SBA black-listed him as a result. Both moved to dismiss under the
TCPA. The trial court denied both motions; the court of appeals affirmed,
holding that neither showed the Act applies.

## What was decided

The TCPA applies, under both the free-speech and the petition prongs, on
Andrew's own pleadings. Judgments reversed and both cases remanded to the court
of appeals, which has not yet reached the prima facie case (§ 27.005(c)) or
defenses (§ 27.005(d)).

## Formalization notes

- Blocks: `CP.TcpaProtectedActivity` (§ 27.001), `CP.TcpaMotionTimeline`
  (§ 27.005), `Precedent.TcpaApplicability`.
- Governing date: the opinion gives no date for the statements or the suit; the
  start of the loan program is used.
- Two judgments are inputs: that the reports would likely be reviewed by the
  SBA, and that a report of fraud on the government concerns the public. The
  second is this decision's own rule (`fraudReportConcernsPublic`), not one
  taken from an earlier authority.
- So the public-concern point is judgment entered as an input: the claims on
  § 27.001(3) and (7) only carry it through. "Based on or in response to" is
  likewise read off the one fact that Andrew sues on the statements themselves.
- Kelly and Minns are formalized as one speaker; the Court treats them alike.
- Nothing is claimed about whether the motions should be granted.

## Doubts about the opinion

- *D Magazine*, 529 S.W.3d at 441, is cited "treating" welfare-fraud
  accusations as a matter of public concern "for purposes of the TCPA". At 441
  it did treat them so in putting the burden of proving falsity on the
  plaintiff, but TCPA applicability was not decided there: "the parties do not
  dispute that the TCPA applies".
- *ExxonMobil v. Coleman*'s "tangential relationship" and *D Magazine* were
  decided under the pre-2019 statute. The opinion does not quote the current
  definition of "matter of public concern" (§ 27.001(7)) or mention the 2019
  amendment. The block uses the current definition.
- *Lippincott* decides that no public form is required. It does not speak to
  intent; the opinion applies its no-added-words canon to reach that.
