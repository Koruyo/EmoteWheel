# EmoteWheel

Ein eigenständiges Emote-Rad für WoW Forever (Interface 16001). Wähle mit der Maus eine Kategorie, eine Untergruppe und ein Emote. Erst der letzte Klick löst das Emote mit dem aktuellen WoW-Ziel aus.

![Onyxia mit geflügeltem Drachenkopf und violetten Smileys](OnyxiaPreview.png)

**Schlachtfelder** – Außerhalb des Kampfes löst ein Linksklick im Rad, in den Favoriten oder in der Liste den lokalisierten Emote-Befehl über einen geschützten Makrobutton aus. Du musst dafür kein eigenes Makro anlegen. Im Kampf wechselt das Addon zum normalen Emote-Aufruf. Nach Kampfende ist der Makrobutton wieder aktiv.

Wenn WoW den normalen Emote-Aufruf des Addons einschränkt, trägt EmoteWheel den vom Client gelieferten Befehl in den Chat ein. Bestätige mit **Enter** oder brich mit **Esc** ab. Ist der Chat schon aktiv oder enthält er einen Entwurf, erscheint der Befehl stattdessen als Hinweis.

## Einstellungen

Über das Zahnrad, einen Rechtsklick auf das Minimap-Symbol oder `/ew settings` öffnest du drei Tabs.

- **Allgemein** enthält das Minimap-Symbol, die Tastenkürzel und das automatische Schließen.
- **Design** enthält die Designauswahl, Öffnungsposition, Größe, Transparenz und Sperre.
- **Sounds** enthält den Hauptschalter, die Lautstärke, die Suche und die einzelnen Hörproben.

Beim Wechsel bleiben Suchbegriff und Seite erhalten. Das Fenster merkt sich den zuletzt geöffneten Tab bis zum nächsten Neuladen der Benutzeroberfläche.

Unter **Einstellungen → Design** wechselst du zwischen **Original** (Standard), **WoW** und **Onyxia**. Die Vorschau zeigt das gewählte Design beim Anklicken. Die Wahl gilt accountweit und wird ohne Neuladen auf Rad, Liste, Einstellungen, Tooltips und Minimap-Symbol angewendet. Externe Broker-Leisten bestimmen den Rahmen ihrer eigenen Tooltips.

Onyxia ersetzt Drachenglut und übernimmt die bisherige Auswahl. Jedes Design hat 227 passende Symbole mit 91 Gesichtsmotiven und 136 weiteren Grafiken für Gesten, Tiere, Gegenstände und Kategorien. Die Symbole wechseln auch in den Favoriten, der Liste und den Soundeinstellungen. Das Leuchten und die Funken am Rad pausieren im Kampf.

![Symbolvergleich von oben nach unten für Onyxia, WoW und Original](IconPreview.png)

Im WoW-Design nutzen Liste und Einstellungen die Dialograhmen und Titelleisten des WoW-Clients. Das Rad hat einen genieteten Metallrand, rote Schaltflächen und eine goldene Markierung für die aktuelle Auswahl.

![Vorschau der drei Ebenen mit deutschen Beispieltexten](Preview.png)

## Installation

1. [EmoteWheel herunterladen](https://github.com/Koruyo/EmoteWheel/releases/latest). Die ZIP aus den Release-Dateien entpacken und den Ordner `EmoteWheel` nach `_forever_/Interface/AddOns/` kopieren.
2. WoW neu starten. Rechtsklick auf das Minimap-Symbol oder `/ew settings` öffnet die Einstellungen. Im Tab **Allgemein** neben **Emote-Menü öffnen** auf **Belegen** klicken und die gewünschte Taste drücken.
3. Taste einmal drücken, das Minimap-Symbol anklicken oder `/ew` eingeben. Beim ersten Öffnen erscheint das Rad am Mauszeiger. Danach öffnen die Taste, ein Linksklick auf das Minimap-Symbol und `/ew` die zuletzt verwendete Ansicht. Die Auswahl gilt accountweit und bleibt nach einem Neustart erhalten.

**Linksklick** führt ein Emote aus. Das Rad bleibt auf derselben Seite offen, auch bei Favoriten. Im Untermenü führt ein **Rechtsklick im Rad** oder ein Klick auf die Mitte eine Ebene zurück.

**Unten links** öffnet das Zahnrad die Einstellungen. **Unten rechts** kannst du mit gedrückter linker Maustaste die Größe ändern. Der Regler in den Einstellungen übernimmt die Änderung.

**Verschieben** kannst du das Rad am Außenrand. Wenn du mit der Maus darüberfährst, leuchtet der verschiebbare Bereich in der Designfarbe auf. Vier Pfeilkreuze markieren den Rand auch während des Ziehens. Die Position bleibt accountweit gespeichert. Unter **Einstellungen → Design → Rad öffnen** wählst du **Am Mauszeiger** oder **Gespeicherte Position**. Ohne gespeicherten Platz startet das Rad bei der zweiten Option in der Bildschirmmitte. Bis zur ersten ausdrücklichen Auswahl wechselt das Rad beim Verschieben wie bisher zur gespeicherten Position. Danach bleibt deine Auswahl auch beim Verschieben erhalten.

**Umschalt + Linksklick auf den Rand** wechselt zu **Am Mauszeiger**. Der gespeicherte Platz bleibt erhalten.

**Schließen** kannst du das Rad auf jeder Ebene mit derselben Taste, mit der du es geöffnet hast, oder mit dem **X rechts oben**. Ein Rechtsklick außerhalb schließt es nicht.

Unter **Einstellungen → Allgemein → Rad bei größerem Mausabstand schließen** kannst du das automatische Schließen einschalten. Es greift erst, wenn der Mauszeiger mehr als 80 UI-Pixel über den Rand hinauswandert. Beim Verschieben von Favoriten und beim Verschieben oder Skalieren des Rads pausiert es.

Mit **Position und Größe des Rads sperren** in den Einstellungen schützt du deine Auswahl accountweit. Der Außenrand reagiert dann weder auf Ziehen noch auf Umschalt + Klick. Der Skaliergriff verschwindet, die Öffnungsposition und der Größenregler sind gesperrt. Im Modus **Am Mauszeiger** folgt das Rad beim Öffnen weiterhin dem Mauszeiger. Für einen festen Platz wähle vor dem Sperren **Gespeicherte Position**. Die Sperre ist standardmäßig aus.

## Minimap und Broker-Leisten

Über **`/ew settings` → Allgemein → Minimap-Symbol** oder `/ew map` blendest du das Symbol ein und aus. Die Position und Sichtbarkeit werden accountweit gespeichert. Linksklick öffnet die letzte Ansicht, Rechtsklick die Einstellungen.

In Titan Panel, ChocolateBar, Bazooka oder EllesmereUI DataBars kannst du **EmoteWheel** als LibDataBroker-Eintrag auswählen. Die Leiste verwaltet die Platzierung. Der Eintrag bleibt auch bei ausgeblendetem Minimap-Symbol verfügbar. LibDataBroker und LibDBIcon sind optional.

## Listenansicht

Das **Listensymbol links oben neben dem Rad** oder `/ew list` öffnet die Übersicht. Das **Radsymbol links oben** oder `/ew wheel` bringt dich zurück. Die Live-Vorschau in den Einstellungen ändert deine Auswahl nicht. Mit Mausrad oder Pfeilen blätterst du durch die Treffer.

Die Liste merkt sich Suchtext, Kategorie, Untergruppe, Favoritenfilter, WoW-Ton und Seite accountweit. Wenn die gespeicherte Seite wegfällt, öffnet sich die letzte verfügbare Seite. Nach einer Filteränderung beginnt die Liste wieder auf Seite 1.

- Suche nach Namen, Emote-Kennung, lokalisiertem Befehl oder Kategorie. Die Suche lässt sich mit Kategorie, Untergruppe, Favoriten und **WoW-Ton** kombinieren.
- Ein Linksklick auf Symbol, Namen oder Zeile führt das Emote wie im Rad aus und spielt den zugehörigen Sound gemäß deinen Einstellungen ab. Die Liste bleibt geöffnet. Ein Klick auf den Stern fügt es den Favoriten im Rad hinzu oder entfernt es. **Zurücksetzen** löscht die gespeicherten Filter und den Suchtext und springt auf Seite 1.
- Ein **goldumrandeter Lautsprecher** kennzeichnet in beiden Ansichten bekannte WoW-Töne, die andere Spieler in der Nähe hören können. Die Markierung beruht auf den Spieldaten, dem Volk und bekannten vertonten Animationen. Sie garantiert keine Wiedergabe. Die zusätzlichen Sounds von EmoteWheel hörst nur du.

## Radgröße und Transparenz

**Transparenz** reicht von 0 % (deckend) bis 90 % (fast durchsichtig) in 5-Prozent-Schritten. Sie gilt für das gesamte Rad einschließlich Symbolen, Text und Favoriten. Beide Regler haben eine Live-Vorschau und speichern ihre Werte accountweit.

Unter **Einstellungen → Design → Radgröße** lässt sich das gesamte Rad von 60 bis 160 % in 5-Prozent-Schritten skalieren. 100 % entspricht der ursprünglichen Größe. Sobald die Maus über dem Regler liegt, erscheint neben den Einstellungen eine Vorschau mit deinen Favoriten. Sie folgt dem Regler in Echtzeit und verschwindet, wenn du den Regler nach dem Ziehen verlässt. Die Größe wird accountweit gespeichert. Bei wenig Platz begrenzt das Addon die Größe automatisch, damit das Rad vollständig sichtbar bleibt.

## Tastaturbelegung

Für **Emote-Menü öffnen** und **Einstellungen** kannst du jeweils zwei Tasten direkt im Addon festlegen. Klicke auf das gewünschte Feld und drücke eine Taste oder eine Kombination wie Alt + E. Auch die mittlere Maustaste und seitliche Maustasten werden unterstützt.

**Esc** bricht die Eingabe ab. **Rechtsklick** auf eine Belegung entfernt sie. Belegte Tasten werden nicht überschrieben. Änderungen sind außerhalb des Kampfes möglich und werden sofort in der aktiven WoW-Tastaturbelegung gespeichert. Unter **Optionen → Tastaturbelegung → AddOns → EmoteWheel** findest du dieselben Einträge.

## Favoriten

Beim ersten Öffnen nach Installation oder Update auf 0.15.0 ergänzt EmoteWheel einmalig **Winken, Danken, Nicken, Nein, Lachen und Jubeln** auf freien Plätzen. Deine vorhandenen Favoriten bleiben an ihrer Position. Entfernte Einträge werden danach nicht automatisch wieder hinzugefügt.

Mit **Umschalt + Linksklick** auf ein Emote heftest du es an den nächsten freien Platz im Innenring. Ein Stern am Emote zeigt dir die Auswahl. Derselbe Klick entfernt es wieder. Die acht Plätze gelten accountweit und behalten ihre Position.

- **Ziehen mit der linken Maustaste** verschiebt einen Favoriten im Innenring. Auf einem belegten Platz tauschen die beiden Symbole die Position. Loslassen außerhalb des Innenrings oder Rechtsklick bricht das Verschieben ab.
- **Klick auf ein Symbol im Innenring** führt das Emote sofort aus.
- **Klick auf den Stern in der Mitte** öffnet alle Favoriten mit Namen. Der Stern erscheint ab dem ersten Favoriten.
- Bei vollem Innenring entfernst du zuerst einen Favoriten. Die übrigen bleiben an ihrem Platz.

## Soundeinstellungen

**Rechtsklick auf das Minimap-Symbol** oder **`/ew settings`** öffnet die Einstellungen. Wähle den Tab **Sounds**. Änderungen werden sofort für den Account gespeichert.

- Der Regler steuert alle EmoteWheel-Effekte von 0 bis 100 % in Zehnerschritten. Die übrigen WoW-Sounds bleiben unverändert.
- Suche nach Soundname oder Emote. Mit dem Mausrad oder den Pfeilen im Fenster blätterst du durch die Liste. Wenn du die Maus über eine Zeile hältst, siehst du die zugehörigen Emotes.
- Das Häkchen einer Zeile aktiviert diesen Sound für alle zugehörigen Emotes. Der Hauptschalter oben behält die Einzelauswahl beim Stummschalten bei.
- **Anhören** spielt nur die Hörprobe ab, auch wenn der Effekt deaktiviert ist. Bei 0 % oder stummem WoW-Effektkanal hörst du keine Vorschau.

## Lokale Sounds

Bei der Auswahl spielt EmoteWheel für stumme Emotes kurze Effekte über den WoW-Kanal für Soundeffekte ab. Nur du hörst diese Zusatzsounds. **`/ew sound`** schaltet sie accountweit aus oder wieder ein. WoW-eigene Geräusche bleiben unverändert.

52 Effekte werden von verwandten Gesten gemeinsam genutzt. Die Zuordnung berücksichtigt die Sprachliste des Clients, das Volk deines Charakters und bekannte vertonte Animationen. Grundlage sind [EmotesTextSound](https://wago.tools/db2/EmotesTextSound?build=1.60.1.71619) und [EmotesText](https://wago.tools/db2/EmotesText?build=1.60.1.71619). Das Addon prüft keine laufende Tonausgabe. Je nach Client und Animation kann ein Ton fehlen oder doppelt erklingen. Unbekannte Emotes erhalten keinen Zusatzsound.

## Emotes und Sprachen

251 Emotes in 8 Kategorien und 36 Untergruppen. Der Client bestimmt anhand seiner Emote-Kennungen, welche Einträge erscheinen. Zusätzliche Kennungen landen unter **Aktionen → Weitere**. Fehlen die Kennungen vollständig, verwendet das Addon den eingebauten Katalog. Freitext über /me ist kein vordefiniertes Emote.

Deutsch, Englisch, Französisch, Spanisch, Italienisch, Portugiesisch, Russisch, Koreanisch und Chinesisch (vereinfacht und traditionell). Die meisten Emote-Namen stammen aus den lokalisierten Slash-Befehlen des Clients. Die Suche berücksichtigt auch Großbuchstaben mit Akzenten und kyrillische Buchstaben.

## Development

After changing any source OGG in `Media/Sounds`, run `python tools/volume.py` with FFmpeg to rebuild the quieter versions. Run `lua5.1 tests/check.lua` from the project root. The tests simulate WoW UI functions. To rebuild the artwork and catalog, edit `tools/catalog.txt` and run `python tools/art.py` with Pillow and Noto Color Emoji installed. Keep the category order in sync with Locales.lua and tools/preview.py.

[Classic emote identifiers](https://github.com/Gethe/wow-ui-source/blob/classic_era/Interface/AddOns/Blizzard_ChatFrameBase/Classic/ChatEmoteConstants.lua) · [Emote API](https://warcraft.wiki.gg/wiki/EmoteToken) · Code under MIT · Icons rendered from Google Noto Color Emoji, [SIL OFL 1.1](Media/Noto-LICENSE.txt).

## Chatvorschau

Beim Überfahren eines Emotes im Rad, in den Favoriten oder in der Liste zeigt **Chat ≈** einen Beispieltext aus Sicht anderer Spieler. Der Text berücksichtigt bei vielen Emotes das aktuelle Ziel. Für alle 251 Emotes gibt es Beispiele in der jeweiligen Clientsprache. Spanisch für Spanien und Mexiko verwendet dieselben Texte. Die Formulierung kann im Spiel abweichen. Manche Aktionen spielen nur eine Animation ab. Die Vorschau sendet nichts und spielt keinen Ton ab.

## Releases

Für ein Release die Version in `EmoteWheel.toc` und einen gleichnamigen Abschnitt in `CHANGELOG.md` aktualisieren. Den Commit und den passenden Tag `vX.Y.Z` pushen. [GitHub Actions](https://github.com/Koruyo/EmoteWheel/actions/workflows/release.yml) testet das Addon und veröffentlicht das installierbare ZIP. Ein manueller Start testet nur.

Für CurseForge die Projekt-ID in der Actions-Variable `CURSE_PROJECT_ID` und das Upload-Token im Actions-Secret `CF_API_KEY` hinterlegen. Ohne beide Werte wird nur auf GitHub veröffentlicht. Die [Kurzbeschreibung](docs/curseforge-summary.txt), [Projektbeschreibung](docs/curseforge-description.md), [Logo](Media/Icon.png) und [Vorschau](Preview.png) stehen für das Autorenportal bereit.


Onyxia uses Cinzel Bold, Alegreya Sans Bold and Cormorant SC Bold. Their SIL Open Font License texts are in `Media/Fonts`. The client font is retained for Korean and Chinese. Run `python tools/preview.py --onyxia` to rebuild the Onyxia preview.
