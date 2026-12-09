# 📓 Mein Bloodhammer-Handbuch (privat)

## Seite 1 — Einleitung & Vision

**Was ich vorhabe:** Bloodhammer — ein dystopisches Tower-Defense-Idle-Spiel (Mobile/Web). Eine kommunistische Festung (☭) verteidigt eine Wüstenlandschaft gegen Monsterwellen. Steinzeit-Start (Keulenmann), Evolution bis Cyber-Base/Nanobots (Wall-Level 1000).

**Wo:** Godot 4 (Prototyp hier im Repo) + später GDevelop/Web für Mobile-Release.

**Wie:** Seite für Seite dieses Handbuchs — erst das Prinzip, dann Layout, dann Mechaniken. Code im Repo, Branch `vibe/bloodhammer-hub-6d24f5`, PR #10.

## Seite 2 — Platzhalter
_(kommt später)_

## Seite 3 — Platzhalter
_(kommt später)_

## Seite 4 — Platzhalter
_(kommt später)_

---

# 📖 Kapitel 1 — Die Steinzeit

## 1.1 Die erste Szene
Wüste, lila Gewitterhimmel, roter Riesenstern links oben, Windsturm.

## 1.2 Das Spielfeld
Shelter links, 4 Turret-Zonen, 3 Truppenfelder, Sandmauer, 2×3 Felder vorne.

## 1.3 Die 3 Start-Klassen
- ⚔️ Keulenmann (3 Schaden / 3s, Nahkampf)
- 🏹 Speerwerfer (16 Schaden, 260 Reichweite)
- 🪨 Steinwerfer (14 Schaden, 320 Reichweite)

## 1.4 Erste Wellen
Monster von rechts, HP = 5 + 3×Welle, Mauer hält / Game Over.

### 🗺️ Tutorial-Map im Detail (Wellen 1–5)

| Welle | Banner-Text | Gegner | HP | Speed | DMG | Reward | Besonderheit |
|-------|-------------|--------|-----|-------|-----|--------|--------------|
| 1 | „Keule/Nahkampf: hoher Schaden, kurze Reichweite!" | 3 Monster | 8 | 33 | 7 | 6 | Auto-Start, direkt nach Klassenwahl |
| 2 | „Fernkampf: große Reichweite, sicher!" | 4 Monster | 11 | 36 | 9 | 7 | – |
| 3 | „Türme (🔧) platzieren!" | 5 Monster | 14 | 39 | 11 | 8 | Turret-Button freigeschaltet |
| 4 | „Upgrades & Shop (Tabs oben)!" | 6 Monster | 17 | 42 | 13 | 9 | – |
| 5 | „👹 MINI-BOSS!" | 1 Mini-Boss | 80 | 20 | 30 | 100 | 2× groß, rot glühend |

**Ablauf:** Klassenwahl → direkt Welle 1 (auto) → Banner pro Welle → nach Welle 5 normales Spiel (Boss alle 10).

### 🗺️ Inselkarte-Design (Tab „🗺 Inseln")
5 Inseln von billig/schwach nach teuer/stark, von links nach rechts aufsteigend:

| # | Insel | Position | Kosten | Tribute/s |
|---|-------|----------|--------|-----------|
| 1 | Data Mine Alpha | (300, 200) | 100 | 2 |
| 2 | Server Farm Beta | (600, 350) | 250 | 4 |
| 3 | Ad Spire Gamma | (900, 200) | 500 | 7 |
| 4 | Cloud Bastion | (450, 500) | 1000 | 12 |
| 5 | The Core | (1000, 500) | 2500 | 25 |

**Kampf:** Klick = Angriff (Credits als Stärke), Siegchance steigt mit Einsatz, Niederlage = 50% Rückerstattung. Eroberte Inseln zahlen dauerhaften Tribute.
