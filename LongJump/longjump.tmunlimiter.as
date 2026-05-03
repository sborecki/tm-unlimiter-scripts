/*
 * Script allows for long jump gamemode to be played!
 * On contact with free wheeling zone car distance is starting to get measured.
 * After the car has stopped score is being recorded and optionally sent to a server-side via sendTunnelMessage().
 * Pair up with server-side plugin to capture the result and create a scoring list.
 *
 * Prerequesites: Track must contain a free wheeling block.
 * Track still must get validated in race mode.
 * Make sure to avoid falling into the void (infinite distance scores).
 *
 * Author: Sebik1992
 * 
 * Used in track: Longjump tour (https://tmuf.exchange/trackpackshow/6818466)
 */

bool isJumping = false;
bool isJumpDone = false;
Vec3 jumpingPadLoc = Vec3(0, 0, 0);
int distance = 0;
int maxDistance = 0;
int ticksToBeatScore = 0;
MediaTrackerBlock@ textMediaBlock;

void onStart(TrackManiaRace@ race) {
    @textMediaBlock = race.challenge.globalClip.tracks[0].blocks[0];
    textMediaBlock.text_setText("$sGo to jumping pad and make a jump");
}

bool onBindInputEvent(TrackManiaRace@ race, BindInputEvent@ inputEvent, uint eventTime) {
    if (inputEvent.getBindName() == "Respawn" || inputEvent.getBindName() == "Give up") {
        if (inputEvent.getEnabled()) {
            isJumpDone = true;
            isJumping = false;
            textMediaBlock.reset();
            sendResultToServer(race, 0);
        }
    }
    return false;
}

void onTick(TrackManiaRace@ race) {
    if (isJumpDone) {
        return;
    }

    VehicleCar@ vehicle = race.getPlayingPlayer().vehicleCar;

    if (!vehicle.isFreeWheeling) {
        return;
    }

    if (!isJumping) {
        if (vehicle.syncVehicleState.hasAnyContact) {
            textMediaBlock.text_setText("$sMake a jump");
            return;
        }

        isJumping = true;
        jumpingPadLoc = vehicle.hmsDyna.currentState.location;
    }

    distance = int(Math::floor(jumpingPadLoc.distance(vehicle.hmsDyna.currentState.location)));
    console.info("distance: " + distance);

    if (distance > maxDistance) {
        ticksToBeatScore = 0;
        maxDistance = distance;
        textMediaBlock.text_setText("$sJump: " + maxDistance + "m");
    }
    ticksToBeatScore++;
    if (ticksToBeatScore == 20) {
        textMediaBlock.text_setText(textMediaBlock.text_getText() + ".");
    }
    if (ticksToBeatScore == 40) {
        textMediaBlock.text_setText(textMediaBlock.text_getText() + ".");
    }
    if (ticksToBeatScore == 60) {
        textMediaBlock.text_setText(textMediaBlock.text_getText() + ".");
    }
    if (ticksToBeatScore == 100) {
        isJumping = false;
        isJumpDone = true;
        textMediaBlock.text_setText("$s$fa0Final Jump: " + maxDistance + "m!");
        sendResultToServer(race, maxDistance);
    }
}

void sendResultToServer(TrackManiaRace@ race, int distance) {
    console.info("Sending score: " + distance);
    if (race.isNetworkRace()) {
        TrackManiaRaceNet@ raceNet = race.getNetworkRace();
        WritableStream msg;
        msg.writeInt8(100);
        msg.writeInt32(distance);
        console.info("Sending score to server");
        raceNet.sendTunnelMessage(msg);
    }
}