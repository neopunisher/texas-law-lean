# Stinson v. Fontenot

- Court: Supreme Court of Texas (per curiam)
- Docket: 11-1015
- Decided: 6 June 2014
- CourtListener cluster: 2831379
- Block: `TxLaw.Rules.CP.CommonClaims` (§ 101.106)

## Facts (from the opinion)

After an arrest at her home following a traffic stop, Stinson sued Harris
County Sheriff's Deputy Fontenot in state court for slander, trespass, assault
and battery, intentional infliction of emotional distress, wrongful arrest,
false imprisonment and malicious prosecution. Several weeks later she sued the
County and the former Sheriff in federal court over the same incident. Fontenot
moved for summary judgment under § 101.106(a), (e) and (f). Stinson did not
dispute that the suit was based on conduct within the scope of his employment.

## What the court decided

Fontenot was entitled to dismissal under subsection (f), not (a): the claims
could have been brought against the County, so he was sued in his official
capacity only.

> "For this reason, subsection (a) does not bar the suit, but Fontenot was
> entitled to dismissal under subsection (f)."

(The opinion's line breaks are removed from the quote.)

Results checked:

1. Fontenot is out.
2. Without his motion he would not be out merely because the County was later
   sued (the court of appeals' subsection (a) route rejected).

## Formalization notes

- Governing date: the filing of suit. Not stated; 1 June 2008 is a stand-in.
  Any date from 1 September 2003 gives the same result.
- `theory := .commonLawTort`: every claim is a common-law tort, intentional
  ones included, as the block's docstring says.
- `sued := .employeeThenUnit`, `withinScope := true` (undisputed),
  `employeeMoved` present; its date does not affect the result and is a
  stand-in.
- The County was not substituted by amended pleading in this suit, so
  `unitNamed` is empty. Whether the federal suit against the County is barred
  was not decided and is not claimed.
- `employeeDismissed` does not say which subsection applies; claim 2 reaches the
  difference by removing the motion.
