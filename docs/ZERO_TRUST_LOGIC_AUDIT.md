# Pathbreak — Zero-Trust Logic Audit

**Branch:** `codex/pattern-level-pack-100`  
**Scope:** gameplay movement, level data, solver assumptions, progression plumbing, production safety, Levels 1–110  
**Audit date:** 2026-12-07  
**Status:** automated logic audit green; human gameplay/difficulty/Android QA still required before merge/release.

## Audit rule

Nothing in the recent content pipeline was assumed correct because it had previously “worked.”

The audit re-derived the data flow:

`Level JSON → strict decode → ordered path data → occupancy → movement rule → solver → runtime board → escape animation → progression`

and required the same physical rule to be used by gameplay, solver, tests and animation.

## Root cause found: collision model disagreed with animation

Normal bent-path escape had already been accepted as snake-like:

`head advances → body follows authored path → bend travels → body straightens → exits`

However, the old movement validator tested an escape ray from **every cell of the path**. That models rigid translation, not snake-like motion.

That could mark a bent path blocked by an object the moving body would never touch.

### Correct invariant

For Pathbreak's accepted snake motion:

- authored cells are ordered tail → head;
- exit direction comes from the head endpoint and adjacent cell;
- the body initially moves through cells already occupied by that same path;
- only the head creates new board occupancy;
- therefore collision is tested on the **head escape ray only**.

This is now the shared movement rule used by runtime and solver.

Reduce Motion was also corrected so it follows the same snake route in a shorter duration instead of rigidly translating a bent piece.

## Data boundary hardened

Production JSON is now decoded by the pure `LevelJsonLoader`.

The loader rejects:

- invalid JSON;
- missing width/height/pieces;
- mismatched `level_id`;
- invalid difficulty;
- non-integer board/life/cell/direction values;
- malformed cells/directions;
- invalid `head_endpoint`;
- stored direction that disagrees with the ordered endpoint direction;
- any final `LevelDataValidator` error.

The gameplay manager delegates to this loader. Tests use the same pure loader without UI or autoload dependencies.

## Production hazards removed

The old `scripts/generate_random_levels.gd` previously had direct production-write behavior for existing levels.

It is intentionally quarantined and now fails with an instruction to use Production Level Studio.

Main Menu, Level Select and gameplay loading use `LevelCatalog`; there is no production `TOTAL_LEVELS = 110` constant to update manually.

## Level repairs caused by the corrected physics

The head-ray rule changed the dependency graph of existing content.

Foundation levels were re-audited rather than grandfathered:

- Level 2 was minimally redesigned into a true one-opening forced teaching chain.
- Level 4 kept its geometry and was reoriented to restore 2 openings / 15 solution sequences.
- Level 5 kept its staged dependency sequence; its correct head-ray solution count is 15.
- Levels 7–10 were reoriented so they are not almost entirely open at the start.

Pattern content was also re-audited under the corrected physics.

Weak outliers were repaired by endpoint reversal where possible. Leaf and Sword required same-silhouette path repartitioning. Pattern artwork identity was preserved.

## Automated gates

### Canonical path gate

All production pieces must use valid cardinal ordered paths and endpoint-derived direction.

### Pattern dependency gate

For Levels 11–110:

- at least 4 pieces;
- at least one opening;
- not every piece open initially;
- no more than 60% of pieces open initially;
- full solver-clear solution.

### Full production pack gate

`tests/test_full_level_pack_logic.gd` checks every discovered level with the strict production loader, shared validator, shared solver and post-tutorial openness rule.

### Safety gate

`tests/test_production_safety.gd` prevents:

- unsafe legacy production generation;
- hardcoded `TOTAL_LEVELS` returning to UI;
- bypassing `LevelCatalog`;
- bypassing the shared strict `LevelJsonLoader`.

## Independent data audit

Separate from the Godot tests, every `data/level1.json` through `data/level110.json` was re-read and independently checked for:

- JSON validity;
- board bounds;
- path adjacency;
- duplicate cells;
- inter-piece overlaps;
- endpoint metadata;
- exact stored-vs-derived direction agreement;
- at least one opening;
- full clearability under the head-ray rule;
- post-tutorial opening ratio ≤ 60%;
- pattern metadata for Levels 11–110.

No failures remained after repair.

Pattern manifest checks:

- 100 entries;
- Levels 11–110 contiguous;
- 100 unique pattern names;
- 100 unique pattern codes;
- 0 dependency-gate violations;
- 25 Easy / 50 Normal / 25 Hard labels currently stored.

Difficulty labels remain provisional until human calibration.

## GitHub Actions evidence

GitHub Actions uses official Godot 4.7.1 and runs `tools/logic_regression.sh`.

Verified green run on the audited code reported:

- migration preview: 110 levels / 957 canonical pieces / 0 ambiguous;
- ordered path geometry: 7/7;
- MovementValidator: 12/12;
- LevelDataValidator: 11/11;
- vertical-slice levels: 7/7;
- satisfaction safeguard: 1/1;
- release polish: 3/3;
- completion finish: 3/3;
- Level Studio analysis: 2/2;
- Level Studio preview: 2/2;
- unique pattern pack: 100/100;
- level catalog: 110 total / 100 pattern levels;
- strict JSON loader: 8/8;
- production safety: PASS;
- full level pack logic: 110/110;
- pattern difficulty audit: PASS;
- overall logic regression: PASS.

## What this audit does NOT prove

A green logic suite does not prove:

- every pattern is immediately recognizable to a player;
- every level is fun;
- Easy/Normal/Hard labels feel correct;
- touch targets feel correct on every Android device;
- pause/background/resume/save behavior is perfect on physical devices;
- visual clipping never occurs on every aspect ratio;
- Play Store release configuration is complete.

Those remain human/device QA gates and must not be silently marked complete from automated results.

## Merge rule

Keep PR #12 draft until:

1. current CI remains green;
2. representative Easy/Normal/Hard human playtest is recorded;
3. representative pattern recognition/readability is checked in real gameplay;
4. required Android physical-device regression is complete.
