# Renteria v. State

- Court: Court of Criminal Appeals of Texas
- Docket: AP-74,829
- Decided: 4 May 2011
- CourtListener cluster: 2945069
- Block: `TxLaw.Rules.CR.AppealsArrestAndStrikes` (art. 35.16)

## Facts (from the opinion)

Capital murder of a five-year-old; the punishment phase was retried in May
2008 and the sentence was again death. The defense complained of the denial of
its challenges for cause to eighteen venire members. Among them:

- Daniel Gurany said he was willing to consider character and background, but
  the defense argued he would not treat failings of education and upbringing as
  mitigating.
- Howard Bryan said he tended to believe police officers more than others, but
  would not automatically believe them and would keep an open mind.
- Cruz Ochoa and Longino Gonzalez had formed an opinion on punishment from the
  news, said it would not influence a verdict, and said they were open to life
  or death. Ochoa's answers vacillated.
- Mark Williams could not say with total certainty that his first impression of
  the case would not influence him, but said he would set it aside.
- Carlos Martinez vacillated on whether he would want to hear from the
  defendant, and finally told the judge he would not hold silence against him.

## What the court decided

No abuse of discretion in any of the denials discussed; harm would in any event
need eight erroneous denials, seven extra strikes having been granted.
Affirmed.

> "Even if we were to assume that Gurany would not consider Renteria's
> educational, parental, or personal failings to be mitigating, he was not
> challengeable for cause on that basis."

Results checked:

1. Gurany was not challengeable by the defense.
2. Bryan was not challengeable by the defense.
3. The denials as to Ochoa and Martinez, who vacillated, are upheld.
4. Art. 35.16(a)(10) did not require Williams to be discharged.

## Formalization notes

- Governing date: the rulings at the voir dire before the May 2008 punishment
  hearing; 1 April 2008 stands in (the questionnaires were filled out on an
  unstated 10 October).
- Gurany's stance is the one the court assumed for argument. Bryan's is the
  mild preference he described; the court held it was not extreme or absolute.
  The other choice (`fixedOnWitnessCredibility`) would be the defense's reading,
  which his answers on the stand do not support.
- `vacillates` is taken from the court's account that Ochoa and Martinez
  vacillated. With it set the block upholds any ruling, so claim 3 tests only
  the deference rule.
- Williams (a)(10): formed from the media, says it will not influence him and
  that he can be impartial. `courtSatisfied := true` is the trial judge's own
  satisfaction, shown by the denial.
- Not modelled: that a juror who would put the burden on mitigation on the
  defense is not challengeable (Tapia, Martinez, Watt); commitment questions;
  sufficiency of the future-dangerousness evidence; the number of erroneous
  denials needed for harm when extra strikes were granted (see McCall,
  cluster 9435862).
