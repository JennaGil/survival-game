import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/affection_manager.dart';
import '../core/score_manager.dart';
import '../data/minigame_meta.dart';
import '../theme/app_theme.dart';
import '../widgets/dokkaebi_character.dart';

/// 마을 화면 = 미니게임 메뉴.
///
/// PoC v2 (`02a-poc-gdd.md` §2.1):
/// - 자원·시설 HUD 없음
/// - 떡쇠 캐릭터 + 말풍선 + 미니게임 카드 리스트
/// - 카드 탭 = 해당 미니게임 화면으로 (떡 만들기 1개만 available)
class VillageMenuScreen extends StatelessWidget {
  const VillageMenuScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final score = context.watch<ScoreManager>();
    final affection = context.watch<AffectionManager>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('솔바람골'),
        actions: [
          // 디버그·리셋 — 사용자 테스트 시 깨끗한 상태로 되돌리기 위함.
          IconButton(
            tooltip: '진행 초기화',
            icon: const Icon(Icons.refresh),
            onPressed: () => _confirmReset(context),
          ),
        ],
      ),
      body: Stack(
        fit: StackFit.expand,
        children: [
          // 배경 sprite (missing 시 cream color fallback).
          Image.asset(
            'assets/backgrounds/village_solbaram.png',
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) =>
                Container(color: const Color(0xFFF5E6C8)),
          ),
          // 가독성 overlay — 텍스트 위에 cream 반투명.
          Container(color: const Color(0xFFFFF8EC).withOpacity(0.55)),
          SafeArea(
        child: Column(
          children: [
            // 1. 떡쇠 + 말풍선 영역.
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
              child: _DokkaebiGreeting(line: affection.greetingLine()),
            ),
            // 2. 점수 / 호감도 / 클리어 카운트 stat strip.
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: _StatStrip(
                totalScore: score.totalScore,
                affection: affection.affection,
                tteokClears: score.clearCountFor(kMinigameTteok),
              ),
            ),
            const SizedBox(height: 12),
            // 3. 미니게임 카드 리스트.
            Expanded(
              child: ListView.separated(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                itemCount: kMinigameCatalog.length,
                separatorBuilder: (_, __) => const SizedBox(height: 12),
                itemBuilder: (ctx, i) =>
                    _MinigameCard(meta: kMinigameCatalog[i]),
              ),
            ),
          ],
        ),
      ),
        ],
      ),
    );
  }

  Future<void> _confirmReset(BuildContext context) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('진행 초기화'),
        content: const Text('점수·호감도·도감을 모두 지울까요?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('취소'),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('초기화'),
          ),
        ],
      ),
    );
    if (ok == true && context.mounted) {
      await context.read<ScoreManager>().reset();
    }
  }
}

class _DokkaebiGreeting extends StatelessWidget {
  const _DokkaebiGreeting({required this.line});

  final String line;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        const DokkaebiCharacter(
          expression: DokkaebiExpression.idle,
          size: 110,
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _SpeechBubble(text: line),
        ),
      ],
    );
  }
}

class _SpeechBubble extends StatelessWidget {
  const _SpeechBubble({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: AppTheme.colorDokkaebiMint,
          width: 2,
        ),
        boxShadow: [
          BoxShadow(
            color: AppTheme.colorTextInk.withValues(alpha: 0.06),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Text(text, style: AppTheme.bubbleText),
    );
  }
}

class _StatStrip extends StatelessWidget {
  const _StatStrip({
    required this.totalScore,
    required this.affection,
    required this.tteokClears,
  });

  final int totalScore;
  final int affection;
  final int tteokClears;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _StatCell(
            label: '총점',
            value: '$totalScore',
            color: AppTheme.colorHanbokNavy,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _StatCell(
            label: '떡쇠 호감도',
            value: '$affection',
            color: AppTheme.colorDokkaebiMint,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _StatCell(
            label: '떡 만든 횟수',
            value: '$tteokClears',
            color: AppTheme.colorAccentGold,
          ),
        ),
      ],
    );
  }
}

class _StatCell extends StatelessWidget {
  const _StatCell({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color.withValues(alpha: 0.4)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              fontFamily: AppTheme.fontFamilyPretendard,
              fontSize: 12,
              color: AppTheme.colorTextInk.withValues(alpha: 0.7),
            ),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style: TextStyle(
              fontFamily: AppTheme.fontFamilyPretendard,
              fontWeight: FontWeight.w700,
              fontSize: 20,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}

class _MinigameCard extends StatelessWidget {
  const _MinigameCard({required this.meta});

  final MinigameMeta meta;

  @override
  Widget build(BuildContext context) {
    final available = meta.status == MinigameStatus.available;
    return Material(
      color: available
          ? Colors.white
          : AppTheme.colorBgCream.withValues(alpha: 0.6),
      borderRadius: BorderRadius.circular(16),
      // ux-motif.md §3.1 탭 ripple — splashColor 는 ThemeData 에서 gold 적용됨.
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: available ? () => _onTap(context) : null,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: available
                  ? AppTheme.colorDokkaebiMint
                  : AppTheme.colorTextInk.withValues(alpha: 0.15),
              width: 2,
            ),
          ),
          child: Row(
            children: [
              // 좌측 아이콘 — available 은 떡 이모지, coming soon 은 자물쇠.
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: available
                      ? AppTheme.colorAccentGold.withValues(alpha: 0.5)
                      : AppTheme.colorTextInk.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(12),
                ),
                alignment: Alignment.center,
                child: Text(
                  available ? '🍡' : '🔒',
                  style: const TextStyle(fontSize: 24),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      meta.displayName,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      meta.tagline,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: AppTheme.colorTextInk.withValues(alpha: 0.7),
                          ),
                    ),
                  ],
                ),
              ),
              Icon(
                available ? Icons.play_arrow_rounded : Icons.lock_outline,
                color: available
                    ? AppTheme.colorHanbokNavy
                    : AppTheme.colorTextInk.withValues(alpha: 0.4),
                size: 28,
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _onTap(BuildContext context) {
    if (meta.id == kMinigameTteok) {
      Navigator.pushNamed(context, '/tteok');
    }
  }
}
