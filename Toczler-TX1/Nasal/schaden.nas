# Toczler TX-1: failures and damage model (28.11.2026)
#
# 1. System failures, registered with FlightGear's FailureMgr, so they appear next to the generic ones in
#    Equipment - System Failures (set by hand, random MTBF, or repaired there):
#      tx1/generator, tx1/battery, tx1/avionics (G1000 bus), tx1/fuel-leak-left, tx1/fuel-leak-right, tx1/oil-loss
#    Each one sets /tx1/failures/<name> (0/1); Nasal/elektrik.nas and this file react to it.
# 2. Damage caused by the pilot (limits of the TX-1):
#      VNE 190 KIAS (> 3 s)                 -> aileron flutter: aileron jammed
#      flaps > 10 deg above 120 KIAS, any flaps above 150 KIAS (> 3 s) -> flaps jammed
#      load factor beyond +3.8 / -1.52 g    -> structure overstressed: flaps jammed
#      load factor beyond +5.7 / -2.3 g     -> structural failure: aileron and elevator jammed
#      ITT above 805 C for 10 s in total    -> engine damage, engine fails 60 s later
#      oil loss                             -> oil pressure falls, engine seizes when it reaches 0
#      touchdown sink rate > 600 fpm        -> hard landing (message), > 900 fpm -> propeller strike, engine fails
#    Messages on screen and in /tx1/damage/log. Equipment - System Failures - "Repair all" clears everything.
# 3. Display values: /tx1/display/oil-pressure-psi (JSBSim value scaled to PT6 range, falls with oil loss).

var F = "/tx1/failures/";
var namen = {
    "generator":        "Generator",
    "battery":          "Battery",
    "avionics":         "Avionics bus (G1000)",
    "fuel-leak-left":   "Fuel leak left tank",
    "fuel-leak-right":  "Fuel leak right tank",
    "oil-loss":         "Engine oil loss",
};

var VNE = 190; var VFE_10 = 150; var VFE = 120;
var G_MAX = 3.8; var G_MIN = -1.52; var G_BRUCH = 5.7; var G_BRUCH_MIN = -2.3;

var meldung = func(text) {
    screen.log.write("TX-1: " ~ text, 1.0, 0.4, 0.2);
    var n = props.globals.getNode("/tx1/damage/log", 1);
    n.addChild("entry").setValue(sprintf("%s  %s", getprop("/sim/time/gmt-string") or "", text));
    print("TX-1 damage: ", text);
};

var ausfall = func(id) {
    # FailureMgr id ("controls/flight/aileron", "engines/engine", "tx1/...")
    if (FailureMgr.get_failure_level(id) == 0) FailureMgr.set_failure_level(id, 1);
};

var aktor = func(name) {
    var p = F ~ name;
    props.globals.initNode(p, 0, "BOOL");
    return {
        parents: [FailureMgr.FailureActuator],
        set_failure_level: func(level) {
            setprop(p, level > 0);
            if (level > 0) meldung("failure: " ~ namen[name]);
        },
        get_failure_level: func getprop(p) ? 1 : 0,
    };
};

# --- state of the pilot-caused damage --------------------------------------------------------------------------
var zeit_vne = 0; var zeit_vfe = 0; var itt_s = 0; var motorschaden_s = -1;
var ueberlast = 0; var bruch = 0; var harte_landung = 0;
var war_boden = 1; var sink_fpm = 0; var luft_s = 0; var oel = 1.0;
var DT = 0.2;
var schonzeit = 0;   # seconds without damage checks after start/reset (JSBSim load spikes when placed in the air)

var zustand_zuruecksetzen = func {
    zeit_vne = 0; zeit_vfe = 0; itt_s = 0; motorschaden_s = -1;
    ueberlast = 0; bruch = 0; harte_landung = 0; oel = 1.0;
};

var takt = func {
    if (!getprop("/sim/failure-manager/enabled")) return;
    if (!getprop("/sim/sceneryloaded") or getprop("/sim/freeze/master")) { schonzeit = 10; return; }
    if (schonzeit > 0) { schonzeit -= DT; war_boden = 1; luft_s = 0; return; }
    var kias = getprop("/instrumentation/airspeed-indicator/indicated-speed-kt") or 0;
    var klappen = getprop("/surface-positions/flap-pos-norm") or 0;
    var g = getprop("/fdm/jsbsim/accelerations/Nz") or 1;
    var boden = getprop("/gear/gear[1]/wow") or getprop("/gear/gear[2]/wow") or getprop("/gear/gear[0]/wow");

    # Overspeed: flutter
    zeit_vne = kias > VNE ? zeit_vne + DT : 0;
    if (zeit_vne > 3 and !FailureMgr.get_failure_level("controls/flight/aileron")) {
        meldung(sprintf("overspeed %d KIAS (VNE %d) - aileron flutter, ailerons jammed", kias, VNE));
        ausfall("controls/flight/aileron");
    }
    # Flap overspeed
    var vfe = klappen > 0.26 ? VFE : VFE_10;
    zeit_vfe = (klappen > 0.02 and kias > vfe) ? zeit_vfe + DT : 0;
    if (zeit_vfe > 3 and !FailureMgr.get_failure_level("controls/flight/flaps")) {
        meldung(sprintf("flaps overspeed %d KIAS (VFE %d) - flaps jammed", kias, vfe));
        ausfall("controls/flight/flaps");
    }
    # Load factor
    if (!boden) {
        if ((g > G_BRUCH or g < G_BRUCH_MIN) and !bruch) {
            bruch = 1; ueberlast = 1;
            meldung(sprintf("%.1f g - structural failure, ailerons and elevator jammed", g));
            ausfall("controls/flight/aileron"); ausfall("controls/flight/elevator");
        } elsif ((g > G_MAX or g < G_MIN) and !ueberlast) {
            ueberlast = 1;
            meldung(sprintf("%.1f g - structure overstressed (limit +%.1f / %.2f g), flaps jammed", g, G_MAX, G_MIN));
            ausfall("controls/flight/flaps");
        }
    }
    # Hot engine
    var itt = getprop("/fdm/jsbsim/propulsion/engine/itt-c") or 0;
    if (itt > 805) itt_s += DT;
    if (itt_s > 10 and motorschaden_s < 0) {
        motorschaden_s = 0;
        meldung(sprintf("ITT %d C over limit - engine damaged", itt));
    }
    # Oil loss: pressure falls over about 3 minutes, then the engine seizes
    if (getprop(F ~ "oil-loss")) oel = math.max(0, oel - DT / 180);
    else oel = 1.0;
    if (oel == 0 and motorschaden_s < 0) {
        motorschaden_s = 55;
        meldung("no oil pressure - engine seizing");
    }
    if (motorschaden_s >= 0) {
        motorschaden_s += DT;
        if (motorschaden_s > 60 and !FailureMgr.get_failure_level("engines/engine")) {
            meldung("engine failure");
            ausfall("engines/engine");
        }
    }
    # Flap motor sound (Sounds/tx1-sound.xml) while the flaps move
    setprop("/tx1/sound/flaps-moving", math.abs((getprop("/controls/flight/flaps") or 0) - klappen) > 0.01);
    var psi = (getprop("/engines/engine[0]/oil-pressure-psi") or 0) * 2.9 * oel;
    setprop("/tx1/display/oil-pressure-psi", psi);

    # Touchdown
    if (!boden) { sink_fpm = (getprop("/velocities/vertical-speed-fps") or 0) * 60; luft_s += DT; }
    if (boden and !war_boden and luft_s > 2) {
        if (sink_fpm < -900) {
            meldung(sprintf("touchdown at %d fpm - propeller strike, engine failure", -sink_fpm));
            ausfall("engines/engine");
        } elsif (sink_fpm < -600) {
            meldung(sprintf("hard landing at %d fpm - have the landing gear inspected", -sink_fpm));
        }
    }
    if (boden) luft_s = 0;
    war_boden = boden;

    # Fuel leaks: about 120 lb/h per tank
    foreach (var t; [["fuel-leak-left", 0], ["fuel-leak-right", 1]]) {
        if (!getprop(F ~ t[0])) continue;
        var p = "/consumables/fuel/tank[" ~ t[1] ~ "]/level-lbs";
        setprop(p, math.max(0, (getprop(p) or 0) - 120 / 3600 * DT));
    }
};

var zeitgeber = nil;   # global, otherwise garbage-collected (see elektrik.nas)

var start = func {
    foreach (var k; keys(namen))
        FailureMgr.add_failure_mode("tx1/" ~ k, namen[k], aktor(k));
    # Repair all (Equipment - System Failures) also resets the damage state
    foreach (var id; ["controls/flight/aileron", "controls/flight/elevator", "controls/flight/flaps", "engines/engine"])
        setlistener("/sim/failure-manager/" ~ id ~ "/failure-level", func(n) {
            if (!n.getValue()) zustand_zuruecksetzen();
        }, 0, 0);
    setlistener("/sim/signals/reinit", func { schonzeit = 10; zustand_zuruecksetzen(); }, 0, 0);
    schonzeit = 10;
    zeitgeber = maketimer(DT, takt);
    zeitgeber.start();
    print("TX-1: Schadensmodell bereit");
};

var lauscher = setlistener("/sim/signals/fdm-initialized", func(n) {
    if (n.getBoolValue()) { removelistener(lauscher); settimer(start, 1); }
}, 1, 0);
