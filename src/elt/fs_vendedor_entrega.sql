WITH tb_pedido AS (

  SELECT t1.idPedido,
        t2.idVendedor,
        t1.descSituacao,
        t1.dtPedido,
        t1.dtAprovado,
        t1.dtEntregue,
        t1.dtEstimativaEntrega,
        sum(vlFrete) as totalFrente       

  FROM pedido AS t1

  LEFT JOIN item_pedido as t2
  ON t1.idPedido = t2.idPedido

  WHERE dtPedido < '{date}'
  AND dtPedido >= DATE('{date}', '-6 months')
  AND idVendedor IS NOT NULL

  GROUP BY t1.idPedido,
          t2.idVendedor,
          t1.descSituacao,
          t1.dtPedido,
          t1.dtAprovado,
          t1.dtEntregue,
          t1.dtEstimativaEntrega
  )

SELECT

    '{date}' AS dtReferencia,
    DATE('now') AS dtIngestion,
    idVendedor,
    -- Dos pedidos que já deviam ter chegado (prazo vencido, sem cancelados/indisponíveis),
    -- a fração entregue depois do prazo ou ainda não entregue. Sem pedido com prazo vencido: NULL.
    1.0 * COUNT(DISTINCT CASE WHEN date(dtEstimativaEntrega) < '{date}'
                               AND descSituacao NOT IN ('canceled', 'unavailable')
                               AND date(coalesce(dtEntregue, '{date}')) > date(dtEstimativaEntrega)
                              THEN idPedido END)
        / COUNT(DISTINCT CASE WHEN date(dtEstimativaEntrega) < '{date}'
                               AND descSituacao NOT IN ('canceled', 'unavailable')
                              THEN idPedido END) AS pctPedidoAtraso,
    1.0 * count(distinct case when descSituacao = 'canceled' then idPedido end) / count(distinct idPedido) AS pctPedidoCancelado,
    avg(totalFrente) as avgFrete,
    -- percentile(totalFrente, 0.5) as medianFrete,
    max(totalFrente) as maxFrete,
    min(totalFrente) as minFrete,
    avg(julianday(coalesce(dtEntregue, '{date}')) - julianday(dtAprovado)) AS qtdeDiasAprovadoEntrega,
    avg(julianday(coalesce(dtEntregue, '{date}')) - julianday(dtPedido)) AS qtdeDiasPedidoEntrega,
    avg(julianday(dtEstimativaEntrega) - julianday(coalesce(dtEntregue, '{date}'))) AS qtdeDiasEntregaPromessa
      
FROM tb_pedido

GROUP BY 1,2,3