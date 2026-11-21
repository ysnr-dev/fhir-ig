### 留置物の持ち方

患者の体に入っている管(中心静脈カテーテル・末梢ライン・尿道カテーテル・胃管・ドレーン・気管チューブなど)は、1 本ずつ台帳として記録します。留置 1 件 = 挿入の Procedure 1 件で、管の実体は Device、刺入部観察は Observation です。いずれもオーダーには属さず、ServiceRequest・Task・Provenance を持ちません。区分が中心静脈・尿路・気道の留置には、デバイス関連感染の判定 Observation が `partOf` で付くことがあります([医療関連感染サーベイランス](hai-surveillance.html))。

<div style="overflow: hidden;"><pre class="language-mermaid"><code class="language-mermaid">flowchart BT
  PR["Procedure&lt;br/&gt;line / drain"]
  DV["Device&lt;br/&gt;tube"]
  OB["Observation&lt;br/&gt;site check"]
  PT["Patient"]:::ext
  EN["Encounter&lt;br/&gt;admission"]:::ext
  PC["Practitioner&lt;br/&gt;inserter / observer"]:::ext
  PR -- "focalDevice.manipulated" --> DV
  OB -- partOf --> PR
  PR -- subject --> PT
  DV -- patient --> PT
  PR -- encounter --> EN
  PR -- "performer.actor" --> PC
  OB -- performer --> PC
  classDef ext stroke-dasharray: 4 3
</code></pre></div>

<table class="grid" style="clear: both;">
<thead><tr><th>リソース</th><th>プロファイル</th><th>参照</th><th>主な要素・備考</th></tr></thead>
<tbody>
<tr><td style="white-space: nowrap;"><b>Procedure</b> 留置</td><td><a href="StructureDefinition-fc-line-drain-procedure.html">FC_LineDrainProcedure</a></td><td><span style="white-space: nowrap;"><code>subject</code>&nbsp;→&nbsp;患者</span><br><span style="white-space: nowrap;"><code>encounter</code>&nbsp;→&nbsp;入院</span><br><span style="white-space: nowrap;"><code>performer.actor</code>&nbsp;→&nbsp;挿入者</span></td><td><code>category</code> = <code>procedure-category#line-drain</code><br><code>code</code> = 種別(<code>line-drain-type</code>)+ 区分(<code>line-drain-kind</code>)<br><code>performedPeriod</code> = 挿入〜抜去<br><code>outcome</code> = 抜去の区分(<code>line-drain-removal</code>)<br><code>bodySite.text</code> / <code>reasonCode.text</code> / <code>note</code> / <code>order-department</code></td></tr>
<tr><td style="white-space: nowrap;"><span style="white-space: pre; color: #888;">├ </span><b>Device</b> 管</td><td><a href="StructureDefinition-fc-line-drain-device.html">FC_LineDrainDevice</a></td><td><span style="white-space: nowrap;"><code>patient</code>&nbsp;→&nbsp;患者</span></td><td>留置の <code>focalDevice.manipulated</code> が指す<br><code>type</code> = 種別(<code>line-drain-type</code>)<br><code>deviceName</code> = 製品名 / <code>lotNumber</code> / <code>property</code> = サイズ</td></tr>
<tr><td style="white-space: nowrap;"><span style="white-space: pre; color: #888;">└ </span><b>Observation</b> 刺入部観察(観察 1 回に 1 件)</td><td><a href="StructureDefinition-fc-line-drain-site-observation.html">FC_LineDrainSiteObservation</a></td><td><span style="white-space: nowrap;"><code>partOf</code>&nbsp;→&nbsp;留置</span><br><span style="white-space: nowrap;"><code>performer</code>&nbsp;→&nbsp;観察者</span></td><td><code>category</code> = 本 IG の <code>observation-category#line-drain-site</code><br><code>code</code> = <code>line-drain-site-finding#site-check</code><br><code>component[]</code> = 入力した観察項目</td></tr>
</tbody>
</table>

### 留置(Procedure)

- `category` = `http://fhir-client.local/CodeSystem/procedure-category#line-drain`。オーダーの実施記録(`order-type`)とは別の体系で、台帳はこの category で検索します。
- `code.coding` は種別(`line-drain-type`。院内の留置物種別マスタの code と登録時点の名称)と区分(`line-drain-kind`)の 2 つで、`code.text` = 種別の名称です。区分はマスタを引かずに系統(中心静脈・尿路・気道のデバイス日数など)を分けるための写しです。
- `focalDevice[0]`: `action` = `device-action#implanted`、`manipulated` = Device(`display` = 「製品名 サイズ」)。上流に focalDevice を辿る検索が無いので、一覧・患者帯・経過表は Device を読まずにこの display を使います。
- 部位(`bodySite[0].text`)・挿入者(`performer[0].actor`)・目的(`reasonCode[0].text`)・挿入時のコメント(`note[0].text`)・登録した診療科(`order-department`)・入院(`encounter`)は、あるときだけ持ちます。

| 画面の状態 | `status` | `performedPeriod.end` | `outcome` |
|---|---|---|---|
| 留置中 | in-progress | 無し | 無し |
| 抜去済 | completed | 抜去日時 | 抜去の区分 |
| 誤登録 | entered-in-error | 変えない | 変えない |

- 新規登録は Device と Procedure を 1 つの transaction で POST します(Procedure は Device を fullUrl の `urn:uuid` で指す)。編集は両方を同じ transaction で PUT し(`If-Match`)、状態・抜去・診療科・入院は元の値を引き継ぎます。
- 抜去は読んだ Procedure を書き換えて PUT します(`status` = completed、`performedPeriod.end`、`outcome`、抜去時のコメントは `note[1].text`)。抜去の取消は `end`・`outcome`・`note[1]` を外して in-progress に戻します。
- 誤登録は `entered-in-error` にし、削除しません。Device と観察は残りますが台帳には出ません。

抜去の区分(`line-drain-removal`): planned 計画抜去 / self 自己抜去 / accidental 事故抜去 / infection 感染疑い / occlusion 閉塞・不良 / other その他。self と accidental を計画外抜去として数えます。

### 管(Device)

挿入ごとに 1 件作ります(同じ製品を 2 本入れても別の Device)。`meta.profile` = JP_Device、`status` = active(抜去後も変えない)、`type` = 留置の `code.coding` の先頭と同じ種別、`patient` = 患者。製品名(`deviceName[0]`、type = user-friendly-name)・ロット(`lotNumber`)・サイズ(`property[0]`、`type.text` = サイズ、`valueCode[0].text` = 「7Fr」など。単位が Fr / G / mm と混ざるので文字列)は、あるときだけ持ちます。

### 刺入部観察(Observation)

台帳の行から直接書き、看護指示は経由しません。留置との結び付きは `partOf` だけで、台帳の検索が `_revinclude=Observation:part-of` で観察を一緒に読みます。`encounter` は留置の Procedure の入院です。書き直しは同じ id の PUT、削除は DELETE です。

| component.code | 項目 | 値 |
|---|---|---|
| redness | 発赤 | valueCodeableConcept: none なし / mild 軽度 / marked 著明 |
| swelling | 腫脹 | 同上 |
| pain | 疼痛 | 同上 |
| exudate | 滲出液 | 同上 |
| fixation | 固定 | valueCodeableConcept: ok 良 / loose 緩み / detached 外れ |
| patency | 開通性 | valueCodeableConcept: ok 良 / sluggish 不良 / occluded 閉塞(区分が中心静脈・末梢静脈・動脈・尿路・消化管・ドレーンの管だけ) |
| dressing | ドレッシング交換 | valueBoolean = true(交換したときだけ) |

- component は入力した項目だけを持ちます。code・値はどちらも `line-drain-site-finding` です。
- 所見・処置は `note[0].text`。component と note のどちらか 1 つは必ずあります。
- 観察者(`performer`)の既定はログイン中の医療従事者です。

### 例

- [留置(留置中)](Procedure-example-line-drain-procedure.html) / [留置(抜去済)](Procedure-example-line-drain-procedure-removed.html)
- [管](Device-example-line-drain-device.html) / [管(製品名・ロットなし)](Device-example-line-drain-device-removed.html)
- [刺入部観察](Observation-example-line-drain-site-observation.html)
