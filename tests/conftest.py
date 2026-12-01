import sqlite3
from pathlib import Path

import pytest

RAIZ = Path(__file__).resolve().parents[1]
CAMINHO_BANCO = RAIZ / "data" / "olist.db"


@pytest.fixture(scope="session")
def banco():
    """Conexão só leitura com o data/olist.db, aberta uma vez para todos os testes."""
    if not CAMINHO_BANCO.exists():
        pytest.fail(f"{CAMINHO_BANCO} não encontrado. Veja a seção Dados do README.")
    con = sqlite3.connect(f"file:{CAMINHO_BANCO}?mode=ro", uri=True)
    yield con
    con.close()
