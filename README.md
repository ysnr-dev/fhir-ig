# fhir-ig

[fhir-client](https://github.com/ysnr-dev/fhir-client) が上流 FHIR サーバーに作成する FHIR R4 リソースの仕様を、
FHIR Shorthand(FSH)で記述した実装ガイド(IG)です。
`main` ブランチへの push で GitHub Actions がビルドし、GitHub Pages に公開します。

- 公開先: https://ysnr-dev.github.io/fhir-ig/
- canonical: `http://fhir-client.local`(fhir-client のコードが出す Extension / CodeSystem の URL と一致させている)

## 構成

```
fhir-ig/
├── sushi-config.yaml        # IG の定義(id / canonical / 依存 / ページ / メニュー)
├── ig.ini
├── input/
│   ├── fsh/
│   │   ├── aliases.fsh  rulesets.fsh  namingsystems.fsh
│   │   ├── terminology/     # CodeSystem と対の ValueSet(ドメインごと)
│   │   ├── extensions/      # Extension(ドメインごと)
│   │   ├── profiles/        # Profile(オーダー / Task / 薬剤 / 実施記録 / 結果 / 記録 / パス / 管理 / 予約)
│   │   └── examples/        # 例(具象プロファイルごとに 1 件以上)
│   └── pagecontent/         # 本文ページ(Markdown、日本語)
├── _installdeps.sh          # 公開レジストリに無い依存パッケージを ~/.fhir/packages に展開
├── _updatepublisher.sh      # IG Publisher(publisher.jar)のダウンロード
├── _build.sh                # sushi → IG Publisher(-tx n/a)
├── _docker.sh               # hl7fhir/ig-publisher-base コンテナで _build.sh を実行
└── .github/workflows/publish.yml
```

## 依存パッケージ

| パッケージ | バージョン | 入手先 |
|---|---|---|
| jpfhir.jp.core(JP Core) | 1.2.0 | https://jpfhir.jp/fhir/core/1.2.0/package.tgz |
| jpfhir-terminology(.r4) | 1.4.0 | https://jpfhir.jp/fhir/core/terminology/jpfhir-terminology.r4-1.4.0.tgz |
| hl7.fhir.uv.sdc(SDC) | 3.0.0 | packages.fhir.org(SUSHI / IG Publisher が自動で取得) |

JP Core と jpfhir-terminology は公開パッケージレジストリ(packages.fhir.org)には無いため、`_installdeps.sh` でダウンロードして
`~/.fhir/packages/<name>#<version>/package` に展開します(SUSHI と IG Publisher が共用するキャッシュ)。

## ビルド

### FSH だけを検査する(速い)

```bash
npm install -g fsh-sushi   # 初回。node 22 以上
./_installdeps.sh          # 初回
sushi .                    # fsh-generated/ に FHIR JSON を出力
```

ホストに node が無いときは、IG Publisher のコンテナに入っている SUSHI を使えます(1 分ほど)。

```bash
./_installdeps.sh          # 初回
docker run --rm -v "$PWD":/src -v "$HOME/.fhir":/home/publisher/.fhir -w /src \
  hl7fhir/ig-publisher-base:latest sushi .
```

### IG 全体をビルドする(Docker)

ホストに Java 17 以上が無くても、IG Publisher 同梱のコンテナでビルドできます。

```bash
./_docker.sh               # output/index.html と output/qa.html ができる(7 分前後。初回はイメージと publisher.jar の取得が加わる)
open output/index.html
```

バインドマウント上で IG Publisher を動かすと Docker Desktop for Mac では数万ファイルの書き込みが極端に遅い(2 時間以上)ため、
`_docker.sh` はリポジトリをコンテナ内のディスクにコピーしてビルドし、`output/` だけホストに書き戻します。
`IG_HEAP=4g ./_docker.sh` でヒープを変えられます(既定 3g。Jekyll と合わせて Docker Desktop のメモリは 6 GB 以上)。
最後の Jekyll(`Jekyll: Generating...` の直後)で `Killed`(exit 137)になるのは Docker 全体のメモリ不足です。fhir-client・fhir-server の開発コンテナを動かしたままだと 8 GB でも足りないことがあるので、ビルドの間だけ `docker compose stop` で止めます(ヒープを増やすと Jekyll の分が減って逆効果)。
fhir-client の開発コンテナと同居させると、長く動いた Vite(frontend)が 1.5 GB ほど使って Jekyll の段階で kill される(exit 137)ことがあります。そのときは `docker compose restart frontend` で空けてから実行します。

### IG 全体をビルドする(ホスト)

Java 17 以上・jekyll・sushi がある環境では `./_build.sh` を直接実行します。

## 公開(GitHub Pages)

1. GitHub にリポジトリ `ysnr-dev/fhir-ig` を作り、`git remote add origin git@github-ysnr:ysnr-dev/fhir-ig.git` で紐付ける。
2. リポジトリの Settings → Pages → Build and deployment → Source を **GitHub Actions** にする。
3. `main` に push すると `.github/workflows/publish.yml` が SUSHI → IG Publisher → Pages デプロイを行う。
   Pull Request ではビルドだけ行い、デプロイしない。
4. ビルド結果の QA(エラー / 警告数)は Actions の Job Summary に出る。`qa.html` は公開先の `/qa.html`。

ビルドが失敗するのは SUSHI のエラーと IG Publisher の異常終了だけで、IG Publisher の QA のエラー・警告では失敗しません。
QA に残るエラーは、処方・注射ヘッダの prr-1、jpfhir-terminology に無い MEDIS コード、
テンプレートの questionnaire-itemControl の system、様式テンプレートの Questionnaire の url の形、レジメンの PlanDefinition の url の形(適用の instantiatesUri と同じ `http://fhir-client.local/regimen/{code}` で、canonical/PlanDefinition/{id} の形にならない)、院内マスタ由来コードへの narrative リンク、
病理の検体個数の UCUM 注釈コード `{piece}`(用語サーバー無しの検証では未知のコードになり、それに続いて検体のプロファイルとの一致も失敗と出る)だけです。

## 書き方の規約

- Extension / CodeSystem の `Id` は fhir-client が出す URL の末尾と完全に一致させる(`Id: order-department` → `http://fhir-client.local/StructureDefinition/order-department`)。
- Profile の `Id` は `fc-<resource>-<variant>`、`Name` は `FC_<Resource>_<Variant>`。
- コードが列挙されている CodeSystem は `content = #complete` + 日本語 display + 対の ValueSet(`<id>-vs`)。院内マスタ由来は `content = #not-present`。
- 例の `Id` は `package/example/<resourceType>-<Id>.json` が 100 バイト未満に収まる長さにする(IG Publisher がパッケージを tar に書くときの上限で、超えると Generate Native Outputs で異常終了する。`MedicationAdministration` のような長い型名では Id を 50 字ほどに抑える)。
- 具象プロファイルには必ず 1 件以上の例を書く(IG Publisher がプロファイルで検証するので、FSH がアプリの出力と合っているかの主な確認手段)。
- 本文・Title・display は日本語。全アーティファクトに `language = ja` を付ける(`FCMeta` に含まれる。無いと `i18n-default-lang: ja` の展開表で「Display (ja)」列が空になる)。
- 例はアプリの build 関数の出力をそのまま写す(`code.text`、`lastModified`、`description` のように常に出る要素を省かない。コードの値はマスタ・seed にある実際の形にする)。
- アプリが条件付きでしか出さない要素を `1..1` にしない(入外区分の category、診療科コードの identifier など、画面で未選択にできるものは `0..1 MS`)。
- CodeSystem の display はアプリのコードにある表示名と一字一句合わせる(pattern に display を入れると `display-warnings` でも救われない)。
- 例で名前付きスライスの拡張と URL 直書きの拡張を混ぜるときは、名前付きを先に書き、直書きは `extension[1]` から番号を振る(`extension[0]` や `[+]` は名前付きスライスと衝突する)。
- 入れ子の `Questionnaire.item.item` には親プロファイルのスライス名が効かないので、拡張は URL 直書きにする。
- LOINC など手元のパッケージに無い外部の CodeSystem のコードを列挙した ValueSet は作らない(`-tx n/a` のビルドでは展開できず、QA に `No server available` のエラーが出る)。`terminology.hl7.org` の CodeSystem(`v2-0074`・`v3-ActCode` など)はパッケージに入っているので列挙してよい(`FCPathoReportCategoryVS`・`FCCareSettingVS`)。外部のコードが混ざる要素は binding を付けず、`^short` と Description に使うコードを書く。
- オーダーなどのリソース構造は、罫線の木(``` ブロック)ではなく階層付きの HTML 表(`<table class="grid" style="clear: both;">`、列は リソース / プロファイル / 参照 / 主な要素・備考)で書く。1 列目は灰色の罫線(`├` `└` `│`)で字下げし、プロファイルは `StructureDefinition-<Id>.html` へのリンク、要素名は `<code>` にする。参照は 1 件ずつ `<span style="white-space: nowrap;">` で包み、`<code>` の後ろの空白は `&nbsp;` にする(テンプレートの `table code { white-space: normal; }` で `code` の直後から折り返すため)。既存のページの表を写して書き足す。
- 構造の表の直前には Mermaid の関連図を置く(`<div style="overflow: hidden;"><pre class="language-mermaid"><code class="language-mermaid">flowchart BT …</code></pre></div>`。テンプレートの mermaid-init.js が描く。外側の div は、右に浮いたページ目次の横の幅に図を収めるため。無いと幅 100% の iframe が目次の下まで押し下げられて空白ができる)。ノードは「型名&lt;br/&gt;英語の役割」、矢印は参照元 → 参照先で要素名をラベルにし、Reference でない結び付き(contained・識別子の一致・コード)は点線、オーダーの外のリソースは `:::ext`(破線枠)。図の中は ASCII だけで書く(テンプレートの Mermaid 10.9.1 は sandbox 描画で `btoa` を使うため、日本語が 1 文字でもあると描画に失敗して高さが崩れる。`#12504;` のような実体参照も描画前に戻されるので効かない)。```` ```mermaid ```` のコードブロックは kramdown が `language-mermaid` を付けないので使えない。
