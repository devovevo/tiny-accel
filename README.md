# What ISA?

Maybe a slightly modified RISCV32E?

Shrink num registers -> 8
Size of reg -> 16

Then instructions also need to be 16 bit,
would need to define my own final pass

There exists RISCV C extension for
compressed extension. Could try
using this

This should cover the basic control
flow stuff. But what about the fact
that I want acceleration for inference?

# Purpose of chip

Run simple ML models faster than a general
purpose embedded processor would usually be
able to. Be simple, easy to scale, and
efficient

# Memory

Very limited chip space, and flip flops
are expensive. Will likely need external
memory to do anything useful. IO will
almost certainly be bottleneck with this.

Looks like for simplicity I'm going to try
and use the tiny tapeout QSPI PMOD for this.

Data sheet for PSRAM is here
https://www.mouser.com/en/ProductDetail/AP-Memory/APS6404L-3SQR-SN?qs=IS%252B4QmGtzzqsn3S5xo%2FEEg%3D%3D&srsltid=AfmBOorljS3zafS2Q8RQyiP_qUOxJRWoNehwdRc9rRVzm23MxbvdT1sE

The PCB is here
https://github.com/mole99/qspi-pmod

We have two banks which is cool,
plus flash. Will stick to PSRAM for this,
maybe banked?

# IO

Going to need to devote some pins to external
memory stuff. Might also be good to look into
memory mapped IO as well as JTAG or something
so I can poke and prod to see if everything is
working as it should. BIST seems unlikely to fit

Need 4 bidirectioanl for QSPI and 2 output for
clock and chip select (for 2 bank maybe 3 output
for the two chip select)

# Install

I ran
```bash
uv pip install --pre torch-mlir torchvision --extra-index-url https://download.pytorch.org/whl/nightly/cpu -f https://github.com/llvm/torch-mlir-release/releases/expanded_assets/dev-wheels
```
