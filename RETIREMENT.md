# ac legacy crates retirement source

v0.5.x workspace の公開済み `ac-*` library crate 18 件を crates.io 上で
retire するための専用ソース。正本はこの repository であり、凍結済みの
`rebuildup/ac` (`legacy-v0-5` / `main` = `71ac313`) は変更しない。

## provenance の検証方法(公開実行時にその場で計算)

patch artifact は保存しない。base commit と本 repository の確定
commit という 2 つの Git commit から差分をその場で計算し、
package source の provenance を検証する。

```sh
# 1. base subset を展開 (rebuildup/ac の 71ac313)
git clone --filter=blob:none https://github.com/rebuildup/ac /tmp/ac-base
#   または既存 clone で git fetch し同 commit を使う
git -C /tmp/ac-base archive 71ac3138f80eefa080a28502b39ef32d750fa35a \
  Cargo.toml Cargo.lock rust-toolchain.toml \
  LICENSE-APACHE LICENSE-MIT crates \
  | tar -x -C /tmp/ret-base

# 2. 本 repository を展開
git clone https://github.com/rebuildup/ac-legacy-retirement /tmp/ret-final

# 3. 差分を計算して内容を照合
diff -r /tmp/ret-base /tmp/ret-final
```

期待される差分は以下のみであり、これ以外の差異があれば provenance
不一致として公開を中止する:

- `Cargo.toml` / `Cargo.lock` / 各 crate の `Cargo.toml`:
  workspace version `0.5.0` → `0.5.1`、`description` 先頭に
  `[RETIRED]` 告知と canonical CLI (`atcoder-cli`) / source への
  誘導、`readme = "NOTICE.md"` を設定
- 19 crate 分の `NOTICE.md` 追加、`crates/ac/README.md` 削除
  (basename が `README.md` だと guard の root-doc 複製規約
  AG-DOC-002 に抵触するため、crates.io 上の表示名を `NOTICE.md`
  に変えて同一内容を保持する)
- `crates/ac`(= `atcoder-cli`)は `version = "0.5.0"` に固定し、
  workspace bump による `atcoder-cli 0.5.1` の誤 publish を防止
- test fixture / doc comment / captured fixture 内の個人環境絶対
  path (`/home/u`, `/Users/…`, `/home/runner`)を意味同等の portable
  な絶対 path (`/srv/ac`, `/checkout`, `/opt/runner`)へ機械的に
  置換。対象は `crates/ac-session/src/{resolve,session}.rs` の
  `#[cfg(test)]` fixture、`crates/ac/src/tui/ui/algorithm.rs` の
  doc comment、`crates/ac-network/tests/fixtures/pages/contest_rules.html`
- 追加 file: `.gitignore`、`quality-profile.yaml`、`scripts/`、
  `RETIREMENT.md`(本 file)

公開 API・実動作は変更しない(test fixture 文字列と doc comment 内の
絶対 path 置換のみ許容)。

## 検証

```sh
guard check   # exit 0(waiver なし)
# clean な commit tree で 18 crate すべて:
cargo publish --manifest-path crates/<crate>/Cargo.toml --locked --dry-run
```

## 公開手順(承認後のみ実行)

前提: crates.io 上で各 crate の owner 権限を持つ credential
(`CARGO_REGISTRY_TOKEN` 等)が利用可能であること。

```sh
cargo publish --manifest-path crates/<crate>/Cargo.toml --locked --dry-run
# 全 18 crate で dry-run PASS を確認してから実 publish
cargo publish --manifest-path crates/<crate>/Cargo.toml --locked
```

対象 18 crate(公開順は任意。依存 req は既公開の 0.5.0 で充足される
ため順序に依存しない。決定的な順序として名前順を推奨):

```
ac-algorithm ac-analysis ac-binding ac-daemon ac-fit ac-frontend
ac-heuristic ac-iogen ac-ipc ac-llbc ac-llbc-extract ac-llbc-lowering
ac-max ac-network ac-resource ac-services ac-session ac-spec
```

## 公開後の確認

```sh
curl -sS -A "ac-legacy-retirement" \
  https://crates.io/api/v1/crates/<crate>/<version>
# version 0.5.1・description の [RETIRED] 表記・readme 内容を確認
```

yank・削除は行わない。過去 version (0.5.0 以下)と `legacy-v0-5` は
そのまま保存する。
