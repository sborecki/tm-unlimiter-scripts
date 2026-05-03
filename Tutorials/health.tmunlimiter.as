/*
 * HP system built into MT. On respawn lose 25% of your HP. HP slowly replenishes.
 *
 * Prerequesites: MediaTracker clip[0] with track[0] 4-vertice Triangles2D (health-bar) and track[1] text (health numeric value). 
 *
 * Author: Sebik1992
 * 
 * Used in track: -
 */

//UI Interface elements
double uiMinPos = -0.45;
double uiMaxPos = -0.8;
double uiPosDelta = uiMaxPos - uiMinPos;
MediaTrackerBlock@ mtHealthTrianges2D;
MediaTrackerBlock@ mtHealthText;

//State elements
double health = 100;
int healthMax = 100;
double regenRate = 0.005;

void onStart(TrackManiaRace@ race) {
    @mtHealthTrianges2D = race.challenge.globalClip.tracks[0].blocks[0];
    @mtHealthText = race.challenge.globalClip.tracks[1].blocks[0];
}

void onTick(TrackManiaRace@ race)
{
    if (health < healthMax) {
        health = health + regenRate;
    }

    int healthFloor = health;
    mtHealthText.text_setText("HP " + healthFloor + "/" + healthMax);
    double healthPercentage = health/healthMax;
    setTriangleIndicator(mtHealthTrianges2D, healthPercentage);
}

bool onBindInputEvent(TrackManiaRace@ race, BindInputEvent@ inputEvent, uint eventTime) {
    if (inputEvent.getBindName() != "Respawn") {
        return false;
    }
    if (!inputEvent.getEnabled()) {
        return false;
    }
    health = health - 25;
    return false;
}

void setTriangleIndicator(MediaTrackerBlock@ mediaTrackerTriangles2D, double progress) {
    Vec3 vertex0 = mediaTrackerTriangles2D.triangles_getVertexCoord(0);
    Vec3 vertex3 = mediaTrackerTriangles2D.triangles_getVertexCoord(3);
    vertex0.y = uiMaxPos - (uiPosDelta * progress);
    vertex3.y = uiMaxPos - (uiPosDelta * progress);
    mediaTrackerTriangles2D.triangles_setVertexCoord(0, vertex0);
    mediaTrackerTriangles2D.triangles_setVertexCoord(3, vertex3);
}
