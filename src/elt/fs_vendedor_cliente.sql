WITH tb_join AS (

  SELECT DISTINCT
         t1.idPedido,
         t1.idCliente,
         t2.idVendedor,
         t3.descUF

  FROM pedido AS  t1

  LEFT JOIN item_pedido as t2
  ON t1.idPedido = t2.idPedido

  LEFT JOIN cliente as t3
  ON t1.idCliente = t3.idCliente

  WHERE dtPedido < '{date}'
  AND dtPedido >= DATE('{date}', '-6 months')
  AND idVendedor IS NOT NULL

),

tb_group AS (

  SELECT
    idVendedor,

    count(distinct descUF) as qtdeUFsPedidos,

    1.0 * count(distinct case when descUF = 'AC' then idPedido end) / count(distinct idPedido) as pctPedidoAC,
    1.0 * count(distinct case when descUF = 'AL' then idPedido end) / count(distinct idPedido) as pctPedidoAL,
    1.0 * count(distinct case when descUF = 'AM' then idPedido end) / count(distinct idPedido) as pctPedidoAM,
    1.0 * count(distinct case when descUF = 'AP' then idPedido end) / count(distinct idPedido) as pctPedidoAP,
    1.0 * count(distinct case when descUF = 'BA' then idPedido end) / count(distinct idPedido) as pctPedidoBA,
    1.0 * count(distinct case when descUF = 'CE' then idPedido end) / count(distinct idPedido) as pctPedidoCE,
    1.0 * count(distinct case when descUF = 'DF' then idPedido end) / count(distinct idPedido) as pctPedidoDF,
    1.0 * count(distinct case when descUF = 'ES' then idPedido end) / count(distinct idPedido) as pctPedidoES,
    1.0 * count(distinct case when descUF = 'GO' then idPedido end) / count(distinct idPedido) as pctPedidoGO,
    1.0 * count(distinct case when descUF = 'MA' then idPedido end) / count(distinct idPedido) as pctPedidoMA,
    1.0 * count(distinct case when descUF = 'MG' then idPedido end) / count(distinct idPedido) as pctPedidoMG,
    1.0 * count(distinct case when descUF = 'MS' then idPedido end) / count(distinct idPedido) as pctPedidoMS,
    1.0 * count(distinct case when descUF = 'MT' then idPedido end) / count(distinct idPedido) as pctPedidoMT,
    1.0 * count(distinct case when descUF = 'PA' then idPedido end) / count(distinct idPedido) as pctPedidoPA,
    1.0 * count(distinct case when descUF = 'PB' then idPedido end) / count(distinct idPedido) as pctPedidoPB,
    1.0 * count(distinct case when descUF = 'PE' then idPedido end) / count(distinct idPedido) as pctPedidoPE,
    1.0 * count(distinct case when descUF = 'PI' then idPedido end) / count(distinct idPedido) as pctPedidoPI,
    1.0 * count(distinct case when descUF = 'PR' then idPedido end) / count(distinct idPedido) as pctPedidoPR,
    1.0 * count(distinct case when descUF = 'RJ' then idPedido end) / count(distinct idPedido) as pctPedidoRJ,
    1.0 * count(distinct case when descUF = 'RN' then idPedido end) / count(distinct idPedido) as pctPedidoRN,
    1.0 * count(distinct case when descUF = 'RO' then idPedido end) / count(distinct idPedido) as pctPedidoRO,
    1.0 * count(distinct case when descUF = 'RR' then idPedido end) / count(distinct idPedido) as pctPedidoRR,
    1.0 * count(distinct case when descUF = 'RS' then idPedido end) / count(distinct idPedido) as pctPedidoRS,
    1.0 * count(distinct case when descUF = 'SC' then idPedido end) / count(distinct idPedido) as pctPedidoSC,
    1.0 * count(distinct case when descUF = 'SE' then idPedido end) / count(distinct idPedido) as pctPedidoSE,
    1.0 * count(distinct case when descUF = 'SP' then idPedido end) / count(distinct idPedido) as pctPedidoSP,
    1.0 * count(distinct case when descUF = 'TO' then idPedido end) / count(distinct idPedido) as pctPedidoTO

  FROM tb_join

  GROUP BY idVendedor

)

SELECT 
    '{date}' AS dtReferencia,
    DATE('now') AS dtIngestion,
    *

FROM tb_group