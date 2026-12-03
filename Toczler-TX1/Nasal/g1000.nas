# Garmin G1000 of the TX-1 (FG1000 from FGData). Reference: Cessna 208B Grand Caravan (G1000 as standard:
# two PFDs, one MFD). Devices (tx1-model.xml): 1 = left PFD (pilot), 2 = centre MFD, 3 = right PFD.
# Sequence as in FG1000/README: load FG1000.nas, start the interface controller, create and show the devices.
# Engine display: own turbine page (Nasal/eis_tx1.nas + Models/GDU/EIS-TX1.svg) instead of the piston Cessna one.
var nasal_dir = getprop("/sim/fg-root") ~ "/Aircraft/Instruments-3d/FG1000/Nasal/";
io.load_nasal(nasal_dir ~ "FG1000.nas", "fg1000");
io.load_nasal(nasal_dir ~ "Interfaces/GenericInterfaceController.nas", "fg1000");
# With an own EIS class FG1000.new does not load the EIS helper files itself (only if EIS_Class == nil)
foreach (var f; ["EIS/EISController.nas", "EIS/EISStyles.nas", "EIS/EISOptions.nas"]) io.load_nasal(nasal_dir ~ f, "fg1000");
io.load_nasal(getprop("/sim/aircraft-dir") ~ "/Nasal/eis_tx1.nas", "fg1000");

# 28.11.2026: Geräte als eigenes Fenster (Menü TX-1 → PFD/MFD-Fenster), Bild + klickbare Tasten (FG1000 GUI)
var geraet = nil;
var fenster = func(i, groesse = 0.75) {
    if (geraet == nil) { gui.popupTip("G1000 not started yet"); return; }
    geraet.displayGUI(int(i), groesse);
};
# also by property (telnet tests, key bindings): /tx1/g1000-fenster = 1, 2 or 3
setlistener("/tx1/g1000-fenster", func(n) { var i = int(num(n.getValue()) or 0); if (i >= 1 and i <= 3) { n.setValue(0); fenster(i); } }, 0, 0);

var start = func {
    var ic = fg1000.GenericInterfaceController.getOrCreateInstance();
    ic.start();
    # piston engine data off, TX-1 turbine data on
    ic.GenericEISPublisherInstance.stop();
    var eis = fg1000.TX1EISPublisher.new();
    eis.start();
    var g1000 = fg1000.FG1000.getOrCreateInstance(fg1000.EIS_TX1, "Aircraft/Toczler-TX1/Models/GDU/EIS-TX1.svg");
    geraet = g1000;
    g1000.addPFD(1);
    g1000.addMFD(2);
    g1000.addPFD(3);
    g1000.display(1);
    g1000.display(2);
    g1000.display(3);
    # Power: shown here once; the listener below switches via the avionics bus
    foreach (var i; [1, 2, 3]) {
        g1000.show(i);
        # next: canvas also as emissive texture, otherwise dull, dark screens (same method as the Dash 8;
        # 2024.1 does not know this texture and ignores the placement)
        g1000.getDisplay(i).getCanvas().addPlacement({"node": "Screen" ~ i, "texture": "emissive"});
    }
    # 27.11.2026: power from the avionics bus (Nasal/elektrik.nas, AVIONICS switch)
    var strom = func {
        var an = (getprop("/systems/electrical/outputs/avionics") or 0) > 20;
        foreach (var i; [1, 2, 3]) {
            if (an) g1000.show(i); else g1000.hide(i);
        }
    };
    setlistener("/systems/electrical/outputs/avionics", strom, 1, 0);
    print("TX-1: G1000 (FG1000) gestartet – PFD 1, MFD 2, PFD 3");
    # Test helper (like the Dash 8 FMS): key press without mouse, e.g. /instrumentation/FG1000/test/taste = "AP"
    # (names as in GDU-1045.1.xml <notification>: AP, FD, HDG, ALT, NAV, VS, FLC, APR, VNV, NOSE_UP, NOSE_DOWN ...)
    setlistener("/instrumentation/FG1000/test/taste", func(n) {
        var t = n.getValue();
        if (t == nil or t == "") return;
        fgcommand("FG1000HardKeyPushed", props.Node.new({"device": 1, "notification": t, "offset": 1}));   # offset like the real keys
        n.setValue("");
    }, 0, 0);
};
var lauscher = setlistener("/sim/signals/fdm-initialized", func(n) {
    if (n.getBoolValue()) { removelistener(lauscher); start(); }
}, 1, 0);
