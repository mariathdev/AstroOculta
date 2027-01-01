<h1 align="center">
  <img src="docs/brand/banner.svg" width="100%" alt="Astro Oculta">
</h1>

<p align="center"><strong>Nove perguntas para descobrir qual signo mais combina com as suas escolhas.</strong></p>

<p align="center">
  <a href="https://astrooculta.waguri.dev/">Demonstração</a> ·
  <a href="https://astrooculta.com/">Site oficial</a> ·
  <a href="#como-funciona-o-quiz">Como funciona</a> ·
  <a href="#telas">Telas</a> ·
  <a href="#como-rodar">Como rodar</a> ·
  <a href="#configuração">Configuração</a>
</p>

Em cada pergunta, escolha a frase que mais tem a ver com você. Ao final, o Astro Oculta mostra o signo predominante, a participação dos doze signos e uma leitura das suas respostas.

| [Versão 1 · Quiz](https://astrooculta.waguri.dev/v1/) | [Versão 2 · Portal](https://astrooculta.waguri.dev/v2/) |
| :--- | :--- |
| [![Página de entrada do quiz original](docs/screens/v1.jpg)](https://astrooculta.waguri.dev/v1/) | [![Portal ilustrado com o signo do dia](docs/screens/v2.jpg)](https://astrooculta.waguri.dev/v2/) |

Este repositório contém a **primeira versão**. Na demonstração, use a barra superior para alternar entre as duas edições. Você também pode abrir diretamente o [quiz original](https://astrooculta.waguri.dev/v1/quiz/) ou o [quiz do portal](https://astrooculta.waguri.dev/v2/quiz/).

## Como funciona o quiz

Cada pergunta corresponde a uma vibração da numerologia, de 1 a 9. Todas têm doze alternativas, uma por signo. A associação fica oculta durante a escolha. A cada resposta, o signo correspondente soma um ponto.

[![Resultado com a leitura de Escorpião e o início da distribuição dos pontos](docs/screens/result.jpg)](docs/screens/result.jpg)

Três decisões ajudam a entender o resultado.

- **Percentuais.** Se nove signos tiverem um ponto cada, arredondar cada parcela para 11% daria 99%. O cálculo distribui os pontos percentuais restantes pelas maiores frações até completar 100%.
- **Ordem das alternativas.** O índice da pergunta determina o embaralhamento. Assim, a posição da resposta não revela o signo e o navegador reproduz a mesma ordem gerada pelo servidor.
- **Vibração regente.** O cálculo soma os números das perguntas em que o signo predominante foi escolhido e reduz o total a um dígito. Por exemplo, 45 se reduz a 9.

O resultado fica codificado no endereço da página. Quem receber o link poderá abrir a mesma leitura. O quiz dispensa cadastro e banco de dados.

## Telas

<table>
<tr>
<td width="78%" valign="top"><a href="docs/screens/detail.jpg"><img src="docs/screens/detail.jpg" alt="Os doze signos e os filtros pelos quatro elementos" width="100%"></a><br><sub>Signos por elemento</sub></td>
<td width="22%" valign="top"><a href="docs/screens/mobile.jpg"><img src="docs/screens/mobile.jpg" alt="Convite para o quiz no celular" width="100%"></a><br><sub>Celular</sub></td>
</tr>
</table>

Os temas cósmico e lunar compartilham a mesma estrutura. O navegador guarda a escolha em `localStorage` e aplica o tema antes de exibir a página. [Ver galeria anterior](docs/telas/).

## Como rodar

Use Node.js 22.6 ou superior e npm na raiz do repositório.

```sh
npm ci
npm run dev
```

Abra [localhost:3000/quiz](http://localhost:3000/quiz), conclua as nove perguntas e abra o endereço do resultado em outra aba para conferir a leitura.

```sh
npm run verify    # tipos, testes do quiz e da URL pública, ESLint
npm run build     # compila as páginas e os arquivos de indexação
npm audit         # verifica as dependências do projeto
```

O Next.js baixa Cormorant Garamond e Jost durante a compilação. As fontes são servidas pela própria aplicação.

### Ambiente local com Docker

Na primeira execução, crie os dois arquivos de configuração a partir dos modelos. Preserve qualquer configuração local existente.

```sh
cp -n infra/.env.example infra/.env
cp -n infra/.env.local.example infra/.env.local
npm run up
```

O Caddy encaminha [localhost:8080](http://localhost:8080) para o Next.js. Acompanhe a saída com `npm run logs` e encerre com `npm run down`. O perfil do túnel fica desativado nessa execução.

## Configuração

| Onde alterar | O que controla |
| --- | --- |
| [URL pública](apps/frontend/src/lib/site-url.ts) | `NEXT_PUBLIC_SITE_URL` define a base dos metadados de compartilhamento, de `robots.txt` e de `sitemap.xml`. Se estiver vazia, vale `https://astrooculta.com`. |
| [Modelo do ambiente](infra/.env.example) | `SITE_ADDRESS`, portas, e-mail de contato do ACME e dados públicos de contato e redes sociais. |
| [Modelo local](infra/.env.local.example) | Sobrescreve os valores de produção para usar HTTP local. |
| [Modelo do túnel](infra/.env.tunnel.example) | Mantém a conexão com a Cloudflare separada da execução local. |

Para usar outra URL, configure `NEXT_PUBLIC_SITE_URL` em `apps/frontend/.env.local` no desenvolvimento ou em `infra/.env` com Docker. Refaça a compilação após mudar uma variável `NEXT_PUBLIC_*`. Esses valores são públicos. Guarde o token do túnel apenas em `infra/.env.tunnel`, fora do Git e do contexto de compilação.

**Publicação.** Em um servidor autorizado, `npm run up:prod` usa o domínio configurado no Caddy. O fluxo alternativo `npm run publish` inicia o túnel configurado na Cloudflare. Use `npm run publish:logs` para acompanhar e `npm run publish:down` para encerrar. A [tarefa opcional de logon do Windows](infra/windows/registrar-tarefa.ps1) também inicia o túnel.

## Guia do código

| Área | Onde começar |
| --- | --- |
| Rotas e metadados do Next.js | [app](apps/frontend/src/app/) |
| Perguntas, signos, vibrações e conteúdo | [content](apps/frontend/src/content/) |
| Pontuação e reconstrução do resultado | [lib/quiz](apps/frontend/src/lib/quiz/) |
| Telas e interações | [features](apps/frontend/src/features/) |
| Cores, tipografia e componentes | [Sistema visual](apps/frontend/src/styles/astro-oculta-ds/) |

`npm run logo` e `npm run art` regeneram os recursos de marca a partir das artes originais, mantidas fora do repositório. Com o site em execução, `npm run shots` atualiza a galeria em `docs/telas/`.

### Limites desta versão

O formulário de contato valida os campos e mostra uma confirmação local, sem enviar mensagens. O blog apresenta quatro prévias e ainda não possui páginas individuais para os artigos.

## Licença

© 2026 Matheus Tavares Mariath Vianna. Todos os direitos reservados. O código está disponível para estudo e avaliação técnica. A publicação não concede licença de uso, cópia ou redistribuição. A marca Astro Oculta e o conteúdo original pertencem à titular. Consulte a [licença](LICENSE.md).

<p align="center"><a href="https://waguri.dev/"><img src="docs/brand/waguri-mark.svg" alt="" width="17" height="19"></a> &nbsp;<sub>Desenvolvido por <a href="https://waguri.dev/">Waguri.dev</a></sub></p>
