/// Límite seguro para un `Timer` en la web.
///
/// En el navegador, `Timer` usa `setTimeout`, que guarda el retraso en un
/// entero de 32 bits: con más de 2^31-1 ms (unos 24,8 días) se desborda y el
/// temporizador salta **al momento**. Por eso los recordatorios lejanos se
/// programan en tramos de, como mucho, este tiempo.
const Duration maxWebTimerDelay = Duration(days: 20);

/// Cuánto esperar en el siguiente tramo para llegar a [remaining].
///
/// Devuelve [remaining] si cabe en un solo `Timer`, o [maxWebTimerDelay] si
/// hay que encadenar otro tramo después.
Duration nextWebTimerStep(Duration remaining) {
  return remaining > maxWebTimerDelay ? maxWebTimerDelay : remaining;
}
