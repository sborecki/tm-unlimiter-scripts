/*
 * Press action keys to bet on your new maximum speed :)
 *
 * Prerequesites: MediaTracker clips from track below.
 *
 * Author: FabiTM
 * 
 * Used in track: Let's go gambling (https://tmuf.exchange/trackshow/6909652)
 */

const BlockGroup@ resetBlockGroup;
string mediaTrackerString = "";
uint last_used = 1600;
float sped = 200.0;
int superhorn = 1;
bool hashorned = false;
bool gps = false;
uint g_seed = 1;  // Global seed variable

// Function to set the seed for the random number generator
void SetSeed(uint seed) {
    g_seed = seed;
}

// Linear Congruential Generator (LCG) function to generate random numbers
uint LCG_Random() {
    const uint a = 1664525;  // Multiplier
    const uint c = 1013904223;  // Increment
    const uint m = 0xFFFFFFFF;  // Modulo (2^32)

    g_seed = (a * g_seed + c) & m;  // Update the seed using the LCG formula
    return g_seed;
}

// Function to generate a random integer between min and max (inclusive)
int Rand(int min, int max) {
    if (min > max) {
        int temp = min;
        min = max;
        max = temp;
    }
    uint range = uint(max - min + 1);
    return min + int(LCG_Random() % range);  // Return a random value within the range
}

// Function to set media tracker text safely
bool setMediaTrackerText(TrackManiaRace@ race, int clipIndex, int blockIndex, const string &in text, MediaTrackerClipPlayer@ clip_player) {
    auto mtctracks = clip_player.clip.tracks;
    auto blockArray = mtctracks[clipIndex].blocks;
    auto block = blockArray[blockIndex];
    if (block.isVisible()) {
        block.text_setText(text);
        return true;
    } 
    return false;
}

void onTriggerGroupEnter(TrackManiaRace@ race, TriggerGroup@ triggerGroup, GameBlock@ triggerBlock){
    gps = true;
}
// Function that runs every frame (updates the tuning)
void onTick(TrackManiaRace@ race) {
    race.getPlayingPlayer().get_vehicleCar().maxLinearSpeed = sped * 0.2777777;
    if (hashorned){
        mediaTrackerString = "Super horns left: $f000";
        if(superhorn == 2){
            mediaTrackerString += "\n $c90Superhorn active!";
        } 
        setMediaTrackerText(race, 4, 0, mediaTrackerString, race.inGameClipPlayer);
    }
    else if (!hashorned && !gps){
        mediaTrackerString = "Super horns left: $0881"; 
        setMediaTrackerText(race, 4, 0, mediaTrackerString, race.inGameClipPlayer);
    }
    else if (gps){
        mediaTrackerString = "$sIf max speed < 200: $77frespawn$fff to go back to 200"; 
        setMediaTrackerText(race, 4, 0, mediaTrackerString, race.inGameClipPlayer);
    }
}

void onStart(TrackManiaRace@ race) {
    sped = 200.0;
    last_used = 1600;
    gps = false;
    hashorned = false;
}

// Handling input event
bool onBindInputEvent(TrackManiaRace@ race, BindInputEvent@ inputEvent, uint eventTime) {
    if (inputEvent.getBindName() == "TMUnlimiter - Action Key 1" && eventTime - last_used >= 1000) {
        last_used = eventTime;
        SetSeed(eventTime);
        int randomInt = Rand(1, 100);  // Generate a random integer between 1 and 100
        sped += (randomInt - 40.0) * superhorn;  // Modify max speed
        race.getPlayingPlayer().get_vehicleCar().maxLinearSpeed = sped * 0.2777777;
        if (randomInt - 40.0 > 0){
            mediaTrackerString = "Max Speed: " + race.getPlayingPlayer().get_vehicleCar().maxLinearSpeed * 3.6;
            setMediaTrackerText(race, 0, 0, mediaTrackerString, race.inGameClipPlayer);
            mediaTrackerString = "$0f0+" + ((randomInt - 40.0)*superhorn); 
            if(superhorn == 2){
                mediaTrackerString += " $c90(x2)";
            }
            setMediaTrackerText(race, 2, 0, mediaTrackerString, race.inGameClipPlayer);
        }
        else if (randomInt == 40){
            mediaTrackerString = "Max Speed: " + race.getPlayingPlayer().get_vehicleCar().maxLinearSpeed * 3.6;
            setMediaTrackerText(race, 0, 0, mediaTrackerString, race.inGameClipPlayer);
            mediaTrackerString = "$7770"; 
            if(superhorn == 2){
                mediaTrackerString += " $c90(x2)";
            }
            setMediaTrackerText(race, 2, 0, mediaTrackerString, race.inGameClipPlayer);
        }
        else{
            mediaTrackerString = "Max Speed: " + race.getPlayingPlayer().get_vehicleCar().maxLinearSpeed * 3.6;
            setMediaTrackerText(race, 0, 0, mediaTrackerString, race.inGameClipPlayer);
            mediaTrackerString = "$f00" + ((randomInt - 40.0)*superhorn); 
            if(superhorn == 2){
                mediaTrackerString += " $c90(x2)";
            }
            setMediaTrackerText(race, 2, 0, mediaTrackerString, race.inGameClipPlayer);
        }
        if(hashorned){
            superhorn = 1;
        }      
    }
    if (inputEvent.getBindName() == "Respawn" && sped < 200.0){
        sped = 200.0;
        last_used = eventTime;
        mediaTrackerString = "Max Speed: 200";
        setMediaTrackerText(race, 0, 0, mediaTrackerString, race.inGameClipPlayer);
    }
    if (inputEvent.getBindName() == "Horn" && !hashorned && eventTime > 4000){
        superhorn = 2;
        hashorned = true;

    }
    return false;
}
