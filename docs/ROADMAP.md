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
- [ ] Lock the first-person / camera and interaction direction.

## Phase 1 — First playable appraisal
- [ ] Create the Godot project and a small test shop / appraisal workspace.
- [ ] Implement one inspectable item.
- [ ] Implement item rotation and close inspection.
- [ ] Implement at least three distinct appraisal tools.
- [ ] Record discovered evidence.
- [ ] Calculate and display an estimated resale-value interval.
- [ ] Make the interval respond to evidence and uncertainty.

**Exit criterion:** a player can inspect one object in multiple ways and understand why its value estimate changes.

## Phase 2 — First customer transaction
- [ ] Implement one customer with a motive and a target loan amount.
- [ ] Present the customer's request and item description.
- [ ] Allow the player to enter a loan offer.
- [ ] Implement accept, counter-offer, and reject responses.
- [ ] Record the accepted loan and collateral.
- [ ] Add a simple cash balance.

**Exit criterion:** one complete pawn transaction can be played from customer arrival to accepted or rejected offer.

## Phase 3 — Day and loan management
- [ ] Add a start-of-day preparation screen or routine.
- [ ] Add consecutive workdays and a closing phase.
- [ ] Add loan deadlines, repayments, and redemption.
- [ ] Add expired loans and forfeited collateral.
- [ ] Add inventory and a simple resale transaction.
- [ ] Add an end-of-day financial report.

**Exit criterion:** the player can run several days and the shop's financial state persists correctly.

## Phase 4 — Customers and risk
- [ ] Add multiple customer archetypes and personality variables.
- [ ] Add customer knowledge, urgency, and negotiation behaviour.
- [ ] Add financial traps and hidden item defects.
- [ ] Add stolen / corporate property and legal consequences.
- [ ] Add hazardous or tracked technology.
- [ ] Add one item-driven narrative thread.

**Exit criterion:** the same shop loop produces meaningfully different decisions and consequences.

## Phase 5 — Business progression and world simulation
- [ ] Add equipment purchases and upgrades.
- [ ] Add operating expenses and shop improvements.
- [ ] Add market demand changes and news.
- [ ] Add recurring customers and long-term story threads.
- [ ] Add buyers and resale channels.

## Development principles
- Prefer a working, testable loop over large amounts of disconnected content.
- Keep gameplay systems data-driven where practical.
- Make risks discoverable and consequences legible.
- Avoid adding open-world features that dilute the shop simulation.
- Keep the implementation compatible with Godot 4.7.
- Do not expand scope before the first playable appraisal-and-loan loop is fun.
