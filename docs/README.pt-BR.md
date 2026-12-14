# Launcher de Silver Palace para Mac (não oficial, experimental)

[English](../README.md) · [한국어](README.ko.md) · [日本語](README.ja.md) · [简体中文](README.zh-Hans.md) · [繁體中文](README.zh-Hant.md) · [ไทย](README.th.md) · [Français](README.fr.md) · [Deutsch](README.de.md) · [Español](README.es.md) · [Русский](README.ru.md) · **Português (Brasil)** · [Bahasa Indonesia](README.id.md)

Dúvidas e problemas: entre na [comunidade do Discord](https://discord.gg/y9mxJv2ctT).

Um launcher que roda a versão de PC de Silver Palace em Macs com chip Apple, usando Wine e D3DMetal (Apple GPTK).
Projeto não oficial, sem relação com Elementa Games, Apple ou CodeWeavers. Qualquer risco para a sua conta do jogo é responsabilidade sua.

## Requisitos

| | |
|---|---|
| Chip | Chip Apple (M1 ou mais recente). Macs com Intel não são compatíveis |
| macOS | Recomendado: 27. O jogo abre no 26.6 ou posterior. No macOS 26.2 a janela do jogo nunca aparece e a memória não para de crescer ([#6](https://github.com/SELCORE/silver-palace-launcher/issues/6)); o mesmo Mac abre o jogo depois de atualizar para o macOS 27. Do 26.3 ao 26.5 não foi testado. O launcher em si abre a partir do 14 Sonoma e, abaixo do 27, sugere atualizar uma vez antes de jogar |
| Rosetta 2 | Necessário. No Terminal: `softwareupdate --install-rosetta --agree-to-license` |
| Espaço em disco | 115 GB para o jogo (requisito oficial para PC, cerca de 124 GB pela contagem do macOS) e cerca de 1 GB para o Wine. O launcher confere o espaço livre antes de baixar o jogo |
| Apple GPTK | Recomendado (veja [D3DMetal](#d3dmetal-apple-gptk) abaixo) |

### Especificações de Mac esperadas (estimativas)

São estimativas, não limites testados: até agora só um Mac foi testado, e só até a tela de título (os servidores abrem em 14 de dezembro de 2026). O jogo é um jogo de PC Windows que roda pelo Wine e pelo Rosetta 2, então um Mac precisa de mais do que os requisitos oficiais do Windows sugerem (mínimo GTX 1060 e 12 GB de RAM, recomendado RTX 3060 e 16 GB). Resultados de outros Macs são bem-vindos.

| | Mínimo (estimativa) | Recomendado (estimativa) | Testado |
|---|---|---|---|
| Chip | M1 Pro, M2 Pro, M3 ou M4 | M3 Max, M4 Pro, M5 Pro ou mais novo | M5 Pro (GPU de 16 núcleos) |
| Memória | 16 GB (Macs com 8 GB provavelmente não rodam bem) | 24 GB ou mais | |
| macOS | 26.6 | 27 ou mais novo | 27 |
| Espaço livre | 115 GB para o jogo + cerca de 1 GB para o Wine | O mesmo, com folga para patches | |
| Silver Wine | Leve (download de cerca de 56 MB, cerca de 1 GB a menos no disco; não é mais rápido) | Padrão | Ambos |
| Ajustes | Qualidade baixa, upscaler ligado, limite de 30 FPS | Qualidade alta, DLSS (MetalFX), 60 FPS | Tela de título em 3600x2338, qualidade alta: 60 FPS a 60 Hz (GPU cerca de 12 ms por quadro); 107-120 FPS a 120 Hz com DLSS (MetalFX). O jogo usou cerca de 2,2-2,8 GB de memória e 1,5-2,5 núcleos de CPU a 60 FPS |

## Instalação

1. Baixe `SilverPalaceLauncher.dmg` em [Releases](https://github.com/SELCORE/silver-palace-launcher/releases/latest).
2. Abra a imagem de disco e arraste **Silver Palace Launcher** para a pasta **Aplicativos**.
3. Abra pela pasta Aplicativos. O app não é notarizado, então o macOS bloqueia a primeira abertura: vá em **Ajustes do Sistema > Privacidade e Segurança** e clique uma vez em **Abrir Mesmo Assim**.

## Primeiros passos

Na primeira vez, o launcher pergunta o idioma. Você pode escolher entre os 12 idiomas do jogo e mudar depois em **Ajustes > Launcher**.

O botão grande no canto inferior direito mostra o próximo passo. É só apertar na ordem.

1. **Preparar**: baixa o Wine compilado para Silver Palace (Silver Wine) e cria o ambiente Windows.
2. **Baixar**: baixa o instalador de PC do [site oficial](https://silverpalace.elementagames.com), executa no Wine para instalar o launcher oficial e segue direto para o passo 3. Siga você mesmo os passos do instalador, incluindo o aceite dos termos.
3. **Baixar jogo**: o launcher oficial baixa o jogo (cerca de 42 GB) em segundo plano, com a janela escondida. O progresso aparece no cartão da esquerda.
4. **Jogar**: o launcher oficial escondido inicia o jogo. O jogo só funciona quando é iniciado pelo launcher oficial, então este launcher aperta o botão de iniciar dele por você. O login na conta é feito dentro do jogo.

As atualizações do jogo também são feitas pelo launcher oficial em segundo plano. Para ver a tela dele, aperte **Mostrar launcher**.

## D3DMetal (Apple GPTK)

Silver Palace é um jogo da Unreal Engine 5, então o motor gráfico padrão é o D3DMetal, que suporta DirectX 12. O D3DMetal não pode ser redistribuído, então você precisa baixá-lo: em [developer.apple.com](https://developer.apple.com/download/all/?q=Evaluation%20environment%20for%20Windows%20games), baixe "Evaluation environment for Windows games" com sua conta Apple e importe em **Ajustes > Gráficos**. Sem ele, o jogo inicia no modo DirectX 11 com o DXMT.

## Ajustes (⌘,)

- **Jogo**: jogo e launcher oficial instalados, verificação da pasta do jogo, DirectX (automático/DX11/DX12), argumentos do jogo
- **Wine**: o Wine em uso, winecfg, terminal do Wine, unidade C
- **Gráficos**: D3DMetal/DXMT, MetalFX, importar D3DMetal, Retina, HUD do Metal, Modo Jogo do macOS
- **Launcher**: idioma, o que fazer depois do jogo, ícone na barra de menus e atalhos, tempo de jogo, fundo, atualizações
- **Avançado**: entrada, solução de problemas, anticheat, pasta de dados, limpeza, desinstalação

A **compatibilidade com tpshell** em **Avançado > Anticheat** vem desativada em instalações novas (desde a 0.3.27; ajustes existentes não mudam). Ela entrega ao shell de proteção da Tencent substitutos para duas funções da ntdll; se o anticheat considerar isso uma adulteração, a conta pode ser banida.

## Recursos úteis

- **Ícone na barra de menus**: status e tempo de jogo de hoje, Jogar, captura de tela, forçar encerramento, relatar um problema
- **Atalhos**: ⌘⇧9 captura a janela do jogo (salva em Imagens > Silver Palace), ⌃⌥⌘G força o encerramento do jogo, do launcher oficial e do Wine
- **Enquanto você joga**: a janela do launcher vai para o Dock e volta quando o jogo fecha (dá para mudar)
- **Tempo de jogo**: hoje, últimos 7 dias e total. Fica registrado só neste Mac
- **Detecção de travamento**: avisa quando a janela do jogo fica mais de 30 segundos sem responder e, se você quiser, fecha o jogo depois de mais um minuto
- **Guarda de memória**: até a janela do jogo aparecer, o launcher soma a memória de todos os processos do Wine que ele iniciou (o jogo, o launcher oficial, os serviços do Wine), contada como no Monitor de Atividade. Se passar de 70% da memória do Mac (40% com pressão de memória crítica) e o jogo ainda não tiver janela, ele pausa o jogo, salva um relatório de memória para o relatório de problema e fecha o jogo antes que o macOS comece a pausar apps. Um jogo que já mostrou a janela nunca é fechado por causa do uso de memória
- **Registro de diagnóstico e verificação gráfica**: se a janela do jogo nunca aparecer, ligue Ajustes > Avançado > Registro de diagnóstico e pressione Jogar uma vez. O launcher anota o que o Wine e o mecanismo gráfico estavam fazendo (erros, recursos ausentes, DLLs carregadas, exceções) em um registro com tamanho limitado. Cada relatório de problema também executa uma verificação gráfica curta sem o jogo (se o relógio da GPU responde, o que o mecanismo gráfico informa) e começa com um resumo das linhas mais importantes, para que elas permaneçam quando o relatório é encurtado para o link do GitHub. Os arquivos do jogo não são alterados.
- **Relatar um problema**: cria um relatório em inglês com seus dados pessoais ocultos para enviar como issue no GitHub. Você pode escrever a descrição em português
- **Correção de digitação**: evita que coreano, japonês ou chinês digitados no jogo se desmontem
- **Armazenamento**: mover a pasta de dados (Wine, ambiente Windows, jogo) para um SSD externo, fazer limpeza ou desinstalar

## Atualizações do launcher

Ao abrir, o launcher procura uma versão nova; se houver, mostra as novidades e se atualiza. Ele confere o checksum e a assinatura do arquivo baixado e guarda a versão anterior, que pode ser restaurada em **Ajustes > Launcher**.

## Se algo der errado

- Se a tela do jogo ficar preta ou parecer travada, clique na janela do jogo para trazê-la para a frente. Quando ela fica atrás de outras janelas, o jogo para de desenhar.
- Se continuar, envie um relatório em **Ajustes > Avançado > Relatar um problema…**
- Detalhes técnicos (linha de comando, build, runtime do Wine) estão no [README em inglês](../README.md).
