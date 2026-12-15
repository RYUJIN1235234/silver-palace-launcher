# Lanceur Silver Palace pour Mac : FAQ

[English](FAQ.en.md) · [한국어](FAQ.ko.md) · [日本語](FAQ.ja.md) · [简体中文](FAQ.zh-Hans.md) · [繁體中文](FAQ.zh-Hant.md) · [ไทย](FAQ.th.md) · **Français** · [Deutsch](FAQ.de.md) · [Español](FAQ.es.md) · [Русский](FAQ.ru.md) · [Português (Brasil)](FAQ.pt-BR.md) · [Bahasa Indonesia](FAQ.id.md)

Problèmes fréquents et leurs solutions. Si rien ici ne vous aide, envoyez un rapport depuis le lanceur ou posez votre question sur [Discord](https://discord.gg/y9mxJv2ctT).

### 1. macOS bloque l'app à la première ouverture

Ouvrez-le depuis Applications. L'app n'est pas notarisée, donc macOS bloque la première ouverture : allez dans **Réglages Système > Confidentialité et sécurité** et cliquez une fois sur **Ouvrir quand même**.

### 2. La fenêtre du jeu n'apparaît jamais et la mémoire ne cesse d'augmenter

Cela arrive sur macOS 26.2 et antérieur (15 aussi). Après la mise à jour vers macOS 27, le jeu s'est ouvert.

### 3. La connexion finit par « Échec de l'authentification »

La connexion au jeu s'ouvre dans votre navigateur par défaut. Avec Safari par défaut elle échouait ; définir un autre navigateur comme Chrome par défaut a réglé le problème.

### 4. La fenêtre de connexion du jeu est noire

Cela arrive avec DX11. Réglez Réglages > Jeu > DirectX sur Auto ou DX12.

### 5. Taches noires ou trous sur les arbres, les cheveux, les piliers et d'autres objets

C'est un problème connu du moteur DXMT. Dans **Réglages > Graphismes**, réglez Moteur graphique > Moteur sur **D3DMetal** (par défaut) puis relancez le jeu. Détails : [#10](https://github.com/SELCORE/silver-palace-launcher/issues/10)

### 6. L'écran du jeu est noir ou semble figé

Cliquez sur la fenêtre du jeu pour la mettre au premier plan. Quand elle est cachée par d'autres fenêtres, le jeu arrête de s'afficher.

### 7. Sur un écran 4K, le jeu s'affiche en 8K

Désactivez « Résolution Retina » dans Réglages > Graphismes. Depuis 0.3.21, elle se désactive seule quand la mise à l'échelle macOS est à 1x.

### 8. La manette n'est pas détectée, ou les indications de boutons alternent entre manette et clavier

Vérifiez dans Réglages > Wine que le runtime est sp11 ou plus récent, puis reconnectez la manette. Si cela continue, envoyez un rapport.

### 9. J'utilise une DualSense mais je vois des boutons Xbox (Y A X)

Choisissez PlayStation dans Réglages > Avancé > Manette > Icônes des boutons. Le changement s'applique quand le jeu est fermé.

### 10. Dans le chat, le coréen n'apparaît qu'après avoir appuyé sur Espace

Correction en cours. Appuyez une fois sur Espace avant Entrée pour que la dernière lettre soit aussi envoyée.

### 11. Moins de 16 Go de mémoire, et le jeu saccade ou se ferme

Le jeu recommande 16 Go ou plus. Fermez les autres apps pendant le jeu et essayez Configuration modeste dans Réglages > Wine.

### Toujours pas réglé ?

- Envoyez un rapport avec **Réglages > Avancé > Signaler un problème…**. Vous pouvez écrire en français.
- Posez votre question dans la [communauté Discord](https://discord.gg/y9mxJv2ctT).
- Problèmes connus et autres rapports : [GitHub Issues](https://github.com/SELCORE/silver-palace-launcher/issues)
