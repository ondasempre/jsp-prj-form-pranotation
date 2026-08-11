/* Indicatore di completamento: conta i campi obbligatori compilati
   e muove lancetta e barra. Nessuna libreria, nessuna validazione qui:
   quella vera sta nel JSP lato server. */
(function () {
  var campi    = document.querySelectorAll('[data-conta]');
  var carica   = document.getElementById('carica');
  var lancetta = document.getElementById('lancetta');
  var lettura  = document.getElementById('lettura');
  if (!campi.length || !carica) return;

  function compilato(el) {
    if (el.type === 'checkbox') return el.checked;
    return el.value.trim() !== '';
  }

  function aggiorna() {
    var fatti = 0;
    for (var i = 0; i < campi.length; i++) if (compilato(campi[i])) fatti++;
    var perc = Math.round((fatti / campi.length) * 100);
    carica.style.width = perc + '%';
    lancetta.style.left = perc + '%';
    lettura.textContent = fatti + ' / ' + campi.length;
  }

  for (var i = 0; i < campi.length; i++) {
    campi[i].addEventListener('input', aggiorna);
    campi[i].addEventListener('change', aggiorna);
  }
  aggiorna(); // stato iniziale (utile quando il form torna precompilato dopo un errore)
})();
