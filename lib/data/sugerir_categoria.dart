/// Palabras que delatan la categoría de un comercio.
/// El orden importa: se mira de arriba abajo y gana la primera que encaje
/// (por eso "amazon prime" va antes que "amazon").
const _palabrasPorCategoria = {
  'suscripciones': ['netflix', 'spotify', 'hbo', 'disney', 'amazon prime', 'youtube', 'icloud'],
  'comida': ['mercadona', 'lidl', 'carrefour', 'aldi', 'eroski', 'alcampo', 'consum', 'supermercado',
      'restaurante', 'cafeter', 'burger', 'mcdonald', 'telepizza', 'glovo', 'just eat', 'panader'],
  'transporte': ['repsol', 'cepsa', 'galp', 'shell', 'gasolinera', 'renfe', 'metro', 'emt',
      'uber', 'cabify', 'bolt', 'taxi', 'parking'],
  'salud': ['farmacia', 'clinica', 'clínica', 'dentista', 'optica', 'óptica'],
  'ocio': ['cine', 'yelmo', 'cinesa', 'teatro', 'concierto', 'steam', 'playstation'],
  'casa': ['ikea', 'leroy', 'iberdrola', 'endesa', 'naturgy', 'alquiler'],
  'compras': ['zara', 'primark', 'decathlon', 'mediamarkt', 'fnac', 'corte ingl', 'amazon'],
};

/// Devuelve el id de la categoría que parece corresponder al comercio,
/// o null si no lo sabe.
String? sugerirCategoria(String comercio) {
  final texto = comercio.toLowerCase().trim();
  if (texto.length < 3) return null;

  for (final entrada in _palabrasPorCategoria.entries) {
    for (final palabra in entrada.value) {
      if (texto.contains(palabra)) return entrada.key;
    }
  }
  return null;
}
