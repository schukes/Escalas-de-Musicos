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

## Instalar como app

- **Android (Chrome):** menu ⋮ → “Instalar app” (ou o botão no app).
- **iPhone/iPad (Safari):** Compartilhar → “Adicionar à Tela de Início”.
- **Computador (Chrome/Edge):** ícone de instalar na barra de endereço.

Depois da primeira visita, abre mesmo sem internet, mostrando a última
escala baixada.
## Backup

Admin → Backup do banco exporta/importa `.json` com tudo (inclui o
histórico do admin — guarde como documento pessoal).
