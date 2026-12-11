# Bennett v. Reynolds (exemplary-damages cap)

- Court: Supreme Court of Texas (tex)
- Docket: 08-0074; 315 S.W.3d 867
- Decided: 25 June 2010
- CourtListener cluster: 895240
- Block: `CP.ExemplaryDamagesCap` (§ 41.008(b), (c)(13))
- Slug note: `cases/tex-2010-bennett-v-reynolds/` is another agent's check of the
  same opinion against the Theft block; this one checks § 41.008.

## Facts (from the opinion)

Neighbouring ranchers. In 2000 thirteen head of Reynolds's cattle strayed down a
dry riverbed onto land of the James B. Bonham Corporation, whose president,
Bennett, had ranch hands sell them at auction for $5,327.11. Bennett was indicted
for cattle theft in early 2002 (acquitted in 2003); "upon Bennett's indictment,
Reynolds sued him and Bonham Corporation for conversion and sought exemplary
damages in excess of the statutory caps", alleging third-degree felony theft. The
civil jury found conversion, $5,327.11 actual damages (market value), malice, and
that Bennett and the Corporation committed "theft of 10 or more head of cattle
during a single transaction" worth less than $100,000; it awarded $250,000
exemplary damages against Bennett and $1,000,000 against the Corporation.
Reynolds sought no mental-anguish damages.

## Holding

"the civil jury found his actions constituted cattle theft, thus triggering the
felony exception to the exemplary-damages cap" (§ 41.008(c)(13)); "the
Legislature makes this statutory ceiling inapplicable to conduct constituting
third-degree (and higher) felony theft". The court nonetheless held the awards
unconstitutionally excessive under due process and remanded for a remittitur.

## Governing date

§ 41.008 as amended in 1995 applies to actions filed before 1 September 2003; the
suit was filed in early 2002 (day not stated; 1 March 2002 used).

## Claims (all hold; stale)

1. § 41.008 does not apply (felony-theft exception).
2. No statutory limit (`limit = none`).
3. The general ceiling would be $200,000 (2 × $5,327.11 is far less), as the court says.
4. The $250,000 against Bennett is within whatever § 41.008 allows (no limit).
5. The $1,000,000 against the Corporation likewise.

## Formalization notes

- `item := .c13`, `grade := .third`: the jury's finding tracks then-Penal Code
  § 31.03(e)(5)(A) (10+ head of cattle, < $100,000: third-degree felony), and the
  court itself cites (c)(13).
- `mental := .intentional`: theft requires intent to deprive; the jury's theft
  finding is read as intentional conduct ((c) requires "knowingly or
  intentionally"). The opinion does not quote a separate mental-state question.
- One `Claim` serves for both defendants: same compensatory finding and conduct.
  The Corporation's liability for the agent's criminal act (§ 41.005(c)) is not
  modelled.
- Not modelled: the due-process reduction, which is constitutional, not statutory.

## Analysis

All claims hold, but are stale: § 41.008 was amended after the filing date
(Acts 2003, ch. 204, § 13.06, eff. 1 Sept 2003, for actions filed on or after that
date; then 2007, 2009 and 2021). The (b) cap structure the court describes
($200,000, or 2 × economic plus noneconomic up to $750,000) is the 1995 text and
is unchanged today; the later acts amended the list and conditions in (c). The
court applied (c)(13) (Chapter 31 theft of the third degree or higher) as it read
in 1995, so a dated rule for that version would most likely give the same
answers; the knowingly/intentionally condition the block checks should be
confirmed against the 1995 wording.
