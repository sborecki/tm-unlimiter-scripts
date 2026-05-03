/*
 * Simulates MS-DOS Skyroads game.
 * O2 meter that depletes, onces reach 0 forces a respawn.
 * Three types of special surfaces: insta-kill one, O2 refill one and O2 fast deplete one.
 * Allows car to jump.
 *
 * Prerequesites: MediaTracker clip[0] with track[1] 4-vertice Triangles2D (O2-bar).
 * Blockset with Danger/GolfGround/GolfWall surfaces (https://supercoby.pages.dev/united).
 *
 * Author: Sebik1992
 * 
 * Used in track: Skyroads (https://tmuf.exchange/trackshow/7139532)
 */


MediaTrackerBlock@ mediaTrackerCamera;
MediaTrackerBlock@ mediaTrackerO2Trianges2D;
const double o2max = 35;
double o2current = 35;
const int o2DepleteCyclesMax = 10;
int o2DepleteCycles = 0;
const Vec3 jumpForce = Vec3(5.0f, 35.0f, 0.0f);
const PlugSurfaceMaterialId o2killSurface = PlugSurfaceMaterialId::Danger;
const PlugSurfaceMaterialId o2refilSurface = PlugSurfaceMaterialId::GolfGround;
const PlugSurfaceMaterialId o2depleterSurface = PlugSurfaceMaterialId::GolfWall;


void onStart(TrackManiaRace@ race) {
    VehicleCar@ vehicle = race.getPlayingPlayer().get_vehicleCar();
    VehicleCarTunings@ tunings = vehicle.get_carTunings();
    const VehicleCarTunings@ tuningsModel = vehicle.get_carTuningsModel();

    @mediaTrackerCamera = race.challenge.globalClip.tracks[0].blocks[0];
    @mediaTrackerO2Trianges2D = race.challenge.globalClip.tracks[1].blocks[0];

    forceGlobalClip(race);
}

void onTick(TrackManiaRace@ race) {
    int raceTime = race.getPlayingPlayer().raceTime;
    if (raceTime % 100 == 0 && o2DepleteCycles > 0) {
        o2DepleteCycles--;
        updateO2(race);
    } else if (raceTime % 500 == 0) {
        updateO2(race);
    }
}


bool onBindInputEvent(TrackManiaRace@ race, BindInputEvent@ inputEvent, uint eventTime) {
    if (inputEvent.getBindName() != "Horn") {
        return false;
    }
    if (!inputEvent.getEnabled()) {
        return false;
    }
    jump(race);
    return false;
}

void jump(TrackManiaRace@ race) {
    if (getGroundContacts(race) < 1) { //currently in the air
        return;
    }
    auto hmsDyna = race.getPlayingPlayer().get_vehicleCar().get_hmsDyna();
    hmsDyna.currentState.linearSpeed += jumpForce;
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

void updateO2(TrackManiaRace@ race) {
    o2current--;
    if (o2current < 0) {
      race.getPlayingPlayer().respawn();
      o2current = o2max;
    }
    updateO2MTIndicator();
}


void updateO2MTIndicator() {
    double percentage = o2current/o2max;
    Vec3 vertex2 = mediaTrackerO2Trianges2D.triangles_getVertexCoord(2);
    Vec3 vertex3 = mediaTrackerO2Trianges2D.triangles_getVertexCoord(3);
    vertex2.x = -0.78f + 0.43f - (0.43f * percentage);
    vertex3.x = -0.83f + 0.43f - (0.43f * percentage);
    mediaTrackerO2Trianges2D.triangles_setVertexCoord(2, vertex2);
    mediaTrackerO2Trianges2D.triangles_setVertexCoord(3, vertex3);
}


bool onVehicleCollision(TrackManiaRace@ race, PhysicalContact@ physicalContact) {
    TrackManiaLocalPlayer@ player = race.getPlayingPlayer();
    TrackManiaPlayer::RaceState raceState = player.raceState;
    if (raceState != TrackManiaPlayer::RaceState::Running) {
        return false;
    }
    PlugSurfaceMaterialId material = physicalContact.contactMaterialId;
    if (material == o2killSurface) {
        player.respawn();
    } else if (material == o2refilSurface) {
        o2current = o2max;
        o2DepleteCycles = 0;
        updateO2MTIndicator();
    } else if (material == o2depleterSurface) {
        o2DepleteCycles = o2DepleteCyclesMax;
    }
    return false;
}

void forceGlobalClip(TrackManiaRace@ race) {
    MediaTrackerClip@ clip = race.challenge.globalClip;
    MediaTrackerClipPlayer@ playerMT = race.globalClipPlayer;
    playerMT.play(clip);
}
