### 判定の持ち方

医療関連感染のサーベイランスでは、手術部位感染(SSI)とデバイス関連感染(中心ライン関連血流感染 CLABSI・カテーテル関連尿路感染 CAUTI・人工呼吸器関連肺炎 VAP)の判定を記録します。感染の判定 1 件 = Observation 1 件で、対象の Procedure を `partOf` で指します。手術部位感染の対象は手術の実施記録のハブ、デバイス関連感染の対象は留置です。判定はオーダーに属さず、ServiceRequest・Task・Provenance を持ちません。

<div style="overflow: hidden;"><pre class="language-mermaid"><code class="language-mermaid">flowchart BT
  OS["Observation&lt;br/&gt;SSI judgment"]
  OD["Observation&lt;br/&gt;device infection judgment"]
  SP["Procedure&lt;br/&gt;surgery hub"]:::ext
  LP["Procedure&lt;br/&gt;line / drain"]:::ext
  PT["Patient"]:::ext
  EN["Encounter&lt;br/&gt;admission"]:::ext
  PC["Practitioner&lt;br/&gt;judge"]:::ext
  OS -- partOf --> SP
  OD -- partOf --> LP
  OS -- subject --> PT
  OD -- subject --> PT
  OD -- encounter --> EN
  OS -- performer --> PC
  OD -- performer --> PC
  classDef ext stroke-dasharray: 4 3
</code></pre></div>

<table class="grid" style="clear: both;">
<thead><tr><th>リソース</th><th>プロファイル</th><th>参照</th><th>主な要素・備考</th></tr></thead>
<tbody>
<tr><td style="white-space: nowrap;"><b>Procedure</b> 手術の実施記録(ハブ)</td><td><a href="StructureDefinition-fc-surgery-procedure.html">FC_SurgeryProcedure</a></td><td></td><td>手術部位感染の対象。<a href="procedures.html">実施記録</a> を参照</td></tr>
<tr><td style="white-space: nowrap;"><span style="white-space: pre; color: #888;">└ </span><b>Observation</b> 手術部位感染の判定(手術 1 件に 1 件)</td><td><a href="StructureDefinition-fc-hai-ssi-observation.html">FC_HaiSsiObservation</a></td><td><span style="white-space: nowrap;"><code>partOf</code>&nbsp;→&nbsp;手術の実施記録</span><br><span style="white-space: nowrap;"><code>subject</code>&nbsp;→&nbsp;患者</span><br><span style="white-space: nowrap;"><code>performer</code>&nbsp;→&nbsp;判定者</span></td><td><code>category</code> = 本 IG の <code>observation-category#hai-surveillance</code><br><code>code</code> = <code>hai-surveillance#ssi</code><br><code>valueCodeableConcept</code> = 感染あり / 感染なし<br><code>component[]</code> = 感染部位・埋入物・起因菌</td></tr>
<tr><td style="white-space: nowrap;"><b>Procedure</b> 留置</td><td><a href="StructureDefinition-fc-line-drain-procedure.html">FC_LineDrainProcedure</a></td><td></td><td>デバイス関連感染の対象(区分が中心静脈・尿路・気道のもの)。<a href="line-drain.html">留置物</a> を参照</td></tr>
<tr><td style="white-space: nowrap;"><span style="white-space: pre; color: #888;">└ </span><b>Observation</b> デバイス関連感染の判定(留置 1 件に 1 件)</td><td><a href="StructureDefinition-fc-hai-device-observation.html">FC_HaiDeviceObservation</a></td><td><span style="white-space: nowrap;"><code>partOf</code>&nbsp;→&nbsp;留置</span><br><span style="white-space: nowrap;"><code>subject</code>&nbsp;→&nbsp;患者</span><br><span style="white-space: nowrap;"><code>encounter</code>&nbsp;→&nbsp;入院</span><br><span style="white-space: nowrap;"><code>performer</code>&nbsp;→&nbsp;判定者</span></td><td><code>category</code> = 本 IG の <code>observation-category#hai-surveillance</code><br><code>code</code> = <code>hai-surveillance#clabsi</code> / <code>cauti</code> / <code>vap</code><br><code>valueCodeableConcept</code> = 感染あり / 感染なし<br><code>component[]</code> = 起因菌</td></tr>
</tbody>
</table>

### 判定(Observation)の共通の形

共通の形は [FC_HaiObservation](StructureDefinition-fc-hai-observation.html)(抽象)です。

| 要素 | 値 |
|---|---|
| `status` | final |
| `category` | `http://fhir-client.local/CodeSystem/observation-category#hai-surveillance` 「医療関連感染」(HL7 の observation-category ではない) |
| `code` | `http://fhir-client.local/CodeSystem/hai-surveillance` の感染の種別、`code.text` = 種別の名称 |
| `subject` | 患者 |
| `encounter` | 対象の Procedure の `encounter`(あるときだけ) |
| `partOf[0]` | 対象の Procedure |
| `effectiveDateTime` | 診断日(感染なしは判定日)。日付だけ(YYYY-MM-DD) |
| `performer[0]` | 判定者(ログイン中の医療従事者。管理者ログインでは持たない) |
| `valueCodeableConcept` | `hai-surveillance#infected` 感染あり / `not-infected` 感染なし |
| `component[]` | 種別ごとの項目(下記)。あるものだけ |
| `note[0].text` | コメント(判定の根拠。入力があるときだけ) |

- 同じ `partOf` には手術の測定値や留置の刺入部観察も並びます。判定は `category` で見分けます。
- 判定は単独では検索せず、対象(手術の実施記録・留置)の検索の `_revinclude=Observation:part-of` で一緒に読みます。
- 判定は対象 1 件に 1 つです。同じ対象に複数あるときは `effectiveDateTime` の新しいものを採ります。
- 診断日・判定日は、対象の始まり(手術日・挿入日)から判定した日までです。
- 登録は transaction の POST です。更新はフォームから組み直して同じ id を PUT し、読んだ時点の版を `If-Match` に添えます(版違いは 412)。判定者は登録した人のまま変えません。削除は DELETE です。

| 画面の状態 | 判定の Observation | `valueCodeableConcept` |
|---|---|---|
| 未判定 | 無し | — |
| 感染なし | あり | not-infected |
| 感染あり(SSI) | あり | infected |

### 手術部位感染

`code` = `hai-surveillance#ssi` 「手術部位感染」、`partOf` = 手術の実施記録のハブです。

| component.code | 項目 | 値 |
|---|---|---|
| depth | 感染部位 | valueCodeableConcept: superficial 表層切開創 / deep 深部切開創 / organ-space 臓器・体腔(感染ありのときは必ずあり、感染なしでは持たない) |
| implant | 埋入物 | valueBoolean = true(埋入物のある手術のときだけ。感染の有無によらない) |
| pathogen | 起因菌 | valueString = 菌名(感染ありで入力があるときだけ) |

- component はこの順に、あるものだけを持ちます。code・値はどちらも `hai-surveillance` です。
- 観察期間は術後 30 日、`implant` があれば 90 日です。
- 起因菌は文字列です。入力欄の候補には、手術の翌日から観察期間の終わりまでに採取した細菌検査結果のうち分離菌のあるものの菌名を出します。細菌検査結果への参照は持ちません(検体と感染は 1 対 1 にならず、対応は判定者が決めます)。

### デバイス関連感染

`partOf` = 留置です。種別は留置の区分(`line-drain-kind`、留置の `code.coding` の 2 つ目)から決まり、それ以外の区分の留置は対象にしません。

| 留置の区分 | `code` |
|---|---|
| vascular-central 中心静脈 | `hai-surveillance#clabsi` 中心ライン関連血流感染 |
| urinary 尿路 | `hai-surveillance#cauti` カテーテル関連尿路感染 |
| airway 気道 | `hai-surveillance#vap` 人工呼吸器関連肺炎 |

- `encounter` は留置の Procedure の入院です。
- component は pathogen 起因菌(valueString = 菌名)だけで、感染ありで入力があるときだけ持ちます。
- 感染率は病棟 × 月で数えます。分母はデバイス日数(留置の `performedPeriod` と在院から数える)、分子は診断日が月内の感染ありの判定です。判定には病棟を持たず、転棟した患者の感染はその月に居た病棟すべてで数えます。

### 例

- [手術部位感染(感染あり)](Observation-example-hai-ssi-observation.html)
- [デバイス関連感染(カテーテル関連尿路感染、感染あり)](Observation-example-hai-device-observation.html) / [デバイス関連感染(中心ライン関連血流感染、感染なし)](Observation-example-hai-device-observation-negative.html)
