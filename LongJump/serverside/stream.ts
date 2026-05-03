import type { Player } from "@core/playermanager";

export class WriteStream {
    private buffer: Buffer;
    currentOffset: number = 0;
    allocationIncrement: number;

    constructor(buffer?: Buffer) {
        if (!buffer) {
            this.buffer = Buffer.allocUnsafe(128);
            this.allocationIncrement = 128;
        } else {
            this.buffer = Buffer.from(buffer);
            this.allocationIncrement = buffer.byteLength;
        }
    }

    private allocationCheck(dataSize: number): void {
        if (this.currentOffset + dataSize <= this.buffer.byteLength) {
            return;
        }

        const newBuffer = Buffer.allocUnsafe(this.buffer.byteLength + this.allocationIncrement);
        this.allocationIncrement *= 2;
        this.buffer.copy(newBuffer);
        this.buffer = newBuffer;
    }

    reset(): void {
        this.currentOffset = 0;
    }

    writeString(value: string): void {
        const byteLength = 3 + Buffer.byteLength(value, "utf-8");
        this.writeNat32(byteLength);
        this.allocationCheck(byteLength);
        this.buffer.write("\ufeff", this.currentOffset, "utf-8");
        this.buffer.write(value, this.currentOffset + 3, "utf-8");
        this.currentOffset += byteLength;
    }

    writeInt8(value: number): void {
        this.allocationCheck(1);
        this.buffer.writeInt8(value, this.currentOffset);
        this.currentOffset += 1;
    }

    writeInt16(value: number): void {
        this.allocationCheck(2);
        this.buffer.writeInt16LE(value, this.currentOffset);
        this.currentOffset += 2;
    }

    writeInt32(value: number): void {
        this.allocationCheck(4);
        this.buffer.writeInt32LE(value, this.currentOffset);
        this.currentOffset += 4;
    }

    writeInt64(value: bigint): void {
        this.allocationCheck(8);
        this.buffer.writeBigInt64LE(value, this.currentOffset);
        this.currentOffset += 8;
    }

    writeNat8(value: number): void {
        this.allocationCheck(1);
        this.buffer.writeUint8(value, this.currentOffset);
        this.currentOffset += 1;
    }

    writeNat16(value: number): void {
        this.allocationCheck(2);
        this.buffer.writeUint16LE(value, this.currentOffset);
        this.currentOffset += 2;
    }

    writeNat32(value: number): void {
        this.allocationCheck(4);
        this.buffer.writeUint32LE(value, this.currentOffset);
        this.currentOffset += 4;
    }

    writeNat64(value: bigint): void {
        this.allocationCheck(8);
        this.buffer.writeBigUint64LE(value, this.currentOffset);
        this.currentOffset += 8;
    }

    writeFloat(value: number): void {
        this.allocationCheck(4);
        this.buffer.writeFloatLE(value, this.currentOffset);
        this.currentOffset += 4;
    }

    writeDouble(value: number): void {
        this.allocationCheck(8);
        this.buffer.writeDoubleLE(value, this.currentOffset);
        this.currentOffset += 8;
    }

    writeData(data: Buffer): void {
        this.allocationCheck(data.byteLength);
        data.copy(this.buffer, this.currentOffset);
        this.currentOffset += data.byteLength;
    }

    getBufferCopy(): Buffer {
        const bufferCopy = Buffer.allocUnsafe(this.currentOffset);
        this.buffer.copy(bufferCopy, 0, 0, this.currentOffset);
        return bufferCopy;
    }
}

export class ReadStream {
    private buffer: Buffer;
    currentOffset: number = 0;

    constructor(buffer: Buffer) {
        this.buffer = buffer;
    }

    getLength(): number {
        return this.buffer.byteLength;
    }

    readString(): string {
        const length = this.readNat32();
        const result = this.buffer.toString("utf-8", this.currentOffset, this.currentOffset + length);
        this.currentOffset += length;
        return result;
    }

    readInt8(): number {
        const result = this.buffer.readInt8(this.currentOffset);
        this.currentOffset += 1;
        return result;
    }

    readInt16(): number {
        const result = this.buffer.readInt16LE(this.currentOffset);
        this.currentOffset += 2;
        return result;
    }

    readInt32(): number {
        const result = this.buffer.readInt32LE(this.currentOffset);
        this.currentOffset += 4;
        return result;
    }

    readInt64(): bigint {
        const result = this.buffer.readBigInt64LE(this.currentOffset);
        this.currentOffset += 8;
        return result;
    }

    readNat8(): number {
        const result = this.buffer.readUInt8(this.currentOffset);
        this.currentOffset += 1;
        return result;
    }

    readNat16(): number {
        const result = this.buffer.readUInt16LE(this.currentOffset);
        this.currentOffset += 2;
        return result;
    }

    readNat32(): number {
        const result = this.buffer.readUInt32LE(this.currentOffset);
        this.currentOffset += 4;
        return result;
    }

    readNat64(): bigint {
        const result = this.buffer.readBigUInt64LE(this.currentOffset);
        this.currentOffset += 8;
        return result;
    }

    readFloat(): number {
        const result = this.buffer.readFloatLE(this.currentOffset);
        this.currentOffset += 4;
        return result;
    }

    readDouble(): number {
        const result = this.buffer.readDoubleLE(this.currentOffset);
        this.currentOffset += 8;
        return result;
    }

    readData(length: number): Buffer {
        const result = Buffer.allocUnsafe(length);
        this.buffer.copy(result, 0, this.currentOffset, this.currentOffset + length);
        this.currentOffset += length;
        return result;
    }
}

export const tunnelSendDataToPlayer = (player: Player, writeStream: WriteStream) => {
    tmc.server.call("TunnelSendDataToLogin", player.login, writeStream.getBufferCopy());
}