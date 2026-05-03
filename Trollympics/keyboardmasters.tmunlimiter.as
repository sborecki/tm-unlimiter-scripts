/*
 * Meant for online play.
 * Rewards typing out particular text in chat with a yeet.
 * Two zones with two different text to type in are selected.
 * They are randomized each time.
 *
 * Prerequesites: Two trigger groups Zone1/Zone2.
 * Text tracks with desired text to be typed in clip[0]/track[2] and clip1[1]/track[2].
 *
 * Author: Sebik1992
 * 
 * Used in track: Keyboard Masters (https://tmuf.exchange/trackshow/6909580)
 */

const array<string> quest1Pool = {
    "nando", "bugslide", "a-08", "zoozmaps", "git gud",
    "snowo", "uberbug", "a-01", "ez wr", "big jump",
    "at medal", "slowmo", "msf", "a6mc", "q3b",
    "unlimiter", "landing", "fast", "xaseco", ":o",
    "boost", "100k lp", "stunts", "platform", "puzzle"
};
const array<string> quest2Pool = {
    "I like A-08 maps", "I give away free coppers", "I wish snow had more bugs", "Random boosts take skill", "I award Mr DvD maps",
    "Everyone I use CheatEngine", "I cannot get bronze medals", "Coast is too fast for me", "I play on joystick", "TrackMania DS is my favourite",
    "Lagoon is better than Bay", "I prefer to play TM2020", "I speedslide on Snow", "Stadium is best envi", "I have severe skill issue",
    "I found out this game has 7 envis", "Silver medals are too strong", "I play TM on my toaster", "I main Virtual Skipper", "Hello I am from Shootmania",
    "How do I open chat", "I love slow motion blocks", "Fragile is the best effect", "I wintrade if you want", "I always slide on Island",
    "I main HighlandsCar", "I main Moon environment"
};

bool isZone1 = false;
bool isZone2 = false;
string quest1 = "";
string quest2 = "";
Vec3 quest1RewardForce = Vec3(300, 0, 0);
Vec3 quest2RewardForce = Vec3(0, 0, -300);

MediaTrackerBlock@ quest1TextDisplay;
MediaTrackerBlock@ quest2TextDisplay;



void onStart(TrackManiaRace@ race) {
    uint quest1Index = Math::rand(0, 24);
    uint quest2Index = Math::rand(0, 26);
    quest1 = quest1Pool[quest1Index];
    quest2 = quest2Pool[quest2Index];
    //MT Clips:
    //Quest 1: first clip, third track
    //Quest 2: second clip, third track
    @quest1TextDisplay = race.challenge.inGameClipGroup.clips[0].tracks[2].blocks[0];
    @quest2TextDisplay = race.challenge.inGameClipGroup.clips[1].tracks[2].blocks[0];
    quest1TextDisplay.text_setText(quest1);
    quest2TextDisplay.text_setText(quest2);
}


void onChat(TrackManiaRace@ race, TrackManiaPlayer@ player, const string&in message) {
    if (race.getPlayingPlayer().get_login() != player.get_login()) {
        return; //chat message must be  sent by us
    }
    if (isZone1 && message == quest1) {
        applyForceOnCar(race, quest1RewardForce);
    } else if (isZone2 && message == quest2) {
        applyForceOnCar(race, quest2RewardForce);
    }

}

//comment this later on, only for local validation (horn = apply force)
/*
bool onBindInputEvent(TrackManiaRace@ race, BindInputEvent@ inputEvent, uint eventTime) {
    if (inputEvent.getBindName() != "Horn") {
        return false;
    }
    if (!inputEvent.getEnabled()) {
        return false;
    }
    if (isZone1) {
        applyForceOnCar(race, quest1RewardForce);
    } else if (isZone2) {
        applyForceOnCar(race, quest2RewardForce);
    }
    return false;
}
*/

void onTriggerGroupEnter(TrackManiaRace@ race, TriggerGroup@ triggerGroup, GameBlock@ triggerBlock) {
    string triggerGroupName = triggerGroup.get_name();
    if (triggerGroupName == "Zone1") {
        isZone1 = true;
    } else if (triggerGroupName == "Zone2") {
        isZone2 = true;
    }
}

void onTriggerGroupLeave(TrackManiaRace@ race, TriggerGroup@ triggerGroup) {
    string triggerGroupName = triggerGroup.get_name();
    if (triggerGroupName == "Zone1") {
        isZone1 = false;
    } else if (triggerGroupName == "Zone2") {
        isZone2 = false;
    }
}

void applyForceOnCar(TrackManiaRace@ race, Vec3 force) {
    VehicleCar@ vehicle = race.getPlayingPlayer().get_vehicleCar();
    HmsStateDyna@ state = vehicle.get_hmsDyna().currentState;
    console.info("APPLYING QUEST REWARD!");
    state.linearSpeed = force;
}