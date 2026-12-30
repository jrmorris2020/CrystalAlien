// Run once on the display stage, after the game's scripts are ready. The
// separate simulation used for online play never loads this UI extension.
window.Player.installSkirmish = function (r) {
    'use strict';

    const done = r.ccDebriefDone;
    if (typeof done !== 'function') throw new Error('Missing campaign debrief');

    // The standard callback saves the score and disposes of the old level.
    // Capture the side first, then let the original ending play.
    r.ccDebriefDone = function (game) {
        const { level, victory } = game.level;
        done.call(r, game);
        if (!victory || (level !== 10 && level !== 20) || r.panel.state !== 'gameComplete') return;

        const side = r.ccTeam(level);
        const layer = r.ccLayer('campaignEnd', 'cc_dim');
        layer.bg._visible = false; // original PLAY AGAIN stays clickable
        layer.onEnterFrame = function () {
            if (r.panel.state !== 'gameComplete' && r.ccL === layer) r.ccClose();
        };
        r.ccButton(328, 286, 'SKIRMISH', () => {
            if (r.ccL !== layer || r.panel.state !== 'gameComplete') return;
            r.ccClose();
            r.panel.pressAgain();
            r.ccSkScreen(side);
        });
    };
};
