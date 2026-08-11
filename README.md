# Volteria Booking — form di prenotazione test drive (JSP)

Applicazione web didattica in **JSP puro** (nessun framework, nessuna dipendenza esterna,
nessun database relazionale) che simula il flusso di prenotazione di un test drive per
un concessionario di auto elettriche di fantasia, **Volteria**.

L'utente compila un form, i dati vengono validati e salvati lato server in un file
**CSV** persistente, e un'area interna (`admin.jsp`) elenca tutte le prenotazioni ricevute.

> Per l'installazione passo-passo (JDK, Tomcat, deploy su Windows) vedi [`LEGGIMI.md`](LEGGIMI.md).
> Per un approfondimento teorico sull'architettura JSP/Servlet/MVC Model 2 (container,
> ciclo di vita, DAO, scope, sicurezza) vedi
> [`docs/Guida_Architettura_JSP_Servlet_MVC.pdf`](docs/Guida_Architettura_JSP_Servlet_MVC.pdf) —
> nota: quel documento descrive un progetto gemello più evoluto (`registrazione-jsp`, con
> Servlet, JSTL/EL e database H2 via JDBC), utile come riferimento per l'evoluzione discussa
> nella [sezione 11](#11-come-evolvere-verso-un-vero-mvc-model-2) di questo README.
> Questo documento si concentra su **cosa fa** l'applicazione e **come è strutturata**.

---

## 1. Indice

- [2. Stack tecnologico](#2-stack-tecnologico)
- [3. Struttura del progetto](#3-struttura-del-progetto)
- [4. Funzionalità](#4-funzionalità)
- [5. Flusso di prenotazione](#5-flusso-di-prenotazione)
- [6. Persistenza dei dati](#6-persistenza-dei-dati)
- [7. Architettura: perché è "Model 1" e non MVC vero](#7-architettura-perché-è-model-1-e-non-mvc-vero)
- [8. Mappatura dei componenti sul pattern MVC](#8-mappatura-dei-componenti-sul-pattern-mvc)
- [9. Sicurezza](#9-sicurezza)
- [10. Avvio rapido](#10-avvio-rapido)
- [11. Come evolvere verso un vero MVC (Model 2)](#11-come-evolvere-verso-un-vero-mvc-model-2)

---

## 2. Stack tecnologico

| Livello | Tecnologia |
|---|---|
| Linguaggio pagine | JSP con scriptlet Java (nessun JSTL/EL avanzato) |
| Server applicativo | Apache Tomcat 10.1+ (Jakarta EE, namespace `jakarta.*`) |
| Persistenza | File **CSV** su filesystem (nessun database) |
| Frontend | HTML5 + CSS puro + un file JavaScript vanilla (nessuna libreria) |
| Build | Nessuna: si copia la cartella dentro `webapps` e Tomcat compila le JSP al volo |

Non ci sono `pom.xml`, `build.gradle` né file `.war` precompilati: il progetto è pensato
per essere leggibile riga per riga da chi sta imparando JSP e il ciclo richiesta/risposta
di una servlet container.

---

## 3. Struttura del progetto

```
.
├── index.jsp                  Form di prenotazione (GET) + ripresentazione con errori
├── salva-prenotazione.jsp     Riceve il POST del form: valida, salva, reindirizza
├── conferma.jsp                Pagina di riepilogo con il codice prenotazione
├── admin.jsp                   Area interna: elenco di tutte le prenotazioni
├── errore.jsp                  Pagina di errore personalizzata (404 / 500 / eccezioni)
├── css/
│   └── style.css                Foglio di stile unico per tutte le pagine
├── js/
│   └── strumento.js             Indicatore visivo di completamento del form (solo UX)
├── WEB-INF/
│   ├── web.xml                  Descrittore dell'applicazione (encoding, welcome file,
│   │                             pagine di errore, blocco opzionale di autenticazione)
│   └── jspf/
│       └── comune.jspf          Funzioni condivise: escape HTML, lettura/scrittura CSV,
│                                 costanti (modelli auto, showroom)
└── LEGGIMI.md                   Guida di installazione (JDK, Tomcat, deploy, troubleshooting)
```

---

## 4. Funzionalità

1. **Form di prenotazione** (`index.jsp`)
   Raccoglie: nome, cognome, e-mail, telefono, modello auto, showroom e tre consensi
   privacy (trattamento dati — obbligatorio; marketing e profilazione — facoltativi).
   Un piccolo script (`strumento.js`) mostra una barra di avanzamento "X / 7 campi
   compilati", puramente estetica: non sostituisce la validazione server.

2. **Validazione e salvataggio** (`salva-prenotazione.jsp`)
   Riceve il POST, verifica ogni campo lato server, controlla che non esista già una
   prenotazione con la stessa e-mail per lo stesso modello, genera un codice
   prenotazione univoco (`VLT-AAAAMMGG-XXXX`) e scrive il record in append su un file CSV.

3. **Conferma** (`conferma.jsp`)
   Mostra il riepilogo della prenotazione appena registrata e il codice da conservare.

4. **Area interna** (`admin.jsp`)
   Elenca tutte le prenotazioni ricevute (più recenti in cima), con contatori
   aggregati (totale richieste, quante con consenso marketing).
   Può essere protetta con autenticazione HTTP Basic di Tomcat (blocco commentato
   in `web.xml`, vedi `LEGGIMI.md` §6).

5. **Gestione errori** (`errore.jsp`)
   Pagina unica per 404, 500 ed eccezioni non gestite, registrata come
   `<error-page>` in `web.xml`.

6. **Anti-bot**: un campo nascosto (*honeypot*) nel form — se viene compilato (solo
   uno script automatico lo farebbe), la richiesta viene scartata silenziosamente.

---

## 5. Flusso di prenotazione

```
 index.jsp                     form (GET)
     │  utente compila e preme "Invia"
     │  POST /salva-prenotazione.jsp
     ▼
 salva-prenotazione.jsp
     1. legge i parametri della request
     2. scarta silenziosamente se il campo honeypot è compilato (bot)
     3. valida ogni campo lato server (regex, lunghezze, appartenenza a liste)
     4. controlla i duplicati (stessa e-mail + stesso modello) leggendo il CSV
     5a. se KO → salva {errori, valori digitati} in sessione → redirect a index.jsp
     5b. se OK → genera codice VLT-…, scrive la riga sul CSV, salva il record
                  in sessione → redirect a conferma.jsp
     │
     ▼ (solo ramo OK)
 conferma.jsp                  legge il record dalla sessione e lo mostra
```

Il redirect dopo il POST è il pattern **POST-Redirect-GET**: evita che un F5 sulla
pagina di conferma reinvii il form e duplichi la prenotazione. Sia in caso di errore
che di successo la sessione HTTP viene usata come "cassetta della posta" temporanea
tra `salva-prenotazione.jsp` e la pagina successiva, e viene ripulita subito dopo
la lettura (`session.removeAttribute(...)`).

---

## 6. Persistenza dei dati

Non c'è un database: ogni prenotazione è una riga in

```
<TOMCAT>/volteria-data/prenotazioni.csv
```

- Il percorso sta **fuori** dalla cartella della webapp, così i dati sopravvivono
  a un ridispiegamento dell'applicazione.
- Separatore `;`, codifica UTF-8 con BOM iniziale (`﻿`) così Excel apre il file
  senza corrompere gli accenti.
- Colonne, nell'ordine: `codice, dataOra, nome, cognome, email, telefono, modello,
  showroom, privacy, marketing, profilazione`.
- La scrittura (`salvaRiga`) è racchiusa in `synchronized (application)` per evitare
  che due richieste concorrenti intreccino le righe (il file non supporta scritture
  concorrenti sicure senza questo lock esplicito).
- La lettura (`leggiTutte`) fa il parsing manuale del CSV (gestendo i campi tra
  virgolette) e restituisce le righe in ordine dalla più recente alla più vecchia.

Tutte queste funzioni vivono in `WEB-INF/jspf/comune.jspf`, incluso staticamente
in ogni pagina che ne ha bisogno.

---

## 7. Architettura: perché è "Model 1" e non MVC vero

Il progetto **non implementa un MVC in senso stretto** (quello che in ambito
Java EE si chiama **"Model 2"**, con una servlet-controller unica davanti a tutte
le richieste). Implementa invece il pattern storico **JSP Model 1**:

- **Ogni JSP è responsabile sia della logica sia della presentazione.**
  `index.jsp` e `admin.jsp` contengono scriptlet Java (`<% ... %>`) mescolati
  all'HTML: leggono dati, applicano condizioni (`if (errori.containsKey(...))`),
  e li stampano nello stesso file.
- **Non esiste una servlet-controller unica** che riceva tutte le richieste,
  istanzi un model, scelga la view e faccia il dispatch. Al suo posto,
  `salva-prenotazione.jsp` fa da "controller" solo per l'azione di submit del form,
  ma è comunque una JSP, non una servlet Java pura sotto `WEB-INF/classes`.
- **Il "model" è procedurale**, non ad oggetti: non ci sono classi `Prenotazione`,
  `PrenotazioneDAO`, ecc. I dati viaggiano come `Map<String, String>` e le funzioni
  di dominio sono metodi statici in `comune.jspf`.

Questa scelta è intenzionale: il `LEGGIMI.md` lo dichiara esplicitamente come primo
passo didattico, propedeutico a introdurre servlet, DAO e infine un vero pattern
Model 2 (si veda la sezione [11](#11-come-evolvere-verso-un-vero-mvc-model-2)).

---

## 8. Mappatura dei componenti sul pattern MVC

Anche in un'architettura Model 1 è utile individuare **quali responsabilità**
corrispondono concettualmente a Model, View e Controller, per capire dove
andrebbe il codice se lo si rifattorizzasse:

### Model (dati e regole di dominio)

| Componente | Responsabilità |
|---|---|
| `WEB-INF/jspf/comune.jspf` | Costanti di dominio (`MODELLI`, `SHOWROOM`, `COLONNE`); accesso ai dati (`leggiTutte`, `salvaRiga`); utility di dominio (`csvEsc`, `csvSplit`, `contiene`) |
| File `volteria-data/prenotazioni.csv` | Lo store persistente vero e proprio (il "database") |
| Blocco di validazione in `salva-prenotazione.jsp` | Le regole di business (formato e-mail, lunghezza nome, anti-duplicato) — concettualmente model, anche se fisicamente vive nello scriptlet del controller |

### View (presentazione)

| Componente | Responsabilità |
|---|---|
| `index.jsp` (parte HTML) | Form di input e ripresentazione con errori/valori precompilati |
| `conferma.jsp` | Riepilogo della prenotazione registrata |
| `admin.jsp` | Tabella/elenco delle prenotazioni |
| `errore.jsp` | Vista di errore |
| `css/style.css`, `js/strumento.js` | Presentazione visiva e micro-interazione client-side (nessuna logica di dominio) |

### Controller (gestione della richiesta, orchestrazione, redirect)

| Componente | Responsabilità |
|---|---|
| `salva-prenotazione.jsp` | Riceve il POST, invoca la validazione, invoca il model per leggere/scrivere, decide quale view successiva mostrare tramite `response.sendRedirect(...)` |
| Scriptlet iniziale di `index.jsp` | Recupera `errori`/`valori` dalla sessione (stato passato dal controller) prima di renderizzare — è un piccolo controller "in ingresso" |
| Scriptlet iniziale di `conferma.jsp` | Recupera il record dalla sessione, o reindirizza a `index.jsp` se la pagina è stata aperta direttamente (guard di navigazione) |
| `WEB-INF/web.xml` | Instrada gli errori HTTP verso `errore.jsp`; configura encoding e welcome file — è il "controller" a livello di container |

**In sintesi:** la logica è distribuita per convenzione (ogni pagina fa da controller
di sé stessa), mentre `comune.jspf` concentra la maggior parte del model condiviso.
Non esiste un singolo punto di ingresso (`FrontController`) come richiederebbe un
MVC Model 2 in stile Spring MVC / Struts.

---

## 9. Sicurezza

Il codice segue deliberatamente alcune pratiche difensive, utili come riferimento:

- **Validazione lato server obbligatoria.** Gli input hanno `novalidate` nel form
  perché i controlli del browser (HTML5 `required`, `type="email"`, ecc.) si
  aggirano in pochi secondi con gli strumenti di sviluppo. La verità sta tutta in
  `salva-prenotazione.jsp`.
- **Escape HTML sistematico.** Ogni valore proveniente dall'utente e ristampato in
  pagina passa da `esc(...)` (funzione in `comune.jspf`), per prevenire XSS —
  es. un nome `<script>alert(1)</script>` nell'area `admin.jsp` diventerebbe
  altrimenti codice eseguibile.
- **Consenso privacy bloccante, marketing/profilazione no.** I tre consensi sono
  registrati separatamente: solo l'assenza del consenso al trattamento dati impedisce
  il salvataggio, in linea con il principio di non impacchettare consensi differenti
  in un'unica spunta (GDPR-friendly by design, anche se il progetto è puramente
  dimostrativo).
- **Honeypot anti-bot.** Campo nascosto via CSS (`.trappola`), non tramite
  `display:none` banale, con `tabindex="-1"` e `autocomplete="off"` per ridurre le
  possibilità che un bot lo ignori.
- **Cookie di sessione `HttpOnly`** (`web.xml`) per limitare il furto di sessione via XSS.
- **Nessuna credenziale hardcoded**: l'autenticazione dell'area interna, se attivata,
  si appoggia al realm utenti di Tomcat (`tomcat-users.xml`), non a credenziali nel codice.

---

## 10. Avvio rapido

```
1. Installa JDK 17 e Apache Tomcat 10.1+       (dettagli in LEGGIMI.md)
2. Copia l'intera cartella del progetto dentro <TOMCAT>/webapps/volteria-booking
3. Avvia Tomcat (startup.bat / catalina.sh run)
4. Apri http://localhost:8080/volteria-booking/
5. Compila il form → vedi il risultato in .../volteria-booking/admin.jsp
```

Il CSV con i dati si trova in `<TOMCAT>/volteria-data/prenotazioni.csv`.
Per la guida completa (JDK, variabili d'ambiente, protezione dell'area interna,
cambio porta, troubleshooting) vedi [`LEGGIMI.md`](LEGGIMI.md).

---

## 11. Come evolvere verso un vero MVC (Model 2)

Il `LEGGIMI.md` (§10) indica già la direzione; qui si esplicita come si allinea
alla mappatura della sezione 8:

1. **Introdurre una servlet-controller** (es. `PrenotazioneServlet` sotto
   `WEB-INF/classes`) che riceva le richieste al posto di `salva-prenotazione.jsp`,
   ne orchestri la validazione/persistenza e faccia `forward` (non `redirect`)
   verso JSP che diventano viste pure, senza scriptlet.
2. **Estrarre un vero model a oggetti**: una classe `Prenotazione` (POJO) e un
   `PrenotazioneRepository`/DAO che sostituisca le `Map<String,String>` e le
   funzioni statiche di `comune.jspf`, disaccoppiando la persistenza (CSV oggi,
   database domani) dalla logica applicativa.
3. **Sostituire il CSV con un database reale** (H2, poi MySQL/PostgreSQL) via JDBC,
   e in produzione con un `DataSource` configurato in `context.xml` (connection pool).
4. **Rimuovere gli scriptlet dalle viste** introducendo JSTL (`<c:forEach>`,
   `<c:if>`, EL `${...}`) al posto di `<% ... %>`, così le JSP tornano a essere
   template di presentazione e non contengono più logica Java.
5. **Impacchettare come `.war`** con Maven (`maven-war-plugin`), per un deploy
   riproducibile invece della copia manuale della cartella.

Con questi cinque passi il progetto passerebbe da JSP Model 1 a un'architettura
Model 2 canonica: **Controller** (servlet) → **Model** (POJO + DAO/repository) →
**View** (JSP/JSTL pure), con un flusso di richiesta unidirezionale e testabile.
