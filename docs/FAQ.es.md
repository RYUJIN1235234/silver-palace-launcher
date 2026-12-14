# Lanzador de Silver Palace para Mac: preguntas frecuentes

[English](FAQ.en.md) · [한국어](FAQ.ko.md) · [日本語](FAQ.ja.md) · [简体中文](FAQ.zh-Hans.md) · [繁體中文](FAQ.zh-Hant.md) · [ไทย](FAQ.th.md) · [Français](FAQ.fr.md) · [Deutsch](FAQ.de.md) · **Español** · [Русский](FAQ.ru.md) · [Português (Brasil)](FAQ.pt-BR.md) · [Bahasa Indonesia](FAQ.id.md)

Problemas frecuentes y cómo solucionarlos. Si nada de esto te ayuda, envía un informe desde el lanzador o pregunta en [Discord](https://discord.gg/y9mxJv2ctT).

### 1. macOS bloquea la app la primera vez que la abres

Ábrelo desde Aplicaciones. La app no está notarizada, así que macOS bloquea la primera apertura: ve a **Ajustes del Sistema > Privacidad y seguridad** y haz clic una vez en **Abrir igualmente**.

### 2. La ventana del juego nunca aparece y la memoria no deja de crecer

Pasa en macOS 26.2 y anteriores (también en 15). Tras actualizar macOS a 27, el juego se abrió.

### 3. Al iniciar sesión aparece «Error de autenticación»

El inicio de sesión del juego se abre en tu navegador predeterminado. Con Safari fallaba; al poner otro navegador como Chrome como predeterminado funcionó.

### 4. La ventana de inicio de sesión del juego está en negro

Pasa con DX11. Pon Configuración > Juego > DirectX en Automático o DX12.

### 5. Manchas negras o huecos en árboles, pelo, columnas y otros objetos

Es un problema conocido del motor DXMT. En **Configuración > Gráficos**, pon Motor gráfico > Motor en **D3DMetal** (el predeterminado) y vuelve a abrir el juego. Detalles: [#10](https://github.com/SELCORE/silver-palace-launcher/issues/10)

### 6. La pantalla del juego está negra o parece congelada

Haz clic en la ventana del juego para traerla al frente. Cuando otras ventanas la tapan, el juego deja de dibujar.

### 7. En un monitor 4K el juego se renderiza en 8K

Desactiva «Resolución Retina» en Configuración > Gráficos. Desde 0.3.21 se desactiva sola cuando el escalado de macOS es 1x.

### 8. No detecta el mando, o los avisos de botones cambian una y otra vez entre mando y teclado

Comprueba en Configuración > Wine que el runtime sea sp11 o posterior y vuelve a conectar el mando. Si sigue pasando, envía un informe.

### 9. Uso un DualSense pero veo botones de Xbox (Y A X)

Elige PlayStation en Configuración > Avanzado > Mando > Iconos de botones. Se aplica con el juego cerrado.

### 10. En el chat, el coreano solo aparece después de pulsar Espacio

Aún se está corrigiendo. Pulsa Espacio una vez antes de Intro y la última letra también entra.

### 11. Menos de 16 GB de memoria, y el juego va a tirones o se cierra

El juego recomienda 16 GB o más. Cierra otras apps mientras juegas y prueba Equipos modestos en Configuración > Wine.

### ¿Sigue sin solucionarse?

- Envía un informe desde **Configuración > Avanzado > Informar de un problema…**. Puedes escribir en español.
- Pregunta en la [comunidad de Discord](https://discord.gg/y9mxJv2ctT).
- Problemas conocidos y otros informes: [GitHub Issues](https://github.com/SELCORE/silver-palace-launcher/issues)
