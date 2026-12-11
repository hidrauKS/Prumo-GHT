/* Configuração do Prumo GHT.
 *
 * Sem preencher nada, o app funciona em MODO LOCAL (demonstração): as auditorias
 * ficam salvas só no navegador de quem enviou e a área Gestão usa a senha de teste.
 *
 * Para centralizar os dados, preencha os dois campos com os valores do seu
 * projeto no Supabase (Project Settings > API):
 *   SUPABASE_URL  -> "Project URL"            ex.: https://abcdefgh.supabase.co
 *   SUPABASE_KEY  -> chave "anon" ou "publishable" (pública)
 *
 * NUNCA coloque aqui a chave "service_role" ou "secret". Este arquivo é público
 * para quem abrir o site.
 */
window.PRUMO_CONFIG = {
  SUPABASE_URL: "https://nxlhjgdwebyxlnfwnnqd.supabase.co",
  SUPABASE_KEY: "sb_publishable_JBvg2vRkPtO18XuEJNO0Lw_9_DKfVvY",
  // Senha de teste da área Gestão, usada SÓ no modo local (demonstração).
  PIN_DEMO: "prumo"
};
