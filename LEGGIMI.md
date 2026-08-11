# Volteria — demo JSP di prenotazione test drive

App didattica in **JSP puro**: nessun build, nessuna dipendenza esterna, nessun database.
Si copia dentro `webapps` di Tomcat e parte.

Marchio, modelli e showroom sono di fantasia.

---

## 1. Cosa c'è dentro

```
volteria-booking/
├── index.jsp                  form di registrazione (nome, cognome, e-mail, telefono, consensi)
├── salva-prenotazione.jsp     riceve il POST, valida, salva, reindirizza
├── conferma.jsp               riepilogo + codice prenotazione
├── admin.jsp                  elenco delle prenotazioni ricevute
├── errore.jsp                 pagina 404 / 500 personalizzata
├── css/style.css
├── js/strumento.js            indicatore di completamento del form
└── WEB-INF/
    ├── web.xml                descrittore (encoding, welcome file, error page, login opzionale)
    └── jspf/comune.jspf       funzioni condivise: escape HTML, lettura/scrittura CSV
```

I record vengono scritti in un file CSV dentro `<TOMCAT>/volteria-data/prenotazioni.csv`,
così restano anche se ridistribuisci l'applicazione. Il percorso esatto è stampato in fondo
alla pagina di conferma e all'area interna.

---

## 2. Installare il JDK (Java)

Tomcat 10.1 richiede **Java 11 o superiore**; usa Java 17, è lo standard oggi.

1. Scarica **Eclipse Temurin JDK 17 (LTS)**, versione *Windows x64 MSI*:
   <https://adoptium.net/temurin/releases/>
2. Lancia l'installer. Nella schermata dei componenti attiva:
   - *Add to PATH*
   - *Set JAVA_HOME variable*
   (così salti il passo 3)
3. Verifica: apri **Prompt dei comandi** (tasto Windows → `cmd`) e digita

   ```
   java -version
   ```

   Devi vedere qualcosa come `openjdk version "17.0.x"`. Se compare
   *"java non è riconosciuto come comando"*, il PATH non è stato aggiornato: chiudi e
   riapri il prompt, e se non basta imposta le variabili a mano (passo 3).

### 2b. Impostare JAVA_HOME a mano (solo se serve)

1. Tasto Windows → scrivi `variabili` → **Modifica le variabili di ambiente relative al sistema**
2. Pulsante **Variabili d'ambiente…**
3. In *Variabili di sistema* → **Nuova…**
   - Nome: `JAVA_HOME`
   - Valore: `C:\Program Files\Eclipse Adoptium\jdk-17.0.x-hotspot` (la tua cartella reale, **senza** `\bin`)
4. Sempre in *Variabili di sistema*, seleziona `Path` → **Modifica** → **Nuovo** → `%JAVA_HOME%\bin`
5. OK su tutte le finestre, poi **riapri il prompt** e verifica:

   ```
   echo %JAVA_HOME%
   java -version
   ```

---

## 3. Installare Tomcat

Ti consiglio lo **zip** invece dell'installer `.exe`: non tocca il registro di sistema, non
installa servizi e per disinstallarlo basta cancellare la cartella.

1. Vai su <https://tomcat.apache.org/download-10.cgi>
2. Sezione **10.1.x → Binary Distributions → Core**, scarica **`64-bit Windows zip`**
3. Estrai lo zip in un percorso **senza spazi e senza accenti**, per esempio:

   ```
   C:\tomcat\apache-tomcat-10.1.x
   ```

   > Non metterlo in `C:\Program Files`: Windows blocca la scrittura nelle sottocartelle
   > e Tomcat deve poter scrivere in `logs`, `work` e `temp`.

4. (Consigliato) Aggiungi la variabile di sistema `CATALINA_HOME` con valore
   `C:\tomcat\apache-tomcat-10.1.x`, con la stessa procedura del punto 2b.

### Struttura di Tomcat, in breve

| Cartella | A cosa serve |
|---|---|
| `bin` | script di avvio/arresto (`startup.bat`, `shutdown.bat`) |
| `conf` | configurazione: `server.xml` (porte), `tomcat-users.xml` (utenti) |
| `webapps` | **qui si copiano le applicazioni** |
| `logs` | log; il file da guardare quando qualcosa non va |
| `work` | i `.java` e `.class` generati da Tomcat compilando le tue JSP |

---

## 4. Primo avvio

1. Apri il **Prompt dei comandi** e spostati nella cartella `bin`:

   ```
   cd C:\tomcat\apache-tomcat-10.1.x\bin
   ```

2. Avvia:

   ```
   startup.bat
   ```

   Si apre una seconda finestra nera con i log. **Non chiuderla**: è Tomcat in esecuzione.
   Cerca la riga finale `Server startup in [xxxx] milliseconds`.

3. Apri il browser su <http://localhost:8080> — deve comparire la pagina di benvenuto di Tomcat.

4. Per fermarlo:

   ```
   shutdown.bat
   ```

   In alternativa, per vedere i log direttamente nella stessa finestra (comodo in sviluppo,
   si ferma con `Ctrl+C`):

   ```
   catalina.bat run
   ```

---

## 5. Distribuire l'applicazione

1. Copia l'intera cartella **`volteria-booking`** dentro

   ```
   C:\tomcat\apache-tomcat-10.1.x\webapps\
   ```

   Risultato: `...\webapps\volteria-booking\index.jsp`

2. Se Tomcat è già avviato, la rileva da sola in pochi secondi. Altrimenti avvialo.

3. Apri:

   ```
   http://localhost:8080/volteria-booking/
   ```

   Il nome della cartella diventa il *context path*: rinominala e cambia l'URL.

4. Compila il form e invia. Poi guarda l'elenco su

   ```
   http://localhost:8080/volteria-booking/admin.jsp
   ```

5. Il CSV con i record lo trovi in `C:\tomcat\apache-tomcat-10.1.x\volteria-data\prenotazioni.csv`
   (apribile con Excel: separatore `;`, codifica UTF-8).

> **Modifiche a caldo:** se cambi una `.jsp`, una `.css` o un `.js` basta ricaricare la pagina,
> Tomcat ricompila da solo. Se cambi `web.xml` o `comune.jspf`, riavvia Tomcat.

---

## 6. Utenti Tomcat e area interna (opzionale)

Per usare la *Manager App* di Tomcat (distribuire/riavviare app dal browser) e/o proteggere
`admin.jsp`, apri `conf\tomcat-users.xml` con un editor di testo e, **dentro** `<tomcat-users>`,
aggiungi:

```xml
<role rolename="manager-gui"/>
<role rolename="showroom"/>
<user username="admin"     password="cambiami"     roles="manager-gui"/>
<user username="venditore" password="volteria2026" roles="showroom"/>
```

Poi togli i commenti al blocco *PROTEZIONE DELL'AREA INTERNA* in `WEB-INF/web.xml`
e riavvia Tomcat: `admin.jsp` chiederà utente e password.

---

## 7. Cambiare la porta (se 8080 è occupata)

Apri `conf\server.xml`, trova:

```xml
<Connector port="8080" protocol="HTTP/1.1" ... />
```

cambia `8080` in `9090`, salva e riavvia. L'URL diventa `http://localhost:9090/...`.

Per capire chi sta occupando la porta:

```
netstat -ano | findstr :8080
taskkill /PID <numero_del_processo> /F
```

---

## 8. Se qualcosa non funziona

| Sintomo | Causa tipica | Rimedio |
|---|---|---|
| La finestra di `startup.bat` si apre e si chiude subito | `JAVA_HOME` mancante o sbagliata | Rifai il passo 2b; il percorso non deve finire con `\bin` |
| `404 Not Found` sull'app | cartella nel posto sbagliato o URL errato | Deve esistere `webapps\volteria-booking\index.jsp`; l'URL è case-sensitive |
| `500` con *"Unable to compile class for JSP"* | errore di sintassi in una JSP | Il messaggio indica file e riga; controlla `logs\catalina.<data>.log` |
| Accenti sbagliati (`perchÃ¨`) | encoding | Le pagine sono già in UTF-8: verifica che l'editor salvi in UTF-8 senza BOM |
| Le prenotazioni non compaiono in `admin.jsp` | Tomcat non riesce a scrivere il CSV | Sposta Tomcat fuori da `C:\Program Files`, oppure avvia il prompt come amministratore |
| Il browser mostra la vecchia pagina | cache | `Ctrl+F5`; se persiste, ferma Tomcat, svuota la cartella `work` e riavvia |
| La pagina è senza stile | i font Google non si caricano offline | È solo estetica: i fallback di sistema entrano in gioco da soli |

Il log da leggere sempre per primo è `<TOMCAT>\logs\catalina.<data>.log`.

---

## 9. Come funziona il flusso

```
index.jsp                  form (GET)
    │  POST
    ▼
salva-prenotazione.jsp     1. legge i parametri
                           2. valida lato server
                           3. controlla i duplicati (stessa e-mail + stesso modello)
                           4. se KO  → salva errori in sessione, redirect a index.jsp
                           5. se OK  → genera il codice VLT-…, scrive la riga sul CSV
                           6. redirect a conferma.jsp
    │
    ▼
conferma.jsp               legge il riepilogo dalla sessione e lo mostra
```

Il redirect dopo il POST (**POST-Redirect-GET**) evita che premendo F5 il record venga
inserito due volte.

Tre cose da notare nel codice, perché valgono per qualsiasi form reale:

- **La validazione del browser non conta.** `novalidate` è messo apposta: i controlli veri
  stanno tutti in `salva-prenotazione.jsp`, lato server.
- **Ogni valore stampato passa da `esc()`.** Senza escape HTML, un nome come
  `<script>alert(1)</script>` diventa codice eseguibile nella pagina admin (XSS).
- **Il consenso privacy è bloccante, gli altri due no.** Marketing e profilazione vanno
  registrati separatamente, non impacchettati in un'unica spunta.

---

## 10. Dove andare dopo

1. **Servlet al posto degli scriptlet.** Sposta la logica di `salva-prenotazione.jsp` in una
   classe `PrenotazioneServlet` sotto `WEB-INF/classes`: separi logica e presentazione.
   Da lì servono un JDK per compilare e, meglio, Maven.
2. **Database vero.** Sostituisci il CSV con H2 o MySQL via JDBC, e poi con un DataSource
   configurato in `context.xml` (pool di connessioni).
3. **JSTL al posto degli scriptlet nelle viste.** Su Tomcat 10+ va aggiunto il jar
   `jakarta.servlet.jsp.jstl` in `WEB-INF/lib`: gli scriptlet spariscono dalle pagine.
4. **Pacchetto `.war`.** Con Maven (`maven-war-plugin`) generi un singolo file da copiare
   in `webapps`: è così che si distribuisce in produzione.
