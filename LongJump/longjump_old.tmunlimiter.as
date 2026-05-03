/*
 * Older version of longjump gamemode. Please check longjump.tmunlimiter.as for current one.
 * This one instead of checking free wheeling effect just checks if you are in contact with free wheeling block.
 * This can lead to cheating, by touching block geomerty, but not a engine cutoff surface.
 *
 * Prerequesites: Track must contain a free wheeling block.
 * Track still must get validated in race mode.
 * Make sure to avoid falling into the void (infinite distance scores).
 *
 * Author: Sebik1992
 * 
 * Used in track: -
 */

bool isJumping = false;
bool isJumpDone = false;
Vec3 jumpingPadLoc = Vec3(0,0,0);
int distance = 0;
int maxDistance = 0;
int ticksToBeatScore = 0;
MediaTrackerBlock@ textMediaBlock;
string mediaTrackerText = "";
array<string> freeWheelingBlocks = array<string>();

void onStart(TrackManiaRace@ race) {
	@textMediaBlock = race.challenge.globalClip.tracks[0].blocks[0];
	isJumping = false;
    textMediaBlock.text_setText("$sGo to jumping pad");
    freeWheelingBlocks.add("RallyFreeWheeling");
    freeWheelingBlocks.add("SpeedFreeWheeling");
    freeWheelingBlocks.add("AlpineFreeWheeling");
    freeWheelingBlocks.add("StadiumRoadMainFW");
}

bool onBindInputEvent(TrackManiaRace@ race, BindInputEvent@ inputEvent, uint eventTime) {
    if (inputEvent.getBindName() == "Respawn" || inputEvent.getBindName() == "Give up") {
        if (inputEvent.getEnabled()) {
            sendResultToServer(race, 0);
        }
    }
    return false;
}

bool onVehicleCollision(TrackManiaRace@ race, PhysicalContact@ physicalContact) {
	if (!isJumping && !isJumpDone) {   
        if (physicalContact.getContactObjectType() == PhysicalContact::ContactObjectType::Block) {
            GameBlock@ block = physicalContact.getBlock();
            if (freeWheelingBlocks.find(block.get_id()) != -1) {
                TrackManiaLocalPlayer@ player = race.getPlayingPlayer();
                jumpingPadLoc = getPlayerLoc(player);
                isJumping = true;
            }
        }
    }
    return false;
}

void onTick(TrackManiaRace@ race) {
    if (isJumping && !isJumpDone) {
        TrackManiaLocalPlayer@ player = race.getPlayingPlayer();
        Vec3 currentLoc = getPlayerLoc(player);
        distance = Math::floor(jumpingPadLoc.distance(currentLoc));  
        console.info("distance: " + distance);
        if (distance > maxDistance) {
            ticksToBeatScore = 0;
            maxDistance = distance;
            mediaTrackerText = "$sJump: " + maxDistance + "m";
        }
        ticksToBeatScore++;
        if (ticksToBeatScore == 20) {
            mediaTrackerText += ".";
        }
        if (ticksToBeatScore == 40) {
            mediaTrackerText += ".";
        }
        if (ticksToBeatScore == 60) {
            mediaTrackerText += ".";
        }
        if (ticksToBeatScore == 100) {
            isJumping = false;
            isJumpDone = true;
            mediaTrackerText = "$s$fa0Final Jump: " + maxDistance + "m!";
            sendResultToServer(race, maxDistance);
        }
        textMediaBlock.text_setText(mediaTrackerText);
    }
}

bool setMediaTrackerText(TrackManiaRace@ race, int clipIndex, int blockIndex, const string &in text, MediaTrackerClipPlayer@ clip_player) {
    auto mtctracks = clip_player.clip.tracks;
    auto block = mtctracks[clipIndex].blocks[blockIndex];
    if (block.isVisible()) {
        block.text_setText(text);
        return true;
    } 
    return false;
}

Vec3 getPlayerLoc(TrackManiaLocalPlayer@ player) {
    return player.vehicleCar.hmsDyna.currentState.location;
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
        msg.reset();
    }
}
