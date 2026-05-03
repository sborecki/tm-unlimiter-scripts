/*
 * Why's this dealer taking the piss?
 * I've been standing here for thirty mins
 * Why's this dealer taking the piss?
 * I've been standing here, I need my things
 *
 * Prerequesites: enjoyment for bumping Yarises
 *
 * Author: Sebik1992
 * 
 * Used in track: -
 */

VehicleCarTuning@ tuning;

void onTick(TrackManiaRace@ race) {
    TrackManiaLocalPlayer@ player = race.getPlayingPlayer();
    float raceTime = (player.raceTime % 1000);
    float phase = raceTime / 1000;
    player.scaleVehicle(getScale(phase));
}

Vec3 getScale(float phase) {
    float angularFreqPhase = phase * 2 * Math::PI;
    float scaleDelta = Math::pow(Math::sin(angularFreqPhase), 4);
    float scaleY = 1.0f + 0.3f * scaleDelta;
    float scaleXZ = 1.0f - 0.2f * scaleDelta;
    return Vec3(scaleXZ, scaleY, scaleXZ);
}