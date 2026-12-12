# Benton v. State

- Court: the opinion applying art. 38.22 is that of the Eleventh Court of
  Appeals, Eastland, No. 11-13-00308-CR (18 June 2015), scanned into a filing
  in the Court of Criminal Appeals (received 18 September 2015). CourtListener
  lists the record under `tex`.
- Decided: 18 June 2015
- CourtListener cluster: 4279382
- Block: `TxLaw.Rules.CR.StatementsAndSuppression`

## Facts (from the opinion)

In Oregon, Officer Sullivan read Benton his Miranda rights (silence, use
against him, counsel, appointed counsel) at his home, recorded on a vehicle
camera's audio that Benton had been read and understood them, and Benton
confessed to intercourse with his daughter. Benton went to the police station,
where the officer warned him again and recorded a second interview. Neither
time was he told he could terminate the interview, and the first warning itself
was not recorded. He was later tried in Texas.

## What the court decided

Affirmed. Whether or not Benton was in custody, the statements were admissible
under art. 38.22 § 8(1): Officer Sullivan complied with Oregon law in obtaining
them.

> "Officer Sullivan complied with Oregon law to obtain Appellant's statements; therefore, whether Appellant was in custody or not, the statements were admissible pursuant to Article 38.22, section 8(1)."

(The quotation is from a scan; spacing is normalized.)

Results checked:

1. The first statement (warning not on the recording, no terminate warning) was
   admissible even if custodial.
2. The station-house statement was admissible.

## Formalization notes

- Governing date: the interviews. The opinion gives no date; 1 January 2012
  stands in. § 8 has applied since 1 September 2001, so any date between then
  and the trial gives the same result.
- `takenBy := .otherState`. That the officer complied with Oregon law is taken
  as found; the block assumes such a statement meets the Constitution and leaves
  Oregon law out.
- Custody is entered as true for both, to test the "whether in custody or not"
  holding.
