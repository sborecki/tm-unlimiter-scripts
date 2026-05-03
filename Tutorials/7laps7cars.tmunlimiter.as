/*
 * Script to switch car per lap (deterministic order)
 *
 * Prerequesites: enable all 7 cars in track settings
 *
 * Author: Sebik1992
 * 
 * Used in track: -
 */

void onStart(TrackManiaRace@ race) {
    TrackManiaLocalPlayer@ player = race.getPlayingPlayer();
    player.transform(getCar(0);
}

void onLap(TrackManiaRace@ race, GameBlock@ finishBlock) {
    TrackManiaLocalPlayer@ player = race.getPlayingPlayer();
    player.transform(getCar(player.curLap + 1));
}

const string getCar(int lapNo) {
    int lap = lapNo % 7;
    switch (lap) {
    case 0:
        return "American";
    case 1:
        return "SnowCar";
    case 2:
        return "Rally";
    case 3:
        return "CoastCar";
    case 4:
        return "SportCar";
    case 5:
        return "BayCar";
    case 6:
    default:
        return "StadiumCar";
    }
}