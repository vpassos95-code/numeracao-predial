# Numeração predial: como colocar no ar

Página do mapa no GitHub Pages, registros no Supabase. Tudo no plano gratuito.

Sem login, qualquer pessoa com o link vê o mapa, o número sugerido e o número já registrado. Só fiscais cadastrados por você conseguem registrar, e só eles veem quem registrou e o histórico.

## 1. Supabase (banco)

1. Crie um projeto novo em supabase.com (região South America, São Paulo).
2. Vá em **SQL Editor > New query**, cole todo o conteúdo de `sql/01_estrutura.sql` e clique em **Run**.
3. Em **Authentication > Sign In / Providers**, desligue **Allow new users to sign up**. Assim ninguém cria conta sozinho.
4. Cadastre você mesmo como primeiro fiscal:
   - **Authentication > Users > Add user > Create new user**: seu e-mail e uma senha, marcando **Auto Confirm User**.
   - No SQL Editor, rode `sql/02_cadastrar_fiscal.sql` trocando o e-mail e o nome. Deixe `admin` como `true` para você.
5. Em **Project Settings > API**, copie a **Project URL** e a chave **anon public**.

Depois rode também `sql/03_cadastro_pelo_site.sql` e, em **Authentication > Sign In / Providers**:
- ligue **Allow new users to sign up**;
- em **Email**, desligue **Confirm email**.

A partir daí os colegas se cadastram pelo próprio site (botão **Cadastre-se** na página inicial: nome, matrícula e senha). O cadastro fica pendente até você autorizar em **Autorizar fiscais**, na página inicial. Ali também dá para recusar ou retirar o acesso. Fiscais entram com matrícula e senha; você entra com o e-mail.

## 2. Configurar a página

Abra `config.js` e preencha:

```js
SUPABASE_URL: 'https://xxxx.supabase.co',
SUPABASE_ANON_KEY: 'eyJ...',
```

A chave anon pode ficar pública: o banco só aceita gravação de fiscal logado.

## 3. GitHub Pages (link)

1. No GitHub, crie um repositório público, por exemplo `numeracao-predial`.
2. Clique em **Add file > Upload files** e arraste todo o conteúdo desta pasta (index.html, config.js, .nojekyll e as pastas vendor, data e sql). Confirme em **Commit changes**.
3. Vá em **Settings > Pages**. Em *Source*, escolha **Deploy from a branch**, branch **main**, pasta **/ (root)**, e salve.
4. Em um ou dois minutos o link fica disponível: `https://SEU-USUARIO.github.io/numeracao-predial/`.

## Uso pelos fiscais

- Toque no lote (ou busque "V 08", ou use o GPS) para ver o número sugerido.
- Para registrar: botão **Entrar** no topo, depois digite o número encontrado no imóvel e o **número do processo de habite-se** (obrigatório) e toque em **Registrar**. O processo aparece no histórico e na planilha, só para fiscais logados.
- O lote fica verde no mapa para todos. Quem está com a página aberta vê o registro novo na hora.
- Correção não apaga o anterior: o histórico do lote mostra quem registrou cada número e quando.
- Remover: só quem registrou ou um administrador.
- No menu do seu nome (topo) há **Baixar planilha (CSV)** com todos os números registrados e o sugerido ao lado.

## Números já existentes

Números conhecidos antes do registro pelos fiscais (por exemplo, os informados na implantação) ficam no arquivo de dados do loteamento, na lista `existentes` (`[quadra, lote, número]`). Eles aparecem em verde no mapa como "Nº existente no imóvel". Se um fiscal registrar outro número para o mesmo lote, vale o registro do fiscal.

## Novos loteamentos

Cada loteamento ou condomínio é um arquivo em `data/` mais uma linha em `config.js`:

```js
{ id: 'outro-loteamento', nome: 'Outro Loteamento', tipo: 'Loteamento', local: 'Petrolina-PE', lotes: 0, quadras: 0, vias: 0, dados: 'data/outro-loteamento.json' }
```

A página inicial lista tudo o que está em `config.js`, com busca por nome. Com o Supabase configurado, cada cartão mostra também quantos lotes já foram numerados. O botão ‹ no topo do mapa volta para a lista. Para abrir direto um loteamento, use o link com `#outro-loteamento` no final. Os registros ficam separados por loteamento na mesma tabela.

## Observações

- O Supabase gratuito pausa o projeto depois de uma semana sem nenhum acesso. Os dados ficam guardados; basta clicar em **Resume project** no painel. Com uso semanal isso não acontece.
- Quando tiver domínio próprio, ele é apontado para o GitHub Pages em Settings > Pages > Custom domain.
