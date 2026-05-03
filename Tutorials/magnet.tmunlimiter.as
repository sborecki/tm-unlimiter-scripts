/*
 * Very strong persistent magnet effect that will stick to whatever you are driving on.
 * Can be localized to specific location with changing method to onTriggerGroupInside() and linking to specific trigger group.
 *
 * Prerequesites: -
 *
 * Author: Sebik1992
 * 
 * Used in track: -
 */

void onTick(TrackManiaRace@ race)
{
    auto player = race.getPlayingPlayer();
    Vec3 gravityForce;
    Mat3 matrix;

    matrix.set( player.get_vehicleCar().get_hmsDyna().currentState.rotation );
    gravityForce.x = -100 * matrix.x.y;
    gravityForce.y = -100 * matrix.y.y;
    gravityForce.z = -100 * matrix.z.y;

    race.setGravityForce( gravityForce );
}