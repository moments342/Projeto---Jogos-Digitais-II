## 1 Resposta

Floresta: ambiente verde, com céu, nuvens e colinas. O jogador atravessa plataformas e pode subir até um baú secreto. Coloquei esse caminho acima da rota principal para incentivar a exploração.
Gelo: ambiente nevado, com montanhas e árvores congeladas. O jogador percorre partes altas e baixas até a saída. Ajustei a câmera para acompanhar as descidas sem mostrar o vazio.

## 2 Resposta

Na floresta usei 0.1, 0.2, 0.3, 0.5 e 1.0. No gelo usei 0.1, 0.5 e 1.0. deixei assim para ter uma divisão legal, gostei logo de inicio então nunca mudei

## 3 Resposta

A área secreta é o poço na fase de gelo, que seguindo as moedas mostra que a parede é falsa e leva para a fase deadend, onde é uma caverna com bau e moedas.

## 4 Resposta

Escolhi colocar a Camera2D como filha do jogador, pois é mais facil de configurar e já tinha ela configurada da atividade anterior, a outra eu perderia essa pre config

## 5 Resposta

A troca não deve acontecer diretamente dentro da colisão porque a Godot ainda está processando a física e os nós da cena. O call_deferred() espera esse processamento terminar e só depois carrega a próxima fase com segurança.
6.

## 6 Resposta

Não tive nenhum "travamento" por que apenas segui os pdfs das aulas, mas se for falar algo que tive que pesquisar foi para deixar apenas alguns tiles sem colisão sem ter que criar um tilemaplayer separado
