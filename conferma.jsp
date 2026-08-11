<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ include file="/WEB-INF/jspf/comune.jspf" %>
<%
    Map<String, String> r = (Map<String, String>) session.getAttribute("ultima");
    if (r == null) { // pagina aperta direttamente, senza aver inviato nulla
        response.sendRedirect("index.jsp");
        return;
    }
%>
<!DOCTYPE html>
<html lang="it">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>Volteria &middot; Richiesta registrata</title>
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
    <p class="occhiello">Richiesta registrata</p>
    <h1>Ci sentiamo<br>entro un giorno.</h1>
    <p class="sommario">
      Abbiamo mandato il riepilogo a <strong><%= esc(r.get("email")) %></strong>.
      Conserva il codice: serve allo showroom per ritrovare la tua richiesta.
    </p>
  </section>

  <div class="targa">
    <span class="targa-etichetta">Codice prenotazione</span>
    <span class="targa-codice"><%= esc(r.get("codice")) %></span>
  </div>

  <section class="scheda">
    <h2>Riepilogo</h2>
    <dl class="dettagli">
      <dt>Intestatario</dt> <dd><%= esc(r.get("nome")) %> <%= esc(r.get("cognome")) %></dd>
      <dt>E-mail</dt>       <dd><%= esc(r.get("email")) %></dd>
      <dt>Telefono</dt>     <dd><%= esc(r.get("telefono")) %></dd>
      <dt>Modello</dt>      <dd><%= esc(r.get("modello")) %></dd>
      <dt>Showroom</dt>     <dd><%= esc(r.get("showroom")) %></dd>
      <dt>Ricevuta il</dt>  <dd><%= esc(r.get("dataOra")) %></dd>
    </dl>

    <h2>Consensi registrati</h2>
    <ul class="consensi-esito">
      <li class="<%= "SI".equals(r.get("privacy")) ? "si" : "no" %>">Trattamento dati per la prenotazione</li>
      <li class="<%= "SI".equals(r.get("marketing")) ? "si" : "no" %>">Comunicazioni commerciali</li>
      <li class="<%= "SI".equals(r.get("profilazione")) ? "si" : "no" %>">Profilazione</li>
    </ul>
  </section>

  <div class="azioni">
    <a class="bottone" href="index.jsp">Registra un'altra richiesta</a>
    <p class="nota">Il record e' stato scritto nel file <span class="mono"><%= esc(fileDati().toString()) %></span></p>
  </div>

</main>

<footer class="pieduzzo">
  <span>Volteria S.p.A. &mdash; marchio di fantasia usato a scopo dimostrativo</span>
  <span class="mono">JSP + Apache Tomcat</span>
</footer>

</body>
</html>
