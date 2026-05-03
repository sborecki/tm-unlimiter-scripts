/*
 * Provide jumping (via extending suspension) on pressing horn button.
 * On top of that uses dynamic gates system, where up to 2 gates from a row are opened (removed) each round at random.
 * Since this script was written, jump function has been streamlined, check: Tutorials/simplejumping.tmunlimtier.as
 *
 * Prerequesites: Three block groups "gate1"/"gate2"/"gate3" with 4/5/5 dynamic solid blocks each.
 *
 * Author: Sebik1992
 * 
 * Used in track: Fail Guys: Maze Craze (https://tmuf.exchange/trackshow/6840784)
 */



bool inputDown = false;
int jumpTime = 0;
bool jumping = false;

void onStart(TrackManiaRace@ race) {
    iterateOverBlocks(race, race.challenge.blocks);
}

void iterateOverBlocks(TrackManiaRace@ race, const array<GameBlock@ const>& blocks) {
    uint row1a = Math::rand(1, 4);
    uint row1b = Math::rand(1, 4);
    uint row2a = Math::rand(1, 5);
    uint row2b = Math::rand(1, 5);
    uint row3a = Math::rand(1, 5);
    uint row3b = Math::rand(1, 5);
    console.info("Gates:" + row1a + row1b + row2a + row2b + row3a + row3b);
    uint row1i = 0;
    uint row2i = 0;
    uint row3i = 0;

    GameChallenge@ challenge = race.challenge;
    auto gate1 = challenge.getBlockGroup("gate1");
    auto gate2 = challenge.getBlockGroup("gate2");
    auto gate3 = challenge.getBlockGroup("gate3");

    for (uint index = 0; index < blocks.length; index++) {
        GameBlock@ block = blocks[index];
        auto blockSettings = block.get_blockSettings();
        if (blockSettings == null) {
            continue;
        }
        checkForGate(block, blockSettings, gate1, row1i, row1a, row1b);
        checkForGate(block, blockSettings, gate2, row2i, row2a, row2b);
        checkForGate(block, blockSettings, gate3, row3i, row3a, row3b);
    }
}

void checkForGate(GameBlock@& block, const BlockSettings@const& blockSettings, const BlockGroup@const& gateGroup, uint& iterator, uint firstRand, uint secondRand) {
    if (blockSettings.isInBlockGroup(gateGroup)) {
        //console.info("Block detected group=" + gateGroup.get_name() + " pos=(" + block.coord.x + ", " + block.coord.y + ", " + block.coord.z + ")");
        iterator++;
        if (iterator == firstRand || iterator == secondRand) {
            //console.info("deleting gate");
            block.getBlockState().setFlags(FlagOption::Enable, FlagOption::Enable);
        } else {
            block.getBlockState().setFlags(FlagOption::Disable, FlagOption::Disable);
        }
    }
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
