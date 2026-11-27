### 構造

<div style="overflow: hidden;"><pre class="language-mermaid"><code class="language-mermaid">flowchart BT
  SR["ServiceRequest&lt;br/&gt;order header"]
  IT["ServiceRequest&lt;br/&gt;item"] -- basedOn --> SR
  IT -. contained .-> CS["Specimen&lt;br/&gt;contained specimen"]
  CH["ServiceRequest&lt;br/&gt;panel member"] -- basedOn --> IT
  TK["Task&lt;br/&gt;lab-exam"] -- focus --> SR
  LS["Specimen&lt;br/&gt;label (per tube)"] -- request --> SR
  DR["DiagnosticReport&lt;br/&gt;result report"] -- basedOn --> SR
  DR -- result --> OB["Observation&lt;br/&gt;per item"]
  DR -- specimen --> LS
  ORG["Organization&lt;br/&gt;outsource lab"]:::ext
  IT -- performer --> ORG
  SR -- performer --> ORG
  LS -. lab-tube-destination .-> ORG
  OB -- performer --> ORG
  classDef ext stroke-dasharray: 4 3
</code></pre></div>

<table class="grid" style="clear: both;">
<thead><tr><th>リソース</th><th>プロファイル</th><th>参照</th><th>主な要素・備考</th></tr></thead>
<tbody>
<tr><td style="white-space: nowrap;"><b>ServiceRequest</b> ヘッダ</td><td><a href="StructureDefinition-fc-lab-order-header.html">FC_LabOrderHeader</a></td><td><span style="white-space: nowrap;"><code>performer</code>&nbsp;→&nbsp;外注先</span></td><td>外注の項目があるときだけ <code>performer</code>(明細の写し)</td></tr>
<tr><td style="white-space: nowrap;"><span style="white-space: pre; color: #888;">├ </span><b>ServiceRequest</b> 明細 = 項目</td><td><a href="StructureDefinition-fc-lab-order-item.html">FC_LabOrderItem</a></td><td><span style="white-space: nowrap;"><code>basedOn</code>&nbsp;→&nbsp;ヘッダ</span><br/><span style="white-space: nowrap;"><code>performer</code>&nbsp;→&nbsp;外注先</span></td><td>外注の項目だけ <code>performer</code></td></tr>
<tr><td style="white-space: nowrap;"><span style="white-space: pre; color: #888;">│ ├ </span><b>Specimen</b> #specimen</td><td><a href="StructureDefinition-fc-lab-order-specimen.html">FC_LabOrderSpecimen</a></td><td><span style="white-space: nowrap;">親の <code>contained</code></span></td><td></td></tr>
<tr><td style="white-space: nowrap;"><span style="white-space: pre; color: #888;">│ └ </span><b>ServiceRequest</b> パネルの子項目</td><td></td><td><span style="white-space: nowrap;"><code>basedOn</code>&nbsp;→&nbsp;パネルの明細</span></td><td></td></tr>
<tr><td style="white-space: nowrap;"><span style="white-space: pre; color: #888;">├ </span><b>Task</b> lab-exam</td><td><a href="StructureDefinition-fc-lab-exam-task.html">FC_LabExamTask</a></td><td><span style="white-space: nowrap;"><code>focus</code>&nbsp;→&nbsp;ヘッダ</span></td><td></td></tr>
<tr><td style="white-space: nowrap;"><span style="white-space: pre; color: #888;">├ </span><b>Specimen</b> 検体ラベル、採血管ごと</td><td><a href="StructureDefinition-fc-lab-label-specimen.html">FC_LabLabelSpecimen</a></td><td><span style="white-space: nowrap;"><code>request</code>&nbsp;→&nbsp;ヘッダ</span></td><td>backend が作る。外注に出す管は <code>identifier</code> = 行き先</td></tr>
<tr><td style="white-space: nowrap;"><span style="white-space: pre; color: #888;">└ </span><b>DiagnosticReport</b> 結果報告</td><td><a href="StructureDefinition-fc-lab-diagnostic-report.html">FC_LabDiagnosticReport</a></td><td><span style="white-space: nowrap;"><code>basedOn</code>&nbsp;→&nbsp;ヘッダ</span></td><td></td></tr>
<tr><td style="white-space: nowrap;"><span style="white-space: pre; color: #888;">  ├ </span><b>Observation</b> 項目ごと</td><td><a href="StructureDefinition-fc-lab-result-observation.html">FC_LabResultObservation</a></td><td><span style="white-space: nowrap;">親の <code>result</code> から参照</span><br/><span style="white-space: nowrap;"><code>performer</code>&nbsp;→&nbsp;外注先</span></td><td>外注の項目だけ <code>performer</code></td></tr>
<tr><td style="white-space: nowrap;"><span style="white-space: pre; color: #888;">  └ </span><b>Specimen</b> 検体ラベル。上の Specimen と同じもの</td><td></td><td><span style="white-space: nowrap;">親の <code>specimen</code> から参照</span></td><td></td></tr>
</tbody>
</table>

### オーダー

- ヘッダは `code` を持たず、`priority`(routine / urgent)、`occurrenceDateTime`(検査日)を持つ。
- 明細の `code.coding` は院内項目コード(`lab-order-item`)を必ず持ち、JLAC11 / JLAC10 / 略称(`lab-item-abbreviation`)を任意で添える。
- 検体は明細の contained Specimen(`id = specimen`)で持ち、`type` = JLAC11 材料コード(`jlac11-specimen`)、`container.type` = 採血管(`lab-container`)。

### 外注

- 外注先は連携先の施設 Organization のうち `type` に `organization-role#clinical-lab`(検査委託先)を持つもの([FC_Facility](StructureDefinition-fc-facility.html))。
- 外注に出す項目の明細は `performer` = 外注先。行き先は項目マスタの実施区分(外注)と外注先で決まり、外注先を決めていない外注の項目は施設設定の既定の外注先に出す。ヘッダの `performer` は明細の外注先を重複なく写したもの。
- 採取管は検体と行き先(院内 / 外注先)の組ごとに分かれる。同じ血清でも院内で測る項目と外注に出す項目は別の管・別のラベルになる。

### 検体ラベル

検体ラベルの発行時に backend が採血管ごとに Specimen を作ります(`accessionIdentifier.system = lab-label-number`、値は上流サーバーが採番)。
検体をまたぐセット項目は採血管グループに乗らないため、ラベルは項目の検体ごとに分かれます。
到着確認で `status = available`、`receivedTime`、`lab-arrival-recorder` 拡張が付きます。
外注に出す管は `identifier` = `lab-tube-destination`(value = 外注先の Organization.id)を持ち、院内の管は持ちません。発行時の重複防止(ifNoneExist)はオーダー・検体・行き先の組で行います。
外注先への提出を記録すると `lab-outsource-shipped-at`(提出日時)と `lab-outsource-shipment-recorder`(記録者)が付き、取消で外れます。

### 結果

[検査結果・報告](results.html) を参照。報告と同時に、パニック値があれば `lab-panic` 通知が、中間報告でなければ結果確認の通知(`result-review`)が作られます(`lab-panic` が未対応の間は `result-review` を作りません)。

### 例

- [ヘッダ](ServiceRequest-example-lab-order-header.html)
- [明細](ServiceRequest-example-lab-order-item.html) / [明細(外注)](ServiceRequest-example-lab-order-item-outsourced.html)
- [検体ラベルの Specimen](Specimen-example-lab-label-specimen.html) / [外注に出す管](Specimen-example-lab-outsource-label-specimen.html)
- [検査委託先の施設](Organization-example-lab-center.html)
- [Task](Task-example-lab-exam-task.html)
- [報告](DiagnosticReport-example-lab-diagnostic-report.html)
