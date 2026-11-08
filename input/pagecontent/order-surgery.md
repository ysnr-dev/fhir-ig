### 構造

<div style="overflow: hidden;"><pre class="language-mermaid"><code class="language-mermaid">flowchart BT
  SR["ServiceRequest&lt;br/&gt;order header"]
  IT["ServiceRequest&lt;br/&gt;operation item"] -- basedOn --> SR
  TK["Task&lt;br/&gt;surgery"] -- focus --> SR
  QR["QuestionnaireResponse&lt;br/&gt;anesthesia preop"] -- basedOn --> SR
  PH["Procedure&lt;br/&gt;record hub"] -- basedOn --> SR
  P2["Procedure&lt;br/&gt;additional operation"] -- partOf --> PH
  MA["MedicationAdministration&lt;br/&gt;drug"] -- partOf --> PH
  OB["Observation&lt;br/&gt;blood loss / urine / transfusion"] -- partOf --> PH
  AC["Procedure&lt;br/&gt;anesthesia chart"] -- basedOn --> SR
  AV["Observation&lt;br/&gt;vital sign"] -- partOf --> AC
  AE["Observation&lt;br/&gt;event"] -- partOf --> AC
  AM["MedicationAdministration&lt;br/&gt;anesthetic"] -- partOf --> AC
</code></pre></div>

<table class="grid" style="clear: both;">
<thead><tr><th>リソース</th><th>プロファイル</th><th>参照</th><th>主な要素・備考</th></tr></thead>
<tbody>
<tr><td style="white-space: nowrap;"><b>ServiceRequest</b> ヘッダ = 申込</td><td><a href="StructureDefinition-fc-surgery-order-header.html">FC_SurgeryOrderHeader</a></td><td></td><td><code>extension</code>: surgery-room / surgery-department / surgery-duration / surgery-position / surgery-estimated-blood-loss / surgery-staff(0..*) / surgery-anesthesia-method(0..*) / surgery-anesthesia-management / surgery-blood-preparation / surgery-equipment(0..*) / surgery-specimen-plan(0..*) / surgery-consent(0..*) / surgery-preop-instruction(-questionnaire-response)</td></tr>
<tr><td style="white-space: nowrap;"><span style="white-space: pre; color: #888;">├ </span><b>ServiceRequest</b> 術式明細、identifier 1 = 主術式</td><td><a href="StructureDefinition-fc-surgery-order-item.html">FC_SurgeryOrderItem</a></td><td><span style="white-space: nowrap;"><code>basedOn</code>&nbsp;→&nbsp;ヘッダ</span></td><td></td></tr>
<tr><td style="white-space: nowrap;"><span style="white-space: pre; color: #888;">├ </span><b>Task</b> surgery</td><td><a href="StructureDefinition-fc-surgery-task.html">FC_SurgeryTask</a></td><td><span style="white-space: nowrap;"><code>focus</code>&nbsp;→&nbsp;ヘッダ</span></td><td></td></tr>
<tr><td style="white-space: nowrap;"><span style="white-space: pre; color: #888;">├ </span><b>QuestionnaireResponse</b> 麻酔科術前診察</td><td><a href="StructureDefinition-fc-questionnaire-response.html">FC_QuestionnaireResponse</a></td><td><span style="white-space: nowrap;"><code>basedOn</code>&nbsp;→&nbsp;ヘッダ</span></td><td>手術オーダー 1 件につき 1 件。<code>questionnaire</code> = 施設設定のテンプレート(既定 sur-anes-preop-01)</td></tr>
<tr><td style="white-space: nowrap;"><span style="white-space: pre; color: #888;">├ </span><b>Procedure</b> 実施記録ハブ</td><td><a href="StructureDefinition-fc-surgery-procedure.html">FC_SurgeryProcedure</a></td><td><span style="white-space: nowrap;"><code>basedOn</code>&nbsp;→&nbsp;ヘッダ</span></td><td></td></tr>
<tr><td style="white-space: nowrap;"><span style="white-space: pre; color: #888;">│ ├ </span><b>Procedure</b> 2 件目以降の術式</td><td></td><td><span style="white-space: nowrap;"><code>partOf</code>&nbsp;→&nbsp;ハブ</span></td><td></td></tr>
<tr><td style="white-space: nowrap;"><span style="white-space: pre; color: #888;">│ ├ </span><b>MedicationAdministration</b> 薬剤</td><td><a href="StructureDefinition-fc-medication-administration.html">FC_MedicationAdministration</a></td><td><span style="white-space: nowrap;"><code>partOf</code>&nbsp;→&nbsp;ハブ</span></td><td></td></tr>
<tr><td style="white-space: nowrap;"><span style="white-space: pre; color: #888;">│ └ </span><b>Observation</b> 出血量 / 尿量 / 輸血量</td><td><a href="StructureDefinition-fc-surgery-observation.html">FC_SurgeryObservation</a></td><td><span style="white-space: nowrap;"><code>partOf</code>&nbsp;→&nbsp;ハブ</span></td><td></td></tr>
<tr><td style="white-space: nowrap;"><span style="white-space: pre; color: #888;">└ </span><b>Procedure</b> 麻酔チャート</td><td><a href="StructureDefinition-fc-anesthesia-chart-procedure.html">FC_AnesthesiaChartProcedure</a></td><td><span style="white-space: nowrap;"><code>basedOn</code>&nbsp;→&nbsp;ヘッダ</span></td><td></td></tr>
<tr><td style="white-space: nowrap;"><span style="white-space: pre; color: #888;">  ├ </span><b>Observation</b> バイタル</td><td><a href="StructureDefinition-fc-anesthesia-vital-observation.html">FC_AnesthesiaVitalObservation</a></td><td><span style="white-space: nowrap;"><code>partOf</code>&nbsp;→&nbsp;麻酔チャート</span></td><td></td></tr>
<tr><td style="white-space: nowrap;"><span style="white-space: pre; color: #888;">  ├ </span><b>Observation</b> イベント</td><td><a href="StructureDefinition-fc-anesthesia-event-observation.html">FC_AnesthesiaEventObservation</a></td><td><span style="white-space: nowrap;"><code>partOf</code>&nbsp;→&nbsp;麻酔チャート</span></td><td></td></tr>
<tr><td style="white-space: nowrap;"><span style="white-space: pre; color: #888;">  └ </span><b>MedicationAdministration</b> 麻酔薬</td><td><a href="StructureDefinition-fc-medication-administration.html">FC_MedicationAdministration</a></td><td><span style="white-space: nowrap;"><code>partOf</code>&nbsp;→&nbsp;麻酔チャート</span></td><td></td></tr>
</tbody>
</table>

### 申込

- `priority`: routine 予定 / urgent 準緊急 / stat 緊急。
- `occurrenceDateTime` は予定日時。未定なら省略します(全種別で手術だけが省略可。カルテでは「日付未定」に表示)。
- 術式明細の `code` = 術式マスタ(`surgery-order-item`)+ レセプト K コード(`surgery-procedure-code`)+ 略称。`bodySite` = 左右 + text。`reasonReference` / `reasonCode` = 術前診断。アプローチは `surgery-approach`。
- 日程の確定はヘッダの PUT と Task(accepted)を同じ transaction で行います。カレンダー上の移動はヘッダの PUT だけで Task は変えません。日程未定のまま入室すると、入室日時を `occurrenceDateTime` に入れ、Task を in-progress で作ります。いずれも術式明細の `occurrenceDateTime` を同じ transaction でヘッダに揃えます。Appointment は作りません。手術室の割当は `surgery-room`(Location)。

### Task

requested 申込済 / accepted 受付済 / in-progress 入室中 / completed 実施済 / cancelled 中止。

### 麻酔科術前診察

麻酔科医が手術の前に書く評価と指示は、テンプレートの記入(QuestionnaireResponse)1 件で、`basedOn` が手術オーダーのヘッダを指します(実施記録はまだ無いので `partOf` は使いません)。

- `questionnaire` = 施設設定のテンプレートの canonical(既定 `http://fhir-client.local/Questionnaire/sur-anes-preop-01|1.0.0`)。`status`: in-progress 記入中 / completed・amended 済。
- 読む側はテンプレートの url を見ず、`basedOn` で術前診察の回答を決めます。同じオーダーに複数あれば確定を優先し、同じ状態なら `authored` が新しい方を採ります(entered-in-error・stopped は数えない)。
- 手術一覧・手術カード・麻酔チャートは次の linkId で要点を読みます。差し替えるテンプレートも同じ linkId を持ちます。

| linkId | 内容 |
|---|---|
| `anes_asa` / `anes_asa-e` | ASA-PS(code 1〜5)と緊急(code yes / no) |
| `anes_nyha` / `anes_mallampati` | NYHA / Mallampati |
| `anes_difficult-airway` | 予測困難気道(code yes / no) |
| `grp-room` | 手術室への指示(グループ) |
| `grp-ward` | 病棟への指示(グループ) |

- 術前診察の回答が付いた手術オーダーはカルテから削除できません(中止します)。
- 麻酔記録(sur-anes-01)と NCD の症例登録(ncd-case-01)の ASA-PS と緊急は、対象の手術の術前診察の回答のコードを初期値(`sdc-questionnaire-initialExpression`)に入れます。

### 実施記録・麻酔チャート

[実施記録](procedures.html) を参照。

### 例

- [ヘッダ](ServiceRequest-example-surgery-order-header.html) / [術式明細](ServiceRequest-example-surgery-order-item.html) / [手術室](Location-example-surgery-room.html)
- [Task](Task-example-surgery-task.html)
- [麻酔科術前診察の記入](QuestionnaireResponse-example-anes-preop-response.html)
- [実施記録](Procedure-example-surgery-procedure.html) / [出血量](Observation-example-surgery-observation.html)
- [麻酔チャート](Procedure-example-anesthesia-chart-procedure.html)
