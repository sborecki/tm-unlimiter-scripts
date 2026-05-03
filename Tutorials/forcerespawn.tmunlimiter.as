/*
 * Small script forcing car to respawn from last checkpoint or to start.
 * Used to block paths or restart some track sequence.
 *
 * Prerequesites: Trigger group blocks that this script will be linked to.
 *
 * Author: Sebik1992
 * 
 * Used in track: -
 */

void onTriggerGroupEnter(TrackManiaRace@ race, TriggerGroup@ triggerGroup, GameBlock@ triggerBlock) {
    race.getPlayingPlayer().respawn();
}
