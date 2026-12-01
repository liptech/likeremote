# Like Remote (fork LIPTECH do RustDesk)

Este repositório é o cliente **Like Remote**, da LIPTECH. Ele é baseado no [RustDesk](https://github.com/rustdesk/rustdesk) e distribuído sob a mesma licença AGPL-3.0 (ver `LICENCE`).

## O que muda em relação ao upstream
- **Nomes:** "Like Remote" é o nome exibido. `LikeRemote` é o nome técnico, usado em pastas de dados, serviço e esquema `likeremote://`.
- **Organização e IDs:** a organização é `br.com.liptech` e o ID de pacote é `br.com.liptech.likeremote` (Android, iOS, macOS e Linux).
- **Submódulo `libs/hbb_common`:** aponta para `liptech/likeremote-hbb_common`.
- **Configuração personalizada:** o `custom.txt` é validado com a chave Ed25519 da LIPTECH (`src/common.rs`, `read_custom_client`).
- **Ícones e logos:** gerados por `/opt/likeremote/brand/tools/aplicar_icones_cliente.sh`.

## Compilação
Não existe servidor público padrão. Informe o servidor e a chave na compilação:

```bash
export LR_RENDEZVOUS_SERVER=id.seudominio.com.br     # host do hbbs
export LR_RS_PUB_KEY=$(cat id_ed25519.pub)            # chave pública do hbbs
export LR_API_SERVER=https://api.seudominio.com.br    # opcional; padrão http://<LR_RENDEZVOUS_SERVER>:21114
python3 build.py --flutter
```

Sem essas variáveis, o app abre apontando para `likeremote.invalid` e precisa ser configurado manualmente.

## Pendências conhecidas
- **Builds Linux em distribuições novas (GCC 13+):** compile com `CXXFLAGS="-include cstdint"` por causa do libwebm. O script `/opt/likeremote/dev/build-linux.sh` já faz isso.
- **"Powered by RustDesk":** o link na tela inicial foi mantido de propósito, como crédito ao projeto original.
- **Binários:** os executáveis ainda se chamam `rustdesk` / `rustdesk.exe`, o que também vale para `build.py`, o instalador MSI, os pacotes deb/rpm e os workflows. A renomeação fica para quando o build estiver validado.
- **Pacote macOS:** o `PRODUCT_NAME` continua `RustDesk` (`RustDesk.app`). Só o nome exibido mudou.
- **Links de documentação:** ainda apontam para rustdesk.com (`LINK_DOCS_*` no hbb_common).
