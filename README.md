GENERAL
=======

This is only a core of beeper sound engine, not a full-fledged engine.

It is assumed that engine will play music by "frames" of length about 20-30 milliseconds,
during which any parameters (frequencies, waveforms) remains unchanged.

This core provides playing of a frame with specified parameters (frequencies and waveforms).
This core DOES NOT provide any interframe logic (changing notes, timbres, modulations) - it's all up to engine.

DETAILS
=======

Music is played by 5 tonal voices and 1 percussion voice as sum of 8-bit-signed integer samples at samplerate 8.1 kHz.

Each tonal voice can be considered as arbitrary waveform generator. Cyclic waveform is specified by 256 8-bit-signed samples.
Frequency of generator is specified as fixedpoint (0.16) ratio to samplerate.

There are no more parameters of voice (volume or somethin other).
Volume, timbre and timbral modulations must be implemented in the waveform itself.
For example, silence of voice - must be just waveform of 256 zero samples.

Percussion voice is just playing specified samples at samplerate.
There are no out-of-range check - it is up to sound engine to provide correct pointer for every frame,
including zeroes-sample during silence.
Also there are no volume or other parameters.


Entrypoint of frame: **iloop**.

State of tonal voices is stored in register pairs:

- main bc:	drum (oneshot) sample pointer
- main de:	voice1 phase
- ix:		voice2 phase
- iy:		voice3 phase
- shadow bc:	voice4 phase
- shadow de:	voice5 phase

So, these registers must remain unchanged after interframe manipulations (except main **bc**, see below).

Also, main accumulator (register **a**) must remain unchanged, since it stores output value for next sample
(calculated during previous sample).

Shadow accumulator is free for use (so, **EX af, af'** can be used to save main accumulator during interframe logic).

Besides percussion voice pointer, register **c** serves as samples counter.
Frame is finished, when register **c** reaches 0 (via overflow).
Register **b** IS NOT INCREMENTED by core, when **c** overflows - it's up to engine to
increment or modify other way register **b** in an interframe logic.
Register **c** also can be changed by interframe logic to achieve specific frame length.
So, percussion samples must be layed out in memory in specific way to achive required frame length.

Parameters of voices are stored in next 16-bit variables:

- **freq1**: voice 1 frequency
- **freq2**: voice 2 frequency
- **freq3**: voice 3 frequency
- **freq4**: voice 4 frequency
- **freq5**: voice 5 frequency

- **wave1**: voice 1 waveform pointer (must be aligned 256)
- **wave2**: voice 2 waveform pointer (must be aligned 256)
- **wave3**: voice 3 waveform pointer (must be aligned 256)
- **wave4**: voice 4 waveform pointer (must be aligned 256)
- **wave5**: voice 5 waveform pointer (must be aligned 256)

Variable **frmexit** contains address to exit when frame is finished.

HOW TO BUILD
============

Run pulses.py to generate _codegen/pulses.asm_
