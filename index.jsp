<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ include file="/WEB-INF/jspf/comune.jspf" %>
<%
    // Se arrivo qui dopo un errore di validazione, recupero errori e valori digitati
    // dalla sessione (pattern POST-Redirect-GET: niente reinvio del form al refresh).
    Map<String, String> errori = (Map<String, String>) session.getAttribute("errori");
    Map<String, String> v      = (Map<String, String>) session.getAttribute("valori");
    session.removeAttribute("errori");
    session.removeAttribute("valori");
    if (errori == null) errori = new LinkedHashMap<String, String>();
    if (v == null)      v      = new LinkedHashMap<String, String>();
%>
<!DOCTYPE html>
<html lang="it">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>Volteria &middot; Prenota il test drive</title>
<link rel="preconnect" href="https://fonts.googleapis.com">
<link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
<link href="https://fonts.googleapis.com/css2?family=Archivo:wght@500;700;800&family=IBM+Plex+Mono:wght@400;500;600&family=IBM+Plex+Sans:wght@400;500;600&display=swap" rel="stylesheet">
<link rel="stylesheet" href="css/style.css">
</head>
<body>

<header class="topbar">
  <a class="marchio" href="index.jsp">
    <span class="marchio-nome">VOLTERIA</span>
    <span class="marchio-claim">Elettriche dal 2019</span>
  </a>
  <nav class="topnav">
    <a href="admin.jsp">Prenotazioni ricevute</a>
  </nav>
</header>

<main class="foglio">

  <section class="intro">
    <p class="occhiello">Test drive &mdash; 45 minuti, con un nostro specialista</p>
    <h1>Guidala prima<br>di deciderlo.</h1>
    <p class="sommario">
      Scegli modello e showroom, lasciaci un recapito e ti richiamiamo entro un giorno
      lavorativo per fissare data e ora. Nessun acconto, nessun vincolo.
    </p>
  </section>

  <!-- Indicatore di completamento: si muove mentre compili il form -->
  <div class="strumento" aria-hidden="true">
    <div class="scala">
      <span class="tacca"></span><span class="tacca"></span><span class="tacca"></span>
      <span class="tacca"></span><span class="tacca"></span><span class="tacca"></span>
      <span class="tacca"></span><span class="tacca"></span><span class="tacca"></span>
    </div>
    <div class="pista"><div class="carica" id="carica"></div><div class="lancetta" id="lancetta"></div></div>
    <div class="letture">
      <span>DATI RICHIESTI</span>
      <span id="lettura">0 / 7</span>
    </div>
  </div>

<% if (!errori.isEmpty()) { %>
  <div class="avviso" role="alert">
    <strong>Manca qualcosa.</strong> Correggi i campi segnalati qui sotto, poi invia di nuovo.
  </div>
<% } %>

  <form class="modulo" method="post" action="salva-prenotazione.jsp" novalidate id="modulo">

    <fieldset>
      <legend>Chi sei</legend>

      <div class="riga">
        <div class="campo <%= errori.containsKey("nome") ? "campo--ko" : "" %>">
          <label for="nome">Nome</label>
          <input type="text" id="nome" name="nome" maxlength="60" autocomplete="given-name"
                 value="<%= esc(v.get("nome")) %>" data-conta>
          <% if (errori.containsKey("nome")) { %><p class="errore"><%= esc(errori.get("nome")) %></p><% } %>
        </div>

        <div class="campo <%= errori.containsKey("cognome") ? "campo--ko" : "" %>">
          <label for="cognome">Cognome</label>
          <input type="text" id="cognome" name="cognome" maxlength="60" autocomplete="family-name"
                 value="<%= esc(v.get("cognome")) %>" data-conta>
          <% if (errori.containsKey("cognome")) { %><p class="errore"><%= esc(errori.get("cognome")) %></p><% } %>
        </div>
      </div>

      <div class="riga">
        <div class="campo <%= errori.containsKey("email") ? "campo--ko" : "" %>">
          <label for="email">E-mail</label>
          <input type="email" id="email" name="email" maxlength="120" autocomplete="email"
                 placeholder="nome@dominio.it" value="<%= esc(v.get("email")) %>" data-conta>
          <% if (errori.containsKey("email")) { %><p class="errore"><%= esc(errori.get("email")) %></p><% } %>
        </div>

        <div class="campo <%= errori.containsKey("telefono") ? "campo--ko" : "" %>">
          <label for="telefono">Telefono</label>
          <input type="tel" id="telefono" name="telefono" maxlength="25" autocomplete="tel"
                 placeholder="+39 333 1234567" value="<%= esc(v.get("telefono")) %>" data-conta>
          <p class="aiuto">Ti chiamiamo solo per fissare l'appuntamento.</p>
          <% if (errori.containsKey("telefono")) { %><p class="errore"><%= esc(errori.get("telefono")) %></p><% } %>
        </div>
      </div>
    </fieldset>

    <fieldset>
      <legend>Cosa vuoi provare</legend>

      <div class="riga">
        <div class="campo <%= errori.containsKey("modello") ? "campo--ko" : "" %>">
          <label for="modello">Modello</label>
          <select id="modello" name="modello" data-conta>
            <option value="">Scegli un modello</option>
            <% for (String m : MODELLI) { %>
              <option value="<%= esc(m) %>" <%= m.equals(v.get("modello")) ? "selected" : "" %>><%= esc(m) %></option>
            <% } %>
          </select>
          <% if (errori.containsKey("modello")) { %><p class="errore"><%= esc(errori.get("modello")) %></p><% } %>
        </div>

        <div class="campo <%= errori.containsKey("showroom") ? "campo--ko" : "" %>">
          <label for="showroom">Showroom</label>
          <select id="showroom" name="showroom" data-conta>
            <option value="">Scegli uno showroom</option>
            <% for (String s : SHOWROOM) { %>
              <option value="<%= esc(s) %>" <%= s.equals(v.get("showroom")) ? "selected" : "" %>><%= esc(s) %></option>
            <% } %>
          </select>
          <% if (errori.containsKey("showroom")) { %><p class="errore"><%= esc(errori.get("showroom")) %></p><% } %>
        </div>
      </div>
    </fieldset>

    <fieldset>
      <legend>Consensi</legend>

      <div class="consenso <%= errori.containsKey("privacy") ? "consenso--ko" : "" %>">
        <input type="checkbox" id="privacy" name="privacy" value="SI"
               <%= "SI".equals(v.get("privacy")) ? "checked" : "" %> data-conta>
        <label for="privacy">
          Ho letto l'informativa privacy e acconsento al trattamento dei miei dati per gestire
          la prenotazione del test drive. <span class="obbligo">Obbligatorio</span>
        </label>
      </div>
      <% if (errori.containsKey("privacy")) { %><p class="errore errore--consenso"><%= esc(errori.get("privacy")) %></p><% } %>

      <div class="consenso">
        <input type="checkbox" id="marketing" name="marketing" value="SI"
               <%= "SI".equals(v.get("marketing")) ? "checked" : "" %>>
        <label for="marketing">
          Voglio ricevere novita' sui modelli Volteria e inviti agli eventi.
          <span class="facolta">Facoltativo</span>
        </label>
      </div>

      <div class="consenso">
        <input type="checkbox" id="profilazione" name="profilazione" value="SI"
               <%= "SI".equals(v.get("profilazione")) ? "checked" : "" %>>
        <label for="profilazione">
          Potete usare i miei dati di navigazione per propormi contenuti piu' pertinenti.
          <span class="facolta">Facoltativo</span>
        </label>
      </div>
    </fieldset>

    <!-- Campo trappola per i bot: un utente non lo vede, uno script lo compila. -->
    <div class="trappola" aria-hidden="true">
      <label for="azienda">Non compilare</label>
      <input type="text" id="azienda" name="azienda" tabindex="-1" autocomplete="off">
    </div>

    <div class="azioni">
      <button type="submit" class="bottone">Invia la richiesta</button>
      <p class="nota">Riceverai una e-mail di riepilogo con il codice prenotazione.</p>
    </div>
  </form>

</main>

<footer class="pieduzzo">
  <span>Volteria S.p.A. &mdash; marchio di fantasia usato a scopo dimostrativo</span>
  <span class="mono">JSP + Apache Tomcat</span>
</footer>

<script src="js/strumento.js"></script>
</body>
</html>
