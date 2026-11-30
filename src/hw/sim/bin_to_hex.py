#!/usr/bin/env python3
import sys
from pathlib import Path
import subprocess
import argparse

def bin_to_hex(bin_path, hex_path):
    data = bin_path.read_bytes()
    pad_len = (4 - (len(data) % 4)) % 4
    if pad_len:
        data += b"\x00" * pad_len

    words = [
        int.from_bytes(data[i : i + 4], byteorder="little")
        for i in range(0, len(data), 4)
    ]

    with hex_path.open("w", encoding="ascii") as f:
        for word in words:
            f.write(f"{word:08x}\n")

def main() -> None: 
    if len(sys.argv) != 2:
        print(f"Usage: {sys.argv[0]} <input.bin>", file=sys.stderr)
        sys.exit(1)

    bin_path = Path(sys.argv[1])
    hex_path = Path("mem.hex")

    print(bin_to_hex(bin_path, hex_path))
   
if __name__ == "__main__":
    main()
