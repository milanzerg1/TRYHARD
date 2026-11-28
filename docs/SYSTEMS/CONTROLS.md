# Controls and Interaction

## Design intent

TRYHARD is first-person, but the player has no visible body, arms, or hands. The camera represents the shopkeeper's viewpoint from behind the counter. The player manipulates objects directly, with mouse-led interactions inspired by the object handling in Probably Stolen.

This is an interaction reference, not a feature-by-feature copy. TRYHARD keeps its own first-person camera, appraisal workbench, tool behaviour, and loan simulation.

## Prototype controls

| Input | Action |
| --- | --- |
| Mouse movement | Look around from the shopkeeper's position |
| Centre reticle | Aim at an object |
| Hold left mouse button | Pick up a targeted object |
| Move mouse while holding | Reposition the held object in front of the camera |
| Mouse wheel while holding | Move the object closer or farther away |
| Q / E while holding | Rotate the object |
| F while holding | Flip the object |
| Release left mouse button | Drop / place the object |
| Right mouse button | Request an inspection prompt for the targeted object |
| Escape | Release / recapture the mouse |

Bindings are provisional and may change after the first playtest. There is no WASD movement in the first prototype: the player remains at the counter and looks around the immediate shop workspace.

## Interaction rules

- Only objects marked as grabbable can be picked up.
- The item follows a stable point in front of the camera while held.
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
- Avoid camera motion that causes unnecessary motion sickness; sensitivity and look limits must be tuned in playtests.

## Reference

Probably Stolen is used as a high-level reference for mouse-led object handling, including picking up, dragging, rotating, and flipping held items. TRYHARD adapts those interaction ideas to a first-person workbench instead of reproducing the reference game's camera or overall design.
