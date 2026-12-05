"""Valores das features: porcentagens entre 0 e 1 e sem divisão inteira."""
from pathlib import Path

import pandas as pd
import pytest

RAIZ = Path(__file__).resolve().parents[1]
PASTA_ELT = RAIZ / "src" / "elt"
DATA_TESTE = "2018-01-01"

# Arquivos que têm colunas pct*. O fs_vendedor_vendas não tem: é testado à parte.
ARQUIVOS_PCT = ["fs_vendedor_avaliacao", "fs_vendedor_cliente", "fs_vendedor_entrega",
                "fs_vendedor_pagamentos", "fs_vendedor_produto"]


@pytest.fixture(scope="module")
def features(banco):
    """Roda cada fs_vendedor_*.sql uma vez para a data de teste."""
    cache = {}

    def rodar(nome):
        if nome not in cache:
            query = (PASTA_ELT / f"{nome}.sql").read_text().format(date=DATA_TESTE)
            cache[nome] = pd.read_sql(query, banco)
        return cache[nome]

    return rodar


def colunas_pct(df):
    return [c for c in df.columns if c.startswith("pct")]


@pytest.mark.parametrize("nome", ARQUIVOS_PCT)
def test_pct_entre_0_e_1(features, nome):
    df = features(nome)
    fora = {c: (df[c].min(), df[c].max()) for c in colunas_pct(df)
            if df[c].min() < 0 or df[c].max() > 1}
    assert not fora, f"pct fora de [0, 1] (min, max): {fora}"


@pytest.mark.parametrize("nome", ARQUIVOS_PCT)
def test_pct_nao_e_divisao_inteira(features, nome):
    # Com divisão inteira, toda pct sai só 0 ou 1. Cada coluna precisa de um valor fracionário.
    df = features(nome)
    so_0_e_1 = [c for c in colunas_pct(df) if not (df[c].dropna() % 1 != 0).any()]
    assert not so_0_e_1, f"pct só com 0 e 1 (divisão inteira?): {so_0_e_1}"


def test_avg_produto_pedido_nao_e_divisao_inteira(features):
    valores = features("fs_vendedor_vendas")["avgProdutoPedido"].dropna()
    assert (valores % 1 != 0).any(), "avgProdutoPedido só com inteiros (divisão inteira?)"
