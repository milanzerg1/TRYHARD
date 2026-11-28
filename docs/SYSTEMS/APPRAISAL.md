# Appraisal System

## Design goal

Make the player feel like a working appraiser. The player selects a tool, performs a small contextual interaction, receives evidence, and decides what that evidence means for the deal.

The system is hybrid:
- **Manual interaction:** pick up, rotate, zoom, aim, connect, or scan the item as appropriate.
- **Concise result:** the tool presents useful findings without requiring a long technical minigame.

The challenge is choosing the right inspection and interpreting incomplete evidence, not repeatedly clicking tiny hotspots.

## Appraisal is not the loan offer

The appraisal system estimates the object's likely **resale value**. It does not decide how much money the shop should lend.

The player chooses the loan offer independently, considering:
- Estimated resale interval.
- How quickly the item is likely to sell.
- Storage and handling cost.
- Risk of defects or legal complications.
- Available shop cash.
- Customer urgency and negotiation behaviour.
- The interest and duration agreed for the loan.

## Item information model

Each item can have the following properties:

| Property | Meaning |
| --- | --- |
| Condition | Wear, damage, missing parts, repairs |
| Authenticity | Genuine, counterfeit, altered, or mixed |
| Materials | Metals, polymers, composites, precious or restricted materials |
| Functionality | Whether it works and how reliably |
| Rarity | How difficult it is to obtain |
| Provenance | Ownership history, serial records, stolen or corporate property flags |
| Market demand | Likely buyer interest and current demand |
| Hidden properties | Concealed components, modifications, data, trackers, hazards, or story clues |

Not every property is relevant to every item category.

## Estimated resale-value interval

The appraisal output is a range, for example:

**Estimated resale value: 1,200–1,850 credits**

It is not a guaranteed sale price. The interval represents the system's current estimate given the evidence discovered so far.

- More relevant evidence should generally narrow uncertainty.
- A discovery can move the interval up or down.
- Unknown provenance or untested functionality can keep the interval broad.
- A legal or safety issue can make an item difficult or impossible to sell through ordinary channels.
- Market demand can change after appraisal, so the estimate is not permanent.

The range is an estimate of potential resale value, not a suggested loan amount.

## Tool interaction principles

Tools should have distinct purposes. No single tool should identify every hidden property.

| Tool | Example inspection | Possible findings |
| --- | --- | --- |
| Magnifying loupe | Examine selected surface details | Fine scratches, engraving, tool marks, seams, counterfeit details |
| UV lamp | Sweep light over surfaces | Security marks, hidden writing, repair traces, fluorescent materials |
| Precision scale | Weigh the item | Weight mismatch, substituted components, material clues |
| Spectrometer | Scan a selected material area | Alloy or compound composition, coatings, unusual materials |
| Electronics diagnostic rig | Connect and run selected tests | Faults, battery health, tampering, modified components |
| Serial / registry reader | Scan an identifier | Model, registration status, theft report, corporate ownership claim |
| Radiation / hazard detector | Scan the item or a suspicious area | Radiation or other detectable hazards |

This is an initial tool list, not a final locked inventory. More tools may be added when item categories require them.

## Inspection interaction

1. The player places or holds the item at the workbench.
2. The player selects a tool.
3. The player performs a short contextual action: focus, sweep, weigh, connect, or scan.
4. The system reveals evidence relevant to that tool and inspection point.
5. Evidence is added to the item's inspection record.
6. The estimated resale interval updates when the new evidence materially affects valuation.

A tool may produce an inconclusive result. A negative result means only that the particular test did not detect the property it is designed to find; it does not prove that the item is safe or genuine in every respect.

## Example: vintage corporate watch

Initial customer claim: "It belonged to my father. I need money today."

Possible evidence:
- Loupe: the rear engraving has tool marks inconsistent with the claimed model.
- UV lamp: a hidden security marking is visible beneath the strap.
- Scale: the watch is heavier than the documented original.
- Serial reader: the identifier is flagged as belonging to a corporate asset.

The evidence can change the value estimate and reveal legal risk. It does not tell the player what loan amount to offer.

## Risk and fairness

The game may conceal information, but it should not conceal every clue.

- Important risks should have discoverable indicators.
- Appropriate tools should provide meaningful evidence.
- Cheap or outdated equipment may be less precise, but should communicate its limitations.
- Players should be able to make a reasoned decision with incomplete information.
- A bad outcome should be traceable to a decision, missed clue, or accepted uncertainty.

## Upgrade path

Tools may differ in:
- Accuracy and sensitivity.
- Supported materials or item categories.
- Scan speed.
- Ability to detect subtle traces.
- Maintenance needs and consumables.
- Purchase and upgrade cost.

Upgrades should broaden inspection capability rather than make all decisions automatic.
