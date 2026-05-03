/*
 * Attach this to ring placements, it is responsible to adding to a score when entering these zones!
 * It tracks rings (trigger group enters) and auto-finishes at 15 rings collected.
 *
 * Prerequesites: MT global clip with text in track[0].
 * Use alongside with fg_ring_core.tmunlimiter.as
 * Use fg_ring_core as a Core script.
 * Use fg_ring_trigger as extra script.
 *
 * Author: Sebik1992
 * 
 * Used in track: Fail Guys: Score Galore (https://tmuf.exchange/trackshow/6840416)
 */

int points = 0;


void onTriggerGroupEnter(TrackManiaRace@ race, TriggerGroup@ triggerGroup, GameBlock@ triggerBlock) {
    points++;
    console.info("points:" + points);
    if (points > 14) {
        triggerFinish(race);
    }
    auto textMediaTrackerBlock = race.challenge.globalClip.tracks[0].blocks[0];
    textMediaTrackerBlock.text_setText("$o" + points + "/15");
}



void triggerFinish(TrackManiaRace@ race) {
    GameBlock@ finishBlock = findFinishBlock(race.challenge.blocks);
    if (finishBlock != null) {
        race.getPlayingPlayer().triggerWaypointBlock(finishBlock);
    }

}

GameBlock@ findFinishBlock(const array<GameBlock@ const>& blocks) {
    for (uint i = 0; i < blocks.length; i++) {
        GameBlock@ block = blocks[i];
        if (block.waypointType == WaypointType::Finish) {
            return block;
        }
    }
    return null;
}
