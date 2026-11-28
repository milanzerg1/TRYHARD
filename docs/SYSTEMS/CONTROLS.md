# Controls and Interaction

## Design intent

TRYHARD is first-person, but the player has no visible body, arms, or hands. The camera is fixed at the shopkeeper's position behind the counter. The mouse cursor is the main interaction instrument.

The control feel takes inspiration from the direct item handling in Probably Stolen: click and drag objects, rotate them while held, flip them, and place them where needed. TRYHARD adapts that interaction to a first-person workbench rather than copying the reference game's camera or full design.

## Prototype controls

| Input | Action |
| --- | --- |
| Mouse movement | Move the cursor and drag a held object across the workspace |
| Left mouse button (hold) | Pick up / hold a targeted item |
| Release left mouse button | Place the held item |
| Mouse wheel while holding | Rotate the held object |
| Middle mouse button while holding | Flip the held object |
| Q / E while holding | Fine rotation around the object's vertical axis |
| F while holding | Flip the held object |
| Right mouse button | Request an inspection prompt for the targeted object |
| Escape | Cancel the current hold / release the item |

Bindings are provisional and may change after the first usability test. There is no WASD movement and no free camera look in the first prototype. The player stays at the counter and works with the objects in the visible workspace.

## Interaction rules

- Only objects marked as grabbable can be picked up.
- The item follows the cursor ray at its original viewing depth while held.
- The player can rotate and flip the item without a visible hand model.
- Releasing the item returns it to physics and collision.
- Tools will later use the same direct interaction language: pick up a tool, bring it to the object or select a tool action, and receive a concise result.
- A tool should reveal only evidence it is designed to detect.
- The appraisal value range is updated from discovered evidence; the player still chooses the loan offer.

## Accessibility and usability goals

- Keep core object manipulation possible with the mouse.
- Keep keyboard shortcuts simple and rebindable later.
- Display concise contextual hints rather than requiring memorization.
- Avoid pixel-perfect hotspots and long precision minigames.
- Avoid unnecessary camera motion; the static viewpoint keeps the focus on object handling.

## Reference

Probably Stolen is used as a high-level reference for mouse-led object handling, including picking up, dragging, rotating, and flipping held items. TRYHARD adapts those interaction ideas to a first-person workbench instead of reproducing the reference game's camera or overall design.
