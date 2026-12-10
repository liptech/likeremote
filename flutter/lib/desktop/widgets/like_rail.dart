// Like Remote: peças do visual próprio da janela principal — a barra lateral
// azul-marinho, o cartão de boas-vindas e os botões que ela usa.
//
// Mora num arquivo só nosso, e não dentro de desktop_home_page.dart, porque
// aquele arquivo o projeto de origem mexe toda versão: assim a atualização
// dele não briga com o nosso visual, e as configurações podem usar a mesma
// barra.

import 'package:flutter/material.dart';
import 'package:flutter_hbb/common.dart';
import 'package:flutter_hbb/common/widgets/login.dart';
import 'package:flutter_hbb/common/widgets/peer_tab_page.dart';
import 'package:flutter_hbb/consts.dart';
import 'package:flutter_hbb/desktop/pages/desktop_setting_page.dart';
import 'package:flutter_hbb/desktop/pages/desktop_tab_page.dart';
import 'package:flutter_hbb/models/peer_tab_model.dart';
import 'package:flutter_hbb/models/platform_model.dart';
import 'package:flutter_hbb/models/state_model.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:provider/provider.dart';

/// Página escolhida na barra lateral: 'inicio', 'computador' ou 'lista'
/// (nesta última, qual lista é assunto do PeerTabModel).
final likePaginaAtual = 'inicio'.obs;

class LikeRail extends StatelessWidget {
  /// comNomes: janela larga mostra o nome de cada item; estreita, só o ícone.
  final bool comNomes;
  const LikeRail({Key? key, this.comNomes = true}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider.value(
      value: gFFI.peerTabModel,
      child: Consumer<PeerTabModel>(builder: (context, model, _) {
        final visible = model.visibleEnabledOrderedIndexs;
        Widget item(IconData icon, String tip, bool selected, VoidCallback onTap) =>
            LikeRailButton(
                icon: icon,
                tip: tip,
                selected: selected,
                comNome: comNomes,
                onTap: onTap);
        // cada item da barra escolhe uma página; as listas também dizem qual
        Widget itemPagina(IconData icon, String tip, String pagina) => Obx(
              () => item(icon, tip, likePaginaAtual.value == pagina,
                  () => likePaginaAtual.value = pagina),
            );
        return Container(
          width: comNomes ? 210 : 64,
          color: MyTheme.navy,
          padding: const EdgeInsets.symmetric(vertical: 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              LikeRailMarca(comNome: comNomes),
              const SizedBox(height: 18),
              // o miolo rola: numa janela baixa, sem isto o rodapé com o
              // estado e a versão sai para fora da tela
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
              itemPagina(Icons.home_outlined, 'likeremote_home', 'inicio'),
              if (!bind.isOutgoingOnly())
                itemPagina(Icons.desktop_windows_outlined,
                    'likeremote_my_computer', 'computador'),
              if (!bind.isIncomingOnly())
                itemPagina(Icons.upload_file_outlined, 'likeremote_transfer',
                    'transferencia'),
              const SizedBox(height: 6),
              for (final i in visible)
                Obx(() => item(
                        PeerTabModel.icons[i],
                        PeerTabModel.tabNames[i],
                        likePaginaAtual.value == 'lista' &&
                            model.currentTab == i, () {
                      final f = PeerTabPage.selectTab;
                      f != null ? f(i) : model.setCurrentTab(i);
                      likePaginaAtual.value = 'lista';
                    })),
                    ],
                  ),
                ),
              ),
              item(
                  Theme.of(context).brightness == Brightness.dark
                      ? Icons.light_mode_outlined
                      : Icons.dark_mode_outlined,
                  'Theme',
                  false,
                  () => MyTheme.changeDarkMode(
                      Theme.of(context).brightness == Brightness.dark
                          ? ThemeMode.light
                          : ThemeMode.dark)),
              if (!bind.isDisableSettings())
                item(Icons.settings_outlined, 'Settings', false,
                    () => DesktopTabPage.onAddSetting()),
              if (!bind.isDisableSettings())
                item(Icons.info_outline, 'About', false,
                    () => DesktopTabPage.onAddSetting(
                        initialPage: SettingsTabKey.about)),
              if (!bind.isDisableAccount())
                LikeAccountButton(comNome: comNomes),
              const SizedBox(height: 10),
              LikeRailRodape(comNome: comNomes),
            ],
          ),
        );
      }),
    );
  }
}

/// Logo e nome do produto no alto da barra lateral.
class LikeRailMarca extends StatelessWidget {
  final bool comNome;
  const LikeRailMarca({required this.comNome});

  @override
  Widget build(BuildContext context) {
    final logo = SvgPicture.asset('assets/icon_dark.svg', width: 34, height: 34);
    if (!comNome) {
      return logo;
    }
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        logo,
        const SizedBox(width: 10),
        Flexible(
          child: Text(appDisplayName,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.3)),
        ),
      ],
    );
  }
}

/// Rodapé da barra lateral: bolinha do serviço e versão.
class LikeRailRodape extends StatefulWidget {
  final bool comNome;
  const LikeRailRodape({required this.comNome});

  @override
  State<LikeRailRodape> createState() => LikeRailRodapeState();
}

class LikeRailRodapeState extends State<LikeRailRodape> {
  String _versao = '';

  @override
  void initState() {
    super.initState();
    bind.mainGetVersion().then((v) {
      if (mounted) setState(() => _versao = v);
    });
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.comNome) {
      return const LikePontoOnline().marginOnly(top: 4);
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(children: [
          const LikePontoOnline(),
          const SizedBox(width: 8),
          Flexible(
            child: Obx(() => Text(
                  translate(likeTextoSituacao()),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: Colors.white70, fontSize: 12),
                )),
          ),
        ]),
        if (_versao.isNotEmpty)
          Text('v$_versao',
                  style:
                      const TextStyle(color: MyTheme.navyLight, fontSize: 11))
              .marginOnly(top: 2),
      ],
    ).marginSymmetric(horizontal: 14);
  }
}

/// Palavra que descreve o estado do serviço, do jeito que a bolinha mostra.
String likeTextoSituacao() {
  if (Get.find<RxBool>(tag: 'stop-service').value) {
    return 'likeremote_status_stopped';
  }
  switch (stateGlobal.svcStatus.value) {
    case SvcStatus.ready:
      return 'likeremote_status_ready';
    case SvcStatus.connecting:
      return 'likeremote_status_connecting';
    default:
      return 'likeremote_status_off';
  }
}

/// Bolinha verde/amarela/vermelha do serviço.
class LikePontoOnline extends StatelessWidget {
  const LikePontoOnline();

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final parado = Get.find<RxBool>(tag: 'stop-service').value;
      final st = stateGlobal.svcStatus.value;
      final cor = parado || st == SvcStatus.connecting
          ? kColorWarn
          : (st == SvcStatus.ready
              ? const Color.fromARGB(255, 50, 190, 166)
              : const Color.fromARGB(255, 224, 79, 95));
      return Container(
        width: 8,
        height: 8,
        decoration: BoxDecoration(color: cor, shape: BoxShape.circle),
      );
    });
  }
}

/// Cartão de boas-vindas no alto da área principal.
class LikeHeroCard extends StatelessWidget {
  const LikeHeroCard({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      constraints: const BoxConstraints(maxWidth: 860),
      decoration: BoxDecoration(
        borderRadius: const BorderRadius.all(Radius.circular(16)),
        gradient: const LinearGradient(
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
          colors: [MyTheme.navy, Color(0xFF1B6FA8)],
        ),
      ),
      child: ClipRRect(
        borderRadius: const BorderRadius.all(Radius.circular(16)),
        child: Stack(
          children: [
            Positioned(
              right: -18,
              top: -14,
              child: Opacity(
                opacity: 0.16,
                child: SvgPicture.asset('assets/icon_dark.svg',
                    width: 120, height: 120),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(22, 18, 22, 18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(translate('likeremote_hero_title'),
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 21,
                          fontWeight: FontWeight.w600)),
                  const SizedBox(height: 6),
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 520),
                    child: Text(translate('likeremote_hero_sub'),
                        style: const TextStyle(
                            color: Colors.white70, fontSize: 13, height: 1.35)),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class LikeRailButton extends StatelessWidget {
  final IconData icon;
  final String tip;
  final bool selected;
  final bool comNome;
  final VoidCallback onTap;
  const LikeRailButton(
      {required this.icon,
      required this.tip,
      required this.selected,
      required this.onTap,
      this.comNome = false});

  @override
  Widget build(BuildContext context) {
    final hover = false.obs;
    return Tooltip(
      message: translate(tip),
      waitDuration: const Duration(milliseconds: 400),
      preferBelow: false,
      child: InkWell(
        onTap: onTap,
        onHover: (v) => hover.value = v,
        borderRadius: BorderRadius.circular(10),
        child: Obx(() {
          final h = hover.value; // lido sempre: o Obx exige um observável
          final cor = selected || h ? Colors.white : MyTheme.navyLight;
          final fundo = BoxDecoration(
            color: selected
                ? MyTheme.cyan.withOpacity(0.25)
                : (h ? Colors.white10 : Colors.transparent),
            borderRadius: BorderRadius.circular(10),
          );
          if (!comNome) {
            return Container(
              width: 42,
              height: 42,
              margin: const EdgeInsets.symmetric(vertical: 4),
              decoration: fundo,
              child: Icon(icon, size: 21, color: cor),
            );
          }
          return Container(
            height: 42,
            margin: const EdgeInsets.fromLTRB(11, 3, 11, 3),
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: fundo,
            child: Row(children: [
              Icon(icon, size: 20, color: cor),
              const SizedBox(width: 12),
              Expanded(
                child: Text(translate(tip),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                        color: cor,
                        fontSize: 13,
                        fontWeight:
                            selected ? FontWeight.w600 : FontWeight.w400)),
              ),
            ]),
          );
        }),
      ),
    );
  }
}

class LikeAccountButton extends StatelessWidget {
  final bool comNome;
  const LikeAccountButton({this.comNome = false});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final name = gFFI.userModel.displayNameOrUserName;
      final logged = gFFI.userModel.isLogin;
      return Tooltip(
        message: logged ? name : translate('Login'),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: () => logged
              ? DesktopTabPage.onAddSetting(initialPage: SettingsTabKey.account)
              : loginDialog(),
          child: Row(
            mainAxisAlignment:
                comNome ? MainAxisAlignment.start : MainAxisAlignment.center,
            children: [
              Container(
                width: 32,
                height: 32,
                margin: EdgeInsets.only(top: 8, left: comNome ? 16 : 0),
                decoration: BoxDecoration(
                  color: logged ? MyTheme.cyan : Colors.white10,
                  shape: BoxShape.circle,
                ),
                alignment: Alignment.center,
                child: logged
                    ? Text(
                        name.isEmpty
                            ? '?'
                            : name.characters.first.toUpperCase(),
                        style: const TextStyle(
                            color: Colors.white,
                            fontSize: 14,
                            fontWeight: FontWeight.w600))
                    : const Icon(Icons.person_outline,
                        size: 18, color: MyTheme.navyLight),
              ),
              if (comNome)
                Expanded(
                  child: Text(logged ? name : translate('Login'),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                              color: Colors.white70, fontSize: 13))
                      .marginOnly(left: 10, top: 8),
                ),
            ],
          ),
        ),
      );
    });
  }
}
