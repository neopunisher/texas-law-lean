# Bennett v. Reynolds

- Court: Supreme Court of Texas
- Docket: 08-0074
- Decided: 25 June 2010 (315 S.W.3d 867)
- CourtListener cluster: 895240
- Block: `TxLaw.Rules.Theft`

## Facts (from the opinion)

During the drought of the summer and fall of 2000, thirteen head of Randy
Reynolds's cattle strayed onto land of the James B. Bonham Corporation.
Bennett had two ranch hands round up and auction them; "they trailered and
sold thirteen head, which netted $5,327.11." Bennett was acquitted of felony
theft in 2003, but a civil jury found conversion, $5,327.11 actual damages
and $1.25 million exemplary damages.

## What the court decided

The holding concerns exemplary damages (the award was constitutionally
excessive; remanded). For the cap exemption of CPRC § 41.008(c)(13) and the
comparable-penalty guidepost, the court classified the conduct:

> "At the time, Section 31.03(e)(5)(A) of the Penal Code provided that
> stealing '10 or more head of cattle ... stolen during a single transaction
> and having an aggregate value of less than $100,000' constituted a
> third-degree felony." (n. 11)

Results checked:

1. Third-degree felony under the text in force in 2000 (dated rule).
2. Third-degree felony under today's text (undated rule).

## Formalization notes

- Governing date: the conversion, "summer and fall of 2000"; 1 June 2000 is
  used. The 2000 text is the 1995 version (Acts 1995, 74th Leg., ch. 318, § 9).
- `livestock := some { kind := .cattle, head := 13, singleTransaction := true }` (one sale of
  thirteen head), `value := 5_327_11` (the sale proceeds, the jury's market
  value).
- The block's dated rules begin 1 September 2011; before that `gradeOn` gives
  `none`. Claim 1 is expected to fail for that reason alone.

## Analysis

Claim 1 fails because the block does not model § 31.03(e) before
1 September 2011 (`gradeOn` returns `none`), not because of any disagreement.
Claim 2 uses today's text: (e)(5)(A) now reaches cattle of any number
"stolen during a single transaction and having an aggregate value of less than
$150,000" (Acts 2009, 81st Leg., ch. 139, dropped the ten-head minimum; H.B.
1396 (2015) raised the cap), and it holds, but it is stale: the 1995 text
required "10 or more head" and a value under $100,000, both met here. A
`v1995` version of the dated rule (and `v2009`) would let the court's result
be checked against the text in force.

The checker reports one conflict under today's text: both (e)(4)(A) ($2,500 –
$30,000: state jail) and (e)(5)(A) (cattle: third degree) apply. The block
takes the highest grade (`grade` docstring: "the reading under which
(e)(2)(B), (e)(4)(B)–(H) and the like have any effect"), which matches the
court; the court's own footnote 82 contrasts the cattle grade with the
state-jail grade a $5,327.11 sculpture would get, the same reading.
