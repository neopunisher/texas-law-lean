# Hernandez v. State

- Court: Texas Court of Criminal Appeals
- Docket: PD-0176-25
- Decided: 19 December 2025
- CourtListener clusters: 10762681 (opinion of the Court), 10762680 (McClure, J., concurring)

## Facts (from the opinion)

On 17 March 2020 a 9-1-1 caller reported a "suspicious" four-door Chevrolet
Silverado in rural Willacy County. Thirty minutes later Officer Garcia saw
Hernandez's pickup (not a Silverado) on a dirt road and activated his lights;
Hernandez kept driving slowly to his brother's gate, then argued with the
officer and was tased and arrested. He was convicted of evading arrest or
detention with a motor vehicle and sentenced to two years, probated. The court
of appeals affirmed.

## What the court said (results checked)

1. "no rational juror could find beyond a reasonable doubt that Officer
   Garcia's attempted detention of Appellant was supported by reasonable
   suspicion" — the lawful-detention element of § 38.04(a) fails; acquittal.
2. REVERSED: the conviction (trial court, affirmed by the court of appeals).
   Expected to fail.

## Formalization notes

- Block: `PE.EvadingArrest`. `lawfulAttempt := false` for the CCA's holding
  (the State failed to prove it); `conductBelow` sets it `true` as the jury
  found. Flight and knowledge that Garcia was an officer are not disputed.
- Facts: peace officer, vehicle used, no prior evading conviction mentioned,
  no injury, no tire device, no smuggling.
- Governing date: 17 March 2020. Both 2011 versions of (b) are checked; the
  grade below (V1 state jail, V2 third degree for a first vehicle flight) is
  not stated in the opinion, and the 2-year sentence fits either.

## Analysis

The reversed claim fails as expected: with the lawful-detention element not
proved, `grade` is `none`. The claims are stale only because S.B. 4 (88th Leg.,
3rd C.S.) amended § 38.04 eff. 6 February 2024 (adding the smuggling
subsection (b-1)); the element in (a) that decides this case was not changed.
