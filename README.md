# Escala de Músicos

Aplicativo para organizar as escalas dos músicos dos ministérios Freedom, Louvor Domingo e Orquestra.

## O que ele faz

- Músico visualiza suas escalas sem login: escolhe o nome uma vez e já cai direto nas suas escalas
- Administrador alimenta as escalas com login próprio
- Geração automática de escalas com base nos padrões e regras da equipe, aguardando aprovação do administrador
- Alertas de conflito: músico fora do ministério, indisponível na data, duplicidade de instrumento e horário especial
- Métricas de quem toca mais e menos
- Registro de cancelamento com substituto
- Cadastro de músicos, instrumentos, ministérios e nomes de culto recorrentes
- Mensagem pronta para copiar e colar no grupo do WhatsApp
- Adicionar a escala ao Google Agenda
- Tema claro e escuro, funciona no celular e no computador

## Como instala

1. Publique os arquivos do aplicativo no GitHub Pages
2. Crie um projeto gratuito no Supabase
3. No Editor SQL do Supabase, rode o arquivo `supabase.sql`
4. Em Authentication → Users, crie o usuário administrador com e-mail e senha
5. Rode a linha do `supabase.sql` que marca esse usuário como super_admin
6. Desligue a opção "Allow new users to sign up" nas configurações de autenticação
7. Preencha a linha `SUPABASE_PUBLICO` do `index.html` com a URL do projeto e a chave publicável do Supabase
8. Acesse o link, entre como administrador e envie os dados para o banco

## Acesso

https://schukes.github.io/Escalas-de-Musicos/
