/*
 * Meant for online play.
 * On anyone typing message from "1" to "5" on chat a different gravity value is selected for everyone.
 * Gravity value can be overriden by anyone.
 *
 * Prerequesites: -
 *
 * Author: Sebik1992
 * 
 * Used in track: I love democracy (https://tmuf.exchange/trackshow/6909575)
 */
 
Vec3 gravityVector = Vec3(0, -10, 0);
MediaTrackerBlock@ mtGravText;

void onStart(TrackManiaRace@ race) {
    @mtGravText = race.challenge.globalClip.tracks[0].blocks[0];
    switchGrav(race, 1);
}

void onChat(TrackManiaRace@ race, TrackManiaPlayer@ player, const string&in message) {
    if (message == "1") {
        switchGrav(race, 0.01);
    } else if (message == "2") {
        switchGrav(race, 0.5);
    } else if (message == "3") {
        switchGrav(race, 1);
    } else if (message == "4") {
        switchGrav(race, 5);
    } else if (message == "5") {
        switchGrav(race, 15);
    }
}

void switchGrav(TrackManiaRace@ race, float scalar) {
    race.setGravityForce(gravityVector * scalar);
    mtGravText.text_setText("Grav: " + scalar + " G");
}
