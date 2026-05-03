/*
 * Forces playing a MediaTracker clip on entering trigger group as-if entered starter zone in the MT editor.
 * Can be modified to be used in any other circumstance.
 *
 * Prerequesites: At least one in-game clip.
 *
 * Author: Sebik1992
 * 
 * Used in track: -
 */

void onTriggerGroupEnter(TrackManiaRace@ race, TriggerGroup@ triggerGroup, GameBlock@ triggerBlock) {
    MediaTrackerClip@ clip = race.challenge.inGameClipGroup.clips[0];
    MediaTrackerClipPlayer@ playerMT = race.inGameClipPlayer;
    playerMT.play(clip);
}