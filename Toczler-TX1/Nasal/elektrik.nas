# Toczler TX-1: simple electrical system, cockpit switches, fuel selector (27.11.2026)
#
# Switch positions live in /tx1/schalter/* (cockpit switches and keyboard keys toggle these):
#   batt, gen, avionics, fuelpump, ignition, starter, beacon, nav, strobe, landing, taxi, pitot
# Bus: battery 24 V, generator 28 V once the gas generator runs (Ng > 50 %). Everything electric needs the bus.
# Outputs: /systems/electrical/volts, /systems/electrical/outputs/avionics (G1000 on/off, Nasal/g1000.nas),
#          /controls/lighting/* (lights in the model), /controls/engines/engine[0]/starter, fuel-pump, ignition,
#          /controls/anti-ice/pitot-heat
# Fuel selector /tx1/tankwahl: 0 OFF, 1 LEFT, 2 BOTH, 3 RIGHT -> /consumables/fuel/tank[0..1]/selected
# Default: battery, generator, avionics ON (aircraft ready to start, as before); lights OFF.

var S = "/tx1/schalter/";
var schalter = ["batt", "gen", "avionics", "fuelpump", "ignition", "starter",
                "beacon", "nav", "strobe", "landing", "taxi", "pitot"];
var licht = {beacon: "beacon", nav: "nav-lights", strobe: "strobe", landing: "landing-lights", taxi: "taxi-light"};

var umschalten = func(k) { setprop(S ~ k, !getprop(S ~ k)); };
var klick = func {
    setprop("/tx1/sound/click", 1);
    settimer(func setprop("/tx1/sound/click", 0), 0.15);
};

var ng = func {
    foreach (var p; ["/engines/engine[0]/n1", "/engines/engine[0]/ng", "/fdm/jsbsim/propulsion/engine[0]/n1"]) {
        var v = getprop(p);
        if (v != nil) return v;
    }
    return 0;
};

# Battery charge 0..1 (/systems/electrical/battery-charge-norm), 42 Ah. Failures from Nasal/schaden.nas:
# /tx1/failures/generator, battery, avionics.
var LADUNG = "/systems/electrical/battery-charge-norm";
var spannung = func {
    var ladung = getprop(LADUNG); if (ladung == nil) { ladung = 1.0; setprop(LADUNG, 1.0); }
    var batt = (getprop(S ~ "batt") or 0) and !getprop("/tx1/failures/battery") and ladung > 0.02;
    var gen = (getprop(S ~ "gen") or 0) and ng() > 50 and !getprop("/tx1/failures/generator");
    var volt = gen ? 28.0 : (batt ? 22.0 + 3.0 * ladung : 0.0);
    setprop("/systems/electrical/volts", volt);
    setprop("/tx1/electrical/bus-volts", volt);   # own copy: FG keeps setting /systems/electrical/volts to 24
    setprop("/systems/electrical/generator-online", gen);
    return volt;
};

# Outputs are written only when a switch changes or the bus comes/goes (not every timer tick), so scripts that set
# /controls/... directly (test flight script) are not overridden all the time.
var war_strom = -1;
var anlassen_s = 0;
var war_avionik_fehler = -1;
var zeitgeber = nil;
var takt = func {
    var strom = spannung() > 20;
    # Battery: charges on the generator, otherwise drains with the load (about 15 A + 20 A avionics + lights)
    var last = 15 + (getprop("/systems/electrical/outputs/avionics") ? 20 : 0) + (getprop("/controls/lighting/landing-lights") ? 8 : 0);
    var l = getprop(LADUNG) or 0;
    if (getprop("/systems/electrical/generator-online")) l = math.min(1, l + 0.5 / 3600 * 30 / 42);
    elsif ((getprop(S ~ "batt") or 0) and !getprop("/tx1/failures/battery")) l = math.max(0, l - 0.5 / 3600 * last / 42);
    setprop(LADUNG, l);
    # Battery current for the EIS: + charging, - discharging
    var amp = 0;
    if (getprop("/systems/electrical/generator-online")) amp = l < 0.999 ? 30 : 2;
    elsif ((getprop(S ~ "batt") or 0) and !getprop("/tx1/failures/battery") and l > 0.02) amp = -last;
    setprop("/systems/electrical/battery-amps", amp);
    if (getprop("/tx1/failures/avionics") != war_avionik_fehler) { war_avionik_fehler = getprop("/tx1/failures/avionics"); aktualisieren(); }
    if (strom != war_strom) aktualisieren();
    # Engine start: the JSBSim turboprop (PT6A-TX.xml) never spins up on the starter alone, so the start sequence
    # is done here: STARTER on + bus + IGNITION on + condition lever out of CUT-OFF + a tank selected -> light-off
    # after 3 s (set-running). No power, no fuel or CUT-OFF -> nothing happens.
    var tank = (getprop("/tx1/tankwahl") or 0) > 0;
    if (strom and getprop(S ~ "starter") and getprop(S ~ "ignition") and tank
        and !getprop("/controls/engines/engine[0]/cutoff") and !getprop("/engines/engine[0]/running")) {
        anlassen_s += 0.5;
        if (anlassen_s >= 3) {
            setprop("/fdm/jsbsim/propulsion/set-running", 0);
            anlassen_s = 0;
        }
    } else {
        anlassen_s = 0;
    }
    # Fuel selector OFF starves the engine
    if (!tank and getprop("/engines/engine[0]/running"))
        setprop("/controls/engines/engine[0]/cutoff", 1);
};

var aktualisieren = func {
    var volt = spannung();
    var strom = volt > 20;
    war_strom = strom;
    setprop("/systems/electrical/outputs/avionics", (strom and (getprop(S ~ "avionics") or 0) and !getprop("/tx1/failures/avionics")) ? volt : 0);
    foreach (var k; keys(licht))
        setprop("/controls/lighting/" ~ licht[k], strom and (getprop(S ~ k) or 0));
    setprop("/controls/engines/engine[0]/starter", strom and (getprop(S ~ "starter") or 0));
    setprop("/controls/engines/engine[0]/fuel-pump", strom and (getprop(S ~ "fuelpump") or 0));
    setprop("/controls/engines/engine[0]/ignition", strom and (getprop(S ~ "ignition") or 0));
    setprop("/controls/anti-ice/pitot-heat", strom and (getprop(S ~ "pitot") or 0));
    # Instrument and placard lighting with the NAV switch (as in many light aircraft), Models/tx1-model.xml
    setprop("/controls/lighting/panel-norm", (strom and (getprop(S ~ "nav") or 0)) ? 1.0 : 0.0);
    # Electric standby attitude gyro (Systems/instrumentation-tx1.xml): runs while the bus has power, spins down without
    setprop("/tx1/standby/suction-inhg", strom ? 5.0 : 0.0);
};

var tankwahl = func {
    var w = getprop("/tx1/tankwahl");
    if (w == nil) w = 2;
    setprop("/consumables/fuel/tank[0]/selected", w == 1 or w == 2);
    setprop("/consumables/fuel/tank[1]/selected", w == 2 or w == 3);
};
var tankwahl_weiter = func { setprop("/tx1/tankwahl", math.mod((getprop("/tx1/tankwahl") or 0) + 1, 4)); };

var start = func {
    # Cold and dark (--prop:/tx1/cold-and-dark=1): everything off, parking brake set, condition lever CUT-OFF
    var kalt = getprop("/tx1/cold-and-dark") and getprop("/sim/presets/onground");
    if (kalt) {
        foreach (var k; schalter) setprop(S ~ k, 0);
        setprop("/controls/gear/brake-parking", 1);
        setprop("/controls/engines/engine[0]/cutoff", 1);
        setprop("/controls/engines/engine[0]/throttle", 0);
        setprop("/tx1/tankwahl", 0);
    }
    foreach (var k; ["batt", "gen", "avionics"])
        if (getprop(S ~ k) == nil) setprop(S ~ k, 1);
    foreach (var k; schalter) {
        if (getprop(S ~ k) == nil) setprop(S ~ k, 0);
        setlistener(S ~ k, aktualisieren, 0, 0);
    }
    if (getprop("/tx1/tankwahl") == nil) setprop("/tx1/tankwahl", 2);
    setlistener("/tx1/tankwahl", tankwahl, 1, 0);
    # Started in the air (--in-air): engine already running, fuel pump and ignition on
    if (!getprop("/sim/presets/onground")) {
        setprop(S ~ "fuelpump", 1);
        setprop(S ~ "ignition", 1);
        setprop("/controls/engines/engine[0]/cutoff", 0);
        setprop("/fdm/jsbsim/propulsion/set-running", 0);
    }
    aktualisieren();
    # Click sound (Sounds/tx1-sound.xml) for switches, parking brake and fuel selector
    foreach (var k; schalter) setlistener(S ~ k, klick, 0, 0);
    setlistener("/controls/gear/brake-parking", klick, 0, 0);
    setlistener("/tx1/tankwahl", klick, 0, 0);
    zeitgeber = maketimer(0.5, takt);   # global, otherwise garbage-collected
    zeitgeber.start();   # generator follows the engine, start sequence
    print("TX-1: Elektrik/Schalter bereit");
};
var lauscher = setlistener("/sim/signals/fdm-initialized", func(n) {
    if (n.getBoolValue()) { removelistener(lauscher); start(); }
}, 1, 0);
