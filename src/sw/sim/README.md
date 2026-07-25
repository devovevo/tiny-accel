# Sim to verify correctness + do co-design

What should the interface look like? Probably
want something per instruction. Need to simulate
main memory + CPU

Decided modeling the bus + CPU separately. The CPU
just executes an instruction and spits out cycle
count. We handle pipeline effects by tracking however
many instructions we have in the past and book-keeping

The bus just reads and writes, recording how long it
took for each. We handle the fact that bus feeds CPU
