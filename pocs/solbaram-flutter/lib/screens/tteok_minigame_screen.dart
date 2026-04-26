import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/score_manager.dart';
import '../data/minigame_meta.dart';
import '../theme/app_theme.dart';
import '../widgets/beat_indicator.dart';
import '../widgets/dokkaebi_character.dart';
import '../widgets/tteok_progress_bar.dart';

/// 떡 만들기 박자 미니게임.
///
/// 메커닉 (`04-minigames/tteok-pounding.md`):
/// - BPM 100 → 140 점진 가속 (8~12 박자)
/// - 박자 도착 시점 ±0.2s = Perfect / ±0.4s = Good / 그 외 = Miss
/// - Perfect = +12% / Good = +8% / Miss = +3%
/// - 100% 도달 시 결과 화면 (별 1~3 + 떡쇠 표정 + 보상 등장 인터랙션)
///
/// 한 탭 원칙: 화면 어디든 탭 1회 = 떡 메 1번. 일시정지 버튼만 우상단.
class TteokMinigameScreen extends StatefulWidget {
  const TteokMinigameScreen({super.key});

  @override
  State<TteokMinigameScreen> createState() => _TteokMinigameScreenState();
}

enum _Judgement { perfect, good, miss }

class _TteokMinigameScreenState extends State<TteokMinigameScreen> {
  // -------- 박자 설정 --------
  static const int _maxBeats = 12; // 최대 박자 수 (떡 100% 채우는 데 필요한 상한)
  static const double _bpmStart = 100.0;
  static const double _bpmEnd = 140.0;

  // 판정 zone (sec).
  static const double _perfectWindow = 0.20;
  static const double _goodWindow = 0.40;

  // 진행도 증가량.
  static const double _gainPerfect = 0.12;
  static const double _gainGood = 0.08;
  static const double _gainMiss = 0.03;

  // -------- runtime state --------
  Timer? _frameTimer;
  Stopwatch? _clock;

  /// 현재 박자 인덱스 (0-based). _maxBeats 도달 또는 progress 100% 시 종료.
  int _beatIndex = 0;

  /// 현재 박자가 시작된 시각 (sec, _clock 기준).
  double _currentBeatStartSec = 0;

  /// 현재 박자의 길이 (sec). BPM 가속을 위해 매 박자마다 갱신.
  double _currentBeatDurationSec = 60.0 / _bpmStart;

  /// 현재 박자에서 이미 탭했는지 (한 박자에 한 번만 판정).
  bool _currentBeatTapped = false;

  /// 0.0 ~ 1.0. 떡 진행도.
  double _progress = 0.0;

  /// 콤보 카운터.
  int _comboPerfect = 0;
  int _perfectCount = 0;
  int _goodCount = 0;
  int _missCount = 0;

  /// 판정 텍스트 ID (판정마다 증가) — TweenAnimationBuilder 가 새 위젯으로 보고 다시 애니메이션.
  int _judgementTick = 0;

  /// 떡쇠 표정.
  DokkaebiExpression _dokkaebiExpression = DokkaebiExpression.idle;

  /// 떡쇠 말풍선 텍스트 (없으면 hidden).
  String _bubbleText = '어이쌰! 같이 떡 만들어볼까?';
  Timer? _bubbleHideTimer;

  /// 마지막 판정 (피드백 텍스트).
  _Judgement? _lastJudgement;
  Timer? _judgementHideTimer;

  /// 게임 종료 처리됨 플래그 (다이얼로그 중복 방지).
  bool _completed = false;
  bool _paused = false;

  @override
  void initState() {
    super.initState();
    // 짧은 인사 후 박자 시작.
    _showBubble('어이쌰! 같이 떡 만들어볼까?', durationMs: 1800);
    Future<void>.delayed(const Duration(milliseconds: 1200), _startGame);
  }

  void _startGame() {
    if (!mounted) return;
    _clock = Stopwatch()..start();
    _currentBeatStartSec = 0;
    _currentBeatDurationSec = 60.0 / _bpmStart;
    _currentBeatTapped = false;
    _beatIndex = 0;
    setState(() {
      _dokkaebiExpression = DokkaebiExpression.focus;
    });

    // ~60Hz frame loop. 박자 phase 계산 + 표정 update.
    _frameTimer = Timer.periodic(
      const Duration(milliseconds: 16),
      (_) => _onFrame(),
    );
  }

  void _onFrame() {
    if (!mounted || _paused || _completed || _clock == null) return;
    final t = _clock!.elapsedMilliseconds / 1000.0;
    final beatEnd = _currentBeatStartSec + _currentBeatDurationSec;

    // 박자 1개가 끝났는데 탭 없었으면 Miss 처리하고 다음 박자.
    if (t >= beatEnd) {
      if (!_currentBeatTapped) {
        _applyJudgement(_Judgement.miss);
      }
      _advanceToNextBeat();
    }
    // setState 로 phase 시각화 갱신.
    setState(() {});
  }

  void _advanceToNextBeat() {
    _beatIndex += 1;
    _currentBeatTapped = false;
    if (_beatIndex >= _maxBeats || _progress >= 1.0) {
      _finishGame();
      return;
    }
    // BPM 점진 가속.
    final t = _beatIndex / (_maxBeats - 1);
    final bpm = _bpmStart + (_bpmEnd - _bpmStart) * t;
    _currentBeatDurationSec = 60.0 / bpm;
    _currentBeatStartSec += _currentBeatDurationSec;
  }

  /// 박자 phase 0.0~1.0. 1.0 = 박자 도착 (target zone 진입 순간).
  double _beatPhase() {
    if (_clock == null) return 0;
    final t = _clock!.elapsedMilliseconds / 1000.0;
    final p = (t - _currentBeatStartSec) / _currentBeatDurationSec;
    return p.clamp(0.0, 1.0);
  }

  void _onTap() {
    if (_paused || _completed || _clock == null) return;
    if (_currentBeatTapped) return; // 한 박자에 한 번만.
    final t = _clock!.elapsedMilliseconds / 1000.0;
    final beatEnd = _currentBeatStartSec + _currentBeatDurationSec;
    final delta = (t - beatEnd).abs();
    _currentBeatTapped = true;

    final _Judgement j;
    if (delta <= _perfectWindow) {
      j = _Judgement.perfect;
    } else if (delta <= _goodWindow) {
      j = _Judgement.good;
    } else {
      j = _Judgement.miss;
    }
    _applyJudgement(j);
  }

  void _applyJudgement(_Judgement j) {
    switch (j) {
      case _Judgement.perfect:
        _progress = (_progress + _gainPerfect).clamp(0.0, 1.0);
        _comboPerfect += 1;
        _perfectCount += 1;
        _dokkaebiExpression = DokkaebiExpression.win;
        if (_comboPerfect >= 3 && _comboPerfect % 3 == 0) {
          _showBubble('와~ 끝내준다!', durationMs: 900);
        }
        break;
      case _Judgement.good:
        _progress = (_progress + _gainGood).clamp(0.0, 1.0);
        _comboPerfect = 0;
        _goodCount += 1;
        _dokkaebiExpression = DokkaebiExpression.focus;
        break;
      case _Judgement.miss:
        _progress = (_progress + _gainMiss).clamp(0.0, 1.0);
        _comboPerfect = 0;
        _missCount += 1;
        _dokkaebiExpression = DokkaebiExpression.lose;
        break;
    }
    _lastJudgement = j;
    _judgementTick += 1;
    _judgementHideTimer?.cancel();
    _judgementHideTimer = Timer(const Duration(milliseconds: 600), () {
      if (!mounted) return;
      setState(() {
        _lastJudgement = null;
        // win/lose 표정은 짧게 보이고 focus 로 복귀.
        if (!_completed) _dokkaebiExpression = DokkaebiExpression.focus;
      });
    });

    if (_progress >= 1.0) {
      _finishGame();
    }
    setState(() {});
  }

  void _showBubble(String text, {required int durationMs}) {
    setState(() => _bubbleText = text);
    _bubbleHideTimer?.cancel();
    _bubbleHideTimer = Timer(Duration(milliseconds: durationMs), () {
      if (!mounted) return;
      setState(() => _bubbleText = '');
    });
  }

  void _finishGame() {
    if (_completed) return;
    _completed = true;
    _frameTimer?.cancel();
    _clock?.stop();

    // 별 점수 — Perfect 비율 기반 (1~3개).
    final total = _perfectCount + _goodCount + _missCount;
    final perfectRatio = total == 0 ? 0.0 : _perfectCount / total;
    final stars = perfectRatio >= 0.7
        ? 3
        : perfectRatio >= 0.4
            ? 2
            : 1;
    final scoreEarned = stars * 100 + _perfectCount * 10;

    setState(() {
      _dokkaebiExpression = stars >= 2
          ? DokkaebiExpression.win
          : DokkaebiExpression.idle;
    });

    // 점수 기록.
    final scoreManager = context.read<ScoreManager>();
    scoreManager.recordMinigameClear(
      minigameId: kMinigameTteok,
      scoreEarned: scoreEarned,
      affectionDelta: 1,
    );

    // 결과 다이얼로그 — INTERACTION_REWARD_POP elasticOut 적용.
    Future<void>.delayed(const Duration(milliseconds: 350), () {
      if (!mounted) return;
      _showResultDialog(stars: stars, scoreEarned: scoreEarned);
    });
  }

  Future<void> _showResultDialog({
    required int stars,
    required int scoreEarned,
  }) async {
    final retry = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => _ResultDialog(
        stars: stars,
        scoreEarned: scoreEarned,
        perfectCount: _perfectCount,
        goodCount: _goodCount,
        missCount: _missCount,
      ),
    );
    if (!mounted) return;
    if (retry == true) {
      _restart();
    } else {
      Navigator.of(context).pop();
    }
  }

  void _restart() {
    setState(() {
      _beatIndex = 0;
      _progress = 0.0;
      _comboPerfect = 0;
      _perfectCount = 0;
      _goodCount = 0;
      _missCount = 0;
      _completed = false;
      _paused = false;
      _lastJudgement = null;
      _dokkaebiExpression = DokkaebiExpression.idle;
      _bubbleText = '어이쌰! 한 판 더 가자!';
    });
    Future<void>.delayed(const Duration(milliseconds: 800), () {
      if (!mounted) return;
      _startGame();
    });
  }

  void _togglePause() {
    setState(() => _paused = !_paused);
  }

  @override
  void dispose() {
    _frameTimer?.cancel();
    _bubbleHideTimer?.cancel();
    _judgementHideTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          // 배경 sprite (missing 시 cream color fallback).
          Image.asset(
            'assets/backgrounds/tteok_stage.png',
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) =>
                Container(color: const Color(0xFFF5E6C8)),
          ),
          // 가독성 overlay.
          Container(color: const Color(0xFFFFF8EC).withOpacity(0.55)),
          // 화면 어디든 탭 = 떡 메. (한 탭 원칙)
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTapDown: (_) => _onTap(),
            child: SafeArea(
              child: Stack(
                children: [
                  _buildMainColumn(context),
              // 우상단 일시정지 버튼.
              Positioned(
                top: 8,
                right: 8,
                child: IconButton(
                  iconSize: 28,
                  tooltip: _paused ? '계속' : '일시정지',
                  icon: Icon(
                    _paused ? Icons.play_arrow_rounded : Icons.pause_rounded,
                  ),
                  onPressed: _togglePause,
                ),
              ),
              // 좌상단 뒤로가기.
              Positioned(
                top: 8,
                left: 8,
                child: IconButton(
                  iconSize: 28,
                  tooltip: '마을로',
                  icon: const Icon(Icons.close_rounded),
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ),
              // 판정 텍스트 (Perfect/Good/Miss) — 0.6초 fade.
              if (_lastJudgement != null)
                Positioned(
                  top: 80,
                  left: 0,
                  right: 0,
                  child: _JudgementText(
                    key: ValueKey('judgement-$_judgementTick'),
                    j: _lastJudgement!,
                  ),
                ),
              // 일시정지 오버레이.
              if (_paused) _buildPausedOverlay(context),
            ],
          ),
        ),
      ),
        ],
      ),
    );
  }

  Widget _buildMainColumn(BuildContext context) {
    return Column(
      children: [
        const SizedBox(height: 56),
        // 진행 바.
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: TteokProgressBar(progress: _progress),
        ),
        const SizedBox(height: 8),
        // 콤보 카운터.
        if (_comboPerfect >= 2)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            decoration: BoxDecoration(
              color: AppTheme.colorAccentGold.withValues(alpha: 0.5),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              'Perfect $_comboPerfect 콤보!',
              style: const TextStyle(
                fontFamily: AppTheme.fontFamilyPretendard,
                fontWeight: FontWeight.w700,
                color: AppTheme.colorTextInk,
              ),
            ),
          ),
        const SizedBox(height: 8),
        // 박자 indicator.
        Expanded(
          child: Center(
            child: BeatIndicator(
              phase: _beatPhase(),
              size: min(MediaQuery.of(context).size.width * 0.7, 320),
            ),
          ),
        ),
        // 떡쇠 + 말풍선.
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              DokkaebiCharacter(
                expression: _dokkaebiExpression,
                size: 130,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: AnimatedOpacity(
                  duration: const Duration(milliseconds: 200),
                  opacity: _bubbleText.isEmpty ? 0 : 1,
                  child: _bubbleText.isEmpty
                      ? const SizedBox.shrink()
                      : _MiniBubble(text: _bubbleText),
                ),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Text(
            '화면 어디든 탭 = 떡 메 한 번',
            style: TextStyle(
              fontFamily: AppTheme.fontFamilyPretendard,
              fontSize: 12,
              color: AppTheme.colorTextInk.withValues(alpha: 0.5),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildPausedOverlay(BuildContext context) {
    return Positioned.fill(
      child: Container(
        color: AppTheme.colorBgCream.withValues(alpha: 0.9),
        alignment: Alignment.center,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text('일시정지',
                style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _togglePause,
              child: const Text('계속하기'),
            ),
          ],
        ),
      ),
    );
  }
}

class _MiniBubble extends StatelessWidget {
  const _MiniBubble({required this.text});
  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppTheme.colorDokkaebiMint, width: 2),
      ),
      child: Text(text, style: AppTheme.bubbleText),
    );
  }
}

class _JudgementText extends StatelessWidget {
  const _JudgementText({super.key, required this.j});
  final _Judgement j;

  @override
  Widget build(BuildContext context) {
    final text = switch (j) {
      _Judgement.perfect => 'Perfect!',
      _Judgement.good => 'Good',
      _Judgement.miss => 'Miss',
    };
    final color = switch (j) {
      _Judgement.perfect => AppTheme.colorAccentGold,
      _Judgement.good => AppTheme.colorDokkaebiMint,
      _Judgement.miss => AppTheme.colorFailPeach,
    };
    return Center(
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0.6, end: 1.0),
        duration: const Duration(milliseconds: 220),
        curve: Curves.elasticOut,
        builder: (ctx, v, child) =>
            Transform.scale(scale: v, child: child),
        child: Text(
          text,
          style: TextStyle(
            fontFamily: AppTheme.fontFamilyPretendard,
            fontWeight: FontWeight.w700,
            fontSize: 32,
            color: color,
            shadows: [
              Shadow(
                color: AppTheme.colorTextInk.withValues(alpha: 0.25),
                offset: const Offset(0, 2),
                blurRadius: 4,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// 결과 화면 다이얼로그. 별 등장 = INTERACTION_REWARD_POP elasticOut.
class _ResultDialog extends StatelessWidget {
  const _ResultDialog({
    required this.stars,
    required this.scoreEarned,
    required this.perfectCount,
    required this.goodCount,
    required this.missCount,
  });

  final int stars;
  final int scoreEarned;
  final int perfectCount;
  final int goodCount;
  final int missCount;

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: AppTheme.colorBgCream,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      title: Center(
        child: Text(
          '떡 완성!',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                color: AppTheme.colorHanbokNavy,
              ),
        ),
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // 떡쇠 + 떡.
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const DokkaebiCharacter(
                expression: DokkaebiExpression.win,
                size: 110,
              ),
              const SizedBox(width: 8),
              const Text('🍡', style: TextStyle(fontSize: 64)),
            ],
          ),
          const SizedBox(height: 12),
          // 별 1~3 — elasticOut 으로 차례 등장.
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(3, (i) {
              final filled = i < stars;
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0.0, end: filled ? 1.0 : 0.6),
                  duration: Duration(milliseconds: 300 + i * 150),
                  curve: Curves.elasticOut,
                  builder: (ctx, v, child) =>
                      Transform.scale(scale: v, child: child),
                  child: Icon(
                    filled ? Icons.star_rounded : Icons.star_border_rounded,
                    size: 56,
                    color: AppTheme.colorAccentGold,
                  ),
                ),
              );
            }),
          ),
          const SizedBox(height: 12),
          Text(
            '+$scoreEarned 점',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: AppTheme.colorHanbokNavy,
                ),
          ),
          const SizedBox(height: 4),
          Text(
            'Perfect $perfectCount · Good $goodCount · Miss $missCount',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: AppTheme.colorTextInk.withValues(alpha: 0.7),
                ),
          ),
          const SizedBox(height: 4),
          Text(
            '떡쇠 호감도 +1',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: AppTheme.colorDokkaebiMint,
                  fontWeight: FontWeight.w700,
                ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: const Text('마을로'),
        ),
        ElevatedButton(
          onPressed: () => Navigator.of(context).pop(true),
          child: const Text('한 판 더'),
        ),
      ],
    );
  }
}
