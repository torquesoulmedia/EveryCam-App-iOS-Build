# EveryCam — Funktionsspezifikation (v1)

> **Status:** In aktiver Umsetzung, Phasen 1–9 gebaut · **Version:** 0.8 · **Stand:** 2026-12-19
> **Zielplattform:** iOS 17+, iPhone 14 und neuer · **Stack:** Swift / SwiftUI / AVFoundation
>
> Dieses Dokument ist die **einzige Quelle der Wahrheit** für den Funktionsumfang von EveryCam.
> Bei Widersprüchen zwischen Code, Kommentaren und diesem Dokument gilt dieses Dokument.
> Arbeitsregeln, Coding-Konventionen und Baureihenfolge stehen in `CLAUDE.md`.

---

## 0. Herkunft & Pivot

EveryCam entsteht als eigenständiges Xcode-Projekt aus einer **1:1-Kopie des fertigen TrickCam-Basic-Stands**
(Action-Sport-Kamera-App, siehe `../Claude Code TrickCam/spec.md`) — Codebasis, Architektur und Kernzyklus sind
übernommen, aber die **Produktausrichtung wird bewusst neu definiert**:

| | TrickCam (Ursprung) | EveryCam (dieses Dokument) |
|---|---|---|
| Zielgruppe | Action-Sport-Filmer | **Jeder Nutzer, jeder Kontext** — Festivals, Familienfeiern, Haustiere, Kids, und alles, was noch niemand bedacht hat |
| Anwendungsbereich | Eng (Trick filmen, Athlet zuordnen) | **Bewusst unbegrenzt** — die App trifft keine Annahme darüber, wofür sortiert wird |
| Aufnahmeart | Nur Video | **Foto und Video** |
| Zuordnung | Fest: „Bail" (Fehlversuch) oder „Make: Athlet" | **Frei benannte Tags**, beliebig viele, ohne feste Rollen |
| Single/Dual-Modus | Aktives Feature | Code bleibt erhalten, **aus der UI entfernt** — zurückgestellt für ein späteres Update |
| Farbschema | Rot=Bail, Grün=Make, sonst Graustufen | **Komplett neu zu gestalten** (siehe §6) |

Alles, was im Folgenden nicht explizit abweicht, gilt als aus TrickCam übernommenes, bewährtes Grundprinzip
(native Kamerafunktionen, kein Nachbau, atomare Persistenz, keine Aufnahme-Limits, Offline-only, ein fester,
nicht vom System abhängiger Darstellungsmodus — jetzt aber **fest hell** mit warmer Sand-/Champagner-Palette
statt TrickCams festem Dunkelmodus, siehe [§6](#6-style-guide)).

---

## Inhaltsverzeichnis

1. [Produktziel & Scope](#1-produktziel--scope)
2. [Glossar](#2-glossar)
3. [Technische Rahmenbedingungen](#3-technische-rahmenbedingungen)
4. [Datenmodell](#4-datenmodell)
5. [Ordner- und Dateistruktur](#5-ordner--und-dateistruktur)
6. [Style Guide](#6-style-guide)
7. [Bildschirm 1 — Aufnahme-Hauptbildschirm](#7-bildschirm-1--aufnahme-hauptbildschirm)
8. [Bildschirm 1a — Dialog „Neue Sammlung anlegen"](#8-bildschirm-1a--dialog-neue-sammlung-anlegen)
9. [Bildschirm 1b — Zuordnungs-Panel](#9-bildschirm-1b--zuordnungs-panel)
10. [Bildschirm 2 — Sammlungen-Übersicht](#10-bildschirm-2--sammlungen-übersicht)
11. [Bildschirm 3 — Sammlung-Galerie](#11-bildschirm-3--sammlung-galerie)
12. [Bildschirm 4 — Globale Settings](#12-bildschirm-4--globale-settings)
13. [Gesamt-Workflow](#13-gesamt-workflow)
14. [Entschiedene Edge Cases](#14-entschiedene-edge-cases)
15. [Explizit NICHT umzusetzen](#15-explizit-nicht-umzusetzen)
16. [Noch offen / Annahmen](#16-noch-offen--annahmen)
17. [Akzeptanzkriterien](#17-akzeptanzkriterien)

---

## 1. Produktziel & Scope

**EveryCam** ist eine native iOS-App zum Aufnehmen und **sofortigen, freien Sortieren** von Fotos und Videos —
für jeden erdenklichen Anlass, nicht für eine bestimmte Zielgruppe.

**Kernversprechen (unverändert aus TrickCam übernommen):** Aufnehmen → in **einem** Tap einer frei benannten
Kategorie zuordnen → Datei liegt automatisch im richtigen Ordner. Kein Nachsortieren am Ende des Tages, keine
Nachbearbeitung, kein Verlassen des Aufnahme-Flows.

**Drei Säulen:**

| Säule | Bedeutung |
|---|---|
| **Aufnahme** | Native iPhone-Kamerafunktionen — **Foto und Video** —, keine Eigenentwicklung von Kamera-Logik |
| **Zuordnung** | Sofort nach jeder Aufnahme, ein Tap auf einen frei benannten Tag, Panel schließt sich automatisch |
| **Organisation** | Deterministische Ordnerstruktur im App-Sandbox-Speicher + `collection.json` als Metadaten-Index |

**Was sich gegenüber TrickCam ändert (Zusammenfassung, Details in den jeweiligen Kapiteln):**

- Aufnahme umfasst jetzt **Fotos** zusätzlich zu Videos ([§7](#7-bildschirm-1--aufnahme-hauptbildschirm)).
- Die feste Zwei-Rollen-Zuordnung „Bail"/„Make: Athlet" entfällt vollständig. An ihre Stelle tritt ein
  **rein flaches System frei benannter Tags** — beliebig viele, gleichberechtigt, ohne eingebaute
  Verwerfen-Sonderrolle ([§9](#9-bildschirm-1b--zuordnungs-panel)).
- „Session" heißt jetzt **„Sammlung"** — bewusst neutral, ohne erzwungenen Zeit- oder Ortsbezug, damit sowohl
  ein einzelnes Festival-Wochenende als auch eine dauerhafte Kategorie wie „Unser Hund" hineinpasst
  ([§2](#2-glossar)).
- Der Single/Dual-Aufnahmemodus (Hochkant + nachgelagerter 16:9-Crop) bleibt **im Code erhalten**, wird aber
  **aus der sichtbaren UI entfernt** — Kandidat für ein späteres Update, siehe `CLAUDE.md` §7.
- Das Farbschema wird komplett neu gestaltet, da die alte Rot/Grün-Logik (Fehlversuch/Erfolg) mit dem
  Wegfall der Bail/Make-Rollen ihre Grundlage verliert ([§6](#6-style-guide)).

**Nicht-Ziele:** Wie in TrickCam — kein Video-Tracking, keine Nachbearbeitung, keine manuellen
Kamera-Detaileinstellungen. Siehe [§15](#15-explizit-nicht-umzusetzen).

---

## 2. Glossar

| Begriff | Bedeutung |
|---|---|
| **Sammlung** (ersetzt „Session") | Ein frei benannter Container für Aufnahmen. Entspricht 1:1 einem Ordner unter `Sammlungen/`. Erzwingt **keinen** Anlass- oder Zeitbezug — kann ein einzelnes Ereignis sein (Festival-Wochenende, Geburtstag) oder eine dauerhafte, offene Kategorie (Haustier, ein bestimmtes Kind). Hat Name, Anlage-Datum, Tags, Aufnahmen. |
| **Aktive Sammlung** | Die Sammlung, der neu aufgenommene Fotos/Videos zugeordnet werden. Genau eine oder keine. |
| **Tag** (ersetzt „Athlet") | Eine frei vom Nutzer benannte Kategorie innerhalb einer Sammlung, z. B. „Oma", „Draußen", „Beste Szenen", „Unscharf". **Keine Rollen-Unterscheidung mehr** — jeder Tag ist gleichberechtigt, es gibt keinen fest eingebauten „Verwerfen"-Tag. Will ein Nutzer eine Verwerfen-Kategorie, legt er sie sich selbst als ganz normalen Tag an. |
| **Aufnahme** (ersetzt „Clip") | Eine einzelne Foto- oder Videoaufnahme. |
| **Foto-Modus / Video-Modus** | Neuer, gleichberechtigter Umschalter für die Aufnahmeart (siehe [§7](#7-bildschirm-1--aufnahme-hauptbildschirm)). |
| **Zuordnung** | Der Vorgang Tag-Tap → Datei verschieben + `collection.json` aktualisieren. |
| **Unsorted** | Zwischenzustand: Aufnahme gemacht, aber noch keinem Tag zugeordnet. |
| **Single-Modus** | Normale Aufnahme, Ausrichtung folgt Gerätehaltung, freie Objektivwahl. Unverändert aus TrickCam übernommen. |
| **Dual-Modus** | Feste Hochkant/Querformat-Aufnahme + nachgelagerter 16:9-Software-Crop. Code bleibt erhalten, **in v1 nicht in der UI sichtbar** — siehe `CLAUDE.md` §7, Phase „Später". |

---

## 3. Technische Rahmenbedingungen

| Aspekt | Vorgabe |
|---|---|
| **Sprache/Framework** | Swift, SwiftUI. UIKit-Interop **nur** dort, wo AVFoundation es verlangt (Preview-Layer, Share Sheet, Gesture Recognizer). |
| **Kamera** | AVFoundation, ausschließlich native/systemeigene Funktionen — jetzt sowohl `AVCaptureMovieFileOutput`/`AVAssetWriter` (Video, inkl. ProRes-Hybrid-Ansatz, unverändert aus TrickCam übernommen) **als auch `AVCapturePhotoOutput`** (Foto, neu). Kein eigenes Kamera-Rendering, keine Drittanbieter-SDKs. |
| **Deployment Target** | iOS 17.0 |
| **Geräte** | iPhone 14 und neuer |
| **Geräte-Kompatibilität** | **Feature-Detection statt Whitelist**, unverändert aus TrickCam: Objektive/Zoomstufen zur Laufzeit über `AVCaptureDevice.DiscoverySession`. Feste Zoom-Sprungmarken (0.5x/1x/2x/5x/10x, `LensDiscovery.swift`) bleiben als dokumentierte Ausnahme bestehen, gekoppelt an den echten, laufzeitermittelten Zoombereich. |
| **Speicher** | App-Sandbox über `FileManager`, `Documents/Sammlungen/`, sichtbar unter „Auf diesem iPhone" in der Dateien-App, bleibt die **alleinige Quelle der Wahrheit** für Sammlungen/Tags/`collection.json`. **Keine** Photos-Library/`PHPhotoLibrary` als primäre Speicherung — auch nicht für Fotos. **Geplant, noch nicht umgesetzt (Nutzerentscheidung, 2026-07-27 — Statuskorrektur 2026-08-03):** ein optionaler Settings-Schalter „Zusätzlich in Fotomediathek sichern" (fire-and-forget-Export nach jeder Aufnahme) ist als Entscheidung dokumentiert ([§12](#12-bildschirm-4--globale-settings)), existiert aber noch nicht im Code — kein solcher Schalter in `SettingsStore`/`SettingsView`. **Teilweise umgesetzt (Nutzerwunsch, 2026-08-03):** `PhotoLibraryExporter` (`Services/Media/`) existiert jetzt für den manuellen, album-basierten Export aus der Galerie ([§11.1](#111-direkter-fotos-export)) — derselbe Service, den der noch offene automatische Schalter später mitnutzen würde, aber eben nur für diesen manuellen Anwendungsfall aufgerufen. Tatsächlich umgesetzt sind also: das **manuelle** „In Fotos speichern" im nativen Share Sheet (`ShareSheet.swift`) sowie der **manuelle** Album-Export aus der Galerie — beide teilen sich dieselbe `NSPhotoLibraryAddUsageDescription`-Berechtigung. Kein automatischer Export nach jeder einzelnen Aufnahme. |
| **Darstellungsmodus** | Fest **hell** — warme Sand-/Champagner-Palette, schwarze/nahezu schwarze Schrift auf dem helleren Untergrund (Nutzerentscheidung vom 2026-07-27, siehe [§6](#6-style-guide)). Löst TrickCams festen Dunkelmodus ab. Kein Folgen des System-Hell-/Dunkelmodus, kein In-App-Override — diese Grundregel (fester Modus, keine Umschaltung) bleibt bestehen, nur die Polung dreht von dunkel auf hell. |
| **Netzwerk** | Keine Cloud, kein iCloud/CloudKit-Sync, kein GPS. Vollständig offline. |
| **Teilen** | Natives iOS Share Sheet (`UIActivityViewController`), für Fotos und Videos gleichermaßen. |
| **Orientierung** | Portrait + Landscape im Single-Modus, unverändert. |
| **Sprache der Oberfläche** | Mehrsprachig: Deutsch (Quellsprache), Englisch, Spanisch, brasilianisches Portugiesisch, Französisch, Italienisch, Niederländisch, Polnisch (acht Sprachen, Update 2026-07-28, Nutzerwunsch) — `Localizable.xcstrings`, Fallback Englisch bei nicht unterstützter Systemsprache. Infrastruktur 1:1 aus TrickCam übernommen. **Entfällt:** die „Bail"/„Make bleiben unübersetzt"-Ausnahme — es gibt diese Wörter nicht mehr. Tag-Namen sind ohnehin freier Nutzertext, genau wie zuvor schon Athletennamen, und damit nie Teil des Katalogs. Handbuch/Terms/Impressum haben denselben Sprachumfang über ihren eigenen, katalogunabhängigen Umschalter (`HandbuchLanguage`, siehe `CLAUDE.md` §5). |

### Erforderliche Info.plist-Einträge

Unverändert aus TrickCam übernommen: `NSCameraUsageDescription`, `NSMicrophoneUsageDescription`,
`UIFileSharingEnabled`, `LSSupportsOpeningDocumentsInPlace`. Kein `UIBackgroundModes`. Kein voller
Photos-Library-Lesezugriff (kein `NSPhotoLibraryUsageDescription`) — Fotoaufnahme über `AVCapturePhotoOutput`
schreibt weiterhin primär in die eigene Sandbox, nicht in die System-Fotomediathek.

**Neu:** `NSPhotoLibraryAddUsageDescription` (reine „Hinzufügen"-Berechtigung, kein Lesezugriff) — ursprünglich
umgesetzt für „In Fotos speichern" im Share Sheet der Galerie-Vorschau (Nutzerwunsch, 2026-07-31 — ohne diesen
Schlüssel blendet iOS diese Option aus jedem Share Sheet der App aus). **Erweitert (Nutzerwunsch, 2026-08-03):**
dieselbe Berechtigung deckt jetzt zusätzlich den direkten Album-Export aus der Galerie ab (`PhotoLibraryExporter`,
[§11.1](#111-direkter-fotos-export)) — der Beschreibungstext wurde entsprechend verallgemeinert, da iOS ihn jetzt
für zwei verschiedene Auslöser anzeigt. Der in [§12](#12-bildschirm-4--globale-settings) beschriebene automatische
Export-Schalter würde dieselbe Berechtigung und denselben Service mitnutzen, ist aber weiterhin noch nicht gebaut
(siehe Statuskorrektur oben).

**Zusätzlich neu (Bugfix, 2026-08-05):** `NSPhotoLibraryUsageDescription` (der allgemeine, nicht auf
„Hinzufügen" beschränkte Schlüssel) ist ebenfalls deklariert, obwohl der Code weiterhin ausschließlich
`.addOnly` anfragt und dieser Text nie in einem echten Berechtigungsdialog erscheint — ohne ihn lehnt Apples
automatische Binary-Prüfung den App-Store-Connect-Upload mit Fehler 90683 ab, sobald der Code
`PHAssetCollection.fetchAssetCollections(...)` verwendet (siehe [§11.1](#111-direkter-fotos-export)).

---

## 4. Datenmodell

Jede Sammlung ist ein Ordner. Eine `collection.json` pro Sammlung hält die Metadaten. **Das Dateisystem ist
die Wahrheit für die Dateien, `collection.json` ist die Wahrheit für die Semantik** — Prinzip unverändert aus
TrickCam übernommen.

### 4.1 `collection.json` — Schema

```json
{
  "collectionId": "uuid",
  "name": "Geburtstag Oma 80",
  "date": "2026-07-27",
  "tags": [
    { "id": "uuid", "name": "Oma" },
    { "id": "uuid", "name": "Kuchen" },
    { "id": "uuid", "name": "Beste Szenen" }
  ],
  "photosAlbumLocalIdentifier": "string | null (Nutzerwunsch, 2026-08-05, siehe §11.1)",
  "captures": [
    {
      "captureId": "uuid",
      "recordedAt": "2026-07-27T15:32:10Z",
      "kind": "photo | video",
      "mode": "single | dual",
      "orientation": "portrait | landscape",
      "lens": "0.5x | 1x | 2x | 5x | 10x",
      "tagId": "uuid | null",
      "files": {
        "primary": "relativer/Pfad/zur/Datei.mov | .jpg",
        "cropped169": "relativer/Pfad/zur/Datei_crop.mov | null"
      },
      "isFavorite": "true | null (Nutzerwunsch, 2026-07-31)"
    }
  ]
}
```

**Wichtigste Abweichung vom TrickCam-Schema:** Das frühere `result`-Feld (`"bail" | "make" | "unsorted"`)
entfällt ersatzlos. Der Zuordnungsstatus ergibt sich allein aus `tagId`: `null` = unzugeordnet (liegt in
`Unsorted/`), gesetzt = zugeordnet zu genau diesem Tag. Es gibt keine Sonderbedeutung mehr für einen
bestimmten Tag — jeder Tag in `tags` ist gleichwertig.

### 4.2 Feld-Invarianten

| Regel | Beschreibung |
|---|---|
| `tagId` | `null`, solange die Aufnahme unzugeordnet ist. Sobald gesetzt, muss es auf einen existierenden Eintrag in `tags` zeigen. |
| `kind` | `"photo"` oder `"video"`, bei Anlage der Aufnahme fest gesetzt, danach unveränderlich. |
| `cropped169` | Nur bei `kind: "video"` **und** `mode: "dual"` gesetzt, sonst `null`. Bei Fotos immer `null` — der Dual-Crop ist ein Video-spezifisches Feature (siehe `CLAUDE.md` §7 zum aktuellen Status von Dual). |
| `files.primary` | Relativer Pfad **ab dem Sammlung-Ordner**, nie absolut. |
| `tags[].name` | Innerhalb einer Sammlung **eindeutig** (case-insensitiv geprüft). Wird als Ordnername verwendet → muss dateisystemsicher sein (`NameSanitizer`, unverändert aus TrickCam). |
| `date` | `YYYY-MM-DD`, lokales Datum bei Sammlung-Anlage, danach unveränderlich. |
| `recordedAt` | ISO-8601 UTC mit `Z`. |
| `isFavorite` | Fehlt der Schlüssel oder ist er `null`/`false`, gilt die Aufnahme als nicht favorisiert — kein separates Migrations-Feld nötig, bereits bestehende `collection.json`-Dateien ohne diesen Schlüssel dekodieren unverändert (Nutzerwunsch, 2026-07-31). Rein lokal, wirkt sich nicht auf Dateipfade aus. |
| `photosAlbumLocalIdentifier` | `null`, solange die Sammlung noch nie in Fotos exportiert wurde. Wird beim ersten Fotos-Export gesetzt (`PHAssetCollection.localIdentifier` des angelegten Albums, siehe [§11.1](#111-direkter-fotos-export)) und bei jedem weiteren Export dieser Sammlung gezielt danach aufgelöst — **niemals** bibliotheksweite Suche nach dem Albumtitel. Fehlt der Schlüssel, dekodieren bestehende `collection.json`-Dateien unverändert weiter (wie `isFavorite`). Rein lokal, wirkt sich nicht auf Dateipfade aus. |

### 4.3 Tags zur Laufzeit hinzufügen

Tags können **jederzeit** ergänzt werden, auch während eine Sammlung aktiv ist und auch, wenn bereits
unzugeordnete Aufnahmen existieren. Jeder neue Tag:

1. erzeugt einen Eintrag in `tags`,
2. legt bei Bedarf seinen Zielordner an (lazy, spätestens bei der ersten zugeordneten Aufnahme),
3. erscheint sofort als zusätzlicher Button im Zuordnungs-Panel — auch rückwirkend nutzbar für bereits in
   `Unsorted/` wartende Aufnahmen.

### 4.4 Persistenz-Regeln

Unverändert aus TrickCam übernommen:

- `collection.json` wird **atomar** geschrieben (Temp-Datei + `replaceItemAt`).
- Reihenfolge: Datei verschieben → JSON aktualisieren → UI aktualisieren.
- Aufnahmen, deren `files.primary` nicht existiert, werden als verwaist markiert, nicht stillschweigend gelöscht.

---

## 5. Ordner- und Dateistruktur

**Kein `Sammlungen`-Wrapper mehr (Nutzerentscheidung, Update 2026-07-27):** `PathBuilder.standard` zeigt direkt auf
`Documents/`, das in der Dateien-App bereits als Ordner „EveryCam" erscheint (App-Anzeigename, siehe `CLAUDE.md`
§7). Ein zusätzlicher generischer Unterordner darin wäre redundant — Sammlungen liegen direkt in `EveryCam/`.

```
EveryCam/                              (= Documents/, App-Anzeigename in der Dateien-App)
  <YYYY-MM-DD>_<Sammlungsname>/
    collection.json
    Unsorted/
      <capture-id>.mov | .mp4 | .jpg | .heic
    <TagName>/
      <TagName>-<YYYY-MM-DD>_<Sammlungsname>.mov | .mp4 | .jpg | .heic
    .thumbs/
      <capture-id>.jpg
```

### Regeln

| Element | Regel |
|---|---|
| `<YYYY-MM-DD>` | Datum der Sammlung-Anlage. |
| `<Sammlungsname>` | Frei vom Nutzer vergeben, beim Anlegen des Ordners auf dateisystemsichere Zeichen bereinigt. Unbereinigter Originalname bleibt in `collection.json.name`. |
| Namenskollision Ordner | Bei identischem `<Datum>_<Name>` wird ` (2)`, ` (3)` … angehängt. |
| `<TagName>` | **Ersetzt** die frühere feste Struktur `Bail/` + `Make/<Kürzel>/`. Jeder Tag ist ein ganz normaler, gleichwertiger Ordner — kein Tag hat eine Sonderstellung, keine Unterstrich-Präfixe, keine reservierten Namen. |
| Tag-Namenskollision | Case-insensitiv geprüft, siehe [§14.1](#141-tag-namenskollision). |
| Dateiendung | Video: `.mov`/`.mp4` je nach Einstellung (unverändert). Foto: `.heic`/`.jpg` je nach Einstellung (neu, siehe [§12](#12-bildschirm-4--globale-settings)). |
| `Unsorted/` | Zwischenspeicher für nicht zugeordnete Aufnahmen, Foto und Video gemischt — Dateiname bleibt die interne `<capture-id>` (UUID), da hier noch kein sinnvoller lesbarer Name existiert. |
| `.thumbs/` | Thumbnail-Cache, unverändert aus TrickCam übernommen — für Fotos direkt aus der Bilddatei erzeugt (kein `AVAssetImageGenerator` nötig), für Videos wie gehabt per Frame-Extraktion. Bleibt UUID-benannt (`<capture-id>.jpg`), unabhängig von der zugehörigen Mediendatei — reiner Cache, nie in der Dateien-App direkt betrachtet. |

**Menschenlesbare Dateinamen ab Zuordnung (Nutzerwunsch, 2026-08-01, zuerst in TrickCam eingeführt):** Sobald eine
Aufnahme einem Tag zugeordnet wird, heißt die Datei nicht mehr nach ihrer internen `<capture-id>`, sondern
`<TagName>-<Sammlung-Ordnername>.ext` — der Sammlung-Ordnername wird dabei unverändert übernommen (er ist
bereits dateisystemsicher und enthält bereits Datum + eigenen Kollisions-Suffix). **Abweichung von TrickCams
Schema:** TrickCam benennt `<Athlet>-<Session>-<Ergebnis>` (drei Bestandteile, Ergebnis = Bail/Make); EveryCam
hat seit dem Wegfall von Bail/Make ([§4.1](#41-collectionjson--schema)) kein separates Ergebnis-Feld mehr —
`tagId` deckt beide TrickCam-Achsen (Person **und** Ergebnis) bereits gemeinsam ab, deshalb nur zwei
Bestandteile. Kollidiert der resultierende Dateiname mit einer bereits vorhandenen Datei im selben Tag-Ordner
(z. B. zwei Zuordnungen zu demselben Tag derselben Sammlung), wird ` (2)`, ` (3)` … angehängt — derselbe
Mechanismus wie bei Sammlung-Ordnernamen. Gilt **nur** für Single-Aufnahmen; der (in der UI seit Phase 4 ohnehin
nicht mehr erreichbare) Dual-Modus behält seinen UUID-basierten Dateinamen unverändert bei, kein
Migrationsbedarf dort. Bereits zugeordnete Aufnahmen mit dem alten UUID-Namen werden beim Öffnen der
Sammlung-Galerie automatisch (Best-Effort, pro Aufnahme unabhängig) auf das neue Schema migriert.

---

## 6. Style Guide

> **Status: Werte entschieden (Phase 5, 2026-07-27).** Die alte Regel „`action.bail` ausschließlich Rot,
> `action.make` ausschließlich Grün" verliert mit dem Wegfall der Bail/Make-Rollen ihre Grundlage — es gibt
> keine feste Erfolg/Fehler-Semantik mehr, die eine Farbzuordnung rechtfertigen würde. EveryCam wird **fest
> hell** dargestellt (löst TrickCams festen Dunkelmodus ab, siehe [§3](#3-technische-rahmenbedingungen)) —
> warme **Sand-/Champagner-Palette**, warm und freundlich, schwarze/nahezu schwarze Schrift auf dem helleren
> Untergrund. Konkrete Hex-Werte siehe [§6.1](#61-token-architektur). App-Icon ist final (siehe
> [§16](#16-noch-offen--annahmen) Punkt 3) — kein Platzhalter mehr.

### 6.1 Token-Architektur

| Token | Verwendung | Hex |
|---|---|---|
| `background.primary` | Haupthintergrund | `#F4E9D8` |
| `surface.panel` | Panels/Karten, etwas dunkler als der Haupthintergrund | `#EDDCC0` |
| `border.subtle` | Dezente Trennlinien/Rahmen | `#D8C3A0` |
| `text.primary` | Primärtext, nahezu schwarz | `#241B12` |
| `text.secondary` | Sekundärtext, warmes Braungrau | `#6B5B47` |
| `action.record` | Dediziert für den Start-/Stopp- bzw. Auslöse-Knopf, unabhängig vom gewählten Foto-/Video-Modus | `#B5502F` |
| `action.tag` | Gemeinsamer Akzent für alle Tag-Buttons im Zuordnungs-Panel — bewusst **ein** Token statt vieler individueller Farben pro Tag, da Tags gleichwertig sind und keine gute/schlechte Konnotation tragen sollen | `#C99B5B` |
| `action.border` | Rahmen um Zuordnungs-Panel-Buttons | `#241B12` (= `text.primary`) |
| `focus.indicator` | Fokus-Rechteck bei Tap-to-Focus/AE-AF-Sperre, unverändert aus TrickCam übernommen (natives Kamera-Gelb) | `#FFCC00` |

### 6.2 Verbindliche Grundregeln (unabhängig von der konkreten Palette)

1. **Keine Hex-Farbwerte im Code** — alle Farben als Color-Set aus dem Asset-Katalog, über `Theme` bezogen.
2. Fehlermeldungen und Warnhinweise verwenden **keine** Signalfarbe, sondern `text.primary`/`text.secondary`.
3. Tags werden **nicht** einzeln eingefärbt — Unterscheidung erfolgt über die Beschriftung (freier Tag-Name),
   nicht über individuelle Farben. Verhindert, dass sich implizit doch wieder eine Erfolg/Fehler-Konnotation
   einschleicht.
4. SF Pro als einzige Schrift, Dynamic Type für Listen-/Settings-Texte, Tap-Ziele ≥ 44×44 pt,
   `accessibilityLabel` in Klartext für jeden Button — alles unverändert aus TrickCam übernommen.

### 6.3 Icon-/Button-Hinterlegung auf dem Aufnahme-Bildschirm (Redesign, Nutzerwunsch, 2026-07-29)

Vorher hatte praktisch jedes frei auf der Kamera-Vorschau schwebende Icon (Blitz, Zahnrad, Raster-Umschalter,
Plus, Tag-Verwalten, jedes einzelne Objektiv) seinen eigenen hell hinterlegten Icon-Kreis — wirkte als "Masse
an runden hell hinterlegten Kreisen" und ließ nicht klar genug erkennen, ob Foto- oder Video-Modus aktiv ist.
Neues Prinzip, angelehnt an native System-Werkzeugleisten (Control Center) statt der bisherigen Einzel-Kreise:

- **Verwandte Icons teilen sich eine gemeinsame `.ultraThinMaterial`-Kapsel** (echtes System-Blur statt
  flacher `surfacePanel`-Füllung) statt je einen eigenen Kreis zu bekommen — z. B. Blitz + Timer-Auslöser oben
  links, Zahnrad + Raster-Umschalter unten links, Plus + Tag-Verwalten unten rechts, die gesamte
  Objektivauswahl-Leiste (inkl. „ZL") in einer einzigen Kapsel statt bis zu sechs Einzel-Kreisen.
- **Aktiv-/Auswahlzustand** innerhalb einer Gruppe zeigt sich über eine kleine gefüllte Pille um das
  betroffene Element (`text.primary`-Füllung, heller Text) statt eines eigenen Rahmens — dasselbe Prinzip wie
  ein natives Segmented Control. Reine Ein-/Aus-Umschalter ohne mehrere Optionen (Komposition-Raster,
  Crop-Hilfsraster) zeigen ihren Zustand stattdessen nur über die Icon-Farbe (dunkel/grau), ohne eigene Füllung.
- **Foto-/Video-Umschalter** (`CaptureKindToggle`) folgt demselben Segmented-Control-Prinzip: das aktive
  Segment ist vollständig `text.primary`-gefüllt mit hellem Text, das inaktive reiner Text ohne Füllung — ein
  deutlich unverwechselbarerer Kontrast als der vorherige dezente Farbton-Unterschied.
- **Ausnahme, bewusst nicht angepasst:** Der Zuordnungs-Panel-Button (`AssignmentToggleButton`, zeigt die
  EveryCam-Marke) bleibt ein eigenständiger, auffälliger Kreis — er soll gerade **nicht** in der Masse
  untergehen, sondern als Marken-Element jederzeit gut sichtbar bleiben (Nutzerwunsch). **Position/Größe
  aktualisiert (Nutzerwunsch, 2026-08-02):** sitzt jetzt oben rechts statt oben mittig (der Platz wurde frei,
  siehe Bildrate-/Auflösungs-Anzeige unten) und ist 9% kleiner.
- **Tastenformen-fest (Nutzerwunsch, 2026-12-18):** Alle Buttons des Aufnahme-Bildschirms nutzen
  `ShapedControlButtonStyle` (`DesignSystem/`), damit die iOS-Bedienungshilfe „Tastenformen" keine zweite Form
  hinter sie legt (sonst: abgeschnittene Labels, überlappende Controls — Ursache des Feldtest-Bugs auf dem
  iPhone 15 Pro Max). Aus TrickCam übernommen, siehe `CLAUDE.md` §6.
- Betrifft ausschließlich den Aufnahme-Bildschirm. Sammlungen-Übersicht und Einstellungen behalten ihre
  bisherige, bereits gruppierte Kapsel-Optik mit flacher Füllung.
- **Bildrate-/Auflösungs-Anzeige entfernt (Nutzerwunsch, 2026-08-02):** saß zuvor oben rechts, spiegelbildlich
  zur Blitz-Kapsel links — ersatzlos gestrichen. Auflösung/Bildrate bleiben weiterhin in den Settings sichtbar
  und einstellbar ([§12](#12-bildschirm-4--globale-settings)).

---

## 7. Bildschirm 1 — Aufnahme-Hauptbildschirm

Grundlayout, native Kamerafunktionen (Blitz, Pinch-to-Zoom, Tap-to-Focus, Objektivauswahl mit
Laufzeit-Discovery) werden **unverändert aus TrickCam übernommen** — siehe `../Claude Code TrickCam/spec.md`
§7 für die technischen Details dieser Mechanismen, sie gelten hier identisch.

**Zwei Bugfixes, auf physischem Gerät diagnostiziert (2026-08-02, zuerst in TrickCam gefixt, EveryCam hatte
denselben Code geerbt):** Tap-to-Focus verfolgt den angetippten Punkt jetzt **kontinuierlich** weiter
(`.continuousAutoFocus`/`.continuousAutoExposure` statt der bisherigen Einmal-Modi, die nach dem ersten Tap
einfroren) — Tippen-und-Halten bleibt weiterhin die einzige echte Sperre. Zusätzlich wird ein automatischer,
für den Nutzer überraschender Objektivwechsel während der Fokus-Nachführung unterbunden
(`AVCaptureDevice.setPrimaryConstituentDeviceSwitchingBehavior(.restricted, ...)`) — vom Nutzer selbst über
Zoom/Pinch/Objektivauswahl ausgelöste Wechsel bleiben uneingeschränkt möglich. Außerdem ist
Videostabilisierung (`preferredVideoStabilizationMode = .auto`) jetzt aktiv — war zuvor nirgends gesetzt und
nahm dadurch komplett unstabilisiert auf (Apples Default ist `.off`).

### 7.1 Neu: Foto-/Video-Umschalter

Tritt an die Stelle, an der in TrickCam der Single/Dual-Umschalter saß (siehe [§7.2](#72-single-dual-in-v1-nicht-sichtbar)).

| Element | Verhalten |
|---|---|
| **Foto/Video-Umschalter** | Zwei gleichberechtigte Optionen, bestimmt, was ein Tap auf den Aufnahmeknopf auslöst. |
| **Aufnahmeknopf im Video-Modus** | Wie gehabt: Start/Stopp, Kreis ↔ Quadrat, `AVCaptureMovieFileOutput`/ProRes-Hybrid (unverändert aus TrickCam). |
| **Aufnahmeknopf im Foto-Modus** | Ein einzelner Tap löst sofort eine Aufnahme aus — kein Start/Stopp-Zustand, keine Aufnahmezeit-Anzeige. `AVCapturePhotoOutput`, Standard-Foto-Settings (kein manueller RAW/Bracketing-Schalter, siehe [§15](#15-explizit-nicht-umzusetzen)). |
| **Zoom/Fokus/Objektivauswahl** | Gelten in **beiden** Modi identisch — dieselbe Vorschau, derselbe Kamera-Stack, nur der Output unterscheidet sich. |
| **Blitz** | **Unterscheidet sich bewusst je Modus** (Update, Nutzerwunsch) — siehe [§7.1a](#71a-foto-blitz-und-selbstauslöser). |

Nach jeder Aufnahme (ob Foto oder Video) öffnet sich das Zuordnungs-Panel automatisch, exakt wie in TrickCam
nach dem Stopp eines Videos ([§9](#9-bildschirm-1b--zuordnungs-panel)).

### 7.1a Foto-Blitz und Selbstauslöser (Update, Nutzerwunsch, 2026-07-27)

| Element | Verhalten |
|---|---|
| **Blitz im Video-Modus** | Unverändert der bisherige Dauerlicht-Toggle (`device.torchMode`, An/Aus). |
| **Blitz im Foto-Modus** | Ersetzt den Dauerlicht-Toggle durch einen Auto/Ein/Aus-Dropdown, der den echten `AVCapturePhotoSettings.flashMode` pro Aufnahme setzt — möglichst nah am systemseitigen Kamera-App-Verhalten. Nur sichtbar, wenn das Gerät/Objektiv tatsächlich einen Blitz unterstützt (Feature-Detection, kein Geräte-Whitelisting). |
| **Selbstauslöser** | Dropdown rechts neben dem Blitz, nur im Foto-Modus: Aus/10/15/20 Sekunden. Aktivierter Zustand ist optisch klar erkennbar (gefüllte Kapsel + Sekunden-Badge). |
| **Countdown-Ablauf** | Nach Tap auf den Aufnahmeknopf zählt eine große, zentrierte Anzeige auf der Vorschau herunter. Ein erneuter Tap während des Countdowns bricht ihn ab. Bei Ablauf: kurzer Vollbild-Weißblitz als Auslöse-Bestätigung, danach die eigentliche Aufnahme. |
| **Nach der Aufnahme** | Selbstauslöser springt automatisch auf „Aus" zurück (einmalige Nutzung) — das Zuordnungs-Panel öffnet sich wie gewohnt und bleibt bis zur manuellen Nutzer-Entscheidung offen. |

### 7.2 Single/Dual: in v1 nicht sichtbar

Der Single/Dual-Modus (Hochkant-Aufnahme + nachgelagerter 16:9-Software-Crop) bleibt **vollständig im Code
erhalten** (`CropService`, `RecordingMode`, zugehörige Tests), wird aber **aus der sichtbaren UI entfernt**:
kein Umschalter auf dem Aufnahme-Bildschirm, kein Eintrag in den Settings. Kandidat für ein späteres Update —
siehe `CLAUDE.md` §7. Bis zur Reaktivierung läuft jede Aufnahme faktisch im bisherigen Single-Modus
(`mode: "single"` fest).

### 7.3 Zustände ohne aktive Sammlung

Existiert **noch gar keine Sammlung**, zeigt der Hinweis „Zuerst Sammlung erstellen und Tags hinzufügen"
(Nutzerwunsch, 2026-07-30) — unterscheidet sich bewusst von „nur keine Sammlung ausgewählt" (Text „Zuerst
Sammlung anlegen"), wenn bereits Sammlungen existieren, nur keine gerade aktiv ist. In beiden Fällen bleibt der
Aufnahmeknopf deaktiviert, Aufnahme ohne aktive Sammlung ist nicht möglich (unverändert aus TrickCam).

### 7.4 Selfie-Kamera-Umschaltung (Nutzerwunsch, 2026-07-31)

Umschalt-Button (`camera.rotate.fill`) zwischen Rück- und Frontkamera, in **beiden** Aufnahme-Modi (Foto und
Video) gleichermaßen verfügbar — echter Geräte-Wechsel (`AVCaptureDeviceInput` austauschen), kein Zoom-Sprung
innerhalb eines virtuellen Mehrlinsen-Geräts wie bei der regulären Objektivauswahl. Beim Wechsel werden
Dauerlicht-Blitz (an der Frontkamera nicht vorhanden) und die 0.5x/1x-Zoom-Sperre zurückgesetzt, Startzoom und
Vorschau-Rotation für das neue Gerät neu aufgebaut. Feature-Detection statt Annahme (CLAUDE.md §3): der Button
erscheint nur, wenn das Gerät tatsächlich eine Frontkamera hat. Während einer laufenden Aufnahme gesperrt.

### 7.5 Aufnahme-Bildschirm: Ergänzungen aus TrickCam (Nutzerwunsch, 2026-12-19)

Übernommen aus dem TrickCam-Stand vom Dezember 2026 (`TrickCam-Designlinie-fuer-EveryCam.md`), jeweils auf
EveryCams eigene Optik und Architektur angepasst:

| Element | Verhalten |
|---|---|
| **Rotationssperre** | Schalter in der oberen linken Kapsel (neben Blitz/Timer): hält die Oberfläche in der aktuellen Haltung, übersteht den App-Neustart (`SettingsStore.isRotationLockEnabled`). Zusätzlich sperrt sich das Fenster **automatisch für die Dauer einer Videoaufnahme** (wie die native Kamera-App) — vorher drehte sich die Oberfläche mitten im Take ins nicht eigens gestaltete Querformat. Beide Quellen sind unabhängig (`RecordingOrientationLock`); die Vorschau-Rotation friert dabei ein, die **Aufnahme-Ausrichtung folgt weiter dem Gerät**. Bewusst nicht aus TrickCam übernommen: die Sonderbehandlung „kopfüber aus dem Querformat" (gehört zur dortigen Icon-Drehung bei festem Hochformat-Layout). |
| **Aufnahme-Rahmen** | Dünner Rahmen (2 pt, `action.record`) um den ganzen Bildschirm, solange ein **Video** aufgenommen wird. Abschaltbar in den Einstellungen („Rahmen bei Videoaufnahme"), Standard an. Dokumentierte Ausnahme der `action.record`-Regel (CLAUDE.md §6): reine Statusanzeige, derselbe Token wie am Auslöser. |
| **Letzte Aufnahme** | Miniatur der zuletzt aufgenommenen Aufnahme der aktiven Sammlung im selben Slot wie die Aufnahmezeit-Kapsel (über dem Auslöser), solange keine Aufnahme läuft. Tippen öffnet sie direkt in der Vollbild-Vorschau (inkl. Teilen/Favorit), Vorbild: „letztes Foto" der nativen Kamera-App. |
| **Bildschirm bleibt an** | `isIdleTimerDisabled` gilt, solange der Aufnahme-Bildschirm sichtbar ist **oder** ein Take läuft — nicht erst ab Aufnahmestart (vorher schlug der Auto-Lock beim bloßen Bereithalten der Kamera zu). |
| **Tippfläche Auslöser** | Layout- und Tippfläche des Auslösers entsprechen dem sichtbaren Ring (rund 86 pt statt 44 pt); der Versatz in `CaptureControlsRow` gleicht das aus, die sichtbare Position bleibt. |
| **Einführungstour** | 13-Schritte-Tour (Auslöser, Foto/Video, Objektive, Blitz, Selbstauslöser, Kamera wechseln, Rotationssperre, Einstellungen, Bildraster, Neue Sammlung, Tags, Sammlungen-Übersicht, Zuordnung): abgedunkelte Fläche mit Spotlight exakt um das echte Bedienelement, Karte bündig daneben, „Weiter"/„Überspringen"/„Fertig". Ist ein Element gerade nicht gerendert (Tags/Zuordnung ohne aktive Sammlung, Blitz ohne Gerätesupport, Selbstauslöser im Video-Modus), erscheint eine Info-Karte statt des Spotlights. Startet beim ersten Start **und einmalig auch für bestehende Nutzer nach dem Update**, sobald Kamera bereit ist und weder Splash noch Datensicherheits-Hinweis noch Einstellungen darüberliegen (plus 1,5 s Puffer, bis alle Anker gemeldet sind). Wiederholbar über Einstellungen → Hilfe & Rechtliches → „Einführung erneut anzeigen" (`SettingsStore.hasSeenOnboarding`). Das Overlay ist modal (VoiceOver und Taps erreichen die verdeckten Bedienelemente nicht). Abweichungen zu TrickCam: kein Voice-Tagging-/Fisheye-/Single-Dual-Schritt, keine geschätzten Karten-Abstände (Karte sitzt am Icon-Rahmen, wichtig bei acht Sprachen), keine Zusatz-`offset`-Parameter an den Ankern (im iOS-26.5-Simulator enthält der globale Rahmen Versätze bereits). Im Querformat sitzt die Karte **seitlich** am Icon (auf der Seite mit mehr Platz, vertikal zentriert und an den Rand geklemmt), weil über/unter dem Icon bei ~400 pt Höhe kein Platz bleibt. |
| **Querformat-Layout** | Auf dem iPhone (vertikale Größenklasse `.compact`) steht eine eigene Anordnung statt des gedrehten Hochformat-Layouts (`CaptureLandscapeLayout`). **Links:** Selbstauslöser/Blitz/Rotationssperre oben, der Zuordnungs-Knopf auf halber Höhe. **Rechts**, eine Spalte auf gemeinsamer Achse: Neue Sammlung/Tags und „Sammlungen" oben, Auslöser mittig, Einstellungen/Raster und Foto/Video + Kamera-Wechsel unten. **Objektive** als vertikale Spalte links neben dem Auslöser. Das **Zuordnungs-Panel** erscheint als Overlay in fester Breite (280 pt) in der Mitte über der Vorschau und bricht die Tags je nach Breite um. Hinweise, Aufnahmezeit und „Letzte Aufnahme" stehen unten mittig. Tap-to-Focus gilt nur zwischen linker Spalte und Objektivspalte (statt oberhalb des Steuerbereichs). Die Bausteine (Icon-Gruppen, Kamera-Wechsel) sind dieselben Views wie im Hochformat (`CaptureIconGroups.swift`). Die Oberfläche bleibt während einer Videoaufnahme und bei Rotationssperre eingefroren (siehe oben); der Wechsel Hoch- ↔ Querformat im Leerlauf ordnet live um. Das iPad behält das Hochformat-Layout. |

---

## 8. Bildschirm 1a — Dialog „Neue Sammlung anlegen"

### 8.1 Felder

| Feld | Beschreibung |
|---|---|
| **Sammlungsname** | Freitextfeld. Pflichtfeld. |
| **Datum** | Automatisch aktuelles Datum, nicht editierbar. |
| **Tag-Liste** | Liste bereits hinzugefügter Tags, mit „Entfernen"-Button je Zeile. |
| **+ Tag hinzufügen** | Ein einzelnes Freitextfeld für den Tag-Namen. **Kein Kürzel/Vollname-Split mehr** wie bei TrickCams Athleten — ein Tag ist einfach sein Name, nichts weiter. |
| **Tag-Schnellauswahl** | Wie TrickCams Athleten-Schnellauswahl: listet Tags aus anderen Sammlungen desselben Kalendertags als antippbare Pillen, übernimmt den Namen unverändert. |
| **Bestätigen** | Legt `collection.json` und Ordnerstruktur an, wird zur aktiven Sammlung. |
| **Abbrechen** | Verwirft Eingaben. |

### 8.2 Validierung

| Prüfung | Verhalten |
|---|---|
| Sammlungsname leer | „Bestätigen" deaktiviert |
| Sammlungsname mit Sonderzeichen | Erlaubt, wird beim Ordner-Anlegen bereinigt |
| **Tag-Liste leer** | **Erlaubt** — siehe [§16](#16-noch-offen--annahmen) für die damit verbundene Annahme |
| Tag-Namenskollision | Siehe [§14.1](#141-tag-namenskollision) |

### 8.3 Tags nachträglich ergänzen

Wie TrickCams Athleten-Ergänzung: jederzeit während die Sammlung aktiv ist, über Schnellzugriff auf dem
Aufnahme-Bildschirm oder aus der Galerie heraus. Jeder neue Tag erscheint sofort als Button im
Zuordnungs-Panel.

---

## 9. Bildschirm 1b — Zuordnungs-Panel

Erscheint automatisch nach jeder Aufnahme (Foto oder Video).

### 9.1 Layout (Grundprinzip)

```
┌─────────────────────────────────┐
│              ◐                  │  ← Ausklapp-Button, automatisch offen
│  [Oma]  [Kuchen]  [Beste Szenen]│  ← ein gleichwertiger Button pro Tag
│  [...]                          │
├─────────────────────────────────┤
│      (letzter Frame / Vorschau) │
└─────────────────────────────────┘
```

**Grundlegender Unterschied zu TrickCam:** Es gibt keine feste erste Zeile mehr für einen „Verwerfen"-Button.
Alle Tag-Buttons sind gleichwertig, in **einem** gemeinsamen, umbrechenden Layout.

### 9.2 Elemente

| Element | Verhalten |
|---|---|
| **Tag-Buttons** | Ein Button pro Tag der aktiven Sammlung, beschriftet mit dem freien Tag-Namen. Tap verschiebt die Aufnahme in den Ordner dieses Tags. |
| **Kein Tag vorhanden** | Statt Buttons erscheint ein Hinweistext („Noch keine Tags — leg einen an") mit direktem Zugriff auf die Tag-Verwaltung. Die Aufnahme bleibt so lange in `Unsorted/`. |
| **Vorschau** | Letzter Frame (Video) bzw. das Foto selbst, damit der Nutzer erkennt, worüber er entscheidet. |
| **Automatisches Schließen bei neuer Aufnahme** | Unverändert aus TrickCam: eine neue Aufnahme klappt ein offenes Panel zwingend ein. |

**Offene Architekturfrage (siehe auch [§16](#16-noch-offen--annahmen)):** Da die Zahl der Tags pro Sammlung
jetzt unbegrenzt sein kann (anders als TrickCams typischerweise 1–4 Athleten), muss das Panel mit potenziell
**vielen** Buttons umgehen können. TrickCams `MakeButtonsFlowLayout` (feste 4 Buttons pro Zeile, Panel wächst
mit der Anzahl) ist ein guter Ausgangspunkt, stößt aber bei sehr vielen Tags (zweistellig) an seine Grenzen —
ob ein scrollbares Panel, eine Suchleiste oder eine „zuletzt benutzt"-Sortierung nötig wird, ist eine
UX-Entscheidung für die Umsetzungsphase, nicht Teil dieser Spezifikation.

### 9.3 Zuordnungs-Transaktion

Unverändert aus TrickCam übernommen — Reihenfolge: Zielordner ermitteln → Datei(en) verschieben →
`collection.json` aktualisieren (`tagId`, `files`) → Thumbnail erzeugen → Panel einklappen → zurück zur
Aufnahme. Schlägt das Verschieben fehl, wird nichts committet, die Aufnahme bleibt in `Unsorted/`.

### 9.4 Panel ohne Auswahl einklappen

Unverändert aus TrickCam: Aufnahme bleibt unzugeordnet (`tagId: null`), Zähler nur für VoiceOver.

---

## 10. Bildschirm 2 — Sammlungen-Übersicht

Entspricht TrickCams Sessions-Übersicht ([§10](../Claude%20Code%20TrickCam/spec.md#10-bildschirm-2--sessions-übersicht)),
1:1 mit getauschter Terminologie: Liste der Sammlungen (Datum + Name), Sortiermenü (Datum/Name), Kamera-Icon
je Zeile zum Festlegen der aktiven Sammlung, zweistufige Löschbestätigung, Mehrfachauswahl. Keine inhaltliche
Änderung gegenüber TrickCam nötig — der Wegfall von Bail/Make betrifft diesen Bildschirm nicht.

**Export (Nutzerwunsch, 2026-07-28):** Jede Zeile hat zusätzlich zur „Löschen"-Wisch-Aktion eine
„Exportieren"-Wisch-Aktion; in der Mehrfachauswahl steht ebenso eine Sammelaktion „Exportieren (n)" neben
„Löschen (n)" zur Verfügung. Beide öffnen `UIDocumentPickerViewController(forExporting:asCopy:)` — der native
iOS-Dokumenten-Picker — und kopieren den/die gewählten Sammlung-Ordner vollständig an einen vom Nutzer
bestimmten Ort (Dateien auf dem Gerät, iCloud Drive, oder ein Drittanbieter-Speicher wie Google Drive/Dropbox,
falls installiert). Rein additiv: die Originaldaten in der App-Sandbox bleiben unverändert, es handelt sich um
eine Sicherungskopie, kein Verschieben.

**Nur Favoriten exportieren (Nutzerwunsch, 2026-07-31):** Beide Export-Wege bieten zusätzlich eine
Favoriten-Variante — beim langen Tippen auf eine Zeile (Kontextmenü: „Alles exportieren" / „Nur Favoriten
exportieren") bzw. als Menü statt Direkt-Button bei der Mehrfachauswahl. Anders als der vollständige
Ordner-Export werden hier gezielt nur die Mediendateien der als Favorit markierten Aufnahmen kopiert (Original
+ Crop, falls vorhanden), nicht der ganze Sammlung-Ordner. Enthält die Auswahl keine Favoriten, erscheint ein
Hinweis statt eines leeren Picker-Aufrufs.

---

## 11. Bildschirm 3 — Sammlung-Galerie

Entspricht TrickCams Session-Galerie, mit folgenden Anpassungen:

| Aspekt | Anpassung gegenüber TrickCam |
|---|---|
| **Gliederung** | „Nicht zugeordnet" (falls vorhanden) → ein Abschnitt **pro Tag mit mindestens einer Aufnahme**. Kein fester „Bail"-Abschnitt am Ende mehr — alle Tag-Abschnitte sind gleichwertig. Reihenfolge der Tag-Abschnitte: siehe [§16](#16-noch-offen--annahmen) (Annahme: Anlage-Reihenfolge der Tags). |
| **Thumbnails** | Für Videos unverändert per `AVAssetImageGenerator`-Frame-Extraktion. Für Fotos direkt aus der Bilddatei (downsampled), gecacht in `.thumbs/` wie gehabt. |
| **Tap auf ein Thumbnail** | Öffnet eine Vollbild-Vorschau (Foto: Zoom/Pan; Video: Player) und erlaubt per Wisch, direkt zur nächsten/vorherigen Aufnahme **desselben Abschnitts** (Tag oder Unsorted) zu blättern, ohne zurück zum Raster zu müssen (Nutzerwunsch, 2026-07-28). Foto- und Video-Seiten können sich dabei abwechseln, je nachdem, was der Abschnitt enthält. |
| **Korrektur (verschieben)** | „Verschieben nach…" listet jetzt **alle Tags der Sammlung** statt „Athlet oder Bail". |
| **Teilen** | Unverändert, natives Share Sheet, funktioniert für Fotos und Videos gleichermaßen. |
| **Favorit (Nutzerwunsch, 2026-07-31)** | In der geöffneten Vollbild-Vorschau (Foto und Video) sitzt direkt neben dem Teilen-Symbol ein Favorit-Umschalter (Stern, gefüllt/umrandet — keine eigene Farbe, CLAUDE.md §6.2). Rein lokale Markierung in `collection.json` (`isFavorite`), wirkt sich nicht auf Ordner/Zuordnung aus. Grundlage für den Favoriten-Export in [§10](#10-bildschirm-2--sammlungen-übersicht). |
| **Dual-Modus-Anzeige** | Entfällt in v1 vollständig aus der Galerie-Darstellung, da der Modus nicht aktiv nutzbar ist (Code/Datenmodell-Unterstützung bleibt für die spätere Reaktivierung erhalten). |
| **Export (Nutzerwunsch, 2026-07-28)** | Zusätzlicher Menüpunkt „Sammlung exportieren" im „⋯"-Menü — exportiert die gesamte, gerade geöffnete Sammlung über denselben `UIDocumentPickerViewController`-Weg wie in der Sammlungen-Übersicht ([§10](#10-bildschirm-2--sammlungen-übersicht)), ohne zurück navigieren zu müssen. |
| **Ordner in Dateien-App öffnen (Nutzerwunsch, 2026-08-03)** | Weiterer Menüpunkt im „⋯"-Menü, direkt neben „Sammlung exportieren" — öffnet den Sammlung-Ordner direkt in der Dateien-App (`shareddocuments://`-URL statt eines eigenen In-App-Browsers), spart das manuelle Navigieren über „Auf meinem iPhone" → „EveryCam". |
| **Export nach Tag (Nutzerwunsch, 2026-12-19)** | Weiterer Menüpunkt im „⋯"-Menü, aus TrickCams „Export nach Person" übernommen: öffnet ein Mehrfachauswahl-Sheet mit allen Tags, die mindestens eine Aufnahme enthalten (mit Anzahl, in Anlage-Reihenfolge — „Nicht zugeordnet" ist kein Tag und fehlt). Mit mindestens einem gewählten Tag lässt sich wahlweise „In Dateien exportieren" (derselbe Dokumenten-Picker wie „Sammlung exportieren", nur mit den Mediendateien der gewählten Tags, Original + Crop) oder „In Fotos exportieren" (dasselbe Album wie „Sammlung in Fotos exportieren", [§11.1](#111-direkter-fotos-export) — kein Tag-Album) wählen. Der Dateien-Export startet erst nach dem Schließen des Sheets (zwei Sheets im selben Zug verschluckt SwiftUI). Deaktiviert, solange kein Tag Aufnahmen enthält. |
| **Direkter Fotos-Export (Nutzerwunsch, 2026-08-03)** | Zwei weitere Menüpunkte im „⋯"-Menü: „Sammlung in Fotos exportieren" und „Favoriten in Fotos exportieren" — Alternative zum Dateisystem-Export oben, die statt des System-Dokumenten-Pickers direkt ein Album der Fotos-App befüllt. Details siehe [§11.1](#111-direkter-fotos-export). |

### 11.1 Direkter Fotos-Export

Zusätzlich zum Dateisystem-Export (kopiert an einen vom Nutzer gewählten Ort über den System-Dokumenten-Picker,
siehe oben) exportieren diese beiden Menüpunkte direkt in die geräteeigene Fotos-App:

| Element | Verhalten |
|---|---|
| **„Sammlung in Fotos exportieren"** | Kopiert **alle** Aufnahmen der Sammlung (Original + Crop, falls vorhanden — Dual-Konzept bleibt bestehen, siehe [§7.2](#72-singledual-in-v1-nicht-sichtbar)) in ein Album der Fotos-App. |
| **„Favoriten in Fotos exportieren"** | Wie oben, aber nur die als Favorit markierten Aufnahmen ([§11](#11-bildschirm-3--sammlung-galerie) „Favorit"). Bleibt deaktiviert, solange die Sammlung keinen einzigen Favoriten enthält — kein Antippen mit anschließendem Fehlertext nötig. |
| **Ziel-Album** | Ein Album pro Sammlung, Titel = Sammlung-Ordnername (`<Datum>_<sanitisierter Name>`), identisch zum Ordnernamen im Dateisystem — verhindert, dass gleichnamige Sammlungen an unterschiedlichen Tagen im selben Album verschmelzen. Wird **lazy** angelegt (erst beim ersten tatsächlichen Export-Klick, nicht schon bei Sammlung-Anlage). Existiert das Album bereits (erneuter Export), wird es wiederverwendet, nicht dupliziert. Beide Menüpunkte schreiben ins selbe Album — kein separates Favoriten-Album. |
| **Album-Wiederauffinden (Bugfix, 2026-08-05)** | Die App sucht **niemals** bibliotheksweit nach dem Albumtitel — stattdessen merkt sich `collection.json` die `PHAssetCollection.localIdentifier` des einmal angelegten Albums (`photosAlbumLocalIdentifier`, [§4.1](#41-collectionjson--schema)/[§4.2](#42-feld-invarianten)) und löst künftige Exporte gezielt danach auf. Grund: eine titelbasierte Suche (`fetchAssetCollections(with:subtype:options:)`) hätte unter dem `.addOnly`-Scope auf einem echten Gerät vermutlich nie funktioniert und bei jedem Export ein neues Album angelegt statt das bestehende wiederzuverwenden (in TrickCam Pro so aufgetreten, siehe unten). Ist die gemerkte ID nicht mehr auflösbar (z. B. Album vom Nutzer gelöscht), wird ein neues Album angelegt und dessen ID neu gemerkt. |
| **Berechtigung** | `NSPhotoLibraryAddUsageDescription`, Scope `.addOnly` — dieselbe Berechtigung, die bereits für „In Fotos speichern" im Share Sheet existiert (siehe [§3](#3-technische-rahmenbedingungen)). Nie Lese- oder Löschzugriff auf die Fotomediathek. **Zusätzlich (Bugfix, 2026-08-05):** `NSPhotoLibraryUsageDescription` ist im Info.plist deklariert, wird aber nie für einen echten Berechtigungsdialog verwendet — Apples automatische Binary-Prüfung beim App-Store-Connect-Upload verlangt diesen allgemeinen Schlüssel bereits durch die bloße Verwendung von `PHAssetCollection.fetchAssetCollections(...)` im Code (auch der ID-basierten Variante), unabhängig vom tatsächlich zur Laufzeit angefragten `.addOnly`-Scope. Ohne diesen Schlüssel schlägt der Upload mit Fehler 90683 „Missing purpose string" fehl. |
| **Service** | `PhotoLibraryExporter` (`Services/Media/`) — einzige Stelle im Code mit `PHPhotoLibrary`-Zugriff, analog zur Alleinstellung von `FileStore` für `FileManager` (CLAUDE.md §4.3). Dieselbe Stelle, die perspektivisch auch den in [§12](#12-bildschirm-4--globale-settings) beschriebenen, noch nicht gebauten automatischen Einzel-Aufnahme-Export bedienen würde — kein zweiter PHPhotoLibrary-Zugriffspunkt. |
| **Fehlerfälle** | Keine Aufnahmen zum Exportieren (leere Sammlung), kein Fotos-Zugriff (Berechtigung verweigert/eingeschränkt), Export fehlgeschlagen — jeweils als `EveryCamError` mit deutschem Nutzertext, kein Absturz. |
| **Rückmeldung** | Da kein System-UI wie beim Dokumenten-Picker den Erfolg selbst anzeigt, bestätigt ein kurzer Hinweis „In der Fotos-App gespeichert." den erfolgreichen Export. |
| **Abgrenzung zu §12** | Rein additiv wie der Dateisystem-Export — die App-Sandbox bleibt unangetastet und einzige Quelle für Sammlungen/Tags/`collection.json`. Kein Widerspruch zu SPEC.md §15 „Fotomediathek nicht als Primärablage" — das Verbot betrifft nur eine primäre/alleinige Ablage, nicht einen manuell ausgelösten Zusatz-Export. |

**Herkunft des Bugfixes:** In TrickCam Pro (Schwesterprojekt, gleicher Autor) trat beim App-Store-Connect-Upload
Fehler 90683 auf, verursacht durch exakt dieselbe titelbasierte `fetchAssetCollections`-Suche. Analyse und Fix
1:1 auf EveryCam übertragen, bevor der Bug hier live auf einem echten Gerät oder beim eigenen
App-Store-Connect-Upload auffallen konnte (Nutzerwunsch, 2026-08-05).

---

## 12. Bildschirm 4 — Globale Settings

Gliederung (Nutzerwunsch, 2026-12-19, aus TrickCam übernommen — ohne dessen Voice-Tagging-, Plus- und
Spots-Abschnitte): **Workflow · Video · Foto · Aufnahme · Audio · Sprache · Links · Hilfe & Rechtliches · Gerät.**

- **Workflow:** Hilfeseite „Aufnehmen, zuordnen, sichern" (`WorkflowView`, drei kurze Abschnitte, eigener
  DE/EN/ES/PT/FR/IT/NL/PL-Umschalter wie das Handbuch, gemeinsame `HandbuchBlockView`).
- **Video – Bildrate:** zwei Reihen statt einer — NTSC 24/30/60 fps und PAL 25/50 fps (PAL passt zur
  50-Hz-Netzfrequenz, hilft gegen Flimmern unter Kunstlicht in Europa). Beide Reihen binden an denselben Wert; ob
  eine Rate am aktuellen Format real verfügbar ist, entscheidet nur `CameraService.applyFrameRate` zur Laufzeit
  (kein Ausgrauen, kein `.id()` an den Zeilen — TrickCam-Gerätetest). 100/120 fps bewusst nicht übernommen.
- **Aufnahme:** Schalter „Rahmen bei Videoaufnahme" ([§7.5](#75-aufnahme-bildschirm-ergänzungen-aus-trickcam-nutzerwunsch-2026-12-19)).
- **Links:** Support und Datenschutzerklärung öffnen die Seiten des Privacy-Repos (GitHub Pages).
  „App empfehlen" öffnet das Share Sheet mit der regionsneutralen App-Store-URL (`apps.apple.com/app/id6795910985`).

Zusätzlich neu:

#### Neuer Abschnitt „Foto"

| Einstellung | Optionen |
|---|---|
| **Foto-Format** | „HEIC" / „JPEG" (Segmented Control), Standard HEIC |

Keine weiteren Einstellungen — kein manueller Qualitäts-/Kompressionsregler, kein RAW-Schalter, konsistent
mit dem bestehenden Grundsatz „keine manuellen Kamera-Detaileinstellungen" ([§15](#15-explizit-nicht-umzusetzen)).

#### Neuer Abschnitt „Speicherort" (Nutzerentscheidung, 2026-07-27 — **geplant, noch nicht umgesetzt**, siehe [§3](#3-technische-rahmenbedingungen))

| Einstellung | Verhalten |
|---|---|
| **Zusätzlich in Fotomediathek sichern** | Schalter, Standard **aus**. Bei „ein" wird nach jeder abgeschlossenen Aufnahme (Foto oder Video, unabhängig von Sammlung/Tag/`Unsorted`) zusätzlich eine unveränderte Kopie per `PHAssetCreationRequest` in die System-Kamerarolle geschrieben. Rein additiv — die App-Sandbox bleibt in jedem Fall die primäre Ablage und einzige Quelle für Sammlungen/Tags/`collection.json`; die Fotomediathek wird nie gelesen, nie als Zuordnungsziel verwendet und taucht nirgends im Datenmodell auf. |
| Erste Aktivierung | Fragt genau einmal die `NSPhotoLibraryAddUsageDescription`-Berechtigung ab (reine Hinzufügen-Berechtigung). Lehnt der Nutzer ab, bleibt der Schalter aus, kein blockierender Re-Prompt — Hinweistext statt Systemdialog-Wiederholung. |
| Fehlschlag beim Export | Nicht-blockierend: schlägt das Schreiben in die Fotomediathek fehl (z. B. Berechtigung nachträglich entzogen), wird die eigentliche Aufnahme in der App-Sandbox davon nicht berührt — kein Fehlerdialog, der den Aufnahme-Zyklus unterbricht, höchstens ein `text.secondary`-Hinweis analog zum „Wenig Speicherplatz"-Muster. |

**Ausdrücklich weiterhin nicht erlaubt** ([§15](#15-explizit-nicht-umzusetzen)): die Fotomediathek als *primäre*
oder *einzige* Ablage. Diese Einstellung erlaubt ausschließlich eine optionale, zusätzliche Kopie obendrauf —
keine Abkehr vom Sandbox-Grundprinzip.

**Hilfe & Rechtliches (Phase 6, abgeschlossen 2026-07-27):** Neben „Einführung erneut anzeigen" (setzt die Tour zurück,
siehe §7.5) sind Handbuch/Terms/Impressum inhaltlich für
EveryCam neu geschrieben (Tags/Sammlungen/Foto+Video statt Bail/Make/Session/Athlet). Der zuvor verlinkte
Instagram-Account ist ersatzlos entfernt (Nutzerentscheidung, kein EveryCam-Profil vorhanden) — siehe
`CLAUDE.md` §7.

**Single/Dual:** Kein Eintrag in den Settings in v1 (siehe [§7.2](#72-singledual-in-v1-nicht-sichtbar)).

#### Neuer Dauerhinweis im Abschnitt „Gerät" (Nutzerwunsch, 2026-07-28)

Direkt unter Speicher/Version steht permanent ein unaufdringlicher Hinweistext: alle Sammlungen sind
ausschließlich lokal gespeichert, es gibt keine Cloud-Sicherung, beim Löschen der App gehen sie unwiderruflich
verloren — mit Verweis auf die Export-Funktion ([§10](#10-bildschirm-2--sammlungen-übersicht)). Kein eigenes
Popup an dieser Stelle, nur sichtbar, sobald Einstellungen geöffnet wird.

#### Start-Splash: Überspringen-Button (Nutzerwunsch, 2026-08-03)

`LaunchScreenView` zeigt einmalig beim Kaltstart einen stummen Marken-Splash (Video), unabhängig vom
Kamera-Status. Falls das Gerät schneller startbereit ist als das Video durchläuft, kann der Nutzer über einen
Überspringen-Button unten direkt weiter, statt die volle Videolänge abzuwarten — löst dasselbe Signal aus wie
das natürliche Videoende. `RootView` blendet den Splash trotzdem erst aus, sobald **zusätzlich** auch die
Kamera bereit ist (verhindert eine kurze leere Übergangsfläche), das Überspringen wirkt also nur auf den
Video-Anteil, nicht auf die Kamera-Wartezeit.

#### Neu: Datensicherheits-Hinweis beim App-Start (Nutzerwunsch, 2026-07-28)

Ergänzend zum Dauerhinweis oben zeigt die App ein Sheet mit derselben Kernaussage (lokal-only, kein Cloud,
unwiderruflicher Verlust bei App-Löschung, Verweis auf „Exportieren"): einmalig beim allerersten Start, danach
alle 30 Tage erneut, bis der Nutzer „Nicht mehr anzeigen" wählt. Erscheint zeitlich leicht versetzt nach dem
Ausblenden des Video-Splash-Screens (`RootView`/`LaunchScreenView`), nicht gleichzeitig damit, damit sich die
beiden Übergänge nicht überlagern. Kein Warn-Rot/-Gelb — Dringlichkeit kommt über Text/Hierarchie, nicht über
Farbe (siehe [§6](#6-style-guide)).

---

## 13. Gesamt-Workflow

1. App öffnen → Aufnahme-Hauptbildschirm
2. Plus tippen → Sammlung benennen, Tags hinzufügen (optional), bestätigen
3. Foto- oder Video-Modus wählen, ggf. Blitz aktivieren, Objektiv wählen, Zoom per Pinch anpassen
4. Aufnehmen (Foto: ein Tap: Video: Start/Stopp)
5. **Zuordnung:** einen Tag-Button antippen → Aufnahme wird automatisch in den richtigen Ordner verschoben, Panel klappt ein
6. Weiter aufnehmen (zurück zu Schritt 4) oder zur Sammlungen-Übersicht wechseln
7. Sammlung-Galerie öffnen (jederzeit) → Aufnahmen sichten, korrigieren, teilen
8. Settings bei Bedarf anpassen

**Der kritische Pfad bleibt Schritt 4 → 5 → 4** — unverändert aus TrickCam, unabhängig davon, ob Foto oder
Video, unabhängig von der Zahl der Tags.

---

## 14. Entschiedene Edge Cases

### 14.1 Tag-Namenskollision

Ersetzt TrickCams Kürzel-Kollision, gleiches Grundprinzip:

1. Tag-Namen werden **case-insensitiv** auf Kollision geprüft, aber in der eingegebenen Schreibweise
   gespeichert und angezeigt.
2. Gibt der Nutzer einen bereits vergebenen Namen ein, wird das Feld markiert („Name bereits vergeben"),
   „Hinzufügen" bleibt deaktiviert, bis die Eingabe eindeutig ist.
3. **Kein Vorschlagsmechanismus wie bei Kürzeln** (kein „MM2", „MM3") — da Tag-Namen frei und beliebig lang
   sein können, tippt der Nutzer im Kollisionsfall selbst einen anderen Namen.
4. **Ergänzt (Phase 7, 2026-07-27):** Die Kollisionsprüfung vergleicht die **sanitisierten** Ordnernamen
   (`NameSanitizer.collides`), nicht nur die Rohnamen — zwei Rohnamen, die sich nur durch Leerraum am Ende,
   entfernte Sonderzeichen oder Emoji unterscheiden (z. B. „Oma" und „Oma "), würden sonst auf denselben
   Ordner abbilden, ohne dass die Kollisionsprüfung das bemerkt. Geprüft an allen drei Stellen, die Tags
   entgegennehmen: `NewCollectionViewModel`, `TagManagementViewModel`, `MediaCollectionStore` (`addTag` und
   `createCollection`).

### 14.2 Sammlung ohne Tags

Siehe auch [§16](#16-noch-offen--annahmen). Eine Sammlung ohne Tags ist erlaubt. Aufnahmen sammeln sich in
`Unsorted/`, bis mindestens ein Tag existiert — dann werden sie rückwirkend zuordenbar, ohne erneut
aufgenommen werden zu müssen.

### 14.3 Tag entfernen mit vorhandenen Aufnahmen

Wie TrickCams Athlet-Entfernen-Regel: Ein Tag mit bereits zugeordneten Aufnahmen kann nicht einfach entfernt
werden. Die App bietet an, die Aufnahmen zunächst zu verschieben oder zu löschen. Tags ohne Aufnahmen lassen
sich jederzeit entfernen.

### 14.4 Übernommene Robustheits-Garantien

Unverändert und uneingeschränkt aus TrickCam übernommen, gelten identisch für Fotos **und** Videos:

- Keine Aufnahme-Längen- oder Dateigrößenbegrenzung (betrifft primär Video; für Fotos ohnehin nicht
  einschlägig).
- Kein Aufnahmestart-Blocker wegen knappen Speichers, nur ein nicht-blockierender Hinweistext.
- Volllaufender Speicher während einer Video-Aufnahme rettet das bereits gefilmte Material.
- Unterbrechung (Anruf, App-Wechsel) beendet eine laufende Video-Aufnahme sauber, Datei bleibt in `Unsorted/`.
- Rotation während einer laufenden Video-Aufnahme ändert die fixierte Ausrichtung nicht.

**Ergänzt aus TrickCams Feldtest-Fixes (Nutzerwunsch, 2026-12-18)** — nur die Teile, die zu EveryCams
`AVCaptureMovieFileOutput`-Pfad passen:

- **Kein Kamera-Umbau mitten im Take:** Auflösung, Bildrate, Mikrofon und Codec-Pipeline werden während einer
  laufenden Aufnahme nicht verändert (ein neues Session-Preset oder ein ausgetauschter Audio-Input kann den Take
  abbrechen). Die Änderung wird vorgemerkt und nach dem Dateiabschluss aus den dann aktuellen Einstellungen
  angewendet (`CameraService.reconcileDeferredSettingsIfNeeded`). Unveränderte Werte bauen die Kamera gar nicht
  erst um.
- **Aufnahmestart ohne Ergebnis:** Kommt keine Aufnahme zustande oder endet sie ohne verwertbare Datei (Session
  lief nicht, ProRes-Writer startet nicht), setzt `CameraService.onRecordingFailed` den Aufnahme-Zustand der UI
  zurück und meldet den Fehler — vorher blieb sie auf „Aufnahme läuft“ stehen.
- **Doppelter Stopp-Tap:** Ein zweiter Tap, während der erste noch auf den Dateiabschluss wartet, wird ignoriert
  (`CaptureViewModel.isStoppingRecording`).
- **Laufzeitfehler `-11800`/`-11819`:** Steht die Session danach still, startet sie einmal automatisch neu, sobald
  die App aktiv, kein Take läuft und der Mindestabstand eingehalten ist (`RuntimeErrorRestartPlanner`, reine
  Logik mit Unit-Tests).

*Bewusst nicht übernommen* (passt nicht zur EveryCam-Architektur oder betrifft Voice/Fisheye): Orientierungs-
Benachrichtigungen (EveryCam nutzt `RotationCoordinator`), Stopp-Abgleich/`RecordingStopDrain` und
`RecordingReadinessGate` (nur für den AVAssetWriter-Weg nötig, `MovieFileOutput` schreibt Bild und Ton selbst
bündig), Standardpfad-Stabilisierung `.standard` (TrickCams Problem war das fehlende Clip-Ende im AssetWriter bei
`.auto`; `MovieFileOutput` stabilisiert intern, `.auto` bleibt), Schwarzbild-Wettlauf mit der Audio-Session
(entstand durch Voice-Tagging).

---

## 15. Explizit NICHT umzusetzen

Wie TrickCam, unverändert:

- ❌ Tracking-Editor, Keyframes, Lens Correction
- ❌ Histogramm, Waveform-Anzeige
- ❌ Manuelle Regler für Weißabgleich, ISO, Verschlusszeit, Belichtungskorrektur
- ❌ Colorspace-/HDR-Umschalter, Qualitätsstufen-Auswahl, Anti-Flicker-Setting
- ❌ RAW-Fotoaufnahme, manuelles Bracketing (neu für den Foto-Teil — gleiche Begründung: kein manueller Profi-Regler)
- ❌ GPS-/Standort-Speicherung
- ❌ iCloud-Sync, CloudKit, jede sonstige Cloud-Anbindung
- ❌ Manueller Hell-/Dunkel-Modus-Override in den Settings
- ❌ `AVCaptureMultiCamSession` / echte gleichzeitige Zwei-Kamera-Aufnahme
- ❌ Speicherung in der Photos-Library als **Primär**- oder Einzigablage — eine rein additive, opt-in
  Zusatzkopie in die Kamerarolle ist seit 2026-07-27 als Entscheidung erlaubt, aber noch nicht gebaut, siehe
  [§12](#12-bildschirm-4--globale-settings). Umgesetzt ist bislang nur das manuelle „In Fotos speichern" im
  Share Sheet (kein automatischer Export).
- ❌ Benutzerkonten, Login, Analytics, Crash-Reporting-SDKs

**Neu gegenüber TrickCam:**

- ❌ Jede feste Erfolg/Misserfolg-Rollenunterscheidung (Bail/Make-artiges Konzept) — bewusst durch das flache
  Tag-System ersetzt, nicht wieder einführen.
- ❌ Single/Dual-Umschalter in der sichtbaren UI (v1) — Code bleibt für ein späteres Update erhalten, siehe
  `CLAUDE.md` §7.

---

## 16. Noch offen / Annahmen

Diese Punkte sind **Annahmen**, die für eine kohärente Spezifikation nötig waren, aber vom Nutzer noch nicht
explizit bestätigt wurden. Vor der jeweiligen Umsetzungsphase kurz gegenprüfen:

| # | Annahme | Warum diese Wahl |
|---|---|---|
| 1 | Eine Sammlung ohne jeden Tag ist erlaubt (§8.2, §14.2) — Aufnahmen warten dann unbegrenzt in `Unsorted/`. | Konsistent mit TrickCams bestehender Regel, dass eine Session auch ohne Athleten anlegbar war. Alternative wäre, mindestens einen Tag vor „Bestätigen" zu verlangen. |
| 2 | Tag-Abschnitte in der Galerie ([§11](#11-bildschirm-3--sammlung-galerie)) erscheinen in **Anlage-Reihenfolge** der Tags. | TrickCam hatte eine erzwungene Reihenfolge (Bail immer zuletzt), die mit dem Wegfall der Rollen keine Grundlage mehr hat. Alternativen: alphabetisch, oder nach Anzahl Aufnahmen. |
| 3 | **Entschieden (2026-07-27):** EveryCam wird fest hell dargestellt, warme Sand-/Champagner-Palette, schwarze/nahezu schwarze Schrift auf dem helleren Untergrund. Konkrete Hex-Werte siehe [§6.1](#61-token-architektur). Das App-Icon ist final (`EveryCam_Icon_HQ_render.png`, vom Nutzer geliefertes Artwork — Ring/Hexagon/Farbkugeln-Motiv), `TrickCam ICON v1 Final.icon`-Bundle bleibt technisch bestehen, nur das Bildmotiv wurde ersetzt; eine Umbenennung des Bundle-Ordners selbst ist rein kosmetisch und steht noch aus. | Nutzerentscheidung, löst TrickCams festen Dunkelmodus ab. |
| 4 | **Entschieden (Phase 7, 2026-07-27):** Tag-Buttons im Zuordnungs-Panel scrollen ab einer Kappungshöhe (`AssignmentPanel.maxContentHeight`, ~3–4 Zeilen) intern, statt das Panel weiter wachsen zu lassen — kein Such-/Sortier-UI in v1. Verhindert, dass eine große Tag-Zahl den Aufnahmeknopf vom Bildschirm drückt. Visuelle Feinabstimmung der genauen Kappungshöhe steht noch aus (echtes Gerät). | Einfachste robuste Baseline; Suche/Sortierung wären für v1 Überengineering. |
| 5 | **Erledigt (Phase 6, abgeschlossen 2026-07-27):** Rechtstexte (Impressum/Terms/Handbuch) sind inhaltlich für EveryCam neu geschrieben, siehe [§12](#12-bildschirm-4--globale-settings). |  |

---

## 17. Akzeptanzkriterien

### Aufnahme & Zuordnung

- [ ] Im Querformat (beide Richtungen) ordnet sich die Oberfläche neu: Auslöser rechts mittig, Objektive als Spalte daneben, Zuordnungs-Panel mittig über der Vorschau, nichts überlappt; die Tour funktioniert dort ebenfalls
- [ ] Beim ersten Start (und nach „Einführung erneut anzeigen") läuft die 13-Schritte-Tour mit Spotlight auf den echten Bedienelementen, ist überspringbar und erscheint danach nicht erneut
- [ ] Foto- und Video-Modus sind über einen sichtbaren Umschalter erreichbar, Aufnahmeknopf verhält sich je nach Modus korrekt (Sofort-Auslöser vs. Start/Stopp)
- [ ] Nach jeder Aufnahme (Foto oder Video) öffnet sich automatisch das Zuordnungs-Panel
- [ ] Zuordnungs-Panel zeigt genau die Tags der aktiven Sammlung, keinen festen Bail-Button mehr
- [ ] Tap auf einen Tag verschiebt die Aufnahme korrekt in dessen Ordner und schließt das Panel
- [ ] Eine Sammlung ohne Tags erlaubt weiterhin Aufnahmen, die in `Unsorted/` warten
- [ ] Blitz, Pinch-Zoom, Tap-to-Focus, Objektivauswahl funktionieren unverändert in beiden Aufnahme-Modi
- [ ] Tap-to-Focus verfolgt den angetippten Punkt kontinuierlich, friert nicht nach dem ersten Tap ein; Tippen-und-Halten sperrt weiterhin
- [ ] Front-/Rückkamera-Umschaltung funktioniert in beiden Modi, ist während laufender Aufnahme gesperrt
- [ ] Mit eingeschalteten iOS-Tastenformen bleibt der Aufnahme-Bildschirm intakt (keine abgeschnittenen Labels, keine überlappenden Controls)
- [ ] Tipp am Rand des sichtbaren Auslöser-Rings löst aus, Tipp knapp daneben nicht
- [ ] Rotationssperre hält die Oberfläche beim Drehen des Geräts hochkant; während einer Videoaufnahme dreht sich die Oberfläche nie
- [ ] Aufnahme-Rahmen erscheint nur bei laufendem Video und lässt sich in den Einstellungen abschalten
- [ ] „Letzte Aufnahme"-Miniatur erscheint nach der ersten Aufnahme und öffnet die Vollbild-Vorschau
- [ ] Bildschirm dimmt/sperrt nicht, solange der Aufnahme-Bildschirm offen ist
- [ ] Einstellungen während einer laufenden Videoaufnahme (Auflösung, Bildrate, Mikrofon, Codec) brechen die Aufnahme nicht ab und gelten ab dem nächsten Take
- [ ] Videostabilisierung ist spürbar aktiv (Vergleich Handheld-Clip mit/ohne Bewegung)

### Organisation

- [ ] Ordnerstruktur entspricht exakt [§5](#5-ordner--und-dateistruktur), kein `Bail/`- oder `Make/`-Ordner mehr vorhanden
- [ ] `collection.json` ist nach jeder Aktion valide und konsistent mit dem Dateisystem
- [ ] Tag-Namenskollision wird abgefangen (Fehlertext, kein Speichern möglich), ohne automatischen Namensvorschlag
- [ ] Nachträglich hinzugefügter Tag erscheint sofort als Button, auch für bereits wartende `Unsorted`-Aufnahmen
- [ ] Zugeordnete Single-Aufnahmen tragen den Dateinamen `<Tag>-<Sammlung-Ordnername>.ext`, nicht mehr die UUID
- [ ] Bereits zugeordnete Aufnahmen mit altem UUID-Namen werden beim Öffnen der Galerie automatisch umbenannt

### Galerie & Teilen

- [ ] Galerie zeigt „Nicht zugeordnet" plus je einen Abschnitt pro Tag mit mindestens einer Aufnahme
- [ ] Foto- und Video-Thumbnails erscheinen korrekt gemischt, Foto-Thumbnails ohne Frame-Extraktion
- [ ] Teilen funktioniert für Fotos und Videos über das native Share Sheet, öffnet sich sofort auch bei bereits offener Vollbild-Vorschau
- [ ] „In Fotos speichern" erscheint im Share Sheet
- [ ] Favorit-Umschalter in der Vollbild-Vorschau funktioniert, Favorit-Abzeichen erscheint auch im Thumbnail-Raster
- [ ] „Nur Favoriten exportieren" exportiert ausschließlich favorisierte Aufnahmen, zeigt einen Hinweis bei leerer Auswahl
- [ ] „Ordner in Dateien-App öffnen" springt direkt zum Sammlung-Ordner
- [ ] „Nach Tag exportieren" listet nur Tags mit Aufnahmen, exportiert ausschließlich die Aufnahmen der gewählten Tags (Dateien-Picker bzw. Fotos-Album) und ist ohne solche Tags deaktiviert
- [ ] „Sammlung in Fotos exportieren" legt bei Bedarf ein Album mit dem Sammlung-Ordnernamen an und befüllt es mit allen Aufnahmen (Original + Crop, falls vorhanden)
- [ ] „Favoriten in Fotos exportieren" ist deaktiviert, solange keine Aufnahme favorisiert ist, und schreibt sonst nur die Favoriten ins selbe Album
- [ ] Erneuter Fotos-Export derselben Sammlung erzeugt kein zweites Album, sondern ergänzt das vorhandene

### Robustheit (unverändert aus TrickCam, gilt weiterhin)

- [ ] Ein Video-Take von 30+ Minuten läuft ohne Auto-Stopp durch
- [ ] Knapper Speicher blockiert den Aufnahmestart nicht
- [ ] Volllaufender Speicher während einer Video-Aufnahme rettet das bereits gefilmte Material
- [ ] Eingehender Anruf während der Aufnahme führt nicht zu Datenverlust

### Design

- [ ] Keine Hex-Farbwerte im Code
- [ ] Kein Tag hat eine individuelle, fest zugeordnete Farbe
- [ ] Alle Tap-Ziele ≥ 44×44 pt, alle Buttons mit `accessibilityLabel`
