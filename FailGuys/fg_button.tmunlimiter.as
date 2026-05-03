/*
 * Provide jumping (via extending suspension) on pressing horn button.
 * Also selects at random button colour (Blue/Pink/Yellow) and tracks player button presses.
 * At 5th successful button press it auto-triggers finish block.
 * Since this script was written, jump function has been streamlined, check: Tutorials/simplejumping.tmunlimtier.as
 *
 * Prerequesites: Three clip groups "ScoreBlue"/"ScorePink"/"ScoreYellow".
 * Global MT clip with text track[1].
 *
 * Author: Sebik1992
 * 
 * Used in track: Fail Guys: Press'o'matic (https://tmuf.exchange/trackshow/6840435)
 */

bool inputDown = false;
int jumpTime = 0;
bool jumping = false;


int points = 0;
int rand = 0;
MediaTrackerBlock@ scoreMediaTrackerBlock;
MediaTrackerBlock@ nextMediaTrackerBlock;
string targetTriggerGroupName = "";

void onStart(TrackManiaRace@ race) {
    @scoreMediaTrackerBlock = race.challenge.globalClip.tracks[1].blocks[0];
    @nextMediaTrackerBlock = race.challenge.globalClip.tracks[0].blocks[0];
    scoreMediaTrackerBlock.text_setText("$oPoints: 0/5");
    getNextButton(race);
}

void onTriggerGroupEnter(TrackManiaRace@ race, TriggerGroup@ triggerGroup, GameBlock@ triggerBlock) {
    console.info("Entering" + triggerGroup.get_name());
    if (triggerGroup.get_name() == targetTriggerGroupName) {
        score(race);
        getNextButton(race);
    }
}

void score(TrackManiaRace@ race) {
    points++;
    if (points > 4) {
        triggerFinish(race);
    }
    scoreMediaTrackerBlock.text_setText("$oPoints: " + points + "/5");
}

void getNextButton(TrackManiaRace@ race) {
    uint nextRand;
    do {
        nextRand = Math::rand(1, 3);
    } while (rand == nextRand);
    rand = nextRand;
    string nextText = "";
    if (rand == 1) {
        nextText = "$0afBlue";
        targetTriggerGroupName = "ScoreBlue";
    } else if (rand == 2) {
        nextText = "$fbbPink";
        targetTriggerGroupName = "ScorePink";
    } else {
        nextText = "$ff0Yellow";
        targetTriggerGroupName = "ScoreYellow";
    }
    nextMediaTrackerBlock.text_setText("$oNext: " + nextText);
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

void triggerFinish(TrackManiaRace@ race) {
    GameBlock@ finishBlock = findFinishBlock(race.challenge.blocks);
    if (finishBlock != null) {
        race.getPlayingPlayer().triggerWaypointBlock(finishBlock);
    }

}

GameBlock@ findFinishBlock(const array<GameBlock@ const>& blocks) {
    for (uint i = 0; i < blocks.length; i++) {
        GameBlock@ block = blocks[i];
        if (block.waypointType == WaypointType::Finish) {
            return block;
        }
    }
    return null;
}
