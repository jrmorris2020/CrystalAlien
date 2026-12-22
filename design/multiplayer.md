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

## Still to do before multiplayer
- Move the original unit, building, path and weapon state out of the clips.
- Replace the original random calls that affect the rules.
- Add save, restore and a per-turn checksum, then test by replaying recorded matches.
- Choose a network layer. FlashArch may not allow one, so mobile could need a different player.
