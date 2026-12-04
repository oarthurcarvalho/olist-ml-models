# olist-ml-models

Modelo de churn de vendedores do marketplace da Olist: a cada mês, quais vendedores
ativos devem parar de vender nos próximos 45 dias.

> Rascunho (dez/2026). O README completo entra na semana 4 do plano.

## Dados

O pipeline lê um banco SQLite, `data/olist.db`, que **não está no git** (cerca de 100 MB).

**De onde vem:** os dados são o
[Brazilian E-Commerce Public Dataset by Olist](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce),
do Kaggle.

> **Atenção:** o Kaggle entrega 9 CSVs com nomes em inglês (`olist_orders_dataset`,
> `order_id`...). As queries deste repo leem uma versão em SQLite com tabelas e colunas
> traduzidas (`pedido`, `idPedido`...), que não tem link público. Converter os CSVs
> para esse formato ainda não está automatizado: é o primeiro item da v2. Até lá, o `pytest` aponta as tabelas e colunas que faltarem.

**Onde colocar:** salve o arquivo como `data/olist.db`, na raiz do repo. A pasta `data/`
já existe e está no `.gitignore` (`*.db`), então o banco nunca vai para um commit.

**O que tem dentro:** os dados públicos de e-commerce da Olist (set/2016 a out/2018),
com as tabelas e colunas já em português:

| Tabela | Linhas | Origem no Kaggle |
|---|---|---|
| `pedido` | 99.441 | `olist_orders_dataset` |
| `item_pedido` | 112.650 | `olist_order_items_dataset` |
| `pagamento_pedido` | 103.886 | `olist_order_payments_dataset` |
| `avaliacao_pedido` | 99.249 | `olist_order_reviews_dataset` |
| `cliente` | 99.441 | `olist_customers_dataset` |
| `produto` | 32.951 | `olist_products_dataset` |
| `vendedor` | 3.095 | `olist_sellers_dataset` |
| `geolocalizacao` | 1.000.163 | `olist_geolocation_dataset` |

Para conferir se o banco está certo, rode `pytest`: o teste de contrato confere as
tabelas e colunas que as queries usam e, se o arquivo faltar, diz onde obtê-lo.

**Licença:** os dados são da Olist, publicados no Kaggle como
[Brazilian E-Commerce Public Dataset by Olist](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce),
sob a licença [CC BY-NC-SA 4.0](https://creativecommons.org/licenses/by-nc-sa/4.0/):
uso não comercial, com atribuição e compartilhamento pela mesma licença.

## Como rodar

Precisa de Python 3.12 e do banco em `data/olist.db` (seção acima).

```bash
# 1. Ambiente (com pyenv; um venv comum também serve)
pyenv virtualenv 3.12.15 olist
pyenv local olist
pip install -r requirements-dev.txt

# 2. Conferir o banco
pytest

# 3. Pipeline: features por safra (~2 min), ABT (~3 s) e treino (~35 s)
make features abt train

# 4. Scores da última safra
make predict
```

O `make train` imprime os AUCs de treino, teste e OOT. Na linha de base (tag `v0`),
eles são os de `reports/metricas_v0.json`: 0,9997, 0,8457 e 0,8437.

As safras vão de 2017-01-01 a 2018-07-01. Para mudar:
`make features DT_START=2017-03-01 DT_STOP=2018-06-01`.
