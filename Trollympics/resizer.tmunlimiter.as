/*
 * Upscales/downscales car model on a timer.
 *
 * Prerequesites: -
 *
 * Author: Sebik1992
 * 
 * Used in track: Thicc boi time (https://tmuf.exchange/trackshow/6909600)
 */

VehicleCarTuning@ tuning;

void onTick(TrackManiaRace@ race) {
    TrackManiaLocalPlayer@ player = race.getPlayingPlayer();
    float raceTimeMs = (player.raceTime % 4000) - 2000;
    float phase = raceTimeMs / 2000;
    player.scaleVehicle(getScale(phase));
}

Vec3 getScale(float phase) {
    float size = 0.5 + (Math::abs(phase));
    return Vec3(size, size, size);
}

