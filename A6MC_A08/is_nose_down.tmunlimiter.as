/*
 * Checks the direction the nose is pointing to. Accepts 180 angle when pointed down.
 *
 * Prerequesites: Must be inserted into an actual clip group that triggers something as an condition value.
 *
 * Author: Sebik1992
 * 
 * Used in track: A6MC, but chat tells me what to do... again (https://tmuf.exchange/trackshow/7139572)
 */

bool onTriggerGroupCondition(TrackManiaRace@ race, TriggerGroup@ triggerGroup, GameBlock@ triggerBlock) {
    auto hmsDyna = race.getPlayingPlayer().get_vehicleCar().get_hmsDyna();
    float yaw, pitch, roll;
    hmsDyna.currentState.rotation.getYawPitchRoll(yaw, pitch, roll);
    //console.info("Yaw: " + yaw + " / Pitch: " + pitch + " / Roll: " + roll);
    return (pitch > 0); // if negative then nose pointed up
}