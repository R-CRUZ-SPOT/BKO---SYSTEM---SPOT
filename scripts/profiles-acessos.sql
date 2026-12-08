-- Controle de acessos: quantidade de acessos e último acesso por usuário.
-- Rode no SQL Editor do Supabase.

ALTER TABLE public.profiles
  ADD COLUMN IF NOT EXISTS access_count INTEGER NOT NULL DEFAULT 0,
  ADD COLUMN IF NOT EXISTS last_access_at TIMESTAMP WITH TIME ZONE,
  ADD COLUMN IF NOT EXISTS access_count_month INTEGER NOT NULL DEFAULT 0,
  ADD COLUMN IF NOT EXISTS access_month DATE; -- 1º dia do mês a que access_count_month se refere

-- Função chamada pelo próprio usuário ao iniciar sessão.
-- SECURITY DEFINER porque a RLS de profiles só permite UPDATE por ADMIN.
CREATE OR REPLACE FUNCTION public.registrar_acesso()
RETURNS VOID AS $$
DECLARE
  mes_atual DATE := date_trunc('month', NOW() AT TIME ZONE 'America/Sao_Paulo')::date;
BEGIN
  UPDATE public.profiles
     SET access_count = COALESCE(access_count, 0) + 1,
         -- vira o mês: reinicia o contador mensal
         access_count_month = CASE WHEN access_month = mes_atual THEN access_count_month + 1 ELSE 1 END,
         access_month = mes_atual,
         last_access_at = NOW()
   WHERE id = auth.uid();
END;
$$ LANGUAGE plpgsql SECURITY DEFINER SET search_path = public;

REVOKE ALL ON FUNCTION public.registrar_acesso() FROM PUBLIC;
GRANT EXECUTE ON FUNCTION public.registrar_acesso() TO authenticated;
