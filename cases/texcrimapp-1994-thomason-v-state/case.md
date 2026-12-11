# Thomason v. State

- Court: Court of Criminal Appeals of Texas (en banc)
- Docket: 915-93
- Decided: 21 December 1994 (892 S.W.2d 8)
- CourtListener cluster: 1768728
- Block: `TxLaw.Rules.Theft`

## Facts (from the opinion)

Thomason, an EDS employee, submitted invoices for non-existent computer
equipment and between January and November 1990 received ten checks totalling
$518,787. The indictment alleged that between 9 January and 22 October 1990
he appropriated "lawful United States Currency, of the value of at least
Twenty Thousand dollars ($20,000.00)". "Appellant was convicted by a jury of
theft of property over $20,000.00. Tex.Penal Code Ann. § 31.03(e)(5)(B). The
jury assessed punishment at six years confinement and a $10,000.00 fine. Tex.
Penal Code Ann. § 12.33."

## What the court decided

The indictment charged a single theft under § 31.03, not an aggregated theft
under § 31.09; the court of appeals' judgment was vacated and the case
remanded (election and limiting-instruction issues). The grade is stated as
background: § 31.03(e)(5)(B), punished under § 12.33 (second degree).

Results checked:

1. Second-degree felony under the 1990 text (dated rule).
2. The same under today's text (undated rule).

## Formalization notes

- Governing date: 1990. `Day` cannot express it, so `#date` and `committed`
  are 1 January 2000; the dated rule returns `none` for any day before
  1 September 2011 regardless.
- `value := 20_000_00`: the least value the indictment alleged; the 1990
  (e)(5)(B) band ($20,000 – $100,000, second degree under the pre-1994 code)
  covers it.

## Analysis

Claim 1 fails because the block does not model § 31.03(e) before
1 September 2011. Claim 2 fails under today's text, which grades $20,000 as a
state jail felony ($2,500 – $30,000, (e)(4)(A)); it is stale: the court
applied the pre-1994 Penal Code, under which $20,000 – $100,000 was a
second-degree felony. The bands changed in the 1993 Penal Code revision
(Acts 1993, 73rd Leg., ch. 900, eff. 1 Sept. 1994), again in 2015 (H.B. 1396).
A dated version for the pre-1994 text would be needed to check this result.

**Date update (2026-12-11):** `Day` now reaches dates before 2000, so the `#date` above is the actual (or stated assumed) date, and the report lists the amendments made since it. Earlier notes saying the date was shown as 1 January 2000 no longer apply.
