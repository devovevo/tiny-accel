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

# IO

Going to need to devote some pins to external
memory stuff. Might also be good to look into
memory mapped IO as well as JTAG or something
so I can poke and prod to see if everything is
working as it should. BIST seems unlikely to fit

# Install

I ran
```bash
https://github.com/llvm/torch-mlir-release/releases/expanded_assets/dev-wheels
```
