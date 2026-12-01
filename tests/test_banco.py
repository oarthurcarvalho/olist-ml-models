"""Contrato entre o data/olist.db e as queries da feature store."""
from pathlib import Path

import pandas as pd
import pytest

RAIZ = Path(__file__).resolve().parents[1]
QUERIES_FS = sorted((RAIZ / "src" / "elt").glob("fs_vendedor_*.sql"))
DATA_TESTE = "2018-01-01"
VENDEDORES_EM_2018_01 = 1484

# Colunas que as fs_vendedor_*.sql leem de cada tabela.
# dtResposta ainda não é usada, mas a correção de point-in-time depende dela.
COLUNAS_USADAS = {
    "pedido": {"idPedido", "idCliente", "descSituacao", "dtPedido",
               "dtAprovado", "dtEntregue", "dtEstimativaEntrega"},
    "item_pedido": {"idPedido", "idProduto", "idVendedor", "vlPreco", "vlFrete"},
    "pagamento_pedido": {"idPedido", "descTipoPagamento", "nrParcelas", "vlPagamento"},
    "avaliacao_pedido": {"idPedido", "vlNota", "dtResposta"},
    "cliente": {"idCliente", "descUF"},
    "produto": {"idProduto", "descCategoria", "nrFotos",
                "vlComprimentoCm", "vlAlturaCm", "vlLarguraCm"},
}


def rodar_fs(banco, arquivo, data=DATA_TESTE):
    query = arquivo.read_text().format(date=data)
    return pd.read_sql(query, banco)


@pytest.mark.parametrize("tabela, colunas", COLUNAS_USADAS.items())
def test_colunas_existem(banco, tabela, colunas):
    existentes = {linha[1] for linha in banco.execute(f"PRAGMA table_info({tabela})")}
    faltando = colunas - existentes
    assert not faltando, f"{tabela} sem as colunas {sorted(faltando)}"


@pytest.mark.parametrize("arquivo", QUERIES_FS, ids=lambda a: a.stem)
def test_fs_um_vendedor_por_linha(banco, arquivo):
    df = rodar_fs(banco, arquivo)
    assert len(df) > 0
    assert len(df) == df["idVendedor"].nunique()


def test_quantidade_de_vendedores(banco):
    df = rodar_fs(banco, RAIZ / "src" / "elt" / "fs_vendedor_vendas.sql")
    assert len(df) == VENDEDORES_EM_2018_01
