# TRYHARD

**TRYHARD** is a single-player pawn shop simulator set in a dystopian future, built with **Godot 4.7**.

You run an independent pawn shop in a city shaped by corporate power, debt, and a thriving grey market. People bring everyday possessions, consumer electronics, cybernetics, restricted technology, rare collectibles, and objects with dangerous histories. They need money; you decide whether the collateral is worth the risk.

The game is built around hands-on appraisal, player-controlled loan offers, negotiation, and the consequences of running a business where an ordinary-looking object can hide an extraordinary problem.

## Design pillars

1. **You are the appraiser.** Choose tools, inspect objects, interpret evidence, and decide what it is worth.
2. **The game informs; the player decides.** Appraisal produces an estimated resale-value range. The player independently chooses the loan offer.
3. **Every object can hide something.** Defects, counterfeits, valuable components, stolen property, tracking devices, restricted technology, or a story.
4. **Customers are people, not vending machines.** Each has motives, financial pressure, knowledge, personality, and a reaction to the offer.
5. **The shop is the whole stage.** Gameplay unfolds inside the pawn shop over consecutive workdays. The wider world reaches the player through customers, objects, calls, messages, and news.
6. **Risk has layers.** Bad deals can hurt the finances, attract legal or physical trouble, or open larger storylines.
7. **No visible player hands.** The player sees the shop from a first-person viewpoint and manipulates objects directly through mouse-led interactions.

## Core daily loop

1. Prepare the shop and review the previous day's consequences.
2. Open for business and receive customers.
3. Inspect offered collateral using a selection of tools.
4. Build an understanding of the object's condition, authenticity, function, materials, provenance, and demand.
5. Read the estimated resale-value interval.
6. Choose the loan amount and terms; negotiate with the customer.
7. Manage active loans, repayments, redemptions, expired pledges, and resale inventory.
8. Close the shop, reconcile the books, and move to the next day.

## Controls direction

The camera is first-person, positioned at the shopkeeper's place. There is no visible body, arms, or hand model. The intended feel is direct and tactile: aim at an object, pick it up, move it, rotate or flip it, and place it on the workbench or a tool. The interaction philosophy takes inspiration from the mouse-driven object handling in Probably Stolen, while TRYHARD keeps its own first-person presentation and appraisal systems.

See [Controls and interaction](docs/SYSTEMS/CONTROLS.md).

## Current project decisions

- Genre: single-player tycoon / hands-on shop simulator.
- Setting: futuristic dystopia.
- Engine: Godot 4.7.
- Main location: the pawn shop; no free-roam city gameplay.
- Structure: consecutive workdays.
- Camera: first-person from behind the shop counter.
- Player avatar: no visible body, arms, or hands.
- Item interaction: mouse-led pickup, hold, move, rotate, flip, and place.
- Appraisal interaction: hybrid manual inspection with tools and concise diagnostic results.
- Valuation: an estimated **range**, not a single guaranteed price.
- Loan offer: selected by the player, never automatically dictated by the valuation.
- Customer response: accept, negotiate, or reject the offer.
- Risk: financial, legal / physical, and narrative.
- Item categories: ordinary goods through advanced and restricted technology.

## Documentation

- [Game design overview](docs/GAME_DESIGN.md)
- [Appraisal system](docs/SYSTEMS/APPRAISAL.md)
- [Daily work cycle](docs/SYSTEMS/DAILY_LOOP.md)
- [Controls and interaction](docs/SYSTEMS/CONTROLS.md)
- [First customer cast](docs/SYSTEMS/CUSTOMERS.md)
- [Development roadmap](docs/ROADMAP.md)
- [Art direction](docs/ART_DIRECTION.md)

## Run the prototype

1. Download the repository as a ZIP or clone it.
2. Open `project.godot` in **Godot 4.7**.
3. Run the project (F6 from the main scene or F5 for the project).

The first visitor arrives at 09:05. Use the appraisal buttons or click the physical instruments on the rear edge of the workbench. Inspect the item, read the estimated resale interval, enter your own loan offer, and negotiate. Accepted collateral appears in the inventory list on the left. Select an item and use the stash button to hide it before the inspector arrives at 12:30. The day closes at 18:00.

The visual direction is a stylized, pixel-inspired low-poly 3D interior: a dark industrial palette, teal and amber practical lights, segmented wall panels, a detailed appraisal counter, storage units, and distinct instrument silhouettes. A subtle pixelation and palette-limiting pass is applied to the 3D world while the interface stays crisp. The current environment is built from procedural geometry and is an early art pass; bespoke pixel textures, character art, and final prop models are still planned.

## Development status

**Playable systems prototype with the first environment art pass underway.** The project includes seven appraisal tools, ten customer profiles and ten items, scheduled arrivals, loan negotiation, a three-slot hidden stash, and a 12:30 compliance inspection. This prototype has not yet been launched and verified in the Godot editor.
