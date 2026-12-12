# Mason v. State

- Court: Court of Criminal Appeals of Texas, No. PD-0881-20, delivered 11 May 2022 (663 S.W.3d 621); on remand, Second Court of Appeals, No. 02-18-00138-CR, delivered 28 March 2024 (acquittal)
- After remand: the Court of Criminal Appeals dismissed the State's petition for discretionary review as improvidently granted on 24 September 2026
- CourtListener opinion ids: 6340929 (majority, 2022), 6340930 (Yeary, J.), 9956123 and 10464603 (remand)
- Block: `TxLaw.Rules.EL.IllegalVoting` (which reads `VoterEligibility.s11_002`)

It is contested because a woman on federal supervised release was sentenced to
five years for casting a provisional ballot that was never counted, and the
courts divided over what she had to know.

## Facts

From the opinions. Mason pleaded guilty in 2011 to a federal felony (conspiracy
to defraud the United States), served a prison term and was on supervised
release. Tarrant County had cancelled her voter registration while she was in
custody; she testified that she did not receive the notices. On 8 November 2016
she went to her polling place, was not on the roll, filled out the provisional
ballot affidavit and cast a provisional ballot, which was not counted. Her
federal probation officer testified that he had not told her she was ineligible
to vote. The election judge testified that he asked her to read the
affidavit; she testified that she did not read the part listing the
requirements. She was indicted under § 64.012(a)(1), tried to the bench,
convicted and sentenced to five years.

## What the court held (results checked)

1. The Second Court of Appeals (2020) had held it enough that she knew she was
   on supervised release. The Court of Criminal Appeals rejected that: "A plain
   reading of the language in section 64.012(a)(1)" requires knowledge of
   ineligibility (quoted: "requires knowledge that a defendant herself is
   ineligible to vote, not simple negligence").
2. Casting a provisional ballot that is rejected is voting.
3. S.B. 1's new § 64.012(c) "alone does not decriminalize" her conduct; (c)
   applies to her non-final conviction.
4. The Help America Vote Act does not preempt the statute (not modelled).
5. On remand the court of appeals held the evidence insufficient that she
   "actually realized" she was ineligible, and rendered a judgment of acquittal.
   The Court of Criminal Appeals dismissed the State's petition on 24 September
   2026 without reaching the merits (5 to 4, according to the Tarrant County
   District Attorney's release of that day).

## Formalization notes

- Governing date: 8 November 2016, the day she voted. The version is `v2012`
  (S.B. 14). The 2021 (c) is applied through `cApplies`, as S.B. 1 § 9.04
  directs.
- `ageMonths := 480` is not from the opinions; any adult age gives the same
  result (she voted in 2004 and 2008).
- Eligibility is not asserted. It is computed: a final felony conviction with
  the sentence not discharged fails § 11.002(a)(4), and the cancelled
  registration fails (a)(6). Only (a)(4) was alleged, so the claim on
  eligibility uses `onRemandIfRegistered` (registration supposed still in place)
  and tests (a)(4) alone.
- `knewFactsOfIneligibility := true`: she reported to probation and knew she
  was on supervised release; this was not disputed on the point that matters.
- `knewIneligible` is a **finding of fact**, and it decides the case.
  `onRemand` sets it `false`, which is the court of appeals' holding on
  sufficiency (2024), found by no jury (the trial was to the bench, and the
  trial judge's verdict was reached before the Court of Criminal Appeals stated
  the standard). The claim of acquittal therefore tests that the block requires
  that knowledge, not whether the evidence showed it. `ifKnown` sets it `true`
  and carries the other claims.
- `evidenceBesidesAffidavit := true`: the election judge and a poll worker
  testified about her reading the form, and she had filled out the same form in
  2004. So (c) is not what bars a conviction on this input. The remand opinion
  does end its sufficiency discussion by citing § 64.012(c), after saying that
  even reading the affidavit's words was not enough; the block treats that as
  part of the sufficiency holding, which it does not model.
- `actedKnowingly` is left `true`; it does not enter (a)(1) before December 2021.
- Not modelled: sufficiency review itself, the ineffective-assistance complaint,
  federal preemption, the sentence, and the footnoted question whether Tex.
  Const. art. VI allows re-enfranchisement after some crimes.

## Analysis

The block gives each result. The structure that is exercised: eligibility from
§ 11.002, the knowledge requirement of (a)(1) against the rejected
circumstances reading (which would reach her), the dated grade (second degree in
2016, although the same words were a Class A misdemeanor from December 2021 to
August 2023), and (c)'s retroactive reach.

One disagreement is recorded. The concurring and dissenting opinion says that
when Mason voted, an attempt to vote illegally was "a Class A misdemeanor
rather than a third-degree felony". Those were the grades before S.B. 14. For
offenses committed on or after 1 January 2012 the statute made illegal voting a
second degree felony and an attempt a state jail felony (S.B. 14 §§ 16, 23).
The majority opinion states the second degree grade. The point did not decide
anything, since the remand did not turn on it.

This is not legal advice.
