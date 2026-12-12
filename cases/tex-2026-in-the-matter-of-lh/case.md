# In the Matter of L.H.

- Court: Supreme Court of Texas
- Docket: No. 25-0229 (Justice Sullivan)
- Decided: 4 December 2026
- Opinion: `data/raw/scotx/2026-12-04/txt/250229.txt`
- Modules: `TxLaw.Rules.FA.JuvenileTransfer`, `TxLaw.Precedent.JuvenileWaiver`,
  `TxLaw.Precedent.NoEvidenceReview`

## Facts (from the opinion)

In April 2021, at sixteen, L.H. shot his stepfather and was charged with murder.
Fitness and sanity proceedings followed. In January 2022 the State sought
discretionary transfer under § 54.02(a); the required evaluation was not
complete until June 2022, and the court declined to transfer two days before
L.H.'s eighteenth birthday. On the birthday the State amended its petition to
seek adjudication, and the court retained jurisdiction under § 51.0412. After
further fitness proceedings the State sought transfer under § 54.02(j), and the
court granted it, finding that for a reason beyond the State's control it had
not been practicable to proceed before L.H. turned eighteen. The court of
appeals reversed on the ground that the State could "do something" before the
birthday.

## What the court decided

Reversed; the transfer order is reinstated. "Proceed" in § 54.02(j)(4) means to
proceed toward adjudication, and more than a scintilla of evidence supports the
finding.

> "We therefore hold that “practicable to proceed” means to proceed toward adjudication."

Results checked:

1. The (j) transfer is within the statute.
2. The court of appeals' reading is rejected, and on it the same facts would
   not allow transfer.
3. The earlier § 54.02(a) request does not by itself make it practicable to
   proceed.
4. Only the adjudication reading lets (j)(4)(B)(iii) reach a § 54.02(a)
   transfer that is reversed after the eighteenth birthday.

## Formalization notes

- The offense day is not stated; 1 April 2021 stands in. L.H.'s age at the
  hearing is taken as 19.
- The opinion dates nothing to the day. The eighteenth birthday is taken as
  15 July 2022: the charge came "about fifteen months before he turned
  eighteen", and the hearing two days before the birthday followed the June
  2022 evaluation by "a few weeks". The January 2022 request for transfer under
  § 54.02(a) is taken as 15 January 2022 and the original charge as 15 April
  2021. The juvenile court found no day before the birthday on which the case
  could have moved toward adjudication.
- That the reason was beyond the State's control is the juvenile court's finding
  and is an input. The diligence finding the opinion reports was made to retain
  jurisdiction under § 51.0412, not under (j)(4). The opinion mentions no
  (j)(5) probable-cause determination; it is assumed, since none is challenged.
- The Court's holding that more than a scintilla supports the finding is
  judgment: no claim computes it, and `TxLaw.Precedent.NoEvidenceReview` is not
  run.
- Claim 3 follows from the choice of reading alone. The Court added that even if
  seeking transfer were a delay by the State, reasons beyond its control may
  overcome it (*J.J.T.*); that weighing is inside the finding.
- `pending` shows the § 51.0412 retention on the findings. That the adjudication
  petition was filed before the birthday rests on the original charge and the
  State's account that it first sought adjudication; the determinate petition
  was filed on the birthday itself. The Court did not review retention.
- The 2021 amendment to § 54.02 (S.B. 2049) changed subsection (e), not (j).

## Analysis

The first statement of the rule reads "practicable to procced".
