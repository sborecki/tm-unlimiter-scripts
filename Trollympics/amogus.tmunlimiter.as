/*
 * Randomize 1 out of 3 open gates for two sets of gates. Each gate is simply a dyanmic solid block.
 * Locked gate is raised as player approaches its location.
 * For this use case an Amoung Us impostor models were used, giving an impression of impostors coming out of a vent.
 *
 * Prerequesites: Dynamic block groups "gate1"/"gate2", each of 3 blocks.
 *
 * Author: Sebik1992
 * 
 * Used in track: Amogus (https://tmuf.exchange/trackshow/6909548)
 */

array<GameBlock@> dynamicBlocksPoll = {};

void onStart(TrackManiaRace@ race) {
    iterateOverBlocks(race, race.challenge.blocks);
}

void iterateOverBlocks(TrackManiaRace@ race, const array<GameBlock@ const>& blocks) {
    uint row1 = Math::rand(1, 3);
    uint row2 = Math::rand(1, 3);
    console.info("Gates:" + row1 + row2);
    uint row1i = 0;
    uint row2i = 0;

    GameChallenge@ challenge = race.challenge;
    auto gate1 = challenge.getBlockGroup("gate1");
    auto gate2 = challenge.getBlockGroup("gate2");

    for (uint index = 0; index < blocks.length; index++) {
        GameBlock@ block = blocks[index];
        auto blockSettings = block.get_blockSettings();
        if (blockSettings == null) {
            continue;
        }
        checkForGate(block, blockSettings, gate1, row1i, row1);
        checkForGate(block, blockSettings, gate2, row2i, row2);
    }
}

void checkForGate(GameBlock@& block, const BlockSettings@const& blockSettings, const BlockGroup@const& gateGroup, uint& iterator, uint rand) {
    if (blockSettings.isInBlockGroup(gateGroup)) {
        //console.info("Block detected group=" + gateGroup.get_name() + " pos=(" + block.coord.x + ", " + block.coord.y + ", " + block.coord.z + ")");
        iterator++;
        if (iterator == rand) {
            //console.info("deleting gate");
            block.getBlockState().setFlags(FlagOption::Enable, FlagOption::Enable);
        } else {
            block.getBlockState().setFlags(FlagOption::Disable, FlagOption::Disable);
            dynamicBlocksPoll.add(block);
        }
    }
}

void onTick(TrackManiaRace@ race)
{
    TrackManiaLocalPlayer@ player = race.getPlayingPlayer();
    Vec3 currentLoc = getPlayerLoc(player);
    for (uint index = 0; index < dynamicBlocksPoll.length; index++) {
        GameBlock@ block = dynamicBlocksPoll[index];
        //1 Get distance
        Vec3 blockLoc = Vec3(block.coord.x * 32, block.coord.y * 8, block.coord.z * 32);
        Vec3 blockCenterLoc = Vec3(blockLoc.x + 16, blockLoc.y, blockLoc.z + 16);
        float distance = Math::floor(currentLoc.distance(blockCenterLoc));
        //console.info("distance: " + distance);
        //2 Clamp distance
        distance = Math::clamp(distance, 8, 32) - 32; //from -24 to 0
        distance = Math::abs(distance) - 27; //revert and set to -3 to -27
        //3 Move block
        Vec3 yOffset = Vec3(0, distance, 0);
        block.getBlockState().setPosition(blockLoc + yOffset);
    }

}

Vec3 getPlayerLoc(TrackManiaLocalPlayer@ player) {
    return player.vehicleCar.hmsDyna.currentState.location;
}

