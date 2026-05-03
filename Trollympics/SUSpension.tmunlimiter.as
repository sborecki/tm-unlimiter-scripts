/*
 * Changes suspension height on a timer, giving an impression of broken hydraulic suspension.
 *
 * Prerequesites: -
 *
 * Author: Sebik1992
 * 
 * Used in track: SUSpension (https://tmuf.exchange/trackshow/6909595)
 */

VehicleCarTuning@ tuning;
float defaultAbsorbingValRest;

void onStart(TrackManiaRace@ race) {
    VehicleCar@ vehicle = race.getPlayingPlayer().get_vehicleCar();
    VehicleCarTunings@ tunings = vehicle.get_carTunings();
    @tuning = tunings.getTuningFromIndex(tunings.getCurrentTuningIndex());
    defaultAbsorbingValRest = tuning.absorbingValRest;
}

void onTick(TrackManiaRace@ race) {
    TrackManiaLocalPlayer@ player = race.getPlayingPlayer();
    int raceTime = player.raceTime;
    if (raceTime % 800 == 300) {
        tuning.absorbingValRest = defaultAbsorbingValRest + 2;
    } else if (raceTime % 800 == 0) {
        tuning.absorbingValRest = defaultAbsorbingValRest;
    } 

}
