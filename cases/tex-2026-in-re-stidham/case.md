# In re Stidham

- Court: Supreme Court of Texas (original proceeding, mandamus; per curiam,
  without oral argument)
- Docket: 26-0826
- Date: 4 December 2026
- Opinion: `data/raw/scotx/2026-12-04/txt/260826pc.txt`

## Facts

In 2023 Bryan Stidham, an executive, signed an employment agreement with Weldfit
LLC in which "Employee and Employer irrevocably waive their right to trial by
jury on any claim" arising out of the employment relationship or its
termination. He left for STATS International. Weldfit sued him, STATS, its UK
affiliate and three STATS executives, and demanded a jury. It conceded the waiver
as to Stidham only. The trial court struck the demand as to all; the Fourteenth
Court of Appeals granted mandamus limiting the waiver to claims against Stidham.

## What the Court held

Mandamus conditionally granted, directing the court of appeals to vacate. The
claims against STATS arise out of the employment relationship (but-for cause) and
are within Weldfit's promise of no jury on "any claim". The clear-statement rule
for third-party beneficiaries governs enforcement by a third party, not by
Stidham, who may enforce a promise made to him for consideration even if the
benefit goes to STATS. No adequate appeal for a wrong refusal to enforce a jury
waiver. The estoppel arguments were not reached.

## Formalization notes

- Precedent modules `Waiver` (Bank of America, Utica, MCI, Ulico) and
  `Mandamus`.
- Inputs: that the STATS claims would not exist but for the employment
  relationship (the opinion finds it for interference, participation in a
  fiduciary breach and trade secrets, and says the rest derive from them); that
  the waiver is valid (Weldfit conceded it as to Stidham; the opinion mentions no
  challenge to its knowing and voluntary execution).
- That a contracting party needs no clear statement of third-party benefit is
  how `Waiver.mayEnforce` is defined; the clear-statement and consideration
  claims restate that and the inputs.
- Not modeled: whether STATS could enforce the waiver itself, through estoppel
  or otherwise. The Court did not decide it.
- The day of signing is not stated; 1 January 2023 stands for 2023.

## Doubts

- The quoted waiver ends by referring to "any controversy involving Company and
  Employer", although the opinion says both words mean Weldfit: apparently a
  drafting slip in the contract, or a misquotation of "Employee".
- Utica's question was what "due to" meant in an insurance exclusion; it gave
  "arising out of", used in other exclusions, its but-for meaning by way of
  contrast. The Court applies that meaning to a jury waiver. Utica does say what
  it is cited for.
