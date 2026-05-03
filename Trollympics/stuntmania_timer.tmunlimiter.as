/*
 * Utilizes stunt mechanic in race mode.
 * This script continously decreases score that can be increased with stunts.
 *
 * Prerequesites: MT global clip with three text tracks ([0],[1]).
 *
 * Author: Sebik1992
 * 
 * Used in track: -
 */


MediaTrackerBlock@ mtScoreText;
MediaTrackerBlock@ mtTimerText;

void onStart(TrackManiaRace@ race) {
    @mtScoreText = race.challenge.globalClip.tracks[0].blocks[0];
    @mtTimerText = race.challenge.globalClip.tracks[1].blocks[0];
    forceGlobalClip(race);
}

void onTick(TrackManiaRace@ race) {
    TrackManiaLocalPlayer@ player = race.getPlayingPlayer();
    uint stuntScore = player.stuntsScore;
    uint raceTimeMs = player.raceTime;
    mtScoreText.text_setText("$s" + (500 + stuntScore - (raceTimeMs/200)));
    mtTimerText.text_setText("$s" + stuntScore);
}

void forceGlobalClip(TrackManiaRace@ race) {
    // in case somebody joins mid-round, we need to force a clip again
    MediaTrackerClip@ clip = race.challenge.globalClip;
    MediaTrackerClipPlayer@ playerMT = race.globalClipPlayer;
    playerMT.play(clip);
}
