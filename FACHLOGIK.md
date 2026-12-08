# 📖 Bloodhammer — Fachlogik-Handbuch

## 📄 Seite 1 — Spielprinzip (exakt)

**Was ist Bloodhammer?** Ein dystopisches Tower-Defense-Idle-Spiel im Browser/Handy.

**Der Kernloop (immer gleich):**
1. **Welle starten** → Monster laufen von rechts auf deine Mauer zu
2. **Deine Truppen** (auf den Feldern platziert) schießen automatisch und töten Monster
3. **Jeder Kill gibt Credits (⚡)** + passive Kredite pro Sekunde
4. **Credits ausgeben** für: mehr/bessere Truppen, Türme, Wall-Upgrades, Shop-Ausrüstung, Insel-Angriffe
5. **Mauer hält?** → nächste Welle. **Mauer fällt?** → Game Over

**Langfristig:** Wall bis Level 1000 ausbauen (Sandhaufen → Cyber-Base), 10 Truppentypen freischalten & leveln, Inseln erobern (Tribute), ab Welle 1000 Prestige für permanente Essence-Boni.

**Idle-Teil:** Spiel läuft weiter (passive Einnahmen), auch offline gibt es beim Wiederkommen Credits.

---

## 📄 Seite 3 — Spielfeld-Layout (festgelegt)

**Hintergrund:** Wüste — lila Gewitterhimmel, großer roter Stern links oben (60,40–220,200), Sandboden ab y=490, animierter Windsturm (Sandpartikel von rechts nach links).

**Bauwerke & Felder (Bildschirm-Koordinaten, 1280×720):**

| Element | Position | Anzahl |
|---------|----------|--------|
| Shelter (Hütte) | links bei Wall (x≈270–340) | 1 |
| Turret-Zonen 🔧 | (120,150) (180,150) (240,150) (300,150) | 4 |
| Truppenfelder hinten | (140,320) (200,320) (260,320) | 3 |
| **Mauer (Wall)** | **(380, 360)** | 1 |
| Truppenfelder vorne | Reihe 1: (440,280) (500,280) (560,280) · Reihe 2: (440,440) (500,440) (560,440) | 6 |

**Gegner:** spawnen rechts (x≈1300), laufen nach links auf die Mauer zu.

---

## 1. Spielziel
Dystopisches Tower-Defense-Idle: Verteidige die Mauer gegen Monsterwellen, erobere Inseln, maximiere Wall-Level (bis 1000) und prestige ab Welle 1000.

## 2. Szenenfluss
```
home.tscn → class_select.tscn → main.tscn (Tabs: Cyber-Wall / Inseln / Upgrades / Shop)
```

## 3. Klassenwahl (Start)
- ⚔️ Keulenmann, 🏹 Speerwerfer, 🪨 Steinwerfer
- Gibt **2 Gratis-Starttruppen** der Klasse, sonst kein Effekt.

## 4. Spielfeld-Layout (2D, von links nach rechts)
1. Shelter (Hütte)
2. 4 Turret-Zonen (🔧, 150⚡, 3× Laser-Schaden, 400 Reichweite)
3. 3 Truppenfelder vor der Mauer
4. Mauer (Wall)
5. 2×3 Truppenfelder vor der Mauer

## 5. Mauer (Wall)
- 1000 Level, +25 HP/Level, Kosten = 50 + 10×Level
- Visuelle Stufen: Lv 1–200 Sand, 201–400 Holz, 401–600 Stein, 601–800 Metall, 801–1000 Cyber-Base (☭-Fahne)
- Lv 1–25: neue Stufe alle 5 Level
- **Nagelbrett**: ab Lv 5 +25 Schaden bei Mauerberührung, ab Lv 10 doppelt (+60)

## 6. Truppen (10 Typen)
| Typ | Kosten | Schaden | Intervall | Reichweite | Fähigkeit |
|-----|--------|---------|-----------|------------|-----------|
| Keulenmann | gratis | 3 | 3,0s | 70 | Melee-Slow |
| Speerwerfer | gratis | 16 | 1,1s | 260 | – |
| Steinwerfer | gratis | 14 | 1,0s | 320 | – |
| Partisan | 150 | 20 | 1,6s | 140 | – |
| Laser | 300 | 35 | 2,0s | 350 | – |
| Drohne | 800 | 15 | 0,35s | 280 | – |
| Sniper | 1500 | 120 | 3,5s | 600 | – |
| Flammenwerfer | 2500 | 12 | 0,4s | 120 | Burn (DoT) |
| Demolitionist | 4000 | 45 | 2,5s | 250 | AoE |
| Hacker | 6000 | 6 | 1,2s | 300 | Slow |
| Kriegshund | 9000 | 5 | 0,2s | 180 | – |
| Raketenwerfer | 15000 | 300 | 5,0s | 400 | AoE |

### Truppen-Level & Meilensteine
- +25% Schaden pro Level, Kosten = 100×Level
- **Lv 5**: Fähigkeit ×1.5 · **Lv 10** (Keule): 🪓 Nagelkeule ×3 · **Lv 20**: 🛡️ kommunistischer Kreuzritter

## 7. Wellen & Gegner
- Gegner spawnen rechts, laufen nach links auf die Mauer
- HP = 5 + 3×Welle, Speed = 30 + 3×Welle, DMG = 5 + 2×Welle, Reward = 5 + Welle
- **Jede 10. Welle: Boss** (3× groß, HP = 200+60×Welle, langsam, Reward 200+20×Welle)
- Treffer an der Mauer: Schaden + Nagelbrett-Schaden; Mauer-HP ≤ 0 = Game Over

## 8. Wirtschaft / Idle
- Credits: +Kill-Rewards + Kredite/s (passiv) + Insel-Tribute
- **Offline-Earnings**: beim Laden Credits für vergangene Zeit (max. 8h)
- Auto-Save alle 30s; manuelles Save/Load (Web: localStorage)

## 9. Shop (Ausrüstung)
Better Ammo (+25% DMG), Wall Plating (+100 HP), Credit Magnet (+50% Tribute), Fast Boots (−20% Cooldown), Reactor Core (+50% Kill-Reward) — je einmal kaufbar.

## 10. Upgrades (2 Tracks)
- **Schaden** und **Wall-HP** (+ Slots), skalierende Kosten

## 11. Inseln
Klick = Angriff mit Credits als Stärke; Siegchance steigt mit Einsatz; Niederlage = 50% Rückerstattung. Eroberte Inseln zahlen Tribute/s.

## 12. Prestige
Ab **Welle 1000**: Run wird zurückgesetzt, Essence bleibt. +2 Schaden pro Essence (permanent), +25% Essence-Menge pro Prestige.

## 13. Hintergrund
Wüste: lila Gewitterhimmel, großer roter Stern links oben, Sandboden, animierter Windsturm.
