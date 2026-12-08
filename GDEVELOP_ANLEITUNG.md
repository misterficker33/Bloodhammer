# 🎮 Bloodhammer-Prototyp in GDevelop — Schritt für Schritt

## 1. Projekt anlegen
- gdevelop.io → **New Project → Empty 2D game** → Name „Bloodhammer", 1280×720

## 2. Szene „Home"
- New scene → „Home"
- Objekte: Sprite „Titel" (Text: 🔨 BLOODHAMMER), Button „SPIELEN"
- Event: Button clicked → Change scene to „Klassenwahl"

## 3. Szene „Klassenwahl"
- 3 Buttons: ⚔️ Keulenmann / 🏹 Speerwerfer / 🪨 Steinwerfer
- Globale Variable `Klasse` = „melee"/„spear"/„stone"
- Event: Button clicked → set `Klasse`, change scene to „Spiel"

## 4. Szene „Spiel" (das Spielfeld)
- Hintergrund: lila Himmel (Color), roter Stern (Sprite, Event: scale pulsing via „Tween" behavior), Sandboden
- Objekte platzieren (Positionen wie im Godot-Projekt):
  - Shelter links, Mauer bei x=380, 4 Turret-Felder oben, 3+6 Truppenfelder (als Sprite „Feld")
- Variablen: `Credits`, `WallHP`, `Welle`, `TruppenKosten`

## 5. Truppen platzieren
- Event: „➕ Truppe" clicked + Credits ≥ Kosten → Create object „Truppe" at nearest free field, Credits -= Kosten
- Truppe hat Variablen: Schaden (je nach Klasse: Keule 3 / Speer 16 / Stein 14), Intervall

## 6. Gegner & Wellen
- Objekt „Monster" spawnt rechts (x=1300), every X sec
- Monster: move left (Force), HP = 5 + 3×Welle
- Kollision Truppe-Projektil ↔ Monster → Monster HP -= Schaden, Monster destroyed → Credits += Reward
- Monster erreicht Mauer → WallHP -= Schaden; WallHP ≤ 0 → „Game Over" Szene

## 7. Idle-Mechanik
- Event: every 1 second → Credits += KrediteProSekunde
- **Offline**: Variable „LetzterZeitstempel" in **Storage** speichern; beim Start: Differenz × KrediteProSekunde gutschreiben

## 8. Upgrades & Prestige
- Szene/Tab „Upgrades": Buttons Schaden + Wall-HP, Kosten skalieren
- Prestige ab Welle 1000: Reset + Essence-Variable (Storage, persistent)

## 9. Export
- File → Export → **Web (HTML5)** → auf itch.io / Cloudflare Pages hochladen
