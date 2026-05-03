/*
 * Upgrade your car parameters throughtout the run!
 * You can choose between max speed / acceleration / handling options.
 *
 * Prerequesites: Trigger groups "Accel"/"Speed"/"Handling" where upgrade gates are.
 * It is adjusted so upgrade gates are each second checkpoint on the track.
 * Global MT clip with text in tracks[0][1][2].
 *
 * Author: Sebik1992
 * 
 * Used in track: The Upgrader (https://tmuf.exchange/trackshow/6951008)
 */

//Credits are a safeguard before re-taking the gate over and over again
//You earn them on passing checkpoints and you need 2 to get new powerup
int credits = 2;

//Starting values of driving parameters, updated throughout the run
float accel = 1.0f;
int speed = 125;
float handling = 1.0f;
float handlingGrip = 1.0f;
float handlingSteer = 1.0f;
float handlingGrav = 1.0f;

FuncKeysReal@ defaultAccelCurve;
float defaultSideFriction1;
float defaultMaxSideFrictionBlendCoef;
float defaultMaxSideFrictionSliding;
float defaultGroundGravity;

VehicleCar@ vehicle;
VehicleCarTuning@ tuning;
MediaTrackerBlock@ mtAccelText;
MediaTrackerBlock@ mtSpeedText;
MediaTrackerBlock@ mtHandlingText;

void onStart(TrackManiaRace@ race) {
    @vehicle = race.getPlayingPlayer().get_vehicleCar();
    VehicleCarTunings@ tunings = vehicle.get_carTunings();
    const VehicleCarTunings@ tuningsModel = vehicle.get_carTuningsModel();
    @tuning = tunings.getTuningFromIndex(tunings.getCurrentTuningIndex());
    VehicleCarTuning@ modelTuning = tunings.getTuningFromIndex(tuningsModel.getCurrentTuningIndex());
    @defaultAccelCurve = getNewFuncKeysMultipliedBy(modelTuning.accelCurve, 1);
    defaultAccelCurve.removePair(8); //remove very slow accel after 800 speed - Stadium-Specific!
    defaultSideFriction1 = modelTuning.sideFriction1;
    defaultMaxSideFrictionBlendCoef = modelTuning.maxSideFrictionBlendCoef;
    defaultMaxSideFrictionSliding = modelTuning.maxSideFrictionSliding;
    defaultGroundGravity = modelTuning.gravityCoef;


    @mtAccelText = race.challenge.globalClip.tracks[0].blocks[0];
    @mtSpeedText = race.challenge.globalClip.tracks[1].blocks[0];
    @mtHandlingText = race.challenge.globalClip.tracks[2].blocks[0];

    forceGlobalClip(race);
    updatePhysics();
}


void onTriggerGroupEnter(TrackManiaRace@ race, TriggerGroup@ triggerGroup, GameBlock@ triggerBlock) {
    string triggerGroupName = triggerGroup.get_name();
    if (credits >= 2) {
        if (triggerGroupName == "Accel") {
            credits -= 2;
            accel += 0.75;
        } else if (triggerGroupName == "Speed") {
            credits -= 2;
            speed += 25;
        } else if (triggerGroupName == "Handling") {
            credits -= 2;
            handling += 0.25;
            handlingGrip += 1.875;
            if (handlingSteer > 0.35){ // until 300%, or it gets uncontrollable
                handlingSteer -= 0.0825;
            }
            handlingGrav += 0.375;
        }
    }
    //always update physics (includes also respawn triggers)
    updatePhysics();
}

void forceGlobalClip(TrackManiaRace@ race) {
    // in case somebody joins mid-round, we need to force a clip again
    MediaTrackerClip@ clip = race.challenge.globalClip;
    MediaTrackerClipPlayer@ playerMT = race.globalClipPlayer;
    playerMT.play(clip);
}

void updateAccel(float val) {
    tuning.accelCurve = getNewFuncKeysMultipliedBy(defaultAccelCurve, val);
    mtAccelText.text_setText(string("$s") + (val * 100) + "%");
}

void updateSpeed(int val) {
    tuning.maxSpeed = val;
    vehicle.maxLinearSpeed = val;
    mtSpeedText.text_setText(string("$s") + (val * 3.6f));
}

void updateHandling(float val) {
    tuning.maxSideFrictionBlendCoef = defaultMaxSideFrictionBlendCoef * handlingGrip;
    tuning.sideFriction1 = defaultSideFriction1 * handlingSteer;
    tuning.maxSideFrictionSliding = defaultMaxSideFrictionSliding * handlingGrip;
    tuning.gravityCoef = defaultGroundGravity * handlingGrav;
    mtHandlingText.text_setText(string("$s") + (val * 100) + "%");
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

void onLap(TrackManiaRace@ race, GameBlock@ finishBlock) {
    credits += 1;
}

void onCheckPoint(TrackManiaRace@ race, GameBlock@ checkPointBlock) {
    credits += 1;
}

void updatePhysics() {
    updateAccel(accel);
    updateSpeed(speed);
    updateHandling(handling);
}