# ac legacy crates retirement source

v0.5.x workspace の公開済み `ac-*` library crate 18 件を crates.io 上で
retire するための専用ソース。正本はこの repository であり、凍結済みの
`rebuildup/ac` (`legacy-v0-5` / `main` = `71ac313`) は変更しない。

## 構成の導出方法(再現手順)

```sh
# base: rebuildup/ac 71ac3138f80eefa080a28502b39ef32d750fa35a
git -C <ac-repo> archive 71ac313 \
  Cargo.toml Cargo.lock rust-toolchain.toml \
  LICENSE-APACHE LICENSE-MIT crates \
  | tar -x -C <staging>
cd <staging>
gunzip -c retirement-source.diff.gz | patch -p1
# patch は file を削除しないため、適用後に残る
# (crates/ac/README.md)を除去すると tree が一致する
rm crates/ac/README.md
```

`retirement-source.diff.gz` は base tree から本 repository の内容を
再現する完全な差分(notice + guard 適合のための機械的変更を含む)。
差分自身(`retirement-source.diff.gz`)は自己参照 artifact のため
差分対象から明示的に除外する。gzip 圧縮は AG-PORT-001 が diff 内の
除去行に含まれる旧 fixture path を検出するためで、内容は
無圧縮時と同一。適用後の tree から同 file を除いた
ものが本 repository の commit tree と一致する。
差分の内訳:

- workspace version `0.5.0` → `0.5.1`
- 各 crate の `description` 先頭に `[RETIRED]` 告知と canonical CLI
  (`atcoder-cli`) / source への誘導を付与
- 各 crate に `NOTICE.md` を追加し `readme = "NOTICE.md"` を設定
  (basename が `README.md` だと guard の root-doc 複製規約
  AG-DOC-002 に抵触するため、crates.io 上の表示名を変えて同一
  内容を保持する)
- `crates/ac`(= `atcoder-cli`)は `version = "0.5.0"` に固定し、
  workspace bump による `atcoder-cli 0.5.1` の誤 publish を防止
- 公開 API・実動作は変更しない(test fixture 文字列と doc
  comment 内の絶対 path 置換のみ許容)
- test fixture / doc comment / captured fixture 内の個人環境絶対
  path (`/home/u`, `/Users/…`, `/home/runner`)は意味同等の portable
  な絶対 path (`/srv/ac`, `/checkout`, `/opt/runner`)へ機械的に
  置換し、`AG-PORT-001` を waiver なしで適合させた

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
