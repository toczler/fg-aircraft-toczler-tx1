# Toczler TX-1 – STOL-Turboprop-Buschflieger für FlightGear

[English](README.md) · **Deutsch**

Die TX-1 ist ein eigener Entwurf für **FlightGear 2024.1**: ein einmotoriger Schulterdecker mit Turboprop der PT6A-Klasse, festem Bugradfahrwerk auf Tundrareifen und einem Garmin-G1000-Cockpit mit GFC-700-Autopilot. Sie ist für kurze, holprige Pisten, Schnee und Eis gebaut. Sie hat eine Turbine statt eines Kolbenmotors: wegen der Zuverlässigkeit, des Kaltstarts und weil es im Norden Jet-A gibt.

![TX-1 in FlightGear](docs/tx1_flightgear.png)

| | |
|---|---|
| Spannweite | 15,2 m (50 ft), Flügelfläche 29,7 m² (320 ft²) |
| Höchstabflugmasse | 2950 kg (6500 lb), leer 1540 kg (3400 lb) |
| Triebwerk | Turboprop, 750 PS, Propeller 1700 U/min |
| Kraftstoff | 2 × 800 lb Jet-A |
| Klappen | Doppelspaltklappen bis 40° |
| Flugmodell | JSBSim |
| Stand | Alpha |

## Installation

1. Oben rechts auf **Code → Download ZIP** klicken (oder ein Release laden) und entpacken.
2. Im FlightGear-Launcher **Add-ons → Aircraft folders → +** wählen. Den entpackten Ordner hinzufügen, also den Ordner, in dem `Toczler-TX1` liegt.
3. Im Launcher unter *Aircraft* nach **Toczler TX-1** suchen und auswählen.

Alternativ über die Kommandozeile: `fgfs --fg-aircraft=<ordner> --aircraft=tx1`

## Cockpit

![Cockpit](docs/cockpit.png)

- **G1000:** zwei PFDs und ein MFD (FG1000 aus FGData). Der GFC-700-Autopilot ist auf die TX-1 abgestimmt.
- **Triebwerksanzeige (MFD, linke Leiste):**
  - Drehmoment, ITT, Propellerdrehzahl, Ng, Kraftstoffdurchfluss, Öldruck und -temperatur, Kraftstoff links/rechts
  - Bus-Spannung, Batteriestrom, verbrauchter Kraftstoff, Restflugzeit
  - Warnungen rot (OIL PRESS, ITT, NG), Hinweise gelb (GEN OFF, LOW VOLTS, FUEL L/R, STARTER)
- **Reserveinstrumente:** Fahrtmesser, Höhenmesser und ein elektrischer Horizontkreisel, der ohne Strom ausläuft. Über der Frontscheibe sitzt ein Magnetkompass mit echten Drehfehlern.
- **Deckenkonsole:** 12 Schalter in zwei Reihen und vier beschrifteten Gruppen – POWER (BATT, GEN, AVIONICS), ENGINE (FUEL PUMP, IGNITION, STARTER), LIGHTS (BEACON, NAV, STROBE, LDG, TAXI) und ICE (PITOT HT). Kippschalter mit Knauf und Sechskantmutter, STARTER mit Schutzbügel. Bedienung per Mausklick.
- **Texturen:** Kabine (Sitze mit Lederkorn und Stoffeinsatz, Teppich, Verkleidung, Gurte, Sitzgestelle) und Außenhaut mit Blechstößen und Nietreihen, aus zwei erzeugten Textur-Atlanten.
- **Knieblende unter der Tafel:** Griff der Feststellbremse.
- **Menü TX-1:** *Autostart* arbeitet die Anlass-Checkliste Schritt für Schritt ab (auch aus kalt und dunkel), *Shut down engine* stellt ab, und jeder G1000-Bildschirm (PFD links, MFD, PFD rechts) lässt sich als eigenes, vergrößerbares Fenster mit klickbaren Tasten öffnen.
- **Mittelkonsole:** Leistungs-, Propeller- und Condition-Hebel, Klappenhebel, Höhenrudertrimmrad, Seitenruder-Trimmknopf (Links-/Mittelklick, Mausrad) und Tankwahlschalter (Klick: OFF → LEFT → BOTH → RIGHT).

![Schalterleiste](docs/switch_panel.png)

## Fliegen

**Checklisten:** *Hilfe → Flugzeug Checklisten*. Es gibt sechs Phasen, von *Before Starting Engine* bis *Shutdown*. Der Knopf **?** zeigt, wo das jeweilige Bedienelement sitzt.

**Anlassen:**
1. Batterie EIN, Tankwahl BOTH, Condition-Hebel aus CUT-OFF.
2. FUEL PUMP und IGNITION EIN.
3. STARTER EIN halten, nach etwa 3 s zündet die Turbine.
4. Starter AUS. Der Generator geht ab 50 % Ng ans Netz.

**Startvarianten:**
- *Startbereit (Standard):* Batterie, Generator und Avionik EIN, Motor aus.
- *Kalt und dunkel:* `--prop:bool:/tx1/cold-and-dark=1`. Alles ist aus, die Feststellbremse gezogen und die Tankwahl auf OFF.
- *In der Luft:* `--in-air --altitude=3000 --vc=120`. Der Motor läuft bereits.

**Tasten:**
- Klappen `[` `]`
- Gas Bild hoch/runter
- Propeller Strg+Bild hoch/runter
- Türen `d` / `D` / Strg+D
- Lichter `O` `K` Strg+K `L` Strg+L

### Flugleistungen (eigenständiges JSBSim, ohne Wind)

| | leicht (4580 lb, 1000 lb Kraftstoff) | voll (6500 lb, 1600 lb Kraftstoff) |
|---|---|---|
| Überziehen, Klappen 0 / 40° | 53 / 43 kt | 62 / 50 kt |
| Start, Klappen 20°: Rollstrecke / bis 50 ft | 102 / 238 m | 207 / 404 m |
| Steigen bei 100 kt, Meereshöhe | ~3000 ft/min | ~1900 ft/min |
| Reise 10 000 ft, 80 % Leistung | 174 KTAS, 391 lb/h | 171 KTAS, 391 lb/h, ~700 NM |
| Reise 20 000 ft, 60 % Leistung | 168 KTAS, 291 lb/h | 159 KTAS, 291 lb/h, ~870 NM |

Grenzwerte: VNE 190 KIAS. Klappen bis 10° unter 150 KIAS, mehr als 10° unter 120 KIAS. Lastvielfache +3,8 / −1,52 g. ITT 805 °C.

## Ausfälle und Schäden

Unter *Ausrüstung → Systemausfälle* stehen die FlightGear-Ausfälle (Instrumente, Ruder, Motor) und die TX-1-Systeme:
- Generator
- Batterie
- Avionikschiene
- Kraftstoffleck links/rechts
- Ölverlust

Sie lassen sich von Hand oder zufällig (MTBF) auslösen und dort auch reparieren.

Auch der Pilot kann etwas kaputt machen:
- **Zu schnell:** Über VNE flattern die Querruder und blockieren.
- **Klappen zu schnell gefahren:** Die Klappen blockieren.
- **Zu viel Last:** Über der Grenze blockieren die Klappen, über dem 1,5-Fachen bricht die Struktur.
- **Zu heiß:** Ein überhitzter Motor fällt später aus.
- **Ölverlust:** Der Öldruck fällt, danach frisst der Motor.
- **Aufsetzen:** Eine harte Landung gibt eine Warnung, ab 900 ft/min schlägt der Propeller auf.

Meldungen erscheinen auf dem Bildschirm.

## Noch nicht fertig

- Flugmodell und Systeme sind Alpha.
- Getestet in FlightGear 2024.1. FlightGear next (neuer Renderer) ist vorbereitet, aber noch nicht getestet.

## Lizenz

[GPL-2.0-or-later](LICENSE), wie FlightGear. Die TX-1 ist ein eigener Entwurf. Übernommen aus FlightGear und seinen Flugzeugen (alles GPL):
- **Triebwerks- und Propellertabellen:** nach PT6A-67D und 14SF-23 der FlightGear-**DHC-8** (auf 750 PS skaliert).
- **G1000:** GDU-1045-Anzeigen und GFC-700-Autopilotlogik kopiert aus **FG1000** in FGData (Stuart Buchanan und Mitwirkende). Die Triebwerksseite folgt dessen `EIS-C182T.nas`.
- **Aus FGData:** Standard-Instrumentierung (`instrumentation-tx1.xml`), Pilotenfigur, Checklisten-Marker, Geräusche und die HDR-Shader aus FlightGear next.

Autoren: Toczler, Claude.
