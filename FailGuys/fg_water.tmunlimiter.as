/*
 * Provide jumping (via extending suspension) on pressing horn button.
 * Forces player respawn on hitting the water block (this block can be dynamic and eg. raise up).
 * Since this script was written, jump function has been streamlined, check: Tutorials/simplejumping.tmunlimtier.as
 *
 * Prerequesites: Dynamic water block should be bound to the local timer and not server timer in track settings.
 *
 * Author: Sebik1992
 * 
 * Used in track: Fail Guys: Hydroboys Climb (https://tmuf.exchange/trackshow/6840605)
 */

bool inputDown = false;
int jumpTime = 0;
bool jumping = false;
string waterBlockName = "StadiumWater";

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

bool onVehicleCollision(TrackManiaRace@ race, PhysicalContact@ physicalContact) {
    TrackManiaLocalPlayer@ player = race.getPlayingPlayer();
    TrackManiaPlayer::RaceState raceState = player.raceState;
    if (raceState != TrackManiaPlayer::RaceState::Running) {
        // this ensures that if the block catches the player in countdown or waiting period
        // it gives fair chance and does not auto-eliminate the player
        return false; 
    }
    GameBlock@ block = physicalContact.getBlock();
    string blockName = block.get_id();
    if (waterBlockName != blockName) {
        return false;
    }
    console.info("Player drowned!");
    player.giveUp();
    return false;
}
