# Pathbreak — Pattern Difficulty Calibration

**Status:** manual calibration pending  
**Branch:** `codex/pattern-level-pack-100`

## Why this exists

Pattern levels are now valid, unique, solver-clearable and protected by the dependency quality gate.

Difficulty is a separate question.

Pathbreak difficulty is not one number. Two boards with the same piece count can feel very different because difficulty can come from:

- **forced-chain pressure** — only one or two paths are available;
- **visual density** — many pieces/cells must be read correctly;
- **branching** — several legal choices exist and the board changes frequently;
- **long dependency chains** — a valid route remains hidden behind several releases.

For that reason, no synthetic numeric difficulty score is treated as authoritative.

## Representative manual test

Play these nine levels without using Hint unless genuinely stuck.

### Easy

- **Level 11 — Heart**: small branching baseline.
- **Level 17 — Pine Tree**: small forced-chain baseline.
- **Level 28 — Mountain**: denser Easy baseline.

Expected player feeling: readable quickly, usually under light mental load, no prolonged search.

### Normal

- **Level 16 — Tree**: medium branching.
- **Level 19 — Mushroom**: denser forced-chain structure.
- **Level 52 — House**: narrow opening with a smaller board state.

Expected player feeling: requires deliberate scanning, but should not feel frustrating or opaque.

### Hard

- **Level 13 — Flower**: dense visual/branching challenge.
- **Level 66 — Train**: larger forced-chain challenge.
- **Level 69 — Gift**: single-opening chain with many pieces.

Expected player feeling: noticeably more concentration than Normal, with pauses to inspect blockers.

## What to record

For each level record only:

- approximate completion time;
- mistakes;
- hints;
- whether the label felt **too easy / correct / too hard**;
- one short note if a path or pattern was confusing.

Do not tune from completion time alone. A fast solve can still be cognitively satisfying, and a slow solve can simply be unclear.

## Structural reference

The automated audit prints:

- pieces;
- opening moves;
- blocked-at-start count;
- opening ratio;
- solution count;
- forced states;
- branch states;
- longest forced chain.

Those metrics explain structure. Human play decides the final difficulty label.

## Promotion rule

Do not globally relabel the 100-level pack until this nine-level sample is tested.

If the three tiers separate clearly, use the results to calibrate the remaining labels.

If tiers overlap heavily, revise the difficulty model before changing production content.
