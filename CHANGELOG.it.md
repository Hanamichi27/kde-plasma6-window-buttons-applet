# Registro delle modifiche

[English](CHANGELOG.md)

## 2.1.2 (2026-12-16)

### Correzioni
- Dopo la chiusura di una finestra massimizzata il widget non si nascondeva: restava uno spazio vuoto, visibile nei pannelli che disegnano uno sfondo dietro ai widget.

## 2.1.1 (2026-12-16)

### Aggiunte
- Modello di traduzione (`po/template.pot`) e istruzioni per chi traduce nel README.

## 2.1.0 (2026-12-16)

### Aggiunte
- Cerchio facoltativo dietro i pulsanti, con colore e dimensione a scelta, per i pannelli di colore simile a quello dei simboli (pagina Generale). Spento in partenza.

## 2.0.1 (2026-12-16)

### Correzioni
- Il link "Sito web" nella pagina Informazioni punta al repository del plasmoide.
- Tolto il pulsante "scrivi all'autore" dalla pagina Informazioni: non c'è un indirizzo di contatto.

## 2.0.0 (2026-12-16)

### Modifiche
- Nuovo identificativo: `io.github.hanamichi27.windowbuttons` (era `org.kde.windowbuttons`). Il widget si installa come nuovo: va rimesso sul pannello e le impostazioni vanno rifatte.

## 1.4.0 (2026-12-16)

### Novità
- Traduzione: l'inglese è la lingua originale, l'italiano è incluso. Segue la lingua di sistema; con le lingue non incluse compare l'inglese.
- Il testo da tradurre è in `po/`, i file compilati in `contents/locale/`.

## 1.3.1 (2026-12-16)

### Correzioni
- "Nascondi barra del titolo": quando la si attiva, le finestre già massimizzate vengono ripristinate e rimassimizzate, così perdono subito la barra. Quelle ridotte a icona no.

## 1.3.0 (2026-12-16)

### Novità
- Suggerimenti al passaggio del mouse sui pulsanti, con l'azione e il titolo della finestra.
- Clic centrale su "Ingrandisci": in verticale. Clic destro: in orizzontale. Usa le scorciatoie di KWin dopo aver attivato la finestra.
- Comportamento: due caselle per disattivare le funzioni qui sopra (attive in partenza).

## 1.2.0 (2026-12-16)

### Novità
- Generale: "Mostra il titolo della finestra" accanto ai pulsanti, con larghezza massima regolabile. Disattivato in partenza, solo nei pannelli orizzontali.

## 1.1.0 (2026-12-16)

### Novità
- Comportamento: "Nascondi barra del titolo alle finestre massimizzate" ora è disponibile. Usa `kreadconfig6`, `kwriteconfig6`, `dbus-send` e il modulo `plasma5support`; l'impostazione è quella di KWin e resta attiva anche se si rimuove il plasmoide.

## 1.0.1 (2026-12-16)

### Correzioni
- "È visibile una finestra massimizzata": ora si può applicare.
- "Finestra attiva per singolo schermo": ora ha effetto.

## 1.0.0 (2026-12-16) - compatibilità con Plasma 6.8.2

Parte dalla versione originale 0.16.1.

### Correzioni
- Menu "Colori" e "Decorazione": ora scorrono; prima le voci in eccesso si sovrapponevano.
- Menu "Decorazione": mostra la decorazione effettivamente in uso.
- Colori e decorazione vengono salvati anche se scelti da tastiera.
