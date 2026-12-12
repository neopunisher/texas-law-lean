# City of Waco v. Roberts

- Court: Supreme Court of Texas
- Decided: 6 April 1932
- CourtListener cluster: 4157169
- Block: `TxLaw.Rules.CN.BillOfRightsAndProperty` (art. I §§ 13, 17)

## Facts (from the opinion)

In 1923 or 1924 the City of Waco cut a new channel for Waco Creek and piled the
spoil so that it dammed water on the Roberts' home and two other houses. The
petition alleged the city knew when it built the ditch and embankment that they
would destroy the value of the property; the jury found for the owners on all
issues. The city charter barred liability for any damage claim not filed, sworn,
with the City Secretary within thirty days. The petition alleged no such filing.

## What the court decided

Affirmed for the owners. What the city did was a taking without compliance with
art. I § 17, the cause of action arose under the Constitution itself, and the
charter's notice condition could not be added to it (the court also construed
the charter as never meant to reach such claims).

> "it is obvious that the charter provision as to notice has no application"

Results checked:

1. The harm is compensable under § 17.
2. The city could not take the property before paying or depositing the money.
3. The thirty-day notice provision does not bar the suit.

## Formalization notes

- Governing date: the construction, 1923-24 (1 January 1924 stands in).
- `knewDamageSubstantiallyCertain := true` is the petition's allegation, which
  the jury's findings for the owners are taken to support. `forPublicUse := true`:
  a city drainage work.
- Claim 2 restates the court's sentence that property a municipality takes for
  its use must be paid for, or the money deposited, before it is taken.
- `daysTaken := 31` stands for a claim not presented within the thirty days; the
  opinion gives no filing date.
- `takingClaim := true`: the cause of action arose under art. I § 17 itself.

## Analysis

All three claims hold. § 17 allows a taking or damaging for public use only with
adequate compensation "unless by the consent of such person", and art. XI § 5
forbids a charter provision inconsistent with the constitution, so `noticeBars`
does not apply a charter notice period to a claim under § 17. The court's second
ground, construction of the charter, is not modelled.

Not legal advice.
