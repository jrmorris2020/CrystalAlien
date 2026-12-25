# Keeping rollback multiplayer possible

Rollback needs three things: the same orders must always give the same result, the whole match must be saveable and restorable within a frame, and several turns must be replayable without drawing them. The original code does none of these. Units and buildings live inside their on-screen clips, and about 50 calls use Flash's own random numbers.

## Rules for all new code, in both versions
1. **Orders are data.** Every move, attack, build, sell, repair and superweapon goes through one order list, stamped with the turn number and the side. Touch, mouse and the computer player all use it.
2. **The computer player is just another player.** It issues the same orders a person can, and never changes units or money directly. Lunatic's bonuses are match settings, not hidden edits.
3. **One seeded random source for the game rules.** It is separate from the one used for smoke, sparks and sounds.
4. **Turns, not clocks.** Rules count game turns and never read the time or the frame rate.
5. **State in plain data.** New state holds numbers, text and ids, never links to on-screen clips, so it can be copied.
6. **Rules never read the view.** Camera, zoom, selection and sound options cannot change an outcome.
7. **Either side can be a person.** New code asks "which side?", not "is this the player?".

## In place so far (both V1 games, `src/match.as` and `src/brain.as`)
- One order list. Touch, mouse and keyboard, and the computer commander all send plain orders to `ccOrder`. They run together at a fixed point in the turn (`ccTurn`), and a match can be recorded by setting `ccRec` to an empty list.
- One seeded random source, `ccRnd`, used everywhere the rules need chance. Smoke, sparks and sounds keep Flash's own.
- Units and buildings have ids (`ccId`), and orders name units by id.
- The commander keeps only numbers, text and ids between turns, and works out everything else afresh. Skirmish has the same costs, build speeds, repairs, limits and tech tree for both sides. Lunatic's extras are three match settings: income, build speed and damage.
- Proof that it repeats: the real game and a separate simulator, given the same seed, matched exactly for thousands of turns with two commanders fighting.

## Added by V2 for the phone (`V2/mobile/src`)
- What each side has explored is kept for people too (`L.ccEye[side].seen`), because the driller rule asks for it.
- Shared fields for both sides, crates and the turn of the next crate are plain numbers (`L.ccD`, `L.ccXM`, `L.ccXT`).
- No rule depends on the order of `for ... in` any more: the players do not agree on it.

## Still to do before multiplayer
- Move the original unit, building, path and weapon state out of the clips.
- Mission set-up still draws a few random numbers from Flash (missions 28 and 33). Skirmish does not.
- `friend` in the original code means "the person on this device". Skirmish rules already ask by side, the rest needs the same.
- Add save, restore and a per-turn checksum, then test by replaying recorded matches.
- Choose a network layer. FlashArch may not allow one. The phone's browser version (`V2/mobile/play`) can have one, and on a computer it plays a turn in 0.2 to 1 ms, so replaying several turns within one picture is within reach.
