# VODKA em RDNA3 (RX 7600) - evidencias de 16/12/2026

Todas as sessoes terminam com device removed 0x887A0005 / 0x887A0006 (DXGI_ERROR_DEVICE_HUNG), nunca com erro de shader unico.

## Padroes observados nos logs

- O travamento acontece durante criacao massiva de pipelines a partir do cache (centenas "pipeline blobs: created ... from its blob"), com "stall on draw/dispatch ... being_made=44..229".
- Antes da remocao: hitches de 300 ms a 2,4 s, `thin_wait_ms` alto (884-2165 ms), `pso_wait_ms` alto (677-2015 ms), draws de 2.239 a 8.968 no frame do hitch.
- Pressao de memoria: "host pipeline workers: low Windows memory headroom ... avail_phys_mb=1017..2287", "no upload buffer", "a host texture could not be placed in a heap".
- Um DRED apontou ExecuteIndirect de `compute 03e3e26783a5799b` (adicionado a LARP_SKIP_PIPELINES); outro nao isolou comando unico.
- O shader de vidro AMD (`LARP_AMD_GLASS_PREPASS`) foi desativado e nao resolveu sozinho, mas foi com ele que o jogo entrou pela primeira vez.

## Mitigacoes aplicadas

- `LARP_AMD_GLASS_PREPASS=0`
- `LARP_SKIP_PIPELINES=03e3e26783a5799b`
- `LARP_HOST_MAX_WAVE=32`
- `cardBudget=6144`, `streamBudget=2000`, console Series S, 1920x1080
- Kerosene 0.13.0 + GameBoost (libera RAM/CPU antes do jogo)

## Conclusao parcial

O gargalo nao e um unico shader: e a combinacao de pressao de memoria + criacao de pipelines + fila de submissao funda. O patch de codigo (investigacao em andamento) e o proximo passo real; no curto prazo, Series S + budgets baixos + GameBoost + pagefile presente e o que maximiza o tempo de sessao.

Rollback de tudo: `Larp\bin\larp.exe.bak_v131_original`, `settings.ini.bak_vt_20261214`, `launcher-config.json.bak_vt`, e remover as variaveis LARP_ do usuario.
