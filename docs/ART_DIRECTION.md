# TRYHARD — Art Direction

## Visual target

The active presentation follows the supplied TRYHARD reference screens: a fixed frontal pixel-art view across the pawn shop counter, with a central customer, a dialogue bubble, collateral on a work mat, and compact information cards along the lower edge.

The production palette is restrained and worn: deep petrol, charcoal and blue-green metal for the shop and window frames; aged ivory / parchment for evidence and contract information; muted teal for useful information; amber for money, negotiation and caution; red for legal or physical danger.

Avoid generic glassmorphism, bright neon gradients and glossy 3D forms. The environment is lived-in and practical: service monitors, paperwork, shelves, cables, counter mats and repaired equipment.

## Main screen composition

- Full-screen illustrated pawn shop background.
- Customer sprite centered behind the service counter.
- Short dialogue panel directly under the customer.
- Collateral item on the central work mat, with direct mouse manipulation.
- Customer card at the lower left and appraisal card at the lower right.
- Seven compact inspection tools at the bottom centre.
- Collateral slots along the bottom edge.
- Day, time and cash in a narrow top status strip.

The main work area stays visible while no modal window is open. Modal windows dim, but do not replace, the underlying shop.

## Customer window

Use a framed dark-metal window with three distinct information areas: customer portrait and identity on the left; dialogue, traits, knowledge and motive in the centre; collateral image and item category on the right.

## Inspection window

Use a three-column inspection layout: item preview and description on the left; accumulated evidence in the centre, each result separated into its own paper-like card; resale-value range, overall risk and important warnings on the right. The seven tool choices sit along the bottom.

## Loan negotiation window

Use three columns: visitor portrait, statement and asking price; collateral, inspection progress and resale estimate; player loan amount, interest and duration. A customer counteroffer is a separate highlighted state. The resale estimate is guidance only; the player controls the loan amount.

## Storage window

Use a framed inventory grid with a visible status for each item: display case or hidden stash. The stash capacity is three items. Items in the stash should be visually distinct from exposed collateral.

## Pixel-art rendering rules

- Use nearest-neighbour scaling for all atlas sprites.
- Preserve the original atlas colours and silhouettes.
- Use clear one-pixel borders and restrained highlights.
- Keep text high-contrast and compact.
- Avoid stretching sprites in ways that distort their proportions.
- The background is designed for a 640 × 360 source canvas and is scaled to 1280 × 720.

## Interaction

Drag the item with the left mouse button; rotate using the mouse wheel or Q / E; flip using F or the middle mouse button. The player chooses tools and interprets incomplete evidence. A negative result means only that the particular test did not detect the property it is designed to find.
