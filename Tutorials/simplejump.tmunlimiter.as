/*
 * Jump script skeleton.
 *
 * Prerequesites: -
 *
 * Author: Sebik1992
 * 
 * Used in track: -
 */


const Vec3 jumpForce = Vec3(0.0f, 30.0f, 0.0f);


bool onBindInputEvent(TrackManiaRace@ race, BindInputEvent@ inputEvent, uint eventTime) {
    if (inputEvent.getBindName() != "Horn") {
        return false;
    }
    if (!inputEvent.getEnabled()) {
        return false;
    }
    jump(race);
    return false;
}

void jump(TrackManiaRace@ race) {
    if (getGroundContacts(race) < 1) { //currently in the air
        return;
    }
    auto hmsDyna = race.getPlayingPlayer().get_vehicleCar().get_hmsDyna();
    hmsDyna.currentState.linearSpeed += jumpForce;
}

int getGroundContacts(TrackManiaRace@ race) {
    auto Player = race.getPlayingPlayer();
    auto vehicleCar = Player.get_vehicleCar();       
    int groundContacts = 0;
    
    // loop over the wheels:
    for (uint i = 0; i < vehicleCar.getWheelCount(); i++)
    {
        auto wheel = vehicleCar.getWheel(i).realTimeState.hasGroundContact;
        if (wheel)
            groundContacts++;
    }
    return groundContacts;
}
