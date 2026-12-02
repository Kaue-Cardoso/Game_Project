# Mapa nativo

Abra `res://scenes/MapaNativo.tscn` para editar a reconstrução do layout.

A cena contém apenas nós e recursos nativos da Godot: 51 peças de parede e
13 vergas (os trechos acima das portas). Cada peça tem um `StaticBody3D`,
um filho `Visual` com `BoxMesh` e um filho `Colisao` com `BoxShape3D`.
Não há script de construção em tempo de execução nem dependência de GLB.

## Editar uma peça

1. Expanda `Paredes` ou `Vergas` e selecione a peça desejada.
2. Mova o `StaticBody3D` para deslocar o visual e a colisão juntos.
3. Para redimensionar, altere `Visual > Mesh > Size` e coloque o mesmo
   tamanho em `Colisao > Shape > Size`.

Cada peça possui sua própria malha e forma de colisão: alterar as dimensões
de uma peça não altera as outras. O material das paredes é compartilhado
intencionalmente para facilitar a troca de aparência do mapa inteiro.

## Textura

Abra `res://resources/materials/mapa_nativo_paredes.tres` e atribua uma
imagem de cor em `Albedo > Texture`. O triplanar em espaço de mundo já
está habilitado para manter a textura alinhada entre peças. Os `BoxMesh`
também possuem normais e UVs nativas.

## Usar na partida

A cena reproduz somente a geometria que existia no GLB: paredes e aberturas.
O piso e o teto continuam sendo fornecidos pela `TestMap`.

Para trocar a versão usada na partida, substitua a instância de `MapToon`
em `TestMap/Estrutura` por `MapaNativo`. Mantenha posição e rotação em zero
e escala em `(1, 1, 1)`: a conversão de tamanho e orientação já foi aplicada
às peças. Deixe uma única versão ativa para evitar geometria sobreposta.

A altura das paredes é de 6 metros; as aberturas de porta reproduzem a
altura aproximada de 3 metros do modelo de referência. O arquivo original
permanece disponível para comparação.
