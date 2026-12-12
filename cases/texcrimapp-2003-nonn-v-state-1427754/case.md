# Nonn v. State

- Court: Court of Criminal Appeals of Texas
- Decided: 15 October 2003
- CourtListener cluster: 1427754
- Block: `TxLaw.Rules.CR.StatementsAndSuppression`

## Facts (from the opinion)

Eleanor Ginder was found dead on 24 December 1994. Chicago police arrested
Nonn on a Texas warrant and questioned him at a police station. A detective and
then a Cook County Assistant State's Attorney, who said he was working with the
police, gave him Miranda warnings; he said he understood and agreed to make a
statement. The prosecutor also told him orally that he could end the interview
at any time. The statement was written on a form carrying typed Miranda
warnings, and Nonn signed it. The warning of the right to terminate the
interview was not on the face of the statement. About a month later, in Texas,
he gave videotaped statements after the art. 38.22 warnings, which he said he
understood; he had signed a waiver.

## What the court decided

On remand the court of appeals held the Chicago statement's warnings were not
in substantial compliance with art. 38.22, but the error was harmless. The
Court of Criminal Appeals affirmed, on its own harm analysis. It treated the
Chicago statement as erroneously admitted, not as a Miranda violation, and the
Texas statements as complying.

> "Although appellant’s Chicago statement did not conform to the requirements of Article 38.22, it did meet the criteria of Miranda"

Results checked:

1. The Chicago written statement did not meet art. 38.22.
2. It did not violate Miranda.
3. The later Texas videotaped statement conformed to art. 38.22.

## Formalization notes

- Governing date: the Chicago statement, taken after 24 December 1994. The
  opinion gives no day; 1 January 1995 stands in (no change to the sections
  used between those days). § 8 (statements obtained in another state), added
  in 2001, does not yet apply, and the block's dated rule leaves it out.
- `warnings` includes `terminate := true`, since the warning was given orally
  before the statement. `writing.showsWarnings := false` because the face of
  the statement lacked that warning. This fact decides claim 1.
- The Chicago officials are entered as peace officers: art. 38.22 applies as
  the law of the forum to questioning in custody, whoever the officers are
  (*Nonn*, 41 S.W.3d 677).
- The Texas videotape is taken as a compliant recording (`recording := some {}`);
  the opinion raises no defect. Its date is taken as 1 February 1995.
- The harm analysis (Tex. R. App. P. 44.2(b)) is not modelled.
