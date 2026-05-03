/*
 * A multi-feature tracks simulating real tyre wear and fuel consumption on a GP track.
 * Contains 3 pit-stop areas that tank fuel and offer different tire compounds (soft offer best traction, hard best durability).
 * A DRS (activated on pressing horn) gives temporary acceleration boost, recharges over time.
 * Car parameters are being controller dynamically and change over time.
 * After tyre wear reach 50% grip parameter continously degrades.
 * Fuel is consumed only on pressing gas. After it depletes car max speed is cut off to 100.
 *
 * Prerequesites: Track must contain three trigger groups "TiresSoft"/"TiresMedium"/"TiresHard".
 * Track must contain a MT global clip with 4-vertice 2D Triangles (tracks[0],[1],[2]), texts (tracks [3],[4],[5],[11]).
 * Values are handpicked for used track specifically. Feel free to adjust.
 *
 * Author: Sebik1992
 * 
 * Used in track: GP Interlagos (https://tmnf.exchange/trackshow/12851169)
 */

Vec3 ZERO = Vec3(0, 0, 0);

//UI Interface elements
double uiMinPos = -0.36;
double uiMaxPos = -0.62;
double uiPosDelta = uiMaxPos - uiMinPos;
MediaTrackerBlock@ mediaTrackerDrsTrianges2D;
MediaTrackerBlock@ mediaTrackerFuelTrianges2D;
MediaTrackerBlock@ mediaTrackerTiresTrianges2D;
MediaTrackerBlock@ mediaTrackerDrsUsageText;
MediaTrackerBlock@ mediaTrackerFuelUsageText;
MediaTrackerBlock@ mediaTrackerTiresUsageText;
MediaTrackerBlock@ mediaTrackerTiresText;

//Car physical behaviour elements
VehicleCarTuning@ tuning;
double maxSpeedOutOfFuel = 27.7;
double maxSideFrictionBlendCoef = 0.018;
double minSideFrictionBlendCoef = 0.002;
double sideFrictionBlendCoefDelta = maxSideFrictionBlendCoef - minSideFrictionBlendCoef;
double maxSideFriction = 55;
double minSideFriction = 10;
double sideFrictionDelta = maxSideFriction - minSideFriction;
FuncKeysReal@ defaultSideFrictionKeys;
FuncKeysReal@ defaultAccelCurve;
FuncKeysReal@ drsAccelCurve;

//AVERAGE usage by Lap
// tires = 3000 units
// fuel = 4500 units

//DURABILITIES
// softs = 10 laps = 30000
// meds = 13 laps = 39000
// hards = 17 laps = 51000
// fuel = 22 laps = 99000

//Car state elements
double drs = 0;
int drsMax = 2500;
int drsMinToActivate = 500;
bool drsInUse = false;

double fuel = 99000;
int fuelMax = 99000;
int fuelTankingRate = 25;

double tires = 0;
int tiresMax = 0;
int softTiresDurability = 30000;
int midTiresDurability = 39000;
int hardTiresDurability = 51000;


void onStart(TrackManiaRace@ race) {
    VehicleCar@ vehicle = race.getPlayingPlayer().get_vehicleCar();
    VehicleCarTunings@ tunings = vehicle.get_carTunings();
    const VehicleCarTunings@ tuningsModel = vehicle.get_carTuningsModel();
    @tuning = tunings.getTuningFromIndex(tunings.getCurrentTuningIndex());
    VehicleCarTuning@ modelTuning = tunings.getTuningFromIndex(tuningsModel.getCurrentTuningIndex());
    @defaultAccelCurve = getNewFuncKeysMultipliedBy(modelTuning.accelCurve, 1);
    @drsAccelCurve = getNewFuncKeysMultipliedBy(modelTuning.accelCurve, 3);
    @defaultSideFrictionKeys = getNewFuncKeysMultipliedBy(modelTuning.maxSideFriction, 1);
    @mediaTrackerDrsTrianges2D = race.challenge.globalClip.tracks[0].blocks[0];
    @mediaTrackerFuelTrianges2D = race.challenge.globalClip.tracks[1].blocks[0];
    @mediaTrackerTiresTrianges2D = race.challenge.globalClip.tracks[2].blocks[0];
    @mediaTrackerDrsUsageText = race.challenge.globalClip.tracks[3].blocks[0];
    @mediaTrackerFuelUsageText = race.challenge.globalClip.tracks[4].blocks[0];
    @mediaTrackerTiresUsageText = race.challenge.globalClip.tracks[5].blocks[0];
    @mediaTrackerTiresText = race.challenge.globalClip.tracks[11].blocks[0];

    forceGlobalClip(race);
    changeTires(tuning, midTiresDurability, "$ee1Mid", 40, 60);
}

void onTick(TrackManiaRace@ race)
{
    HmsStateDyna@ state = race.getPlayingPlayer().get_vehicleCar().hmsDyna.currentState;
    //DRS LOGIC
    if (drsInUse) {
        drs = drs - 8;
        if (drs > 0) {
            tuning.accelCurve = drsAccelCurve;
        } else {
            drsInUse = false;
            drs = 0;
            tuning.accelCurve = defaultAccelCurve;
        }
    } else if (drs < drsMax) {
        drs++;
    }
    double drsPercentage = drs / drsMax;
    setMTIndicator(mediaTrackerDrsTrianges2D, mediaTrackerDrsUsageText, drsPercentage);

    //FUEL LOGIC
    double fuelPercentage = fuel / fuelMax;
    setMTIndicator(mediaTrackerFuelTrianges2D, mediaTrackerFuelUsageText, fuelPercentage);

    //TIRES LOGIC
    if (tires > 0) {
        double consumption = state.angularSpeed.distance(ZERO);
        tires = tires - consumption;
        double tiresPercentage = tires / tiresMax;
        setMTIndicator(mediaTrackerTiresTrianges2D, mediaTrackerTiresUsageText, tiresPercentage);
        if (tiresPercentage < 0.5) {
            double newSideFrictionBlendCoef = minSideFrictionBlendCoef + (tiresPercentage * 2 * sideFrictionBlendCoefDelta);
            double newSideFriction = minSideFriction + (tiresPercentage * 2 * sideFrictionDelta);
            tuning.maxSideFrictionBlendCoef = newSideFrictionBlendCoef;
            tuning.maxSideFriction = getNewFuncKeysMultipliedBy(defaultSideFrictionKeys, (tiresPercentage * 1.8) + 0.2);
        }
    }
}


void onVehicleInputEvent(TrackManiaRace@ race, VehicleInputEvent@ inputEvent, uint eventTime) {
    if ((inputEvent.getInputType() == VehicleInputEvent::InputType::Up && inputEvent.getEnabled())
     || (inputEvent.getInputType() == VehicleInputEvent::InputType::Gas && inputEvent.getAnalog() > 0.5)) {
        VehicleCar@ vehicle = race.getPlayingPlayer().get_vehicleCar();
        float rpm = vehicle.carEngine.curRPM;
        
        //FUEL LOGIC
        if (fuel > 0) {
            double consumption = rpm/10000;
            fuel = fuel - consumption;
            if (fuel <=0) {
                fuel = 0;
                tuning.maxSpeed = maxSpeedOutOfFuel;
            }
        }
    }
}

bool onBindInputEvent(TrackManiaRace@ race, BindInputEvent@ inputEvent, uint eventTime) {
    if (inputEvent.getBindName() != "Horn") {
        return false;
    }
    if (!inputEvent.getEnabled()) {
        return false;
    }
    if (drsInUse || drs < drsMinToActivate) {
        return false;
    }
    drsInUse = true;
    return false;
}


void onTriggerGroupEnter(TrackManiaRace@ race, TriggerGroup@ triggerGroup, GameBlock@ triggerBlock) {
    //VehicleCarTuning@ tuning = tunings.getTuningFromIndex(tunings.getCurrentTuningIndex());
    console.info("Entering" + triggerGroup.get_name());
    string triggerGroupName = triggerGroup.get_name();
    if (triggerGroupName == "TiresSoft") {
        changeTires(tuning, softTiresDurability, "$d33Soft", 30, 90);
    } else if (triggerGroupName == "TiresMedium") {
        changeTires(tuning, midTiresDurability, "$ee1Mid", 40, 60);
    } else if (triggerGroupName == "TiresHard") {
        changeTires(tuning, hardTiresDurability, "$dddHard", 47, 30);
    }
}

// only for Tanking fuel
void onTriggerGroupInside(TrackManiaRace@ race, TriggerGroup@ triggerGroup, GameBlock@ triggerBlock) {
    if (fuel < fuelMax) {
        fuel = fuel + fuelTankingRate;
    }
}

//only for checking fuel
void onTriggerGroupLeave(TrackManiaRace@ race, TriggerGroup@ triggerGroup) {
    if (fuel == 0) {
        tuning.maxSpeed = maxSpeedOutOfFuel;
    }
}

void forceGlobalClip(TrackManiaRace@ race) {
    MediaTrackerClip@ clip = race.challenge.globalClip;
    MediaTrackerClipPlayer@ playerMT = race.globalClipPlayer;
    playerMT.play(clip);
    console.info("Forced GP UI");
}

void changeTires(VehicleCarTuning@ tuning, double durability, string mediaTrackerText, int sideFriction, int brakeMax) {
    tires = durability;
    tiresMax = durability;
    mediaTrackerTiresText.text_setText(mediaTrackerText);
    tuning.sideFriction1 = sideFriction;
    tuning.brakeMax = brakeMax;
    tuning.brakeMaxDynamic = brakeMax/2;
    //reset the values
    tuning.maxSideFrictionBlendCoef = maxSideFrictionBlendCoef;
    tuning.maxSideFriction = defaultSideFrictionKeys;
}

void setMTIndicator(MediaTrackerBlock@ mediaTrackerTriangles2D, MediaTrackerBlock@ mediaTrackerUsageText, double progress) {
    mediaTrackerUsageText.text_setText("" + Math::floor(progress*1000)/10 + "%");
    Vec3 vertex0 = mediaTrackerTriangles2D.triangles_getVertexCoord(0);
    Vec3 vertex3 = mediaTrackerTriangles2D.triangles_getVertexCoord(3);
    vertex0.y = uiMaxPos - (uiPosDelta * progress);
    vertex3.y = uiMaxPos - (uiPosDelta * progress);
    mediaTrackerTriangles2D.triangles_setVertexCoord(0, vertex0);
    mediaTrackerTriangles2D.triangles_setVertexCoord(3, vertex3);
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
