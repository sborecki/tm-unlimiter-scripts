/*
 * Teleports car by fixed distance once it hits the trigger.
 * If the track is straight and featureless or repeats itself it should give an impression of continuity.
 * Basically keeping player clueless of driving the same part over and over again.
 * Adjust x/y/z offset to move player in given direction (here given example Stadium block dimensions 32/8/32).
 * Best if used with forced Cam3 (other cameras can give off the rotation "knockback" cue from sudden position change).
 *
 * Prerequesites: Must be linked to a trigger group.
 *
 * Author: Sebik1992
 * 
 * Used in track: The Backrooms (https://tmuf.exchange/trackshow/6951020)
 */

void onTriggerGroupEnter(TrackManiaRace@ race, TriggerGroup@ triggerGroup, GameBlock@ triggerBlock) {
    auto player = race.getPlayingPlayer();
    auto vehicleCar = player.get_vehicleCar();
    auto hmsDyna = vehicleCar.get_hmsDyna();
    auto state = hmsDyna.currentState;
    Vec3 newLoc = Vec3(state.location.x + (0*32), state.location.y + (0*8), state.location.z + (2*32));
    state.location = newLoc;
}
