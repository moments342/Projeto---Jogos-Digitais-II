# Projeto - Jogos Digitais II

Mini cenário jogável criado no Godot 4.7.1 para a atividade A1 da disciplina Jogos Digitais II.

## Atividade 4: combate

Abra `scenes/combate.tscn` no Godot e pressione **F6** para jogar a arena.
O F5 continua abrindo a fase original; o personagem e as fases anteriores foram preservados.

| Comando | Ação |
| --- | --- |
| A/D ou setas esquerda/direita | Andar |
| Espaço, W ou seta para cima | Pular; apertar novamente permite o segundo pulo |
| Shift segurado | Correr |
| J | Atacar no chão |
| R | Reiniciar a arena |

A arena tem 60 células de largura, piso contínuo e paredes laterais. A câmera encontra
o sobrevivente pelo grupo `player`. O HUD mostra vida, inimigos restantes e o resultado.

O sobrevivente tem cena e script próprios (`entities/jogador.tscn` e `scripts/jogador.gd`),
sem agachamento. Possui estados de andar, parar, pular, correr, atacar, receber dano e morrer.
Receber dano interrompe o ataque e concede 0,4 s de invulnerabilidade com indicação visual.
O ataque termina junto com a animação; a morte bloqueia os comandos até reiniciar.

Os três zumbis usam `scripts/zumbi.gd`, com os parâmetros definidos nas respectivas cenas:

| Zumbi | Vida | Velocidade | Dano | Alcance para atacar | Visão | Intervalo entre ataques |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| Lento | 4 | 35 | 1 | 32 | 130 | 1,2 s |
| Rápido | 2 | 110 | 1 | 38 | 140 | 0,6 s |
| Grande | 8 | 25 | 2 | 40 | 120 | 2,0 s |

Cada um espera, persegue, ataca, recebe dano e morre. O dano é aplicado uma única vez
no quadro do golpe; a direção fica fixa durante cada ataque. Ao morrer, o zumbi perde
a colisão e para a física após o recuo, terminando a animação antes de ser removido.

Ao receber um golpe, o zumbi fica vermelho e recua para longe do jogador, inclusive
no golpe letal. O recuo desacelera e respeita as colisões do cenário. A cor volta ao
normal após 0,25 s. `forca_knockback` (180) e `desaceleracao_knockback` (720) podem ser
ajustados no Inspetor de cada zumbi.

As animações em `assets/combate/` usam os tamanhos e as contagens dos `sprite.json`
fornecidos. Os quadros de impacto, contando a partir de zero, foram ajustados pela
inspeção das tiras: sobrevivente 6 na cena base, ajustado para 4 na arena;
lento 3, rápido 3 e grande 4. Todos são editáveis no Inspetor.
O pulo usa 17 fps e a corrida, 11 fps.

O alcance foi encurtado para combate corpo a corpo: os zumbis chegam a 32–40 px
do centro do jogador antes de atacar. As áreas avançam 24, 30 e 32 px a partir
do centro dos zumbis lento, rápido e grande; a do jogador avança 38 px.
O deslocamento fica no Area2D e os colisores filhos ficam centralizados, garantindo
o mesmo alcance para a esquerda e para a direita.

Como este projeto mantém seu terreno embutido na fase original, a arena usa um
TileSet próprio em `assets/combate/terrain.tres`, com a mesma textura de terreno
já existente no projeto.

### Verificação

Com o executável do Godot disponível como `godot`, execute na pasta do projeto:

```powershell
godot --headless --path . --script res://tests/combate.gd
godot --headless --path . --script res://tests/zumbi_melee.gd
godot --headless --path . --script res://tests/player_state_machine.gd
godot --headless --path . --script res://tests/camera_vertical_bounds.gd
godot --headless --path . --script res://tests/ice_land_camera_descent.gd
```

O teste de combate verifica a arena com física real, parâmetros dos três inimigos,
perseguição, alcance dos dois lados, preparação e repetição dos golpes, ataque pelas
costas, interrupção, invulnerabilidade, corrida, pulo duplo, paredes e morte.
