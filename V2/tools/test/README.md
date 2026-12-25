# Testing the phone version

Build a test copy first; it has the hooks from `V2/mobile/src/hooks.as`:

    FFDEC=/path/to/ffdec-cli.jar python3 V2/mobile/src/build.py /tmp/t/test.swf
    python3 V2/mobile/src/web.py /tmp/t/test.swf /tmp/t      # game.bin and fine.bin of the test copy
    python3 V2/tools/test/gen.py                              # the rules for the simulator, into /tmp/sim
    cd V2/tools/test && npm install && npx playwright install webkit

| Tool | What it answers |
|---|---|
| `sim.js` | Plays the game's own rules without drawing, a hundred times faster than real time |
| `mix.js "name" "ccXU.UF.cost=1100" 10` | How matches between two equal commanders go, with a change to the numbers: length, winners, what gets built, what does the damage |
| `ladder.js 5` | Does a higher skill still beat a lower one? |
| `missions.js /tmp/before /tmp/sim 2500 missions` | Are the story missions still the same, turn by turn? Make `/tmp/before` with `gen.py` from the older sources |
| `browser.js /tmp/t match.js` | Does the browser version give the same match as the simulator? |
| `browser.js /tmp/t shown.js` | Is everything in the battle also on the screen, and nothing else? |
| `browser.js` with your own steps | Drive the page with fingers and take pictures, see the top of the file |

The phone has iOS 15.6. Playwright 1.22.2 brings the engine of Safari 15.4 (`PW=` in `browser.js`). On Ubuntu 24.04 that engine needs focal's `libicu66`, `libwebp6`, `libffi7`, `libpcre3` and jammy's `libsoup2.4-1` in its `minibrowser-wpe/sys/lib`, and its own `libglib`, `libgobject`, `libgio` and `libgmodule` moved out of the way.
