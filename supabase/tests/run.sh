#!/bin/sh
# Aplica as migrações duas vezes num banco novo e roda os testes. Precisa de um Postgres local
# (usuário postgres). Uso: sh supabase/tests/run.sh
set -e
cd "$(dirname "$0")/.."
db=koq_ranking_test
psql -U postgres -qc "drop database if exists $db" -c "create database $db"
psql -U postgres -q -v ON_ERROR_STOP=1 -d $db -f tests/supabase_stub.sql
for i in 1 2; do psql -U postgres -q -v ON_ERROR_STOP=1 -d $db -f migrations/*_ranking.sql 2>/dev/null; done
for i in 1 2; do psql -U postgres -q -v ON_ERROR_STOP=1 -d $db -f migrations/*_board.sql 2>/dev/null; done
for i in 1 2; do psql -U postgres -q -v ON_ERROR_STOP=1 -d $db -f migrations/*_original_only.sql 2>/dev/null; done
for i in 1 2; do psql -U postgres -q -v ON_ERROR_STOP=1 -d $db -f migrations/*_country.sql 2>/dev/null; done
for i in 1 2; do psql -U postgres -q -v ON_ERROR_STOP=1 -d $db -f migrations/*_account.sql 2>/dev/null; done
for i in 1 2; do psql -U postgres -q -v ON_ERROR_STOP=1 -d $db -f migrations/*_shared_sessions.sql 2>/dev/null; done
psql -U postgres -q -v ON_ERROR_STOP=1 -d $db -f tests/shared_test.sql
psql -U postgres -q -d $db -f tests/ranking_test.sql 2>&1 | sed 's/^psql:[^ ]* //'
# Por último: apaga as notas sem voz e fecha o envio antigo.
for i in 1 2; do psql -U postgres -q -v ON_ERROR_STOP=1 -d $db -f migrations/*_voice_required.sql; done
psql -U postgres -q -v ON_ERROR_STOP=1 -d $db -f tests/voice_required_test.sql
# Release da 0.32: sai o que foi medido pelo YIN.
psql -U postgres -q -v ON_ERROR_STOP=1 -d $db -f tests/swiftf0_before.sql
for i in 1 2; do psql -U postgres -q -v ON_ERROR_STOP=1 -d $db -f migrations/*_swiftf0.sql 2>/dev/null; done
psql -U postgres -q -v ON_ERROR_STOP=1 -d $db -f tests/swiftf0_test.sql
# O .txt de quem criou a música (0.37).
for i in 1 2; do psql -U postgres -q -v ON_ERROR_STOP=1 -d $db -f migrations/*_shared_txt.sql 2>/dev/null; done
psql -U postgres -q -v ON_ERROR_STOP=1 -d $db -f tests/shared_txt_test.sql
