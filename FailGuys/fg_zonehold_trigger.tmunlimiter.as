/*
 * Attach this to scoring zone. This script will increase score as long as player is inside the zone trigger.
 * It tracks time spent in zone and auto-finishes after reaching 20 seconds inside the zone.
 *
 * Prerequesites: MT global clip with text in track[0].
 * Use alongside with fg_zonehold_core.tmunlimiter.as
 * Use fg_zonehold_core as a Core script.
 * Use fg_zonehold_trigger as extra script.
 *
 * Author: Sebik1992
 * 
 * Used in track: Fail Guys: Goldilock Zone (https://tmuf.exchange/trackshow/6840428)
 */

int points = 0;


void onTriggerGroupInside(TrackManiaRace@ race, TriggerGroup@ triggerGroup, GameBlock@ triggerBlock) {
    points++;
    console.info("points:" + points);
    if (points > 2000) {
        triggerFinish(race);
    }
    auto textMediaTrackerBlock = race.challenge.globalClip.tracks[0].blocks[0];
    textMediaTrackerBlock.text_setText("$o" + Math::floor(points/20) + "%");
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
