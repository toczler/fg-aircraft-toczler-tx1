# Toczler TX-1 – STOL turboprop bush plane for FlightGear

**English** · [Deutsch](README.de.md)

The TX-1 is an original design for **FlightGear 2024.1**: a single-engine high-wing bush plane with a PT6A-class turboprop, a fixed tricycle gear on tundra tyres, and a Garmin G1000 cockpit with the GFC 700 autopilot. It is built for short and rough strips, snow and ice. It uses a turbine, not a piston engine, for reliability, cold starts and Jet-A in the north.

![TX-1 in FlightGear](docs/tx1_flightgear.png)

| | |
|---|---|
| Wingspan | 15.2 m (50 ft), wing area 29.7 m² (320 ft²) |
| Maximum take-off weight | 2,950 kg (6,500 lb), empty 1,540 kg (3,400 lb) |
| Engine | turboprop, 750 shp, propeller 1,700 rpm |
| Fuel | 2 × 800 lb Jet-A |
| Flaps | double-slotted, up to 40° |
| Flight model | JSBSim |
| Status | alpha |

## Installation

1. Click **Code → Download ZIP** at the top right, or download a release, and unzip it.
2. In the FlightGear launcher choose **Add-ons → Aircraft folders → +**. Add the unzipped folder, which is the folder that contains `Toczler-TX1`.
3. In the launcher, search for **Toczler TX-1** under *Aircraft* and select it.

Command line alternative: `fgfs --fg-aircraft=<folder> --aircraft=tx1`

## Cockpit

![Cockpit](docs/cockpit.png)

- **G1000:** two PFDs and an MFD (FG1000 from FGData). The GFC 700 autopilot is tuned for the TX-1.
- **Engine display (MFD, left strip):**
  - torque, ITT, propeller rpm, Ng, fuel flow, oil pressure and temperature, fuel left/right
  - bus volts, battery amps, fuel used, endurance
  - warnings in red (OIL PRESS, ITT, NG) and cautions in yellow (GEN OFF, LOW VOLTS, FUEL L/R, STARTER)
- **Standby instruments:** airspeed, altimeter and an electric attitude gyro that spins down without power. Above the windshield is a magnetic compass with real turning errors.
- **Overhead switch console:** 12 switches in two rows and four labelled groups – POWER (BATT, GEN, AVIONICS), ENGINE (FUEL PUMP, IGNITION, STARTER), LIGHTS (BEACON, NAV, STROBE, LDG, TAXI) and ICE (PITOT HT). Bat-handle toggles with hex nuts, the STARTER switch has a guard. Click to operate.
- **Textures:** cabin (seats in leather grain with fabric inserts, carpet, trim panels, belts, seat frames) and exterior skin with panel seams and rivet rows, from two procedural texture atlases.
- **Knee panel below the instrument panel:** parking brake handle.
- **Menu TX-1:** *Autostart* runs the start checklist step by step (also from cold and dark), *Shut down engine*, and each G1000 screen (PFD left, MFD, PFD right) as a separate, resizable window with clickable keys.
- **Console:** power, propeller and condition levers, flap lever, elevator trim wheel, rudder trim knob (left/middle click, mouse wheel) and fuel selector (click: OFF → LEFT → BOTH → RIGHT).

![Switch panel](docs/switch_panel.png)

## Flying

**Checklists:** *Help → Aircraft Checklists*. There are six phases from *Before Starting Engine* to *Shutdown*. The **?** button shows where each control is.

**Engine start:**
1. Battery on, fuel selector BOTH, condition lever out of CUT-OFF.
2. FUEL PUMP and IGNITION on.
3. Hold STARTER on. The engine lights off after about 3 s.
4. Starter off. The generator comes online above 50 % Ng.

**Start options:**
- *Ready to start (default):* battery, generator and avionics on, engine off.
- *Cold and dark:* `--prop:bool:/tx1/cold-and-dark=1`. Everything is off, the parking brake is set and the fuel selector is OFF.
- *In the air:* `--in-air --altitude=3000 --vc=120`. The engine is already running.

**Keys:**
- flaps `[` `]`
- throttle Page Up/Down
- propeller Ctrl+Page Up/Down
- doors `d` / `D` / Ctrl+D
- lights `O` `K` Ctrl+K `L` Ctrl+L

### Performance (standalone JSBSim, no wind)

| | light (4,580 lb, 1,000 lb fuel) | full (6,500 lb, 1,600 lb fuel) |
|---|---|---|
| Stall, flaps up / 40° | 53 / 43 kt | 62 / 50 kt |
| Take-off, flaps 20°: ground roll / to 50 ft | 102 / 238 m | 207 / 404 m |
| Climb at 100 kt, sea level | ~3,000 ft/min | ~1,900 ft/min |
| Cruise 10,000 ft, 80 % power | 174 KTAS, 391 lb/h | 171 KTAS, 391 lb/h, ~700 NM |
| Cruise 20,000 ft, 60 % power | 168 KTAS, 291 lb/h | 159 KTAS, 291 lb/h, ~870 NM |

Limits: VNE 190 KIAS. Flaps up to 10° below 150 KIAS, more than 10° below 120 KIAS. Load factor +3.8 / −1.52 g. ITT 805 °C.

## Failures and damage

*Equipment → System Failures* lists the FlightGear failures (instruments, controls, engine) and the TX-1 systems:
- generator
- battery
- avionics bus
- fuel leak left/right
- engine oil loss

They can be triggered by hand or at random (MTBF), and repaired there.

The pilot can also break things:
- **Overspeed:** above VNE, the ailerons flutter and jam.
- **Flaps overspeed:** the flaps jam.
- **Over-g:** beyond the limit the flaps jam; beyond 1.5 × the limit the structure fails.
- **Hot engine:** an over-temperature engine fails later.
- **Oil loss:** oil pressure falls, then the engine seizes.
- **Touchdown:** a hard landing gives a warning, above 900 ft/min the propeller strikes.

Messages appear on screen.

## Not yet done

- Flight model and systems are alpha.
- Tested in FlightGear 2024.1. FlightGear next (new renderer) is prepared but not tested yet.

## License

[GPL-2.0-or-later](LICENSE), like FlightGear. The TX-1 is an original design. Parts taken from FlightGear and its aircraft (all GPL):
- **Engine and propeller tables:** based on the PT6A-67D and 14SF-23 of the FlightGear **DHC-8** (scaled to 750 shp).
- **G1000:** GDU-1045 displays and GFC 700 autopilot logic copied from **FG1000** in FGData (Stuart Buchanan and contributors). The engine page follows its `EIS-C182T.nas`.
- **From FGData:** generic instrumentation (`instrumentation-tx1.xml`), pilot figure, checklist marker, sounds, and the HDR shaders from FlightGear next.

Authors: Toczler, Claude.
