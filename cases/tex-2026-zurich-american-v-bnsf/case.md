# Zurich American v. BNSF

- Court: Supreme Court of Texas
- Docket: 25-0511
- Date: 4 December 2026
- Author: Bland, J.
- Opinion text: `data/raw/scotx/2026-12-04/txt/250511.txt`

## Facts (from the opinion)

Grace and BNSF built a vermiculite loading facility at Libby, Montana in 1950.
Grace bought three three-year Zurich policies (1965, 1968, 1971), each with
limits of $100,000 per person and $500,000 per accident or occurrence; the 1965
policy covers injury "caused by accident", the later two injury caused by an
occurrence and deem continuous exposure to substantially the same conditions
one occurrence. Libby claimants allege asbestos disease from the operations. In
2012 Zurich paid $5.4 million into an $18 million settlement fund for releases
of BNSF, which Zurich says is $4.5 million of indemnity and $900,000 of
defense. Zurich went on paying defense under reservation, sending at least one
letter claiming a right to recoup. No policy provides one. The trial court held
each claim a separate occurrence; the Fort Worth court of appeals held one per
policy period, but no exhaustion and no recoupment.

## What was decided

1. One accident (1965) and one occurrence (1968, 1971) in each period.
2. The 1965 duty to defend ends when the limits are paid.
3. The settlement exhausted the limits as a matter of law.
4. No recoupment of defense costs, absent policy language permitting it.
5. Fees are left to the trial court.
6. Reversed in part and remanded, with instructions to render judgment that
   BNSF exhausted the limits of the three policies.

## Formalization notes

- Blocks: `Precedent.InsuranceLimits` (*Lamar Homes*, *Soriano*),
  `Precedent.Recoupment` (*Matagorda County*, *Frank's Casing*),
  `Precedent.Waiver` (*Ulico*'s burden on limitations).
- "One unintended event" and "substantially the same general conditions" are
  judgments the Court makes; they are inputs. `oneEvent` checks only that the
  happening is an accident under *Lamar Homes* and then takes them.
- The *Ulico* claim restates the exhaustion result once pleading and coverage
  are entered, and no recoupment follows from entering no policy right and no
  agreement.
- Claimants' damages are not stated in the opinion; `sixClaimants` is
  illustrative.
- The $4.5 million total needs three annual periods under each of three
  policies. The opinion speaks of "each policy period" (which could be a
  three-year policy term), then of an "annual cap", and takes nine periods from
  Zurich and the court of appeals; it quotes no clause making the limit annual.
  On one limit per three-year policy the total would be $1.5 million and the
  exhaustion result would be the same.
- The opinion twice says Zurich paid "more than" or an amount "exceeding" $4.5
  million. That is true of the $5.4 million, but on Zurich's own split only
  $4.5 million of it was indemnity and the rest defense cost, which the 1965
  policy puts outside the limits. The claim uses the split; it passes with
  equality.
- *Soriano* approves a "reasonable" settlement with one of several claimants;
  the opinion states a "right" without that word. BNSF apparently did not
  attack reasonableness.
- *Matagorda County* and *Frank's Casing* concerned settlement money; this
  opinion extends the rule to defense costs. *Frank's Casing* at 48 also says
  that accepting a defense offered under reservation implies consent to "the
  reservation", a sentence the opinion does not address.
- The opinion quotes *Matagorda County* as citing Williston § 6:67; the text on
  disk of 52 S.W.3d at 132 cites § 6:49. Worth checking against the reporter.
- Part III says the Court rejected a nearly identical "agreement" in *Matagorda
  County*; "argument" is evidently meant.
- Not computed: attorney's fees (left to the trial court), Montana law (Zurich
  elected Texas law below), the unreached premises-scope argument.

Not legal advice.
