CREATE OR REPLACE FUNCTION public.mensalidades_baixar_lote(
  p_itens jsonb,
  p_data date,
  p_forma text,
  p_banco text,
  p_conta uuid
) RETURNS integer
LANGUAGE plpgsql
SET search_path TO 'public'
AS $$
DECLARE
  item jsonb;
  qtd integer := 0;
BEGIN
  IF NOT public.has_owner_access() THEN
    RAISE EXCEPTION 'Acesso não autorizado.';
  END IF;
  IF p_itens IS NULL OR jsonb_typeof(p_itens) <> 'array' OR jsonb_array_length(p_itens) < 2 THEN
    RAISE EXCEPTION 'Selecione pelo menos duas parcelas em aberto para baixa em lote.';
  END IF;
  IF jsonb_array_length(p_itens) > 60 THEN
    RAISE EXCEPTION 'Limite de 60 parcelas por baixa em lote.';
  END IF;
  FOR item IN SELECT * FROM jsonb_array_elements(p_itens) LOOP
    PERFORM public.mensalidade_baixar(
      (item->>'id')::uuid,
      p_data,
      (item->>'valor')::numeric,
      p_forma,
      p_banco,
      p_conta
    );
    qtd := qtd + 1;
  END LOOP;
  RETURN qtd;
END;
$$;

REVOKE ALL ON FUNCTION public.mensalidades_baixar_lote(jsonb, date, text, text, uuid) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.mensalidades_baixar_lote(jsonb, date, text, text, uuid) TO authenticated;