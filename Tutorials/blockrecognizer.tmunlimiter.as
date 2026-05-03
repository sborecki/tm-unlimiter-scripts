/*
 * Helper script to print out block name car collides with.
 * Useful for debug session.
 *
 * Prerequesites: -
 *
 * Author: Sebik1992
 * 
 * Used in track: -
 */

bool onVehicleCollision(TrackManiaRace@ race, PhysicalContact@ physicalContact) {
    GameBlock@ block = physicalContact.getBlock();
    string blockName = block.get_id();
    console.info(blockName);
    return false;
}
