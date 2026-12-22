-- Ajuda de Custo: novo tipo de ocorrência "folga"
-- Execute no SQL Editor do Supabase DEPOIS de publicar a versão do sistema que conhece o tipo "folga"
-- (a versão anterior pagaria esses dias). Pode ser rodado mais de uma vez.

BEGIN;

ALTER TABLE public.ajuda_custo_ocorrencias DROP CONSTRAINT IF EXISTS ajuda_custo_ocorrencias_tipo_check;
ALTER TABLE public.ajuda_custo_ocorrencias
  ADD CONSTRAINT ajuda_custo_ocorrencias_tipo_check
  CHECK (tipo IN ('ferias', 'atestado', 'falta', 'feriado_local', 'folga', 'desligamento'));

-- Folgas de Natal e Ano Novo que foram lançadas como "Feriado local"
UPDATE public.ajuda_custo_ocorrencias
   SET tipo = 'folga'
 WHERE tipo = 'feriado_local'
   AND observacao ILIKE 'folga%'
   AND (observacao ILIKE '%natal%' OR observacao ILIKE '%ano novo%');

COMMIT;

-- Conferência
SELECT observacao, data_inicio, data_fim, count(*)
  FROM public.ajuda_custo_ocorrencias
 WHERE tipo = 'folga'
 GROUP BY observacao, data_inicio, data_fim
 ORDER BY data_inicio;
