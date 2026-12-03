# Pipeline do churn de vendedores (Olist).
# Precisa do data/olist.db: veja a seção Dados do README.

PYTHON ?= python

# Safras mensais. A base acaba em ago/2018 e o alvo precisa de 45 dias de futuro,
# por isso a última safra é 2018-07-01. Troque na hora: make features DT_STOP=2018-06-01
DT_START ?= 2017-01-01
DT_STOP ?= 2018-07-01

FS_TABELAS = fs_vendedor_vendas \
             fs_vendedor_avaliacao \
             fs_vendedor_cliente \
             fs_vendedor_entrega \
             fs_vendedor_pagamentos \
             fs_vendedor_produto

.PHONY: features abt train predict

# Uma tabela por vez: o SQLite não aceita duas escritas ao mesmo tempo (não use make -j).
features:
	for t in $(FS_TABELAS); do \
		echo "== $$t ($(DT_START) a $(DT_STOP))"; \
		$(PYTHON) src/elt/ingestaofeature_store.py --table $$t \
			--dt_start $(DT_START) --dt_stop $(DT_STOP) --dt_period monthly || exit 1; \
	done

# ABT de treino (todas as safras, com flChurn) e fs_join (última safra, para o predict).
# Não depende de features de propósito: pipeline completo é make features abt.
abt:
	$(PYTHON) src/elt/rodar_sql.py src/elt/abt_churn.sql
	$(PYTHON) src/elt/rodar_sql.py src/elt/fs_join.sql

# Treina com a abt_olist_churn e salva models/churn_olist_lgbm.pkl (~35 s).
train:
	$(PYTHON) src/ml/train.py

# Scores da última safra (tabela fs_join) com o modelo salvo pelo train.
predict:
	$(PYTHON) src/ml/predict.py
