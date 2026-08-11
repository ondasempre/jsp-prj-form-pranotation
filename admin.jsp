<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ include file="/WEB-INF/jspf/comune.jspf" %>
<%
    List<Map<String, String>> righe = leggiTutte();
    int optIn = 0;
    for (Map<String, String> r : righe) if ("SI".equals(r.get("marketing"))) optIn++;
%>
<!DOCTYPE html>
<html lang="it">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>Volteria &middot; Prenotazioni ricevute</title>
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
    <a href="index.jsp">Nuova prenotazione</a>
  </nav>
</header>

<main class="foglio foglio--largo">

  <section class="intro">
    <p class="occhiello">Area interna</p>
    <h1>Prenotazioni<br>ricevute.</h1>
  </section>

  <div class="contatori">
    <div class="contatore"><span class="numero"><%= righe.size() %></span><span class="etichetta">richieste totali</span></div>
    <div class="contatore"><span class="numero"><%= optIn %></span><span class="etichetta">consenso marketing</span></div>
    <div class="contatore"><span class="numero"><%= righe.size() - optIn %></span><span class="etichetta">senza marketing</span></div>
  </div>

<% if (righe.isEmpty()) { %>
  <div class="vuoto">
    <p>Non e' ancora arrivata nessuna richiesta.</p>
    <a class="bottone" href="index.jsp">Compila il form di prenotazione</a>
  </div>
<% } else { %>
  <div class="tabella-scorri">
    <table class="tabella">
      <thead>
        <tr>
          <th>Codice</th><th>Ricevuta il</th><th>Nome e cognome</th>
          <th>E-mail</th><th>Telefono</th><th>Modello</th><th>Showroom</th>
          <th>Priv.</th><th>Mkt.</th><th>Prof.</th>
        </tr>
      </thead>
      <tbody>
      <% for (Map<String, String> r : righe) { %>
        <tr>
          <td class="mono"><%= esc(r.get("codice")) %></td>
          <td class="mono"><%= esc(r.get("dataOra")) %></td>
          <td><%= esc(r.get("nome")) %> <%= esc(r.get("cognome")) %></td>
          <td><%= esc(r.get("email")) %></td>
          <td class="mono"><%= esc(r.get("telefono")) %></td>
          <td><%= esc(r.get("modello")) %></td>
          <td><%= esc(r.get("showroom")) %></td>
          <td class="<%= "SI".equals(r.get("privacy"))      ? "si" : "no" %>"><%= esc(r.get("privacy")) %></td>
          <td class="<%= "SI".equals(r.get("marketing"))    ? "si" : "no" %>"><%= esc(r.get("marketing")) %></td>
          <td class="<%= "SI".equals(r.get("profilazione")) ? "si" : "no" %>"><%= esc(r.get("profilazione")) %></td>
        </tr>
      <% } %>
      </tbody>
    </table>
  </div>
<% } %>

  <p class="nota">Archivio: <span class="mono"><%= esc(fileDati().toString()) %></span></p>

</main>

<footer class="pieduzzo">
  <span>Volteria S.p.A. &mdash; marchio di fantasia usato a scopo dimostrativo</span>
  <span class="mono">JSP + Apache Tomcat</span>
</footer>

</body>
</html>
