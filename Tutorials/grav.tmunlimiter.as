/*
 * Flips gravity around on horn press.
 *
 * Prerequesites: -
 *
 * Author: Sebik1992
 * 
 * Used in track: -
 */

bool isGravityDown = true;
Vec3 gravityDownVector = Vec3(0, -10, 0);
Vec3 gravityUpVector = Vec3(0, 10, 0);

bool onBindInputEvent(
    TrackManiaRace@ race,
    BindInputEvent@ inputEvent,
    uint eventTime) {

        if(inputEvent.getBindName() != "Horn") {
            return false;
        }
        if(!inputEvent.getEnabled()) {
            return false;
        }
        //here is the logic that triggers on pressing horn
        isGravityDown = !isGravityDown;
        if (isGravityDown) {
            race.setGravityForce(gravityDownVector);
        } else {
            race.setGravityForce(gravityUpVector);
        }

    return false; 
}