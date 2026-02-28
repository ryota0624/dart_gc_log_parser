A sample command-line application with an entrypoint in `bin/`, library code
in `lib/`, and example unit test in `test/`.

---

# GCログ構造化ツール 実装計画

## 概要

`gc.log`ファイルをパースし、GC関連のログを構造化して標準出力（infoログ）に流すツールを実装する。  
GC実行ログだけでなく、設定変更や理由行も含めて構造化出力する。

## 要件

- 入力: `gc.log`ファイル
- 出力: 構造化されたGCログ情報（JSON形式、標準出力）
- ログタイプ（log_type）フィールドを付与し、以下を区別する
  - `config`: 設定変更や理由行
  - `gc_event`: GC実行ログ行

## 構造化例

### 設定変更・理由行

```json
{
  "log_type": "config",
  "isolate": "main",
  "hard_threshold_mb": 8796093022208,
  "soft_threshold_mb": 70,
  "idle_threshold_mb": 1,
  "reason": "initial"
}
```

### GCイベント行

```json
{
  "log_type": "gc_event",
  "isolate": "main",
  "gc_type": "StartCMark",
  "reason": "old space",
  "gc_number": 1,
  "start_sec": 0.55,
  "duration_ms": 0.1,
  "new_gen": {
    "used_before": 0.0,
    "used_after": 0.0,
    "capacity_before": 0.5,
    "capacity_after": 0.5,
    "external_before": 0.0,
    "external_after": 0.0
  },
  "old_gen": {
    "used_before": 38.8,
    "used_after": 38.8,
    "capacity_before": 39.3,
    "capacity_after": 39.3,
    "external_before": 0.0,
    "external_after": 0.0
  },
  "store_buffer": {
    "before": 0,
    "after": 0
  },
  "delta_used": {
    "new": 0.0,
    "old": 0.0
  }
}
```

## 実装手順

1. `gc.log`ファイルを1行ずつ読み込む
2. 各行の種類を判定
    - 設定変更・理由行（`main: hard_threshold=...` など）は `config` としてパース
    - GCイベント行（`[ ... ]`）は `gc_event` としてパース
    - ヘッダー行や空行はスキップ
3. パースした情報をJSON形式で標準出力に出力
4. 必要に応じてエラー処理やバリデーションを実装

## 備考

- 使用言語・フレームワークは後で決定
- 出力形式や抽出項目は今後の要件追加で調整可能
