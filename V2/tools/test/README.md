# Testing the phone version

Build a test copy first; it has the hooks from `V2/mobile/src/hooks.as`:

    FFDEC=/path/to/ffdec-cli.jar python3 V2/mobile/src/build.py /tmp/t/test.swf
    python3 V2/mobile/src/web.py /tmp/t/test.swf /tmp/t      # game.bin, fine.bin and retro.bin of the test copy
    python3 V2/tools/test/gen.py                              # the rules for the simulator, into /tmp/sim
    cd V2/tools/test && npm install && npx playwright install webkit

| Tool | What it answers |
|---|---|
| `sim.js` | Plays the game's own rules without drawing, a hundred times faster than real time |
| `mix.js "name" "ccXU.UF.cost=1100" 10` | How matches between two equal commanders go, with a change to the numbers: length, winners, what gets built, what does the damage |
| `worth.js /tmp/sim 8 "ccXU.UG={max:2,cost:900};"` | What does every fighting unit give back for a dollar, how many are lost and how soon? |
| `ladder.js 5` | Does a higher skill still beat a lower one? A folder behind the number tests other rules |
| `missions.js /tmp/before /tmp/sim 2500 missions` | Are the story missions still the same, turn by turn? Make `/tmp/before` with `gen.py` from the older sources |
| `course.js /tmp/sim out.json 20 1` | How long matches last, who leads at which minute and still wins, and how many traps catch something. `course.js show a.json b.json` compares |
| `traps.js /tmp/sim` | Do the bear trap, the soft fog and the satellite's pulse keep to their rules? |
| `rules.js /tmp/sim` | Do buildings hide in the dim fog, does whoever fires show, do towers, headquarters, build speed and pulses keep to their rules? |
| `browser.js /tmp/t match.js` | Does the browser version give the same match as the simulator? |
| `pictures.js /tmp/t` | Does the IMAGES button bring all three sets, also after a reload, without a connection, with a missing file and during a match? `pc` behind it with a folder of the desktop's test copy tests that page |
| `browser.js /tmp/t shown.js` | Is everything in the battle also on the screen, and nothing else? |
| `browser.js /tmp/t mash.js` | Does the debug mode survive random taps? `SEED=3`, `MIS=10` for a mission |
| `ruffle.js /tmp/t/test.swf steps.js` | How does the file for FlashArch do? The same in Ruffle, the player FlashArch is built on. A steps file gets `cc`, `state`, `until`, `tap`, `drag`, `down`, `move`, `up`, `shot`, `w` |
| `browser.js` with your own steps | Drive the page with fingers and take pictures, see the top of the file |

## Looking for cheap ways to win
`tricks/` lets a simulated person play against the computer: a commander at Hard with its building order, building places, army and engineers replaced. It works for both versions. Make the rules first, for example `python3 V2/tools/test/gen.py V1/pc/src /tmp/pc` or `gen.py V2/mobile/src /tmp/phone`.

| Tool | What it answers |
|---|---|
| `tricks/tricks.js` | The tricks found so far, with a line about each |
| `tricks/panel.js /tmp/phone 2 2,3 all` | How often does each trick beat Hard and Lunatic? Two matches for every map and side. Names instead of `all` play only those |
| `tricks/search.js /tmp/phone 10 0,1,2,3 2,3 found.json` | Are there new ones? Ten minutes for each map: orders, places and habits change at random, and what wins stays. `panel.js` also takes the file it writes |
| `tricks/plans.js` | Better plans for the computer, against the same tricks |
| `tricks/lunatic.js /tmp/phone 3 20 found.json` | Better ways to play for a Lunatic that gets nothing for free, here twenty minutes for map 4 (maps count from 0). `check /tmp/phone 60` plays the ways that are in the rules in fresh matches against Hard |
| `tricks/story.js` | What happens in one match, minute by minute |

A way that wins three matches in four of 24 fresh ones, or wins quickly at little cost, needs an answer. Two equal commanders are at one in two.

The phone has iOS 15.6. Playwright 1.22.2 brings the engine of Safari 15.4 (`PW=` in `browser.js`). On Ubuntu 24.04 that engine needs focal's `libicu66`, `libwebp6`, `libffi7`, `libpcre3` and jammy's `libsoup2.4-1` in its `minibrowser-wpe/sys/lib`, and its own `libglib`, `libgobject`, `libgio` and `libgmodule` moved out of the way.
