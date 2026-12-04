// Preencher com os dados do projeto Supabase (Project Settings > API).
// A chave "anon public" pode ficar no site: o banco só aceita gravação de fiscal logado.
window.CONFIG = {
  SUPABASE_URL: 'https://inwdaucnutdurerujzlh.supabase.co',
  SUPABASE_ANON_KEY: 'sb_publishable_oeeKd_DiM47rKNlc2GdUEg_ALr2b6bB',
  // tipo: 'Loteamento' ou 'Condomínio'. lotes/quadras/vias aparecem na página inicial.
  LOTEAMENTOS: [
    { id: 'nova-petrolina', nome: 'Nova Petrolina', tipo: 'Loteamento', local: 'Petrolina-PE', lotes: 9790, quadras: 174, vias: 115, dados: 'data/nova-petrolina.json',
      forma: 'M12.8 15.1 L11.3 5.2 L47.4 4.8 L47.5 8.9 L51.7 8.9 L53.7 4.6 L88.7 4.0 L88.5 7.5 L85.9 7.7 L85.9 9.3 L81.3 9.5 L80.9 7.8 L77.7 7.8 L77.5 10.7 L35.3 11.0 L46.9 39.9 L51.1 53.7 L47.7 54.4 L47.5 62.3 L52.3 62.6 L54.8 96.0 L39.8 95.6 L38.5 93.6 L38.0 95.6 L29.0 95.2 L19.5 50.3 L29.3 50.5 L29.3 48.7 L19.1 48.4 L15.8 31.9 L25.6 32.0 L25.6 30.3 L15.5 29.9 L13.0 16.8 L22.8 17.0 L23.0 15.0 L12.8 15.1Z' },
    { id: 'massangano', nome: 'Residencial Massangano', tipo: 'Loteamento', local: 'Massangano, Petrolina-PE', lotes: 2385, quadras: 95, vias: 102, dados: 'data/massangano.json',
      forma: 'M34.6 34.2 L35.3 30.5 L38.8 29.1 L40.3 32.2 L44.3 30.4 L36.2 26.0 L36.1 24.0 L43.1 10.7 L39.3 8.5 L41.1 4.0 L45.0 5.7 L46.1 4.4 L49.5 6.1 L48.2 9.3 L53.9 12.2 L51.7 16.5 L49.7 15.9 L46.0 23.3 L45.4 24.9 L47.1 25.9 L45.3 29.9 L51.9 47.4 L52.1 49.3 L50.5 50.1 L51.0 51.6 L54.1 59.3 L56.0 58.8 L57.1 60.4 L61.4 71.1 L61.7 73.0 L57.4 74.9 L65.4 95.1 L62.9 96.0 L56.5 80.9 L53.6 81.7 L52.0 78.6 L46.4 64.7 L46.1 62.9 L47.7 62.0 L47.2 60.5 L44.1 52.9 L42.2 53.3 L41.2 51.8 L34.6 34.2Z' },
    { id: 'colinas-das-mangueiras', nome: 'Colinas das Mangueiras', tipo: 'Condomínio', local: 'Petrolina-PE', lotes: 366, quadras: 10, vias: 17, dados: 'data/colinas-das-mangueiras.json',
      forma: 'M4.4 48.7 L24.9 12.5 L96.0 51.3 L92.3 58.2 L88.3 58.0 L75.8 81.1 L71.9 80.6 L67.2 87.5 L4.0 53.4 L4.4 48.7Z' },
    { id: 'monte-carlo', nome: 'Monte Carlo', tipo: 'Condomínio', local: 'Petrolina-PE', lotes: 527, quadras: 25, vias: 18, dados: 'data/monte-carlo.json',
      forma: 'M46.7 96.0 L14.1 23.0 L55.4 4.0 L85.9 74.4 L75.7 79.4 L75.6 82.4 L65.7 87.2 L62.3 81.2 L59.7 80.9 L58.4 83.2 L60.9 89.4 L46.7 96.0Z' }
  ]
};
