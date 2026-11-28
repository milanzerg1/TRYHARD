# Development Roadmap

The project will be developed in small playable milestones. The goal is to prove the pawn-shop loop before expanding content.

## Phase 0 — Design foundation
- [x] Establish high concept and design pillars.
- [x] Establish the shop-only, day-by-day structure.
- [x] Establish manual appraisal with distinct tools.
- [x] Establish estimated resale-value intervals.
- [x] Establish player-controlled loan offers and customer negotiation.
- [x] Establish financial, legal / physical, and narrative risk.
- [x] Choose engine: Godot 4.7.
- [x] Choose stationary first-person camera with no visible hands or player body.
- [x] Choose mouse-led object manipulation inspired by Probably Stolen.

## Phase 1 — Appraisal and interaction prototype
- [x] Create Godot project scaffold and greybox shop.
- [x] Add cursor-based object pickup, drag, rotation, flip, and placement.
- [x] Add seven appraisal tools with item-specific test results.
- [x] Add estimated resale-value interval that narrows with discovered evidence.
- [x] Add ten unique items with hidden defects, materials, ownership flags and contraband states.
- [ ] Tune tool positioning and item collision after in-engine playtest.

## Phase 2 — Customers and deal loop
- [x] Add ten distinct customer profiles with traits, motives, dialogue, item and price expectations.
- [x] Add scheduled customer arrivals and waiting queue.
- [x] Add manual loan offer, accept, counter-offer and reject outcomes.
- [x] Add cash balance and accepted collateral inventory.
- [ ] Add persistent customer memory and return visits.

## Phase 3 — Inspector and contraband
- [x] Add a scheduled compliance inspector at 12:30.
- [x] Confiscate unstashed contraband from shop inventory.
- [x] Add a limited hidden stash with three slots.
- [x] Allow items to be hidden and retrieved.
- [ ] Add suspicion, search warrants, informants and follow-up inspections.

## Phase 4 — Daily business management
- [x] Add a 09:00–18:00 workday clock.
- [x] Add day closing and next-day restart.
- [ ] Add loan deadlines, repayments and redemption.
- [ ] Add expired loans and forfeited collateral.
- [ ] Add end-of-day accounting and expenses.
- [ ] Add resale buyers and realized sale prices.

## Phase 5 — Deeper customers and world simulation
- [ ] Add dialogue choices and customer memory.
- [ ] Add bluffing, lying, trust and customer-specific reactions.
- [ ] Add market shifts and news.
- [ ] Add recurring visitors and item-driven story threads.
- [ ] Add more contraband classes and consequences.

## Development principles
- Prefer a working, testable loop over large amounts of disconnected content.
- Keep gameplay systems data-driven where practical.
- Make risks discoverable and consequences legible.
- Avoid open-world features that dilute the shop simulation.
- Keep the implementation compatible with Godot 4.7.
