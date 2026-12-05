WITH tb_join AS (

  SELECT DISTINCT
         t2.idVendedor,
         t3.*

  FROM pedido AS t1

  LEFT JOIN item_pedido AS t2
  ON t1.idPedido = t2.idPedido

  LEFT JOIN produto as t3
  ON t2.idProduto = t3.idProduto

  WHERE t1.dtPedido < '{date}'
  AND t1.dtPedido >= DATE('{date}', '-6 months')
  AND t2.idVendedor IS NOT NULL

),

tb_summary as (

  SELECT idVendedor,
         avg(coalesce(nrFotos,0)) as avgFotos,
         avg(vlComprimentoCm * vlAlturaCm * vlLarguraCm) as avgVolumeProduto,
         min(vlComprimentoCm * vlAlturaCm * vlLarguraCm) as minVolumeProduto,
         max(vlComprimentoCm * vlAlturaCm * vlLarguraCm) as maxVolumeProduto,
         
        1.0 * count(distinct case when descCategoria = 'cama_mesa_banho' then idProduto end) / count(distinct idProduto) as pctCategoriacama_mesa_banho,
        1.0 * count(distinct case when descCategoria = 'beleza_saude' then idProduto end) / count(distinct idProduto) as pctCategoriabeleza_saude,
        1.0 * count(distinct case when descCategoria = 'esporte_lazer' then idProduto end) / count(distinct idProduto) as pctCategoriaesporte_lazer,
        1.0 * count(distinct case when descCategoria = 'informatica_acessorios' then idProduto end) / count(distinct idProduto) as pctCategoriainformatica_acessorios,
        1.0 * count(distinct case when descCategoria = 'moveis_decoracao' then idProduto end) / count(distinct idProduto) as pctCategoriamoveis_decoracao,
        1.0 * count(distinct case when descCategoria = 'utilidades_domesticas' then idProduto end) / count(distinct idProduto) as pctCategoriautilidades_domesticas,
        1.0 * count(distinct case when descCategoria = 'relogios_presentes' then idProduto end) / count(distinct idProduto) as pctCategoriarelogios_presentes,
        1.0 * count(distinct case when descCategoria = 'telefonia' then idProduto end) / count(distinct idProduto) as pctCategoriatelefonia,
        1.0 * count(distinct case when descCategoria = 'automotivo' then idProduto end) / count(distinct idProduto) as pctCategoriaautomotivo,
        1.0 * count(distinct case when descCategoria = 'brinquedos' then idProduto end) / count(distinct idProduto) as pctCategoriabrinquedos,
        1.0 * count(distinct case when descCategoria = 'cool_stuff' then idProduto end) / count(distinct idProduto) as pctCategoriacool_stuff,
        1.0 * count(distinct case when descCategoria = 'ferramentas_jardim' then idProduto end) / count(distinct idProduto) as pctCategoriaferramentas_jardim,
        1.0 * count(distinct case when descCategoria = 'perfumaria' then idProduto end) / count(distinct idProduto) as pctCategoriaperfumaria,
        1.0 * count(distinct case when descCategoria = 'bebes' then idProduto end) / count(distinct idProduto) as pctCategoriabebes,
        1.0 * count(distinct case when descCategoria = 'eletronicos' then idProduto end) / count(distinct idProduto) as pctCategoriaeletronicos

  FROM tb_join

  GROUP BY idVendedor

)

SELECT '{date}' AS dtReferencia,
       DATE('now') as dtIngestion,
       *

FROM tb_summary