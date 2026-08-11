<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" trimDirectiveWhitespaces="true" %>
<%@ include file="/WEB-INF/jspf/comune.jspf" %>
<%
    // ---------------------------------------------------------------
    // Questa pagina non produce HTML: riceve il POST, valida, salva
    // e rimanda a una GET (pattern POST-Redirect-GET).
    // ---------------------------------------------------------------

    if (!"POST".equalsIgnoreCase(request.getMethod())) {
        response.sendRedirect("index.jsp");
        return;
    }

    request.setCharacterEncoding("UTF-8");

    // 1) Lettura dei parametri
    String nome        = nz(request.getParameter("nome"));
    String cognome     = nz(request.getParameter("cognome"));
    String email       = nz(request.getParameter("email"));
    String telefono    = nz(request.getParameter("telefono"));
    String modello     = nz(request.getParameter("modello"));
    String showroom    = nz(request.getParameter("showroom"));
    String privacy     = request.getParameter("privacy")      != null ? "SI" : "NO";
    String marketing   = request.getParameter("marketing")    != null ? "SI" : "NO";
    String profilazione= request.getParameter("profilazione") != null ? "SI" : "NO";
    String trappola    = nz(request.getParameter("azienda"));

    // Un bot ha compilato il campo nascosto: scarto la richiesta senza salvare.
    if (!trappola.isEmpty()) {
        response.sendRedirect("index.jsp");
        return;
    }

    // 2) Validazione lato server (quella del browser si aggira in 10 secondi)
    Map<String, String> errori = new LinkedHashMap<String, String>();

    if (nome.length() < 2 || nome.length() > 60) {
        errori.put("nome", "Inserisci il nome, almeno 2 caratteri.");
    } else if (!nome.matches("[\\p{L}][\\p{L} '\\-\\.]*")) {
        errori.put("nome", "Il nome puo' contenere solo lettere, spazi e apostrofi.");
    }

    if (cognome.length() < 2 || cognome.length() > 60) {
        errori.put("cognome", "Inserisci il cognome, almeno 2 caratteri.");
    } else if (!cognome.matches("[\\p{L}][\\p{L} '\\-\\.]*")) {
        errori.put("cognome", "Il cognome puo' contenere solo lettere, spazi e apostrofi.");
    }

    if (email.isEmpty()) {
        errori.put("email", "Serve un indirizzo e-mail per il riepilogo.");
    } else if (!email.matches("[^@\\s]+@[^@\\s.]+(\\.[^@\\s.]+)+")) {
        errori.put("email", "Formato non valido. Esempio: nome@dominio.it");
    }

    String telPulito = telefono.replaceAll("[\\s./()-]", "");
    if (telefono.isEmpty()) {
        errori.put("telefono", "Serve un numero per fissare l'appuntamento.");
    } else if (!telPulito.matches("\\+?[0-9]{8,15}")) {
        errori.put("telefono", "Da 8 a 15 cifre, eventualmente con il prefisso +39.");
    }

    if (!contiene(MODELLI, modello))   errori.put("modello",  "Scegli il modello da provare.");
    if (!contiene(SHOWROOM, showroom)) errori.put("showroom", "Scegli lo showroom piu' comodo.");
    if (!"SI".equals(privacy))         errori.put("privacy",  "Senza questo consenso non possiamo gestire la prenotazione.");

    // 3) Controllo anti-duplicato: stessa e-mail, stesso modello
    if (errori.isEmpty()) {
        for (Map<String, String> r : leggiTutte()) {
            if (email.equalsIgnoreCase(r.get("email")) && modello.equals(r.get("modello"))) {
                errori.put("email", "Risulta gia' una prenotazione per questa e-mail su " + modello + ".");
                break;
            }
        }
    }

    // 4) Se ci sono errori torno al form conservando quanto digitato
    if (!errori.isEmpty()) {
        Map<String, String> valori = new LinkedHashMap<String, String>();
        valori.put("nome", nome);
        valori.put("cognome", cognome);
        valori.put("email", email);
        valori.put("telefono", telefono);
        valori.put("modello", modello);
        valori.put("showroom", showroom);
        valori.put("privacy", privacy);
        valori.put("marketing", marketing);
        valori.put("profilazione", profilazione);

        session.setAttribute("errori", errori);
        session.setAttribute("valori", valori);
        response.sendRedirect("index.jsp");
        return;
    }

    // 5) Costruzione del record
    LocalDateTime adesso = LocalDateTime.now();
    String suffisso = Long.toString(Math.abs(new Random().nextLong()) % 1679616L, 36).toUpperCase();
    while (suffisso.length() < 4) suffisso = "0" + suffisso;
    String codice = "VLT-" + adesso.format(DateTimeFormatter.ofPattern("yyyyMMdd")) + "-" + suffisso;

    Map<String, String> rec = new LinkedHashMap<String, String>();
    rec.put("codice",       codice);
    rec.put("dataOra",      adesso.format(DateTimeFormatter.ofPattern("dd/MM/yyyy HH:mm:ss")));
    rec.put("nome",         nome);
    rec.put("cognome",      cognome);
    rec.put("email",        email);
    rec.put("telefono",     telPulito);
    rec.put("modello",      modello);
    rec.put("showroom",     showroom);
    rec.put("privacy",      privacy);
    rec.put("marketing",    marketing);
    rec.put("profilazione", profilazione);

    // 6) Scrittura. Il lock evita che due richieste simultanee mescolino le righe.
    synchronized (application) {
        salvaRiga(rec);
    }

    // 7) Passo il riepilogo alla pagina di conferma e reindirizzo
    session.setAttribute("ultima", rec);
    response.sendRedirect("conferma.jsp");
%>
