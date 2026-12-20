# Sofle Choc Pro ZMK Configuration

Dieses Repository enthält die ZMK-Firmware-Konfiguration für die **Sofle Choc Pro** (eine ergonomische, geteilte Low-Profile-Tastatur mit Drehreglern und RGB-Underglow).

Die Belegung ist für identische Tasten auf Omarchy (Linux) und macOS gebaut. [`docs/tastenplan.html`](docs/tastenplan.html) erklärt das Konzept mit allen Ebenen und Hotkeys. Öffne die Datei lokal im Browser.

---

## 📑 Inhaltsverzeichnis

1. [Benutzerhandbuch & Schnelleinstieg](#-benutzerhandbuch--schnelleinstieg)
   - [Das Split-Keyboard-Prinzip](#1-das-split-keyboard-prinzip)
   - [Das Ebenen-System (Layer-Konzept)](#2-das-ebenen-system-layer-konzept)
   - [Modifikator-Rollen](#3-modifikator-rollen)
   - [Drehregler (Rotary Encoders)](#4-drehregler-rotary-encoders)
   - [Bluetooth: Kopplung & Profilverwaltung](#5-bluetooth-kopplung--profilverwaltung)
   - [RGB-Beleuchtung & Stromspar-Tipps](#6-rgb-beleuchtung--stromspar-tipps)
2. [Tasten-Lexikon & Abkürzungsverzeichnis](#-tasten-lexikon--abkürzungsverzeichnis)
   - [Bluetooth & System](#bluetooth--system)
   - [Stromversorgung & RGB-Beleuchtung](#stromversorgung--rgb-beleuchtung)
   - [Navigation, Bearbeitung & Zwischenablage](#navigation-bearbeitung--zwischenablage)
   - [Modifikatoren & ZMK-Spezialtasten](#modifikatoren--zmk-spezialtasten)
3. [Tastenbelegung nach Ebenen (Keymap Layers)](#-tastenbelegung-nach-ebenen-keymap-layers)
4. [Firmware erstellen (How to Build)](#-firmware-erstellen-how-to-build)
5. [Firmware flashen (How to Flash)](#-firmware-flashen-how-to-flash)
6. [Keymap-Grafiken generieren](#-keymap-grafiken-generieren)
7. [Verzeichnisstruktur](#-verzeichnisstruktur)

---

## 📖 Benutzerhandbuch & Schnelleinstieg

### 1. Das Split-Keyboard-Prinzip

Die **Sofle Choc Pro** besteht aus zwei separaten Hälften (Links und Rechts), die für eine natürliche, schulterbreite Handhaltung sorgen.
- **Linke Hälfte (Master / Central):** Die linke Seite übernimmt die Hauptverbindung zu Ihrem Computer (entweder über USB-C oder drahtlos per Bluetooth).
- **Rechte Hälfte (Peripheral):** Die rechte Seite kommuniziert kabellos via Bluetooth Low Energy (BLE) mit der linken Hälfte.
- **Daumentasten (Thumb Cluster):** Die Daumen übernehmen wichtige Funktionen wie `Space`, `Enter`, Modifikatoren (`ALT`, `CTRL`, `APP`) und das Umschalten der Ebenen (`LOWER`, `RAISE`).

> [!NOTE]
> Wenn Sie die Tastatur per USB nutzen, verbinden Sie stets die **linke Hälfte** mit Ihrem PC.

---

### 2. Das Ebenen-System (Layer-Konzept)

Da kompakte 58-Tasten-Tastaturen weniger Tasten haben als Standardtastaturen, werden zusätzliche Zeichen und Funktionen über **Ebenen (Layers)** erreicht:

```mermaid
graph TD
    Base["0: DEFAULT (Basis-Ebene)<br>Buchstaben, Zahlen, Grundfunktionen"]
    Lower["1: LOWER<br>F-Tasten & Sonderzeichen"]
    Raise["2: RAISE<br>Navigation & Modifikatoren"]
    Adjust["3: ADJUST<br>Bluetooth, USB/BT, RGB & Power"]

    Base -- "Halte LOWER (Linker Daumen)" --> Lower
    Base -- "Halte RAISE (Rechter Daumen)" --> Raise
    Base -- "Halte LOWER + RAISE gleichzeitig" --> Adjust
```

1. **Layer 0 (`default`):** Standard-Schreibebene mit Buchstaben, Zahlen (oberste Reihe), Pfeiltasten über Daumen/Layer und Standard-Satzzeichen.
2. **Layer 1 (`lower`):** Wird aktiviert, indem Sie die Daumentaste **`LOWER` gedrückt halten**.
   - Zugriff auf **F1 bis F12**.
   - Alle Programmier- und Sonderzeichen (`!`, `@`, `#`, `$`, `%`, `{`, `}`, `[`, `]`, `\`, `|`, etc.).
3. **Layer 2 (`raise`):** Wird aktiviert, indem Sie die Daumentaste **`RAISE` gedrückt halten**.
   - **Navigation:** Pfeile auf `H J K L`, darüber `Home`, `PgDn`, `PgUp`, `End`. Dazu `Del` und `Backspace`.
   - **Modifikatoren für die linke Hand** auf `A S D F`: `ALT`, `CTRL`, `Shift`, `APP`.
   - `Caps Lock`, `Print Screen`, `Insert` und die Kontextmenü-Taste.
4. **Layer 3 (`adjust` / Tri-Layer):** Aktiviert sich automatisch, wenn Sie **`LOWER` und `RAISE` gleichzeitig gedrückt halten**.
   - **Bluetooth-Profile** (`BT1`–`BT5`), **`BTCLR`** und **`USB/BT`-Umschalter** (`OUT_TOG`) – sicher getrennt von `RAISE`, damit kein Fehltipp die Verbindung trennt.
   - Steuerung der RGB-Underglow-Beleuchtung (Farbe, Sättigung, Helligkeit, Effekte).
   - `EXTPWR` (Abschalten der Stromversorgung für maximale Akkulaufzeit).
   - `BOOT` und `RESET` für beide Hälften.

---

### 3. Modifikator-Rollen

Jede Modifikator-Rolle sendet einen eigenen Tastencode. Jedes Betriebssystem ordnet die Rollen selbst zu. So brauchen weder Linux noch macOS ein Remapping-Programm für diese Tastatur.

| Rolle | Taste | Tastatur sendet | Linux (Omarchy) | macOS |
| :--- | :--- | :--- | :--- | :--- |
| **`WM`** | Caps-Position halten. Antippen sendet `ESC`. | `LCTRL+LALT+LGUI` | Super | Ctrl+Opt+Cmd (AeroSpace) |
| **`APP`** | Daumen, neben `LOWER` / `RAISE` | `RGUI` | Control | Cmd |
| **`CTRL`** | Daumen, eine Taste weiter außen | `RCTRL` | Control | Control |
| **`ALT`** | Daumen, ganz außen | `RALT` | Alt | Option |

Keine andere Taste sendet `LCTRL`, `LALT` oder `LGUI`. Diese Codes gehören zur `WM`-Taste.

Auf Linux macht die XKB-Option `sofle:mods` aus dem Repository `development-configurations` die Zuordnung. Ohne diese Option verhält sich die Tastatur dort falsch.

---

### 4. Drehregler (Rotary Encoders)

Jede Hälfte verfügt über einen klickbaren Drehregler mit folgenden Funktionen:

| Drehregler | Aktion | Ebene | Funktion |
| :--- | :--- | :--- | :--- |
| **Links** | Drehen im Uhrzeigersinn | Alle Ebenen | **Lautstärke lauter** (`VOL+`) |
| **Links** | Drehen gegen Uhrzeigersinn | Alle Ebenen | **Lautstärke leiser** (`VOL-`) |
| **Links** | Taste / Klick | Alle Ebenen | **Stummschalten** (`MUTE`) |
| **Rechts** | Drehen im Uhrzeigersinn | `default` | **Nach unten scrollen** (Mausrad) |
| **Rechts** | Drehen gegen Uhrzeigersinn | `default` | **Nach oben scrollen** (Mausrad) |
| **Rechts** | Drehen im Uhrzeigersinn | `lower` / `raise` / `adjust` | **Nächster Titel** (`NEXT`) |
| **Rechts** | Drehen gegen Uhrzeigersinn | `lower` / `raise` / `adjust` | **Vorheriger Titel** (`PREV`) |
| **Rechts** | Taste / Klick | Alle Ebenen | **Wiedergabe / Pause** (`PLAY`) |

---

### 5. Bluetooth: Kopplung & Profilverwaltung

Die Tastatur kann mit bis zu **5 verschiedenen Geräten** (PC, Laptop, Tablet, Smartphone etc.) gekoppelt werden:

#### Neues Gerät koppeln:
1. Halten Sie **`LOWER` + `RAISE`** gleichzeitig gedrückt (`ADJUST`-Ebene).
2. Drücken Sie eine der Profil-Tasten **`BT1` bis `BT5`** (Zahlenreihe oben links).
3. Öffnen Sie an Ihrem Computer/Handy die Bluetooth-Einstellungen, suchen Sie nach **`Sofle Choc Pro`** und bestätigen Sie die Verbindung.

#### Gerät wechseln & USB/Bluetooth umschalten:
- Halten Sie `LOWER` + `RAISE` gedrückt und tippen Sie das gewünschte Profil (`BT1` bis `BT5`) an. Die Tastatur verbindet sich sofort mit dem jeweiligen Gerät.
- Tippen Sie auf **`USB/BT`** (`OUT_TOG`, Taste `6` auf `ADJUST`), um zwischen USB- und Bluetooth-Ausgabe umzuschalten (praktisch, wenn die Tastatur per USB lädt, aber per Bluetooth tippen soll).

#### Verbindungsprobleme beheben (Profil zurücksetzen):
- Halten Sie `LOWER` + `RAISE` gedrückt und tippen Sie auf **`BTCLR`** (oben links). Dadurch wird die Kopplung des aktuell aktiven Profils gelöscht und kann neu eingerichtet werden.

---

### 6. RGB-Beleuchtung & Stromspar-Tipps

Die Beleuchtung wird über die **`ADJUST`**-Ebene gesteuert (halten Sie **`LOWER` + `RAISE`**):

- **`RGB_TOG`:** Schaltet die RGB-Beleuchtung **Ein / Aus**.
- **`RGB_EFF`:** Wechselt durch verschiedene RGB-Effekte (Animationen, Farbverläufe, statisches Licht).
- **`RGB_HUI` / `RGB_HUD`:** Farbton (Hue) ändern (Farbkreis vor- oder zurückblättern).
- **`RGB_SAI` / `RGB_SAD`:** Farbsättigung erhöhen oder verringern.
- **`RGB_BRI` / `RGB_BRD`:** Helligkeit erhöhen oder dimmen.

> [!TIP]
> **Akkulaufzeit maximieren mit `EXTPWR` (`EP_TOG`):**
> Auf der `ADJUST`-Ebene (Taste oben links) schaltet **`EXTPWR`** die Stromversorgung für LEDs und Displays hardwareseitig komplett ab. Dies verlängert die Akkulaufzeit im kabellosen Betrieb drastisch von wenigen Tagen auf mehrere Wochen/Monate!

---

## 🔍 Tasten-Lexikon & Abkürzungsverzeichnis

Hier finden Sie eine verständliche Erklärung aller nicht selbsterklärenden Tastenabkürzungen:

### Bluetooth & System

| Tastenbeschriftung | ZMK-Binding | Erklärung |
| :--- | :--- | :--- |
| **`BT1` – `BT5`** | `&bt BT_SEL 0..4` | Wählt Bluetooth-Profil 1 bis 5 aus (für 5 verschiedene Geräte, auf `ADJUST`). |
| **`BTCLR`** | `&bt BT_CLR` | Löscht die Bluetooth-Kopplungsdaten des aktuell ausgewählten Profils. |
| **`USB/BT`** | `&out OUT_TOG` | Schaltet die Ausgabe zwischen USB und Bluetooth um (auf `ADJUST`). |
| **`BOOT`** | `&bootloader` | Versetzt den Controller in den Bootloader-Modus zum Flashen neuer Firmware. |
| **`RESET`** | `&sys_reset` | Führt einen Software-Neustart der Tastatur durch. |

### Stromversorgung & RGB-Beleuchtung

| Tastenbeschriftung | ZMK-Binding | Erklärung |
| :--- | :--- | :--- |
| **`EXTPWR` / `EP TOG`** | `&ext_power EP_TOG` | Schaltet die externe VCC-Stromversorgung für LEDs ab/ein (wichtig für Akku-Schonung). |
| **`RGB_TOG`** | `&rgb_ug RGB_TOG` | Schaltet die RGB-Hintergrundbeleuchtung Ein oder Aus. |
| **`RGB_EFF`** | `&rgb_ug RGB_EFF` | Schaltet zum nächsten RGB-Lichteffekt / Animationsmodus um. |
| **`RGB_HUI` / `RGB_HUD`** | `&rgb_ug RGB_HUI` / `HUD` | **H**ue **I**ncrease / **D**ecrease: Ändert den Farbton (z. B. Rot → Grün → Blau). |
| **`RGB_SAI` / `RGB_SAD`** | `&rgb_ug RGB_SAI` / `SAD` | **Sa**turation **I**ncrease / **D**ecrease: Erhöht oder verringert die Farbsättigung. |
| **`RGB_BRI` / `RGB_BRD`** | `&rgb_ug RGB_BRI` / `BRD` | **Br**ightness **I**ncrease / **D**ecrease: Erhöht oder verringert die Helligkeit. |

### Navigation, Bearbeitung & Zwischenablage

| Tastenbeschriftung | ZMK-Binding | Erklärung |
| :--- | :--- | :--- |
| **`LEFT` / `DOWN` / `UP` / `RIGHT`** | `&kp LEFT/DOWN/UP/RIGHT` | Pfeiltasten zur Cursor-Navigation (auf `RAISE` unter `H`, `J`, `K`, `L`). |
| **`HOME` / `END`** | `&kp HOME` / `&kp END` | Zeilenanfang / Zeilenende (auf `RAISE` über `H` und `L`). |
| **`PGUP` / `PGDN`** | `&kp PG_UP` / `&kp PG_DN` | **Bild auf** / **Bild ab** (seitenweises Scrollen). |
| **`INS`** | `&kp INS` | **Einfügen**-Taste (Insert). |
| **`DEL`** | `&kp DEL` | **Entfernen**-Taste (löscht Zeichen rechts vom Cursor). |
| **`BSPC` / `BKSPC`** | `&kp BSPC` | **Backspace** / Rücktaste (löscht Zeichen links vom Cursor). |
| **`PSCR` / `PSCRN`** | `&kp PSCRN` | **Drucken / Screenshot** (Print Screen). |
| **`CMENU`** | `&kp K_CMENU` | **Kontextmenü-Taste** (entspricht einem Rechtsklick an der Cursor-Position). |
| **`CLCK`** | `&kp CLCK` | **Caps Lock** (Dauerhafte Großschreibung feststellen). |
| **`MUTE`** | `&kp C_MUTE` | Ton stummschalten / Lautstärke ein. |
| **`PLAY`** | `&kp C_PLAY` | Medienwiedergabe starten oder pausieren. |

### Modifikatoren & ZMK-Spezialtasten

| Tastenbeschriftung | ZMK-Binding | Erklärung |
| :--- | :--- | :--- |
| **`WM`** | `&hm LC(LA(LGUI)) ESCAPE` | Halten: Fenster-Manager-Taste. Antippen: `ESC`. Siehe Abschnitt 3. |
| **`APP`** | `&kp RGUI` | App-Befehle wie Kopieren und Speichern. Siehe Abschnitt 3. |
| **`CTRL`** | `&kp RCTRL` | **Steuerungs-Taste** (`Strg` / `Ctrl`). |
| **`ALT`** | `&kp RALT` | **Alt-Taste** (bzw. `Option ⌥` auf Mac). |
| **`SHIFT` / `LSHFT` / `RSHFT`** | `&kp LSHFT` / `RSHFT` | **Umschalttaste** für Großbuchstaben. |
| **`GRAVE` / `` ` ``** | `&kp GRAVE` | Backtick / Gravis (und Tilde `~` mit Shift). |
| **`-`** | `&kp MINUS` | Minus (und Unterstrich `_` mit Shift), oben rechts. |
| **`trans` / `▽`** | `&trans` | **Transparent:** Die Taste leitet den Tastendruck an die darunterliegende Ebene (`default`) weiter. |
| **`none`** | `&none` | **Deaktiviert:** Auf dieser Ebene ohne Funktion (verhindert Fehlbedienung). |

---

## 🗺️ Tastenbelegung nach Ebenen (Keymap Layers)

### Gesamtübersicht

![Keymap Overview](img/keymap.png)

<details>
<summary><b>🔍 Einzelne Ebenen anzeigen (Hier aufklappen)</b></summary>

#### 1. Default Layer (Basis)
![Default Layer](img/keymap-default.png)

#### 2. Lower Layer (F-Tasten & Sonderzeichen)
![Lower Layer](img/keymap-lower.png)

#### 3. Raise Layer (Navigation & Bluetooth)
![Raise Layer](img/keymap-raise.png)

#### 4. Adjust Layer (RGB-Licht & Power-Management)
![Adjust Layer](img/keymap-adjust.png)

</details>

---

## 🛠️ Firmware erstellen (How to Build)

GitHub Actions baut die Firmware automatisch bei jedem Push in dieses Repository:

1. Änderungen zu GitHub committen und pushen:
   ```bash
   git add .
   git commit -m "Update keymap configuration"
   git push origin main
   ```
2. Öffnen Sie den Reiter **Actions** im GitHub-Repository.
3. Wählen Sie den neuesten Workflow-Lauf aus.
4. Laden Sie das Archiv `firmware.zip` aus dem Abschnitt **Artifacts** herunter.
5. Nach dem Entpacken erhalten Sie folgende `.uf2`-Dateien:
   - `sofle_choc_pro_left-zmk.uf2` (Linke Hälfte)
   - `sofle_choc_pro_right-zmk.uf2` (Rechte Hälfte)
   - `sofle_choc_pro_left-settings_reset-zmk.uf2` (Reset-Firmware für links)
   - `sofle_choc_pro_right-settings_reset-zmk.uf2` (Reset-Firmware für rechts)

---

## ⚡ Firmware flashen (How to Flash)

### Automatisch per Skript (Empfohlen)

Das Skript [`flash.sh`](flash.sh) lädt automatisch das neueste Build-Artefakt von GitHub Actions (via `gh`), erkennt das `NICENANO`-Laufwerk auf Linux und macOS und führt dich durch beide Hälften:

```bash
./flash.sh              # Beide Hälften nacheinander (erst links, dann rechts)
./flash.sh --left       # Nur linke Hälfte
./flash.sh --right      # Nur rechte Hälfte
./flash.sh --reset      # settings_reset-Firmware flashen
```

### Manuell

1. Schließen Sie die **linke Hälfte** der Tastatur per USB-C-Kabel an Ihren Computer an.
2. Versetzen Sie die Hälfte in den **Bootloader-Modus**:
   - Drücken Sie den physischen Reset-Taster auf dem Board **zweimal schnell hintereinander**, oder
   - Drücken Sie die Taste `BOOT` auf der Tastatur.
3. Ein neues Wechsellaufwerk namens **`NICENANO`** erscheint auf Ihrem Computer.
4. Kopieren Sie die Datei **`sofle_choc_pro_left-zmk.uf2`** auf das Laufwerk `NICENANO`.
5. Das Laufwerk trennt sich nach dem Schreibvorgang automatisch und die Tastatur startet neu.
6. Wiederholen Sie dieselben Schritte für die **rechte Hälfte** mit der Datei **`sofle_choc_pro_right-zmk.uf2`**.

> [!IMPORTANT]
> Sollten Probleme bei der Bluetooth-Verbindung zwischen den beiden Hälften auftreten, flashen Sie zunächst auf beiden Hälften die jeweilige `settings_reset-zmk.uf2` Datei, um die Konfiguration zurückzusetzen, und anschließend die reguläre Firmware neu.

---

## 🎨 Keymap-Grafiken & Tastenplan generieren

Die Grafiken (`img/*.png`) und die eingebetteten Tastatur-SVGs in [`docs/tastenplan.html`](docs/tastenplan.html) werden **automatisch per GitHub Action** (`.github/workflows/keymap-docs.yml`) aktualisiert, sobald sich `config/sofle_choc_pro.keymap` oder `docs/tastenplan.template.html` ändert.

Sie können alles auch jederzeit lokal mit `draw_keymap.sh` neu erzeugen:

### Voraussetzungen
Installieren Sie folgende Hilfsprogramme:
- `uv` (oder `uvx` / `keymap-drawer` direkt im `PATH`)
- `rsvg-convert` (Paket `librsvg`)
- `python3` mit `pyyaml`

### Skript ausführen
```bash
./draw_keymap.sh
```

Das Skript generiert:
- `img/keymap.png`: Gesamtübersicht aller Ebenen
- `img/keymap-<layer>.png`: Diagramme der einzelnen Ebenen
- `docs/tastenplan.html`: Aktualisierter Tastenplan aus `docs/tastenplan.template.html`

---

## 📁 Verzeichnisstruktur

- `boards/arm/sofle_choc_pro/`: Hardware- und Board-Definitionen (DTS/DTSI, Pinbelegung, Split-Akku-Proxy).
- `config/sofle_choc_pro.keymap`: Tastenbelegung (Keymap) und Layer-Definitionen (Single Source of Truth).
- `config/sofle_choc_pro.conf`: Feature- und Energiespar-Konfiguration (Pointing/Scroll, Deep Sleep, RGB-Auto-Off, BT-Sendeleistung).
- `build.yaml`: GitHub Actions Build-Matrix-Datei.
- `.github/workflows/build.yml`: Automatischer ZMK-Firmware-Build.
- `.github/workflows/keymap-docs.yml`: Automatische Generierung von `img/` und `docs/tastenplan.html`.
- `draw_keymap.sh`: Shell-Skript zur lokalen Generierung von Keymap-Grafiken und `docs/tastenplan.html`.
- `flash.sh`: Interaktives Flash-Skript für Linux & macOS (lädt die neueste CI-Firmware via `gh`).
- `docs/tastenplan.template.html`: HTML-Vorlage für den Tastenplan (Quelltext für Texte & Hotkeys).
- `docs/tastenplan.html`: Generierte Erklärseite mit Rollen, Ebenen und Hotkeys für Linux und macOS.
- `img/`: Generierte Keymap-Grafiken.

