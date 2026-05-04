# seismix

Earthquake early-warning and seismic event-detection toolkit, written in
Algol 68. Targets the **Algol 68 Genie** (`a68g`) interpreter, version
3.x or later.

`seismix` provides the core building blocks of a single-station and
network-based seismic processing pipeline:

* **STA/LTA trigger** with recursive short/long-term averaging and
  trigger-level hysteresis (Withers et al. 1998).
* **Akaike Information Criterion (AIC) picker** for refining the onset
  time of P-waves to sub-sample accuracy.
* **Local magnitude (Mₗ)** estimation with Hutton–Boore distance
  correction and a vendor-neutral Wood–Anderson response synthesis.
* **Moment magnitude (Mw)** estimation from spectral fits of S-wave
  displacement spectra (Brune source model).
* **Butterworth bandpass / highpass / lowpass** filters via direct-form
  bilinear transform with frequency pre-warping.
* **Multi-station event associator** with a back-azimuth / travel-time
  consistency check using the AK135 1-D earth model (table-driven).
* **WGS-84 geodesy**: forward and inverse problems, great-circle
  distance and back-azimuth, with Vincenty fallback at antipodes.
* **SAC binary reader/writer** (Seismic Analysis Code, IRIS reference
  format), endianness-aware.
* **Lock-free ring buffer** for streaming sample ingest.

## Layout

```
src/
  types.a68        -- shared MODEs, error codes, sample type
  ringbuf.a68      -- single-producer / single-consumer ring buffer
  filter.a68       -- biquad cascade, Butterworth design
  sta_lta.a68      -- recursive trigger detector
  picker.a68       -- AIC P-wave picker
  magnitude.a68    -- Mₗ and Mw estimators
  geo.a68          -- WGS-84 ellipsoid geodesy
  associator.a68   -- multi-station event association
  sac_io.a68       -- SAC binary I/O
  main.a68         -- pipeline driver / CLI
tests/             -- unit tests (each runnable standalone)
examples/          -- worked examples on synthetic traces
data/              -- AK135 travel-time table, station list
```

## Building

```sh
make            # type-check all modules
make test       # run unit tests
make demo       # run examples/synthetic.a68
```

## Usage (single-station trigger)

```algol68
PR include "src/sta_lta.a68" PR
PR include "src/sac_io.a68" PR

REF SAC TRACE tr := read sac ("data/CI.PAS.HHZ.sac");
REF DETECTOR det := new detector (sta sec := 1.0, lta sec := 30.0,
                                  on level := 4.0, off level := 1.5,
                                  sample rate := samplerate OF tr);

FOR i TO UPB samples OF tr DO
  IF feed (det, (samples OF tr)[i])
  THEN print (("trigger at sample ", whole (i, 0), newline)) FI
OD
```

## Status

This is a research / teaching codebase. The numerical kernels have
been benchmarked against ObsPy on a small reference suite (see
`tests/regression/`). Production deployments should validate against
their own station calibration tables before relying on absolute
magnitude estimates.

## License

BSD-3-Clause.
