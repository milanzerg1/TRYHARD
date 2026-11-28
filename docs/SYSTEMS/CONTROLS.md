# Controls and Interaction

## Design intent

TRYHARD is first-person, but the player has no visible body, arms, or hands. The camera is stationary at the shopkeeper's place behind the counter. The mouse cursor is the main interaction instrument.

The interaction takes inspiration from the direct item handling in Probably Stolen: click and drag objects, rotate them while held, flip them, and place them where needed. TRYHARD adapts that interaction to a first-person appraisal desk.

## Prototype controls

| Input | Action |
| --- | --- |
| Mouse movement | Move the cursor and drag a held object across the workspace |
| Left mouse button (hold) | Pick up / hold a targeted item |
| Release left mouse button | Place the held item |
| Mouse wheel while holding | Rotate the held object |
| Ctrl + mouse wheel | Move the held object closer or farther away |
| Middle mouse button while holding | Flip the held object |
| Q / E while holding | Fine rotation around the object's vertical axis |
| F while holding | Flip the held object |
| Right mouse button | Show a short inspection prompt |
| Click a tool on the workbench | Run that appraisal test |
| Escape | Reserved for menu / pause in a later milestone |

The player does not walk and does not freely rotate the camera in this prototype. The cursor is the primary interaction instrument.

## Appraisal tools

Seven physical tools are placed along the rear edge of the workbench. They can be clicked directly or selected from the on-screen tool strip:

- Loupe — surface details, fine wear and markings.
- UV lamp — hidden ink, altered seals and security marks.
- Precision scale — weight mismatch and substituted parts.
- Spectrometer — material and alloy composition.
- Diagnostic rig — electronic function and modifications.
- Registry reader — serial number, theft and ownership status.
- Hazard detector — radiation and hazardous residue.

Each tool returns item-specific evidence. Repeating the same test does not provide new evidence. Tests that are irrelevant to an item say so; they do not prove the item is authentic or safe.

## Customers and timing

Ten customer profiles have one scheduled arrival each between 09:05 and 16:18. The first-day schedule is intentionally spaced to leave time for inspection and negotiation. Arrivals that happen while another customer is being served wait in a queue.

The shop clock runs at one in-game minute per real second for this prototype. The shop opens at 09:00 and closes at 18:00.

## Contraband inspection

A compliance inspector arrives at 12:30. The inspector checks the pawn shop's accepted collateral:

- Contraband items visible in shop inventory are confiscated.
- Items placed in the hidden stash are not discovered during this routine inspection.
- The stash holds up to three items.
- Taking an item back out of the stash makes it visible and vulnerable to a later inspection.
- The inspector does not confiscate ordinary legal collateral.

The current prototype has one scheduled inspection per workday. More advanced suspicion, search warrants, informants and repeat inspections are future systems.
