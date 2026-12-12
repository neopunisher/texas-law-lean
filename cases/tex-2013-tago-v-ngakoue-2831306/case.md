# Texas Adjutant General's Office v. Ngakoue

- Court: Supreme Court of Texas
- Docket: 11-0686
- Decided: 30 August 2013
- CourtListener cluster: 2831306
- Block: `TxLaw.Rules.CP.CommonClaims` (§ 101.106)

## Facts (from the opinion)

Ngakoue sued Barnum, a Texas Adjutant General's Office (TAGO) employee, over a
car accident in Austin. Barnum acted within the scope of employment and moved to
dismiss under Tort Claims Act § 101.106(f). Within thirty days Ngakoue amended:
he added TAGO as a defendant but did not dismiss Barnum. TAGO argued that
§ 101.106(b) therefore barred the suit against it.

## What the court decided

Barnum was entitled to dismissal; TAGO was not. A suit against an employee for
conduct within scope is one against him in his official capacity only, so it
does not trigger the (b) bar, whatever the plaintiff does in response to the
(f) motion.

> "In sum, subsection (f) does not require dismissal of the employee by the
> plaintiff to overcome the bar to suit against the government in subsection
> (b)"

The opinion also says that "such failure does not bar subsequent suit against
the government", speaking of a failure to substitute the government for the
employee.

Results checked:

1. Barnum is out of the suit.
2. The suit against TAGO is not barred by § 101.106.
3. The court's rule: failing to substitute the unit under (f) does not bar a
   claim against it.

## Formalization notes

- Dates are not in the opinion. Stand-ins: filed 1 June 2009, motion 1 July
  2009, amended petition 20 July 2009 (within thirty days, as the opinion says).
- `sued := .employeeThenUnit`: Barnum first, TAGO added by amendment.
- The block has no field for whether the amendment also dismissed the employee.
  It asks only when the unit was named, so claim 2 does not test the point TAGO
  pressed.
- Claim 3 is the same facts with the unit never named.
- Not modelled: whether § 101.021 waived immunity for the accident.
- Not legal advice.

## Finding: claim 3 fails

`unitBarred` bars a suit within scope against the employee unless the unit was
"substituted in time" (`!(f.withinScope && substitutedInTime f)`). *Ngakoue*
holds that (b) is not triggered at all by such a suit: § 101.106(f) says it "is
considered to be against the employee in the employee's official capacity only",
and the thirty-day amendment is only a way to get the employee dismissed. The
majority: "If the plaintiff fails to substitute the government, and the employee
was sued in his official capacity only, then the case must be dismissed. Id. But
a suit against the governmental unit for which immunity is otherwise waived may
go forward". So for conduct within scope the bar should not turn on
`substitutedInTime`. The formalization is not the cause: the facts differ from
claim 2 only in `unitNamed`. The likely error is in the block, including its
example "Amending too late". Four justices dissented.

## Update (2026-12-11)

Claim 3 now holds. `unitBarred` no longer asks whether the unit was substituted
in time for conduct within scope: § 101.106(f) says such a suit "is considered to
be against the employee in the employee's official capacity only", and states no
consequence for not substituting other than dismissing the employee.
