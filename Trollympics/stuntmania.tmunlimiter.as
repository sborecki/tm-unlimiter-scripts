/*
 * Utilizes stunt mechanic in race mode.
 * This script caps maximum speed at (300+stunt_score).
 *
 * Prerequesites: MT global clip with three text tracks ([0],[1],[2]).
 *
 * Author: Sebik1992
 * 
 * Used in track: Stunts jumpscare (https://tmuf.exchange/trackshow/6909590)
 */

uint score = 0;
int lastStuntScore = 0;
uint maxSpeed = 300;

VehicleCarTuning@ tuning;
MediaTrackerBlock@ mtScoreText;
MediaTrackerBlock@ mtLastStuntText;
MediaTrackerBlock@ mtMaxSpeedText;

void onStart(TrackManiaRace@ race) {
    VehicleCar@ vehicle = race.getPlayingPlayer().get_vehicleCar();
    VehicleCarTunings@ tunings = vehicle.get_carTunings();
    @tuning = tunings.getTuningFromIndex(tunings.getCurrentTuningIndex());
    tuning.maxSpeed = maxSpeed / 3.6f;

    @mtScoreText = race.challenge.globalClip.tracks[0].blocks[0];
    @mtLastStuntText = race.challenge.globalClip.tracks[1].blocks[0];
    @mtMaxSpeedText = race.challenge.globalClip.tracks[2].blocks[0];

    updateText();
    forceGlobalClip(race);
}

void onTick(TrackManiaRace@ race) {
    TrackManiaLocalPlayer@ player = race.getPlayingPlayer();
    uint stuntScore = player.stuntsScore;
    if (stuntScore != score) {
        lastStuntScore = stuntScore - score;
        score = stuntScore;
        maxSpeed = 300 + score;
        tuning.maxSpeed = maxSpeed / 3.6f;
        updateText();
    }
}

void updateText() {
    mtScoreText.text_setText("$s" + score);
    mtMaxSpeedText.text_setText("$s" + maxSpeed);
    if (lastStuntScore >= 0) {
        mtLastStuntText.text_setText("$s$0f0+" + lastStuntScore);
    } else {
        mtLastStuntText.text_setText("$s$f00" + lastStuntScore);
    }
}

void forceGlobalClip(TrackManiaRace@ race) {
    // in case somebody joins mid-round, we need to force a clip again
    MediaTrackerClip@ clip = race.challenge.globalClip;
    MediaTrackerClipPlayer@ playerMT = race.globalClipPlayer;
    playerMT.play(clip);
}
