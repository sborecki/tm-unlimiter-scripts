/*
 * Meant for online play.
 * On anyone typing message "1" on chat a slidy physics model is triggered for everyone for a short period of time.
 * Sliding mechanic is removed once every 1,5 seconds.
 *
 * Prerequesites: -
 *
 * Author: Sebik1992
 * 
 * Used in track: Type 1 to slide (https://tmuf.exchange/trackshow/6909605)
 */

VehicleCarTuning@ tuning;
FuncKeysReal@ defaultSideFrictionKeys;
FuncKeysReal@ slidySideFrictionKeys;

void onStart(TrackManiaRace@ race) {
    VehicleCar@ vehicle = race.getPlayingPlayer().get_vehicleCar();
    VehicleCarTunings@ tunings = vehicle.get_carTunings();
    const VehicleCarTunings@ tuningsModel = vehicle.get_carTuningsModel();
    VehicleCarTuning@ modelTuning = tunings.getTuningFromIndex(tuningsModel.getCurrentTuningIndex());

    @tuning = tunings.getTuningFromIndex(tunings.getCurrentTuningIndex());
    @defaultSideFrictionKeys = getNewFuncKeysMultipliedBy(modelTuning.maxSideFriction, 1);
    @slidySideFrictionKeys = getNewFuncKeysMultipliedBy(defaultSideFrictionKeys, 0.1);
}

void onTick(TrackManiaRace@ race) {
    auto player = race.getPlayingPlayer();
    int raceTime = player.raceTime;
    if (raceTime % 1500 == 1000) {
        console.info("Reset");
        tuning.maxSideFriction = defaultSideFrictionKeys;
    }
}

void onChat(TrackManiaRace@ race, TrackManiaPlayer@ player, const string&in message) {
    if (message == "1") {
        console.info("Slide time!");
        tuning.maxSideFriction = slidySideFrictionKeys;
    }
}

FuncKeysReal@ getNewFuncKeysMultipliedBy(FuncKeysReal@ ref, double factor) {
    FuncKeysReal funcKeys = FuncKeysReal();
    for (uint index = 0; index < ref.getPairCount(); index++) {
        Vec2 pair = ref.getPair(index);
        pair.y = pair.y * factor;
        funcKeys.addPair();
        funcKeys.setPair(index, pair);
    }
    return funcKeys;
}
