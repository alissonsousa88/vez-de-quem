-- =============================================================
--  VEZ DE QUEM? — banco de dados no Supabase
--  Cole TUDO isto no SQL Editor do Supabase e clique em "Run".
-- =============================================================

-- 1) Tabela: cada casa é uma linha, com todos os dados num campo JSON
create table if not exists public.casas (
  id text primary key check (char_length(id) >= 12),
  dados jsonb not null default '{}'::jsonb,
  atualizado timestamptz not null default now()
);

-- 2) Tranca a tabela: ninguém lê nem grava direto nela.
--    O app só acessa pelas duas funções abaixo, sempre com o código da casa.
alter table public.casas enable row level security;

-- 3) Junta os dados novos com os antigos sem apagar o resto
create or replace function public.jsonb_deep_merge(a jsonb, b jsonb)
returns jsonb language plpgsql immutable as $$
declare
  r jsonb;
  k text;
begin
  if a is null or jsonb_typeof(a) <> 'object' or jsonb_typeof(b) <> 'object' then
    return b;
  end if;
  r := a;
  for k in select jsonb_object_keys(b) loop
    r := jsonb_set(r, array[k], public.jsonb_deep_merge(a -> k, b -> k));
  end loop;
  return r;
end $$;

-- 4) Ler os dados de uma casa (precisa saber o código)
create or replace function public.pegar_casa(codigo text)
returns jsonb language sql stable security definer set search_path = public as $$
  select dados from public.casas where id = codigo;
$$;

-- 5) Salvar alterações de uma casa (cria na primeira vez)
create or replace function public.salvar_casa(codigo text, patch jsonb)
returns jsonb language plpgsql security definer set search_path = public as $$
declare
  novo jsonb;
begin
  if char_length(codigo) < 12 then
    raise exception 'O código da casa precisa ter pelo menos 12 caracteres';
  end if;
  insert into public.casas as c (id, dados) values (codigo, patch)
  on conflict (id) do update
    set dados = public.jsonb_deep_merge(c.dados, excluded.dados),
        atualizado = now()
  returning dados into novo;
  return novo;
end $$;

-- 6) Libera só as duas funções para o app
revoke all on function public.pegar_casa(text) from public;
revoke all on function public.salvar_casa(text, jsonb) from public;
grant execute on function public.pegar_casa(text) to anon, authenticated;
grant execute on function public.salvar_casa(text, jsonb) to anon, authenticated;
