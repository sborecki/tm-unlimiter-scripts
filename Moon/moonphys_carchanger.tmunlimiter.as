/*
 * Accompanied by MoonCar physics this script gives mid-air reactor-like control.
 * This one additionally accounts for "car switches" and disabled air control, when not a MoonCar.
 * As MoonCar is still basically a modded StadiumCar it gets differentiated by mass parameter.
 *
 * Prerequesites: -
 *
 * Author: Sebik1992
 * 
 * Used in track: TM:Moon Alien Invasion (https://tmuf.exchange/trackshow/6891166)
 */


float interpolatePitchRollFactor = 0.99f;
float yawIntensitySteeringFactor = 0.006f;
float interpolationReactorBoost = 0.99f;

// Script that improves air control. Simillar to micro reactor boost.
// When in air:
// 1) pitch and roll is stabilized
// 2) car can do a limited steering in air
void onTick(TrackManiaRace@ race) {
    auto player = race.getPlayingPlayer();
    auto vehicleCar = player.get_vehicleCar();
	if (isMoonCar(vehicleCar) && !hasGroundContact(vehicleCar)) {
		auto hmsDyna = vehicleCar.get_hmsDyna();
		auto state = hmsDyna.currentState;
		float yaw, pitch, roll;
		state.rotation.getYawPitchRoll(yaw, pitch, roll);
		if (Math::abs(pitch) < 1) { //if car is not turned on it's back then give controls
			auto inputSteer = vehicleCar.inputSteer;
			pitch *= interpolatePitchRollFactor; //0 is target val
			roll *= interpolatePitchRollFactor; //0 is target val
			yaw -= yawIntensitySteeringFactor * inputSteer;
			state.linearSpeed = calculateReactorLinearSpeed(state.linearSpeed, yaw);
			state.rotation.setYawPitchRoll(yaw, pitch, roll);
		}
	}
}

Vec3 calculateReactorLinearSpeed(Vec3 linearSpeed, float yaw) {
	Vec3 newDirection = Vec3(Math::sin(yaw), 0.0f, Math::cos(yaw));
	newDirection = normalize(newDirection);
	Vec3 oldForce = Vec3(linearSpeed.x * interpolationReactorBoost, linearSpeed.y, linearSpeed.z * interpolationReactorBoost);
	Vec3 reactorForce = (newDirection * (1 - interpolationReactorBoost) * linearSpeed.distance(Vec3(0.0f, 0.0f, 0.0f)));
	return oldForce + reactorForce;	
}

bool hasGroundContact(VehicleCar@ vehicleCar) {     
    for (uint i = 0; i < vehicleCar.getWheelCount(); i++)
    {
        if (vehicleCar.getWheel(i).realTimeState.hasGroundContact) {
			return true;
		}
    }
    return false;
}

bool isMoonCar(VehicleCar@ vehicleCar) {
    VehicleCarTunings@ tunings = vehicleCar.get_carTunings();
    auto tuning = tunings.getTuningFromIndex(tunings.getCurrentTuningIndex());
    return tuning.get_mass() == 0.5f;
}

Vec3 normalize(Vec3 vec) {
	float size = vec.distance(Vec3(0.0f, 0.0f, 0.0f));
	return vec/size;
}
