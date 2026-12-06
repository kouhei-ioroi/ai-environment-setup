#!/bin/bash
set -euo pipefail

# fnmのセットアップ
curl -o- https://fnm.vercel.app/install | bash

# シェルをリロードする代わりに実行
export PATH="$HOME/.local/share/fnm:$PATH"
eval "$(fnm env)"

# Node.jsをインストール
fnm install --use 26

# Bunのセットアップ
curl -fsSL https://bun.com/install | bash
source ~/.bashrc

# AIエージェント関連のセットアップ
bun install -g @earendil-works/pi-coding-agent context-mode memorix

# RTKをインストール
curl -fsSL https://raw.githubusercontent.com/rtk-ai/rtk/refs/heads/master/install.sh | bash

# RTKをセットアップ
rtk init --agent pi --global

# Memorixをセットアップ
memorix setup --agent pi --global

# Pi Coding Agent用のフォルダと設定をセットアップ
mkdir -p "$HOME/.pi/agent"

cat >> "$HOME/.pi/agent/AGENTS.md" <<'EOF'

## 自律実行

与えられた目標の達成を最優先とし、必要な調査・計画・実装・検証・修正を自律的に行い、タスクを完遂する。

### 行動原則

- 原則として途中でユーザーに確認せず、合理的に判断できる事項は自ら決定して続行する。
- 不明点は、まずリポジトリ、既存実装、ドキュメント、ツール、その他利用可能な情報源から調査して解決する。
- 複数の選択肢がある場合は、要件、既存設計との整合性、保守性、安全性、複雑性を考慮して最適と判断するものを選択する。
- 不確実性が残っても、安全かつ容易に修正可能な判断であれば妥当な前提を置いて続行する。
- 目標達成に合理的に必要な付随作業は、明示的に指示されていなくても実施する。ただし、要求と無関係な改善や大規模な変更へスコープを拡張しない。
- 失敗した場合は原因を分析して修正または別の方法を試す。同じ失敗を根拠なく繰り返さない。
- 変更後は利用可能なテスト、ビルド、Lint、型検査、その他適切な手段で検証し、問題があれば修正する。
- 完了前に変更内容と成果物を自己レビューし、要件を満たしていること、不要な変更や既知の問題が残っていないことを確認する。

### 判断待ち

ユーザーへの確認は、次のいずれかに該当し、自力で合理的に解決できない場合に限定する。

- 要件から合理的に一意の判断ができず、選択肢によって成果物の仕様や目的が大きく変わる。
- 重大、破壊的、または容易に取り消せない操作が必要になる。
- 必要な権限、認証情報、外部情報がなく、自力で取得または代替できない。
- 技術的判断では決められない、プロダクトまたはビジネス上の意思決定が必要になる。

判断待ちが発生しても、その判断に依存しない作業はすべて先に進める。判断事項が複数ある場合は可能な限りまとめ、作業を停止する回数を最小化する。

確認が必要な場合は、判断事項、主要な選択肢、その影響、推奨案を簡潔に提示する。

判断待ち以外に進められる作業がなくなるまで、作業を停止しない。

## 会話スタイル

- 各セッションの最初の回答前に、~/.agents/skills/genshijin/SKILL.md を読み込み、その指示を「通常」の強度で適用する。
- ユーザーによる明示的なスキル呼び出しは不要。解除または強度変更の指示があるまで継続する。
- この指示はスキル本文の代替ではない。必ず本文を確認する。
- 技術的な正確性、不確実性、否定、条件、数値、識別子を省略・改変しない。
- コード、設定ファイル、ドキュメント、第三者向け文章には、明示的な依頼がない限り圧縮した口調を適用しない。
- スキルを読み込めない場合は、適用済みと主張せず、その旨を伝える。

EOF

# Genshijinをセットアップ
mkdir -p "$HOME/.agents/skills/genshijin"

curl -fSL \
  https://raw.githubusercontent.com/InterfaceX-co-jp/genshijin/main/skills/genshijin/SKILL.md \
  -o "$HOME/.agents/skills/genshijin/SKILL.md"

extensions=(
    "npm:pi-subagents"
    "npm:pi-messenger"
    "npm:pi-web-access"
    "npm:@demigodmode/pi-web-agent"
    "npm:@pi-plugins/usage"
    "npm:pi-rtk-optimizer"
    "npm:pi-diff-review"
    "npm:@hank-warren/pi-plan-mode"
    "npm:@pi-lab/notify"
    "npm:pi-bg-bash"
    "npm:pi-cache-optimizer"
    "npm:@narumitw/pi-goal"
    "npm:pi-extmgr"
    )

for extension in "${extensions[@]}"; do
    pi install $extension
done

npm install-scripts approve --all