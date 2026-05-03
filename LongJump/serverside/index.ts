/**
 * An example server-side script (this is plugin for Mini-Control server controller).
 * Important part is on onTunnelDataReceived(), where we capture data onTunnelDataSend() from the Unlimiter track side.
 * Plugin creates a temporary score table with best training scores achieved for each player.
 * stream.ts file is a helper utility that is a must-have when handling TunnelDataSend/Receive methods.
 */

import Plugin from "@core/plugins";
import Score from "@core/schemas/scores.model";
import Player from "@core/schemas/players.model";
import { clone, escape, removeLinks, formatTime } from "@core/utils";
import ListWindow from "@core/ui/listwindow";
import { Op } from "sequelize";
import { ReadStream } from "./stream.ts";

class LjScore {
    playerlogin: string;
    training: number = 0;
}

export default class Records extends Plugin {
    static depends: string[] = [];
    records: Score[] = [];
    currentMapUid: string = "";
    limit: number = 100;
    scores: LjScore[] = [];


    async onLoad() {
        tmc.server.addListener("Trackmania.BeginMap", this.onBeginMap, this);
        tmc.chatCmd.addCommand("/lj", this.cmdJumpList.bind(this), "Show results");
        tmc.server.addListener( "Trackmania.TunnelDataReceived", this.onTunnelDataReceived, this );
        
    }

    async onUnload() {
        tmc.server.removeListener("Trackmania.BeginMap", this.onBeginMap.bind(this));
        tmc.chatCmd.removeCommand("/lj");
        tmc.server.removeListener( "Trackmania.TunnelDataReceived", this.onTunnelDataReceived );
        tmc.storage["menu"]?.removeItem("LongJump");
    }

    async onStart() {
        if (tmc.storage["menu"]) {
            tmc.storage["menu"].addItem({
                category: "Longjump",
                title: "Show scores",
                action: "/lj"
            });
        }
    }

    async onBeginMap(data: any) {
        this.scores = [];
    }

    async onTunnelDataReceived( [ _playerUid, playerLogin, data ]: [ number, string, Buffer ] )
    {
        const player = await tmc.players.getPlayer(playerLogin);
        if (!player) {
            console.error( `Could not find player with "${ playerLogin }" login` );
            return;
        }
        const readStream = new ReadStream(data);
        // first byte: int8 with value 100
        // next 4 bytes: int32 jump lenght
        if (readStream.readInt8() == 100) {
            let distance = readStream.readInt32();
            await this.processScore(playerLogin, distance);
        }
    }

    async cmdJumpList(login: string, args: string[]) {
	let scorestext = this.scores.slice(0,5).map((item) => `${item.playerlogin} ${item.training}m `).join();
		tmc.chat(`Scores: ${scorestext}`);
    }

    async processScore(login: string, distance: number) {
        let playerscores = this.scores.find(score => score.playerlogin == login);
        //creation of new player in case of absence
        if (playerscores == null) {
            playerscores = new LjScore();
            playerscores.playerlogin = login;
            this.scores.push(playerscores);
        }
        if ((distance != 0) && (distance > playerscores.training)) {
			tmc.chat(`Player ${playerscores.playerlogin} improved personal best: ${distance}m`);
            playerscores.training = distance;
            this.scores.sort((a, b) => {
                return b.total - a.total;
            });
        }
    }
}
