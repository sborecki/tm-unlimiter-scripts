/*
 * Prints out car's current RPM. Useful for testing/debug.
 *
 * Prerequesites: -
 *
 * Author: Sebik1992
 * 
 * Used in track: -
 */

VehicleCarTuning@ tuning;

void onStart(TrackManiaRace@ race) {
    VehicleCar@ vehicle = race.getPlayingPlayer().get_vehicleCar();
    vehicle.carEngine.curRPM;
    VehicleCarTunings@ tunings = vehicle.get_carTunings();
    const VehicleCarTunings@ tuningsModel = vehicle.get_carTuningsModel();
    @tuning = tunings.getTuningFromIndex(tunings.getCurrentTuningIndex());
}

void onTick(TrackManiaRace@ race) {
    VehicleCar@ vehicle = race.getPlayingPlayer().get_vehicleCar();
    float rpm = vehicle.carEngine.curRPM;
    console.info("RPM: "+ rpm);
}
