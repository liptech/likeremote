// Like Remote: página "Transferência" da janela principal.
//
// No RustDesk, mandar um arquivo começa pelo caminho mais longo: digitar o ID,
// abrir uma sessão de transferência, achar a pasta dos dois lados e arrastar
// entre dois painéis. Aqui a pessoa larga os arquivos, escolhe o computador e
// pronto — a sessão abre já com a fila montada.
//
// Arquivo só nosso. O que ele precisa do projeto de origem são três ganchos
// pequenos: a fila vai junto com os parâmetros da janela nova
// (multi_window_manager), chega na página da transferência (file_manager_page)
// e é despachada quando a conexão fica pronta (file_model).

import 'dart:io';

import 'package:desktop_drop/desktop_drop.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_hbb/common.dart';
import 'package:flutter_hbb/common/formatter/id_formatter.dart';
import 'package:flutter_hbb/common/widgets/autocomplete.dart';
import 'package:flutter_hbb/models/peer_model.dart';
import 'package:get/get.dart';

/// Arquivos que a página deixou na fila para a próxima sessão de
/// transferência. A janela da transferência é outra janela, com outro motor
/// Flutter, então a lista não viaja por variável: ela entra nos parâmetros da
/// janela, em multi_window_manager.
final likeFilaDeEnvio = <Map<String, dynamic>>[];

class LikeTransferPage extends StatefulWidget {
  const LikeTransferPage({Key? key}) : super(key: key);

  @override
  State<LikeTransferPage> createState() => _LikeTransferPageState();
}

class _LikeTransferPageState extends State<LikeTransferPage> {
  final _arquivos = <_LikeArquivo>[];
  final _idCtrl = TextEditingController();
  final _carregador = AllPeersLoader();
  bool _arrastando = false;

  @override
  void initState() {
    super.initState();
    _carregador.init(setState);
    if (_carregador.needLoad) {
      _carregador.getAllPeers();
    }
  }

  @override
  void dispose() {
    _carregador.clear();
    _idCtrl.dispose();
    super.dispose();
  }

  void _juntar(Iterable<String> caminhos) {
    setState(() {
      for (final caminho in caminhos) {
        if (_arquivos.any((a) => a.caminho == caminho)) continue;
        final dir = FileSystemEntity.isDirectorySync(caminho);
        _arquivos.add(_LikeArquivo(
          caminho: caminho,
          nome: caminho.split(Platform.pathSeparator).last,
          tamanho: dir ? 0 : File(caminho).lengthSync(),
          pasta: dir,
        ));
      }
    });
  }

  Future<void> _escolher() async {
    try {
      final r = await FilePicker.platform.pickFiles(allowMultiple: true);
      if (r == null) return;
      _juntar(r.files.map((f) => f.path).whereType<String>());
    } catch (e) {
      // no Linux o seletor é o zenity; sem ele, resta arrastar
      debugPrint('não foi possível abrir o seletor de arquivos: $e');
      showToast(translate('likeremote_transfer_no_picker'));
    }
  }

  void _enviar() {
    final id = _idCtrl.text.replaceAll(' ', '');
    if (id.isEmpty || _arquivos.isEmpty) return;
    likeFilaDeEnvio
      ..clear()
      ..addAll(_arquivos.map((a) => {
            'path': a.caminho,
            'name': a.nome,
            'size': a.tamanho,
            'dir': a.pasta,
          }));
    connect(context, id, isFileTransfer: true);
    setState(() => _arquivos.clear());
  }

  @override
  Widget build(BuildContext context) {
    final escuro = Theme.of(context).brightness == Brightness.dark;
    final podeEnviar = _arquivos.isNotEmpty && _idCtrl.text.trim().isNotEmpty;
    return SingleChildScrollView(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 860),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(translate('likeremote_transfer'),
                style: TextStyle(
                    fontSize: 21,
                    fontWeight: FontWeight.w600,
                    color: escuro ? Colors.white : MyTheme.navy)),
            const SizedBox(height: 4),
            Text(translate('likeremote_transfer_sub'),
                style: TextStyle(fontSize: 13, color: Theme.of(context).hintColor)),
            const SizedBox(height: 16),
            _areaDeSoltar(escuro),
            if (_arquivos.isNotEmpty) ...[
              const SizedBox(height: 14),
              _listaDeArquivos(escuro),
            ],
            const SizedBox(height: 18),
            Text(translate('likeremote_transfer_to'),
                style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: escuro ? Colors.white : MyTheme.navy)),
            const SizedBox(height: 8),
            Row(children: [
              SizedBox(
                width: 240,
                child: TextField(
                  controller: _idCtrl,
                  onChanged: (_) => setState(() {}),
                  decoration: InputDecoration(
                    isDense: true,
                    hintText: translate('Enter Remote ID'),
                    border: const OutlineInputBorder(),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              ElevatedButton.icon(
                onPressed: podeEnviar ? _enviar : null,
                icon: const Icon(Icons.send_outlined, size: 18),
                label: Text(translate('likeremote_transfer_send')),
              ),
            ]),
            if (_carregador.peers.isNotEmpty) ...[
              const SizedBox(height: 16),
              Text(translate('likeremote_transfer_recent'),
                  style: TextStyle(
                      fontSize: 12, color: Theme.of(context).hintColor)),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _carregador.peers
                    .take(8)
                    .map((p) => _chipDeComputador(p))
                    .toList(),
              ),
            ],
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _areaDeSoltar(bool escuro) {
    final cor = _arrastando ? MyTheme.accent : Theme.of(context).dividerColor;
    return DropTarget(
      onDragEntered: (_) => setState(() => _arrastando = true),
      onDragExited: (_) => setState(() => _arrastando = false),
      onDragDone: (d) {
        setState(() => _arrastando = false);
        _juntar(d.files.map((f) => f.path));
      },
      child: InkWell(
        onTap: _escolher,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          height: 150,
          width: double.infinity,
          decoration: BoxDecoration(
            color: _arrastando
                ? MyTheme.accent.withOpacity(0.06)
                : Theme.of(context).scaffoldBackgroundColor,
            border: Border.all(color: cor, width: _arrastando ? 2 : 1),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.cloud_upload_outlined,
                  size: 38, color: _arrastando ? MyTheme.accent : MyTheme.navyLight),
              const SizedBox(height: 10),
              Text(translate('likeremote_transfer_drop'),
                  style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: escuro ? Colors.white : MyTheme.navy)),
              const SizedBox(height: 2),
              Text(translate('likeremote_transfer_pick'),
                  style: TextStyle(
                      fontSize: 12, color: Theme.of(context).hintColor)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _listaDeArquivos(bool escuro) {
    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: Theme.of(context).dividerColor),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(children: [
        for (final a in _arquivos)
          Row(children: [
            Icon(a.pasta ? Icons.folder_outlined : Icons.insert_drive_file_outlined,
                size: 18, color: MyTheme.navyLight),
            const SizedBox(width: 10),
            Expanded(
              child: Text(a.nome,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 13)),
            ),
            Text(a.pasta ? '' : readableFileSize(a.tamanho.toDouble()),
                style: TextStyle(
                    fontSize: 12, color: Theme.of(context).hintColor)),
            IconButton(
              iconSize: 16,
              splashRadius: 14,
              icon: const Icon(Icons.close),
              onPressed: () => setState(() => _arquivos.remove(a)),
            ),
          ]).paddingSymmetric(horizontal: 12, vertical: 2),
        Align(
          alignment: Alignment.centerRight,
          child: TextButton(
            onPressed: () => setState(() => _arquivos.clear()),
            child: Text(translate('likeremote_transfer_clear')),
          ),
        ).paddingOnly(right: 6, bottom: 4),
      ]),
    );
  }

  Widget _chipDeComputador(Peer p) {
    final nome = p.alias.isNotEmpty
        ? p.alias
        : (p.hostname.isNotEmpty ? p.hostname : formatID(p.id));
    return ActionChip(
      avatar: const Icon(Icons.computer_outlined, size: 16),
      label: Text('$nome  ·  ${formatID(p.id)}',
          style: const TextStyle(fontSize: 12)),
      onPressed: () => setState(() => _idCtrl.text = formatID(p.id)),
    );
  }
}

class _LikeArquivo {
  final String caminho;
  final String nome;
  final int tamanho;
  final bool pasta;
  _LikeArquivo(
      {required this.caminho,
      required this.nome,
      required this.tamanho,
      required this.pasta});
}
