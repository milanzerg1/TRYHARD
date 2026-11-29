# TRYHARD

TRYHARD is a single-player pawn shop simulator set in a corporate dystopia, built with Godot 4.7.

## Active game scene

The active scene is `scenes/main_2d.tscn`: a fixed 2D pixel-art view of the pawn shop, built around the supplied TRYHARD visual references.

The main screen contains the illustrated shop interior, a customer behind the counter with a dialogue bubble, collateral on the central appraisal mat, compact customer/appraisal cards, seven inspection tools and a bottom collateral tray. Separate framed windows are provided for customer details, item inspection, loan negotiation and storage.

The former 3D greybox remains in `scenes/main.tscn` and `scripts/main.gd` as a historical prototype; it is no longer the startup scene.

## Current gameplay prototype

- Ten scheduled customer profiles and ten collateral items.
- Seven specialised appraisal tools with item-specific evidence.
- A resale-value interval that updates as inspection evidence is discovered.
- Player-entered loan amount, interest and duration.
- Accept / counter / reject negotiation.
- Cash balance and accepted collateral inventory with borrower and contract records.
- Full loan lifecycle: redemption, paid extension, overdue state, one-day grace period, 5% late fee, forfeiture and transfer of ownership to the shop.
- Forfeited collateral can be sold from storage; the suggested price is based on the saved appraisal interval and can be edited by the player.
- Three-slot hidden stash.
- Compliance inspector at 12:30; visible contraband is confiscated and fined.
- Consecutive 09:00–18:00 workdays; loan maturities are processed when a day closes.

## Controls

| Input | Action |
| --- | --- |
| Left mouse drag on the collateral sprite | Move the item |
| Mouse wheel | Rotate the item |
| Q / E | Fine rotation |
| F or middle mouse button | Flip the item |
| C | Open customer dossier |
| I | Open inspection |
| N | Open loan offer |
| H | Open storage |
| Escape | Close the current window |

## Run

1. Open `project.godot` in Godot 4.7.
2. Run with F5.
3. The first customer arrives at 09:05.

The atlas is packaged locally in `art/*.b64` parts and reconstructed at scene startup. No external image URL is required.

The 2D scene has been committed as the active scene, but it has not been runtime-tested in Godot 4.7 in this environment. Run it once in the editor and report any parser/runtime error for a follow-up fix.
