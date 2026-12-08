# VirtualArduinoMega v2 — Guide français

[Index des langues / Language index](README.languages.md) · [README d’origine et catalogue complet des modules](README.md)

Copiez le bloc **Virtual Arduino Mega** depuis `VirtualArduinoMega_v2.slx`, puis collez-le dans un modèle Simulink contenant des blocs Arduino. Le lancement de la simulation ouvre la fenêtre de la carte virtuelle Arduino Mega 2560.

## Démarrage rapide

1. Ouvrez `VirtualArduinoMega_v2.slx` et copiez le bloc **Virtual Arduino Mega**.
2. Collez-le dans le modèle à simuler. Utilisez le mode **Normal** ; désactivez ou commentez le bloc lors de la génération pour une carte réelle.
3. Double-cliquez sur le bloc et saisissez la configuration dans **Modules**, par exemple `joystick=A8,A9`.
4. Démarrez la simulation. Les modules d’entrée apparaissent dans la zone **INPUT DEVICES** et les modules de sortie dans la zone supérieure droite.
5. Le bouton **Modules...** permet aussi de modifier la configuration pendant l’exécution.

## Syntaxe des modules

Séparez les modules par des points-virgules :

```text
name=pin,pin,... [option=value ...] ; name=pin,...
```

Exemples à copier :

```text
joystick=A8,A9
pot=A0 ; ldr=A1 ; lm35=A2
button=22 ; switch=23 ; pir=24
encoder=2,3,4
l298n=5,6,7,10,8,9
```

Utilisez `-` pour ignorer une broche non connectée. Les broches peuvent être indiquées par `A8`, `D22`, `SDA` ou `SCL`, ou nommées explicitement, par exemple `joystick=x:A8,y:A9,sw:22`. Les options dépendent du module ; consultez le catalogue complet dans [`README.md`](README.md).

## Interaction avec Simulink

- Les modules d’entrée simulent les valeurs des blocs **Analog Input / Digital Input** connectés aux broches indiquées.
- Les modules de sortie lisent les broches des blocs **Digital Output / PWM** et les représentent par des voyants, des mouvements ou des valeurs affichées.
- Les cartes I2C, SPI, UART et 1-wire sont représentées dans la fenêtre, mais leurs curseurs ne transmettent pas les données du protocole aux blocs Simulink.
- Le Serial monitor indique le nombre de blocs Scope détectés. Cliquez sur un Scope dans la liste pour afficher les signaux et valeurs en temps réel.

Les identifiants de modules, alias, noms de broches, options et exemples d’appel restent identiques dans toutes les langues. Consultez le [catalogue d’origine](README.md) pour la liste complète, l’ordre des broches et les options.