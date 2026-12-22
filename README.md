# Escala de Músicos — versão 2.7.5

Aplicativo de escalas para celular e computador. **Músico não tem login
nem senha**: seleciona o nome uma vez (fica gravado no aparelho) e, nas
próximas aberturas, já vê as próprias escalas (data, culto, ministério,
instrumento e equipe completa), com opção de trocar de músico, ver
todas as escalas e adicionar direto ao Google Agenda. Músico só
visualiza: sem confirmar presença, sem pedir troca, sem copiar escala
e sem ver alertas — isso é só do admin. **Login e senha são só do admin** (no site público, e-mail e senha do
Supabase), que monta e aprova as escalas. **Não existe criar admin pelo
site**: conta de admin nasce só no painel do Supabase, criada pelo dono
do projeto. Não há cadastro de WhatsApp/e-mail de músico.

Já vem com os dados completos da planilha: os 26 músicos cadastrados
(categoria, instrumentos que tocam, ministérios e disponibilidade por
semana do mês — 1º a 5º sábado/domingo), as 44 escalas de out/2026 a
jan/2027 (Freedom, Louvor Domingo, Orquestra e Geral, incluindo Guitarra 2
e Voz 1–8) e padrões reutilizáveis de cada ministério. **Todos os
convidados** (Alison, Dimmy, Eliasafe, Jhony, Samuel (Glaucio), Zabdiel
e quem mais for cadastrado) levam só a **etiqueta amarela
"Convidado"** — nome, cartão, avatar e borda iguais aos dos músicos
locais — e aparecem separados deles.

O app confere as regras da planilha em cada escala (alertas só para o
admin, ao criar/revisar a agenda): músico duplicado em
dois instrumentos, fora do ministério, indisponível
naquela semana do mês e escala sem músicos — mostrando ✅ Regular quando
está tudo certo. Além disso, confere instrumento × músico e o horário
especial por dia da semana (ex.: Gabriel Fialho só após 18h no sábado;
domingo normal). Aviso que estiver certo para uma data pode ser ignorado
só naquela escala, com motivo e registro, sem apagar a regra.

## Instalar como app

- **Android (Chrome):** menu ⋮ → “Instalar app” (ou o botão no app).
- **iPhone/iPad (Safari):** Compartilhar → “Adicionar à Tela de Início”.
- **Computador (Chrome/Edge):** ícone de instalar na barra de endereço.

Depois da primeira visita, abre mesmo sem internet, mostrando a última
escala baixada.
## Backup

Admin → Backup do banco exporta/importa `.json` com tudo (inclui o
histórico do admin — guarde como documento pessoal).
