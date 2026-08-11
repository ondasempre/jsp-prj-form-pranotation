<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" isErrorPage="true" %>
<%@ include file="/WEB-INF/jspf/comune.jspf" %>
<%
    Object codice = request.getAttribute("jakarta.servlet.error.status_code");
    if (codice == null) codice = request.getAttribute("javax.servlet.error.status_code"); // Tomcat 9
    String stato = (codice == null) ? "Errore" : codice.toString();
%>
<!DOCTYPE html>
<html lang="it">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>Volteria &middot; Pagina non disponibile</title>
<link rel="preconnect" href="https://fonts.googleapis.com">
<link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
<link href="https://fonts.googleapis.com/css2?family=Archivo:wght@500;700;800&family=IBM+Plex+Mono:wght@400;500;600&family=IBM+Plex+Sans:wght@400;500;600&display=swap" rel="stylesheet">
<link rel="stylesheet" href="<%= request.getContextPath() %>/css/style.css">
</head>
<body>

<header class="topbar">
  <a class="marchio" href="<%= request.getContextPath() %>/index.jsp">
    <span class="marchio-nome">VOLTERIA</span>
    <span class="marchio-claim">Elettriche dal 2019</span>
  </a>
</header>

<main class="foglio">
  <section class="intro">
    <p class="occhiello">Errore <%= esc(stato) %></p>
    <h1>Questa strada<br>non porta da nessuna parte.</h1>
    <p class="sommario">
      La pagina richiesta non esiste o si e' interrotta durante l'elaborazione.
      Torna al form e riprova; se l'errore si ripete, guarda i log in
      <span class="mono">&lt;TOMCAT&gt;/logs/catalina.out</span>.
    </p>
  </section>

  <div class="azioni">
    <a class="bottone" href="<%= request.getContextPath() %>/index.jsp">Torna al form</a>
  </div>
</main>

</body>
</html>
