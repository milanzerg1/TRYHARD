# TRYHARD — Game Design Overview

## 1. High concept

A single-player pawn shop simulator in a dystopian future. The player runs an independent shop where customers exchange valuable possessions for short-term loans secured by collateral.

The central fantasy is not simply buying low and selling high. It is becoming a skilled appraiser and negotiator: learning how objects work, spotting details other people miss, judging uncertain value, reading customers, and deciding which risks are worth taking.

The player spends the game inside the shop. The city and its larger conflicts are experienced indirectly through the people and objects that enter it.

## 2. Player role

The player is the owner and primary appraiser of the shop. They are responsible for:
- Inspecting collateral.
- Estimating resale value from incomplete information.
- Choosing whether to make an offer.
- Setting the loan amount and terms.
- Negotiating with customers.
- Tracking active loans and deadlines.
- Returning redeemed collateral.
- Taking ownership of forfeited collateral when a loan is not repaid under the agreed rules.
- Selling inventory and keeping the business financially viable.
- Handling suspicious, illegal, or dangerous items and their consequences.

## 3. Setting and tone

The game takes place in a near-future dystopia dominated by corporations and systemic debt. Advanced technology exists alongside worn consumer goods, obsolete devices, repair culture, informal markets, and black-market trade.

The shop is a small independent business in a much larger system. It is not a combat game or an open-world exploration game. Its atmosphere comes from the contrast between intimate customer interactions and the unsettling world hinted at beyond the counter.

### How the world reaches the player

- Customers tell stories, intentionally or otherwise.
- Items reveal traces of their owners and previous uses.
- News screens and radio report city events.
- Calls and messages bring requests, warnings, offers, and pressure.
- Market changes affect resale demand.
- Inspectors, corporate agents, collectors, and suspicious visitors may enter the shop.

## 4. Core pillars

### 4.1 Hands-on appraisal
The player chooses and uses tools. Inspections require attention and interpretation, but interactions should remain readable and quick rather than becoming tedious precision tasks.

### 4.2 Uncertain value, deliberate offers
The game calculates an estimated resale-value interval based on known evidence and remaining uncertainty. It never automatically chooses the player's loan offer.

### 4.3 Human negotiation
Customers have different levels of urgency, knowledge, expectations, patience, and trust. They can accept, counter, or walk away.

### 4.4 Consequential risk
Mistakes can cause financial losses, legal trouble, physical danger, or story consequences. Important risks should have clues that attentive players can discover; the game should not rely on arbitrary punishment.

### 4.5 Day-by-day shop simulation
The game is structured around consecutive workdays. The shop is the player's main and only physical gameplay location.

## 5. Camera and physical interaction

The game uses a first-person viewpoint fixed at the shopkeeper's position behind the counter. There is no visible player body, arm rig, or hand animation. The mouse cursor remains visible and is used to target and manipulate objects directly.

The interaction should feel direct and mouse-led:
- Move the cursor over an object to target it.
- Hold the left mouse button to pick it up.
- Move the mouse to drag the held object across the workspace in front of the camera.
- Use the mouse wheel to rotate the held object.
- Use a dedicated flip action to turn the object over.
- Release the left mouse button to place it.
- Use the secondary mouse button for inspection or contextual actions.

The design takes inspiration from the tactile, mouse-driven object handling in Probably Stolen, but does not copy its camera, presentation, content, or game systems. TRYHARD remains a first-person appraisal simulator.

The first prototype keeps the camera stationary at the counter. There is no WASD movement and no free camera look: the cursor is the primary interaction instrument. Later camera adjustments should only be added if they improve inspection without undermining the simple shop-workflow controls.

## 6. Main gameplay systems

1. **Customers:** identity, personality, motives, finances, item knowledge, urgency, negotiation behaviour, and history.
2. **Items:** category, condition, authenticity, materials, functionality, rarity, provenance, demand, hidden properties, and risks.
3. **Appraisal:** tools, inspection interactions, evidence, uncertainty, and estimated resale range.
4. **Loans:** offer amount, interest, duration, repayment, extension rules, redemption, and forfeiture.
5. **Inventory and resale:** storage, listing, buyers, market demand, and realized sale price.
6. **Business management:** cash reserves, expenses, equipment, upgrades, reputation, and capacity.
7. **World events:** news, market shifts, inspections, shortages, corporate activity, and neighbourhood incidents.
8. **Narrative consequences:** recurring customers, object histories, factions, and story threads.

## 7. Risk model

### Financial risk
Examples: overpaying for collateral, missing a defect, misjudging demand, tying up too much cash, or holding an item whose market price falls.

### Legal and physical risk
Examples: stolen property, corporate ownership claims, prohibited devices, tracking hardware, hazardous materials, or people coming to recover an item.

### Narrative risk
Some objects connect to larger events, organizations, or personal stories. Accepting, keeping, selling, returning, or investigating such an object can open different consequences.

The three risk types can overlap in one item or transaction.

## 8. Daily structure

A workday has a preparation phase, open-shop phase, and closing phase. Exact clock times and customer counts are tuning decisions, not yet locked.

At opening, the player reviews cash, equipment, outstanding loans, deadlines, and relevant news. During business hours, customers arrive and the player handles appraisal, negotiation, payments, and sales. At closing, the player reconciles finances and reviews the day's outcomes. The next day can bring follow-ups and consequences.

## 9. Scope boundaries

- No free-roam city.
- No required trips outside the shop.
- No combat-focused gameplay.
- No automatic appraisal that removes player judgement.
- No single scanner that solves every inspection.
- No arbitrary hidden penalties without discoverable warning signs.
- No visible player hands or body in the first-person view.
- No player locomotion or free camera look in the first prototype.

## 10. First playable milestone

Build a vertical slice that proves the core loop before expanding the world:
- One small shop interior.
- A stationary first-person camera at the counter, with no visible avatar.
- Cursor-based pickup, drag, rotation, flipping, and placement of objects.
- One customer archetype.
- One fully inspectable item with several hidden properties.
- At least three distinct appraisal tools.
- An estimated resale-value interval that changes as evidence is discovered.
- A player-entered loan offer.
- Customer accept / counter / reject logic.
- A minimal loan record and end-of-day summary.

## 11. Open design questions

These remain intentionally undecided:
- Target platforms.
- Exact cursor drag plane and placement snapping behaviour.
- Exact mouse and keyboard bindings after the first interaction test.
- Exact workday length and customer pacing.
- Loan term and interest-rate rules.
- Whether selling forfeited items happens over the counter, through remote buyers, or both.
- How much dialogue is authored versus systemically assembled.
- Initial visual style and final title treatment.
