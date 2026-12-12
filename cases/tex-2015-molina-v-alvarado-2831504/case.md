# Molina v. Alvarado

- Court: Supreme Court of Texas (per curiam), No. 14-0536
- Decided: 8 May 2015
- CourtListener cluster: 2831504
- Block: `TxLaw.Rules.CP.CommonClaims` § 3 (CPRC § 101.106)

## Facts (from the opinion)

Alvarado sued the City of McCamey for negligence and negligence per se, alleging
that its employee Molina, driving a city vehicle under the influence, struck
Alvarado's vehicle. After the City asserted immunity, Alvarado amended to add
Molina, alleging in the alternative that Molina was liable in his individual
capacity if he was not furthering the City's affairs. Molina moved for summary
judgment under § 101.106(a). The trial court denied it.

## What the court held

The court of appeals affirmed, reading § 101.106(a) to bar a suit against an
employee only in his official capacity. The Supreme Court reversed and rendered
judgment for Molina: by suing the City first, Alvarado made an irrevocable
election, and whether Molina acted in scope is irrelevant.

> "reverse the judgment of the court of appeals and render judgment for Molina."

Results checked:

1. Molina is dismissed.
2. He is dismissed even if he acted outside the scope of employment.
3. (rejected) An employee outside scope is not reached by (a).

## Formalization notes

- `sued := .unitThenEmployee` is the order of the pleadings; `theory` is a
  common-law tort (negligence).
- The opinion gives no filing date. It applies the post-2003 text of § 101.106,
  so 1 January 2012 stands in; any date from 1 September 2003 gives the same
  result.
- Whether Molina acted in scope was disputed; both values are claimed.
