// ===============================================================
//  CONFIGURAÇÃO DO VEZ DE QUEM?
//  1) url e chave: no Supabase, botão "Connect" no topo do projeto
//     (ou Project Settings > API Keys). Use a chave "publishable"
//     ou "anon public". NUNCA use a "secret" / "service_role".
//  2) casa: um código só de vocês, sem espaço, mínimo 12 letras.
//     Quem tiver esse código no site vê os mesmos dados.
// ===============================================================
window.VEZ_CONFIG = {
  casa: "joao-anna-troque-este-codigo",
  supabase: {
    url: "https://nltuefbwjpwlnkssucmm.supabase.co",    // ex.: https://abcdefghij.supabase.co
    chave: "sb_publishable_QOi3pF4V5cQj0cxOFpWjcQ_NPOta-Jg"   // ex.: sb_publishable_... ou eyJhbGciOi...
  }
};
