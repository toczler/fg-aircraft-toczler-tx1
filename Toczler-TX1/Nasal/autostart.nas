# Toczler TX-1 – automatic engine start and shutdown (menu TX-1, 28.11.2026)
# Follows the "Before start" / "Engine start" / "After start" checklists step by step with short pauses, so the
# switches and levers can be watched moving. The light-off itself is done by elektrik.nas (STARTER + bus + IGNITION
# + tank + condition out of CUT-OFF -> set-running after 3 s); this file only operates the controls in order.

var S = "/tx1/schalter/";
var E = "/controls/engines/engine[0]/";
var zeitgeber = nil;     # global, otherwise the garbage collector removes the timer (lesson 27.11.)
var schritte = [];
var nr = 0;
var warten_bis = 0;
var frist = 0;

var meldung = func(t) { gui.popupTip("TX-1: " ~ t, 3); print("TX-1 autostart: " ~ t); };
var ng = func { return tx1_elektrik.ng(); };
var jetzt = func { return getprop("/sim/time/elapsed-sec") or 0; };

# Step: [pause in s before the step, action, optional wait condition, timeout in s, message on timeout]
var schritt = func(pause, aktion, bedingung = nil, max = 0, fehler = "") {
    return {pause: pause, aktion: aktion, bedingung: bedingung, max: max, fehler: fehler};
};

var ablauf = func {
    if (nr >= size(schritte)) { zeitgeber.stop(); return; }
    var s = schritte[nr];
    if (warten_bis == 0) warten_bis = jetzt() + s.pause;
    if (jetzt() < warten_bis) return;
    if (frist == 0) {                     # run the action once
        s.aktion();
        frist = jetzt() + s.max;
    }
    if (s.bedingung != nil and !s.bedingung()) {
        if (jetzt() > frist) { meldung(s.fehler); zeitgeber.stop(); }
        return;
    }
    nr += 1; warten_bis = 0; frist = 0;
};

var starten = func(liste) {
    if (zeitgeber != nil) zeitgeber.stop();
    schritte = liste; nr = 0; warten_bis = 0; frist = 0;
    zeitgeber = maketimer(0.2, ablauf);
    zeitgeber.start();
};

var autostart = func {
    if (getprop("/engines/engine[0]/running")) {
        meldung("engine already running – generator and avionics on");
        starten([schritt(0, func { setprop(S ~ "batt", 1); setprop(S ~ "gen", 1); }),
                 schritt(1, func { setprop(S ~ "avionics", 1); setprop(S ~ "nav", 1); })]);
        return;
    }
    starten([
        schritt(0, func {
            meldung("autostart – before start");
            setprop("/controls/gear/brake-parking", 1);
            setprop(E ~ "throttle", 0);
            setprop(E ~ "propeller-pitch", 1);
            setprop(E ~ "cutoff", 1);
            setprop("/tx1/tankwahl", 2);
            setprop(S ~ "avionics", 0);
        }),
        schritt(1.0, func setprop(S ~ "batt", 1)),
        schritt(0.8, func setprop(S ~ "beacon", 1)),
        schritt(0.8, func setprop(S ~ "fuelpump", 1)),
        schritt(0.8, func setprop(S ~ "ignition", 1)),
        schritt(0.8, func { meldung("starter on"); setprop(S ~ "starter", 1); }),
        schritt(2.0, func { meldung("condition lever LOW IDLE"); setprop(E ~ "condition", 0); setprop(E ~ "cutoff", 0); },
                func getprop("/engines/engine[0]/running"), 20, "no light-off – check bus voltage and fuel"),
        schritt(0, func nil, func ng() > 50, 20, "Ng stays below 50 %"),
        schritt(0.5, func { meldung("starter and ignition off"); setprop(S ~ "starter", 0); setprop(S ~ "ignition", 0); }),
        schritt(1.0, func setprop(S ~ "gen", 1)),
        schritt(1.0, func setprop(S ~ "avionics", 1)),
        schritt(0.8, func { setprop(S ~ "nav", 1); meldung("autostart complete – check the checklist"); }),
    ]);
};

var abstellen = func {
    starten([
        schritt(0, func {
            meldung("shutdown – condition lever CUT-OFF");
            setprop(E ~ "throttle", 0);
            setprop("/controls/gear/brake-parking", 1);
            setprop(E ~ "cutoff", 1);
        }),
        schritt(1.5, func { setprop(S ~ "avionics", 0); setprop(S ~ "fuelpump", 0); }),
        schritt(1.0, func { foreach (var k; ["landing", "taxi", "strobe", "nav"]) setprop(S ~ k, 0); }),
        schritt(1.0, func { setprop(S ~ "gen", 0); setprop(S ~ "beacon", 0); }),
        schritt(1.0, func { setprop(S ~ "batt", 0); meldung("shutdown complete"); }),
    ]);
};

# Trigger by property as well (telnet tests, own key bindings): /tx1/autostart = 1, /tx1/abstellen = 1
setlistener("/tx1/autostart", func(n) { if (n.getBoolValue()) { n.setBoolValue(0); autostart(); } }, 0, 0);
setlistener("/tx1/abstellen", func(n) { if (n.getBoolValue()) { n.setBoolValue(0); abstellen(); } }, 0, 0);
