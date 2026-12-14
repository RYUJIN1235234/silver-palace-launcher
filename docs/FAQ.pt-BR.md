# Launcher de Silver Palace para Mac: perguntas frequentes

[English](FAQ.en.md) · [한국어](FAQ.ko.md) · [日本語](FAQ.ja.md) · [简体中文](FAQ.zh-Hans.md) · [繁體中文](FAQ.zh-Hant.md) · [ไทย](FAQ.th.md) · [Français](FAQ.fr.md) · [Deutsch](FAQ.de.md) · [Español](FAQ.es.md) · [Русский](FAQ.ru.md) · **Português (Brasil)** · [Bahasa Indonesia](FAQ.id.md)

Problemas comuns e como resolver. Se nada aqui ajudar, envie um relatório pelo launcher ou pergunte no [Discord](https://discord.gg/y9mxJv2ctT).

### 1. O macOS bloqueia o app na primeira vez que você abre

Abra pela pasta Aplicativos. O app não é notarizado, então o macOS bloqueia a primeira abertura: vá em **Ajustes do Sistema > Privacidade e Segurança** e clique uma vez em **Abrir Mesmo Assim**.

### 2. A janela do jogo nunca aparece e a memória não para de crescer

Acontece no macOS 26.2 e anteriores (no 15 também). Depois de atualizar o macOS para o 27, o jogo abriu.

### 3. Ao fazer login aparece "Falha na autenticação"

O login do jogo abre no navegador padrão. Com o Safari como padrão ele falhava; definir outro navegador, como o Chrome, como padrão resolveu.

### 4. A janela de login do jogo fica preta

Acontece com DX11. Mude Ajustes > Jogo > DirectX para Automático ou DX12.

### 5. Manchas pretas ou buracos em árvores, cabelo, pilares e outros objetos

É um problema conhecido do motor DXMT. Em **Ajustes > Gráficos**, defina Motor gráfico > Motor como **D3DMetal** (o padrão) e abra o jogo de novo. Detalhes: [#10](https://github.com/SELCORE/silver-palace-launcher/issues/10)

### 6. A tela do jogo está preta ou parece travada

Clique na janela do jogo para trazê-la para a frente. Quando ela fica atrás de outras janelas, o jogo para de desenhar.

### 7. Em um monitor 4K o jogo renderiza em 8K

Desligue "Resolução Retina" em Ajustes > Gráficos. Desde a 0.3.21 ela desliga sozinha quando a escala da tela do macOS é 1x.

### 8. O controle não é reconhecido, ou as dicas de botões ficam alternando entre controle e teclado

Confira em Ajustes > Wine se o runtime é sp11 ou mais novo e reconecte o controle. Se continuar, envie um relatório.

### 9. Uso um DualSense, mas aparecem botões do Xbox (Y A X)

Escolha PlayStation em Ajustes > Avançado > Controle > Ícones dos botões. Vale com o jogo fechado.

### 10. No chat, o coreano só aparece depois de apertar Espaço

Ainda em correção. Aperte Espaço uma vez antes do Enter e a última letra também entra.

### 11. Menos de 16 GB de memória, e o jogo trava ou fecha

O jogo recomenda 16 GB ou mais. Feche outros apps enquanto joga e experimente Máquinas modestas em Ajustes > Wine.

### Ainda não resolveu?

- Envie um relatório em **Ajustes > Avançado > Relatar um problema…**. Pode escrever em português.
- Pergunte na [comunidade do Discord](https://discord.gg/y9mxJv2ctT).
- Problemas conhecidos e outros relatórios: [GitHub Issues](https://github.com/SELCORE/silver-palace-launcher/issues)
