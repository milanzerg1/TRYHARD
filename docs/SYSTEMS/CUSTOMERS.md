# First Customer Cast

The first playable day has ten scheduled customers. Each has a distinct job, personality, motive, level of item knowledge and negotiation threshold. Their lines and item pairings are authored for the vertical slice; later systems can make these traits more systemic.

| Arrival | Customer | Job | Traits | Item |
| --- | --- | --- | --- | --- |
| 09:05 | Mara Venn | Courier | Anxious, mostly honest, urgent | Kestrel M-9 terminal |
| 09:48 | Oren Vale | Former watchmaker | Proud, patient, expert | Helios mechanical watch |
| 10:32 | Sia Kade | Street mechanic | Blunt, practical, technically skilled | S-4 servo hand |
| 11:17 | Dax Rourke | Former corporate security | Secretive, observant, knowledgeable | Helix-3 fusion cell |
| 12:00 | Nika Sol | Night-shift medic | Direct, exhausted, values speed | Civicare medkit |
| 13:12 | Ivo Renn | Collector | Charming, confident, persistent negotiator | Orpheus analog camera |
| 13:58 | Yara Chen | Sorting-facility worker | Nervous, evasive, low item knowledge | N-17 memory shard |
| 14:44 | Bram Holt | Scrap collector | Cunning, talkative, tests boundaries | Axiom level-4 badge |
| 15:30 | Elian Voss | Service engineer | Analytical, calm, technically expert | Rook drone controller |
| 16:18 | Nyra Quill | Information broker | Charismatic, manipulative, knows secrets | Vanta encrypted wafer |

## Negotiation model in the prototype

Each NPC has:
- An asking price.
- A minimum amount they will accept immediately.
- A flexibility threshold below which they reject the offer.
- Item knowledge and stated motive.
- Distinct dialogue and traits shown to the player.

An offer at or above the NPC's minimum is accepted, subject to available cash. A lower offer inside the flexibility band triggers a counter-offer. A lower offer is rejected.

This is intentionally deterministic in the first test build so the player can learn the system. Hidden knowledge, bluffing, trust and memory will deepen the model later.

## Special visitor: compliance inspector

**Ren Vald**, Bureau of Illegal Circulation Control, arrives at 12:30. The inspector checks collateral owned by the shop. Unstashed contraband is confiscated and incurs a small fine per item. Contraband placed in the three-slot hidden stash survives this routine inspection.

The inspection is not a surprise random punishment: its time is announced in the interface, and the player has time to prepare.
