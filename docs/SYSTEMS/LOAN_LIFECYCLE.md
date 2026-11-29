# Loan lifecycle

## Contract creation

When a customer accepts an offer, the shop pays the principal and stores a collateral record containing the borrower, principal, interest rate, term, maturity day and the appraisal interval captured at the time of the deal.

The amount due at maturity is principal plus the agreed interest for the term. The due day is the deal day plus the selected number of days.

## Redemption

While a contract is active or overdue, the borrower can return and redeem the collateral. The shop receives the full outstanding amount and the item is removed from the collateral inventory, representing its return to the borrower.

For an active contract, the amount is principal plus interest. During the grace day, a one-time late fee of 5% of principal is added.

## Extension

An active or overdue contract can be extended by paying the term interest. When extending during the grace day, the late fee is paid as well. The principal remains outstanding, the contract returns to the active state, the late fee is cleared and the due day is moved to the current day plus the original term. Each extension is counted in the storage record.

## Default and forfeiture

Loan deadlines are evaluated when the shop closes for the day:

1. At the end of the due day, an unpaid active contract becomes overdue and receives a 5% late fee.
2. The following workday is the one-day grace period. The borrower can still redeem or extend the contract.
3. If the grace day closes without payment or extension, the item is forfeited. Ownership changes from the borrower to the pawn shop, and the item becomes eligible for resale.

## Resale

Forfeited items stay in storage as shop-owned stock. The suggested selling price is 85% of the midpoint of the appraisal interval saved when the loan was issued. The player can edit the price before confirming the sale. Revenue is added to the cash balance and the sold item is removed from storage.

The hidden stash continues to protect stored items from the scheduled visible-contraband inspection. Loan status and ownership are displayed separately from the stash location.
