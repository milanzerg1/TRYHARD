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
7. **No visible player hands.** The player sees the shop from a first-person viewpoint and manipulates objects directly with the mouse.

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

The camera is fixed at a first-person shopkeeper viewpoint behind the counter. There is no visible body, arms, or hand model. The mouse cursor targets and drags physical objects in the scene. While holding an item, the player can rotate it with the wheel, flip it, and place it on the workbench or a tool. This adapts the direct, mouse-led object handling of Probably Stolen to TRYHARD's own first-person presentation and appraisal systems.

See [Controls and interaction](docs/SYSTEMS/CONTROLS.md).

## Current project decisions

- Genre: single-player tycoon / hands-on shop simulator.
- Setting: futuristic dystopia.
- Engine: Godot 4.7.
- Main location: the pawn shop; no free-roam city gameplay.
- Structure: consecutive workdays.
- Camera: stationary first-person viewpoint from behind the counter.
- Player avatar: no visible body, arms, or hands.
- Item interaction: cursor-based pickup and drag, mouse-wheel rotation, flip, and placement.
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
- [Development roadmap](docs/ROADMAP.md)

## Development status

**First prototype foundation.** The project has a Godot 4.7 scaffold and a greybox first-person workbench. The next milestones are appraisal tools, evidence discovery, a value interval, and customer negotiation.
