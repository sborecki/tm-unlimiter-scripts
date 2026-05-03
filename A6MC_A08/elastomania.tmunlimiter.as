/*
 * Script that forces car to always be positioned in a 2D plane (x=16).
 * Useful for 2D-like game experience. Car cannot yaw or roll.
 *
 * Prerequesites: -
 *
 * Author: Sebik1992
 * 
 * Used in track: ElastO8Mania (https://tmuf.exchange/trackshow/7132100)
 */

void onTick(TrackManiaRace@ race) {
    float yaw, pitch, roll;
    auto player = race.getPlayingPlayer();
    auto vehicleCar = player.get_vehicleCar();
    auto hmsDyna = vehicleCar.get_hmsDyna();
    auto state = hmsDyna.currentState;
    state.location.x = 16;
    state.rotation.getYawPitchRoll(yaw, pitch, roll);
    state.rotation.setYawPitchRoll(0, pitch, 0);
}