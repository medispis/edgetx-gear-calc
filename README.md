# EdgeTX Gear Ratio Calculator

A gear ratio calculator Lua tool for EdgeTX radios. Calculates final drive ratio (FDR), rollout, and theoretical top speed for RC cars.

**This script was created with AI assistance. Calculations and code may not be fully reliable. Use as a rough reference, not as precise engineering data.**

## Installation

1. Copy the `SCRIPTS` folder to the **root of your EdgeTX SD card**
2. On the radio: **SYS (long press) > Tools > gear**

The script will appear in your Tools menu alongside ELRS config, etc.

## Compatible Radios

Works on any B&W EdgeTX radio:

| Radio | Screen |
|-------|--------|
| Radiomaster MT12 | 128x64 |
| Radiomaster Boxer | 128x64 |
| Radiomaster Zorro | 128x64 |
| Radiomaster Pocket | 128x64 |
| FrSky X9D / X9D+ | 212x64 |
| FrSky X7 | 128x64 |
| Jumper T-Lite | 128x64 |
| Jumper T-Pro | 128x64 |

Wider screens (212x64) automatically get an expanded output layout with full "Rollout:" label.

## Controls

| Action | Input |
|--------|-------|
| Move cursor | Rotary wheel scroll |
| Edit a value | Press rotary (ENTER) |
| Change value | Scroll wheel while editing |
| Confirm | Press rotary (ENTER) |
| Cancel edit | RTN button (EXIT) |
| Jump 3 fields | PAGE+ / PAGE- |
| Exit tool | RTN button (EXIT) when not editing |

## Input Fields

| Field | Default | Range | Step |
|-------|---------|-------|------|
| Pinion | 13T | 8-50T | 1T |
| Spur | 54T | 30-250T | 1T |
| Int Ratio | 2.85 | 0.50-8.00 | 0.01 |
| Motor KV | 3500 | 500-10000 | 100 |
| Cells | 2S | 1-24S | 1S |
| Tire Dia | 109mm | 20-200mm | 1mm |

Defaults are set to **Traxxas Slash 4x4 VXL** stock specs.

## Calculations

```
Battery voltage  = cells x 3.7V           (nominal LiPo voltage)
Motor RPM        = KV x voltage
FDR              = internal_ratio x (spur / pinion)
Wheel RPM        = motor RPM / FDR
Rollout          = tire_diameter x PI / FDR   (mm per motor revolution)
Speed km/h       = wheel RPM x tire_diameter x PI x 60 / 1,000,000
Speed mph        = km/h x 0.6214
```

### Example (Traxxas Slash 4x4 on 2S)

```
FDR    = 2.85 x (54/13) = 11.84
Speed  = ~45 km/h (28 mph)
```

### Example (Traxxas Slash 4x4 on 3S)

```
FDR    = 2.85 x (54/13) = 11.84
Speed  = ~67 km/h (42 mph)
```

## Accuracy Disclaimer

Speed estimates are theoretical and assume:
- Nominal LiPo voltage (3.7V/cell), not actual loaded voltage
- No-load motor KV, not under load
- No drivetrain losses, tire slip, or aerodynamic drag
- No power delivery losses

**Real-world speeds are typically 20-30% lower** than calculated values. This tool is best used for comparing gear setups against each other, not as an absolute speed prediction.

## File Structure

```
SD_CARD/
  SCRIPTS/
    TOOLS/
      gear.lua        # The calculator script
```

## License

MIT - do whatever you want with it.
