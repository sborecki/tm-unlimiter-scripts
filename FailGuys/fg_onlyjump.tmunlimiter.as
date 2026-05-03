/*
 * Provide jumping (via extending suspension) on pressing horn button.
 * No extra functionality. Refer to other scripts for logic built on top of it.
 * Since this script was written, jump function has been streamlined, check: Tutorials/simplejumping.tmunlimtier.as
 *
 * Prerequesites: -
 *
 * Author: Sebik1992
 * 
 * Used in track: Fail Guys (https://tmuf.exchange/trackpackshow/6840443)
 */

bool inputDown = false;
int jumpTime = 0;
bool jumping = false;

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

void onTick(TrackManiaRace@ race)
{
    auto player = race.getPlayingPlayer();
    auto vehicleCar = player.get_vehicleCar();
    auto tunings = vehicleCar.get_carTunings();
    auto tuning = tunings.getTuningFromIndex(tunings.getCurrentTuningIndex());
    
    if (jumpTime > 0) {
        jumpTime -= 1;
    }

    if (jumpTime == 0 && jumping) {
        tuning.absorbingValRest = 0.2;
        jumping = false;
    }

    if (inputDown && !jumping && getGroundContacts(race) > 1) {
        tuning.absorbingValRest = 3.5;
        jumpTime = 10;
        console.info("Jumping");
        jumping = true;
    }
}

bool onBindInputEvent(TrackManiaRace@ race, BindInputEvent@ inputEvent, uint eventTime) {
    if (inputEvent.getBindName() == "Horn") {
        inputDown = inputEvent.getEnabled();
    }
    return false;
}
