/*
 * Meant for online play.
 * On anyone typing message from "1" to "5" on chat a different gravity value is selected for everyone.
 * Gravity value can be overriden by anyone.
 *
 * Prerequesites: -
 *
 * Author: Sebik1992
 * 
 * Used in track: Unbindall (https://tmuf.exchange/trackshow/6909610)
 */

bool invertedSteering = true;
bool investedAccel = false;

void onStart(TrackManiaRace@ race) {

}

void onVehicleInputEvent(TrackManiaRace@ race, VehicleInputEvent@ inputEvent, uint eventTime) {
    if (invertedSteering) {
        if (inputEvent.getInputType() == VehicleInputEvent::InputType::Steer) {
            inputEvent.setAnalog(-inputEvent.getAnalog());
        } else if (inputEvent.getInputType() == VehicleInputEvent::InputType::Left && inputEvent.getEnabled()) {
            inputEvent.
        }
    } 
}

void onTriggerGroupEnter(TrackManiaRace@ race, TriggerGroup@ triggerGroup, GameBlock@ triggerBlock) {
    string triggerGroupName = triggerGroup.get_name();
    if (triggerGroupName == "InvertSteering") {
        invertedSteering = false;
        investedAccel = false;
    } else if (triggerGroupName == "InvertSteering") {
        invertedSteering = !invertedSteering;
    } else if (triggerGroupName == "InvertAccel") {
        investedAccel = !investedAccel;
    }
}


void setConst(float& target, float value) {
    target = value;
}

void onTick(TrackManiaRace@ race) {
    auto vehicle = race.getPlayingPlayer().vehicleCar;

    float gas = vehicle.inputGas;
    setConst(vehicle.inputGas, vehicle.inputBrake);
    setConst(vehicle.inputBrake, gas);
    setConst(vehicle.inputSteer, -vehicle.inputSteer);
}