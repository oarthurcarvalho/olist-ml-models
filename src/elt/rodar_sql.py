"""Roda um arquivo .sql inteiro no data/olist.db.

Serve para os scripts com mais de um comando (DROP + CREATE), como o
abt_churn.sql e o fs_join.sql. O ingestaofeature_store.py não serve para eles:
usa pd.read_sql, que só aceita um comando e espera linhas de volta.

Uso: python src/elt/rodar_sql.py src/elt/abt_churn.sql
"""
import argparse
import sqlite3
import time
from pathlib import Path

RAIZ = Path(__file__).resolve().parents[2]
CAMINHO_BANCO = RAIZ / "data" / "olist.db"


def main():
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    parser.add_argument("arquivo", type=Path, help="caminho do .sql")
    args = parser.parse_args()

    # Sem esta checagem, o sqlite3.connect criaria um olist.db vazio.
    if not CAMINHO_BANCO.exists():
        raise SystemExit(f"{CAMINHO_BANCO} não encontrado. Veja a seção Dados do README.")

    script = args.arquivo.read_text()
    inicio = time.perf_counter()
    con = sqlite3.connect(CAMINHO_BANCO)
    try:
        con.executescript(script)
    finally:
        con.close()
    print(f"{args.arquivo.name}: ok em {time.perf_counter() - inicio:.1f}s")


if __name__ == "__main__":
    main()
