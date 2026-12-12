# In re Turner

- Court: Supreme Court of Texas
- Docket: 18-0102
- Decided: 20 December 2019
- CourtListener cluster: 4690355
- Block: `TxLaw.Rules.CP.CommonClaims` (§ 74.351(s))

## Facts (from the opinion)

Turner sued Methodist Dallas Medical Center for her child's brain injury during
labor and delivery. The Hospital answered on 28 September 2016 and Turner served
an expert report on it the next day. Dr. Sandate, Turner's obstetrician, was not
a Hospital employee and not a defendant; no report was served on him. Turner
subpoenaed him for an oral deposition and documents. He moved to quash on the
ground that this investigated a potential health care liability claim against
him. The trial court largely denied the motion; the court of appeals held he
could not be deposed before being served with an expert report.

## What the court decided

The stay of § 74.351(s) does reach discovery "in" a potential claim against
Sandate, and the nonparty exception (s)(3) does not help there (*Jorden*). But a
report had been served on the Hospital, so discovery in the claim against the
Hospital was no longer stayed, and Sandate could be deposed as a fact witness in
that claim. Mandamus conditionally granted.

> "Dr. Sandate may be deposed as a fact witness with respect
> to that cause of action"

Results checked:

0. A claim against Sandate over the delivery would be a health care liability
   claim.
1. Oral deposition of Sandate in the claim against the Hospital (report served):
   not stayed.
2. Oral deposition, or Rule 205 nonparty discovery, in the potential claim
   against Sandate (no report on him): stayed.
3. Rejected: the court of appeals' result, that the stay keeps Turner from
   deposing Sandate at all (in the Hospital claim included).

## Formalization notes

- Governing date: the suit, 2016 (the Hospital's answer of 28 September 2016
  stands in for the filing date, which is not given).
- `discoveryAllowed` judges one claim at a time: `reportServed` is whether a
  report has been served on the provider in whose claim the discovery is
  sought. Choosing which claim the discovery is "in" is what the court decided
  here and is not computed; claim 1 therefore tests only that service on the
  Hospital lifts the stay for that claim.
- `aboutPatientsCare`: the deposition concerns MT's and Turner's labor and
  delivery.
- The block's docstring cites this case for (s)(3), so claim 2 is not an
  independent test of that gloss.
- Not modelled: the court's limit that questions must bear on the claim against
  the Hospital.
