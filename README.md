# LVDK-VT

Um pacote comunitário de ajustes para quem curte GTA VI e quer rodá-lo no PC. Feito por fã, para fã: junta a interface em português do StivenLVDK, o menu de mods Kerosene e um perfil medido de verdade numa máquina modesta.

## Para quem é

Este fork é otimizado para **AMD Radeon RX 7600 8 GB + CPU Intel de 4 núcleos + 16 GB de RAM** - o alvo específico onde tudo foi medido. Quem tem especificações parecidas (Radeon de 8 GB, CPU de 4 a 6 núcleos, 16 GB) aproveita o mesmo perfil; as decisões por hardware do launcher continuam valendo para o resto.

> Traga a sua própria cópia do jogo. Nada de arquivos do jogo está aqui.

## Em que PC isso foi medido

| Peça | Detalhe |
|---|---|
| CPU | Intel Core i3-9100F, 4 núcleos / 4 threads, 3,6 GHz |
| RAM | 16 GB (2x8 Kingston 2400 MHz, dual channel) |
| GPU | AMD Radeon RX 7600 8 GB (0x7480), driver 32.0.32029.2010 |
| Sistema | Windows 11 build 26300 x64 |
| Discos | C: NVMe 256 GB · E: SSD SATA 480 GB (jogo) · F: HD USB 932 GB |

## Números medidos (não estimativa)

- **LarpCity v1.3.1** (perfil Series S, 1080p, FSR balanced): **25,9 FPS medianos**, frame time mediano 38,6 ms, 95º percentil 52,8 ms, ~3.539 draws/frame, GPU ~80% ocupada, VRAM 5.829 MB de 6.258 MB de budget. Sessão com 37+ minutos dentro do mundo.
- **VODKA v0.7.5** (mesmo perfil): melhor minuto dentro do mundo **17,5 FPS**; travamentos de GPU (`0x887A0006`) durante criação massiva de pipelines.

## O que está configurado

- Resolução nativa 1920x1080, FSR em upscale, frame generation **desligada** (é o gatilho de crash documentado nessa classe de placa), cap de 30 fps.
- Texturas dentro dos 8 GB, sombras de partículas/grama desligadas, film grain desligado, stream budget de 2000 MB.
- Kerosene 0.13.0 (menu F4) instalado nos dois núcleos (larp e VODKA).
- Windows: Game Mode ligado, Game DVR desligado, HVCI/VBS desligados, plano de energia Desempenho Máximo.

## Ferramentas e créditos

- StivenLVDK por Stiven Melo - https://github.com/Stiven0101/StivenLVDK
- Núcleo AMD: larp-amd 4.7.3 de iceboerg00 (fork do Larp/LarpCity)
- Núcleo NVIDIA: VODKA de skuza - https://github.com/skuza-oss/vodka
- Menu: Kerosene - https://github.com/ACDevkit/Kerosene
- Documentação: LarpCity - https://git.larpcity.xyz/larpcity/larp

## Licença

GPL-3.0, a mesma dos projetos de origem (ver `LICENSE.txt`).

Projeto de fã. Sem nenhuma ligação com Rockstar Games ou Take-Two Interactive.
