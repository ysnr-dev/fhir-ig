### 構造

<div style="overflow: hidden;"><pre class="language-mermaid"><code class="language-mermaid">flowchart BT
  SR["ServiceRequest&lt;br/&gt;order header"]
  SG["ServiceRequest&lt;br/&gt;specimen group"] -- basedOn --> SR
  SG -. contained .-> CS["Specimen&lt;br/&gt;contained specimen"]
  IT["ServiceRequest&lt;br/&gt;test item"] -- basedOn --> SG
  TK["Task&lt;br/&gt;micro-exam"] -- focus --> SR
  CT["Specimen&lt;br/&gt;container (per label)"] -- "request[0]" --> SR
  CT -- "request[1]" --> SG
  CT -. "identifier (bottle)" .-> IT
  DR["DiagnosticReport&lt;br/&gt;result report"] -- basedOn --> SR
  DR -- specimen --> RS["Specimen"]
  DR -- result --> OB["Observation&lt;br/&gt;finding / isolate / susceptibility"]
</code></pre></div>

<table class="grid" style="clear: both;">
<thead><tr><th>リソース</th><th>プロファイル</th><th>参照</th><th>主な要素・備考</th></tr></thead>
<tbody>
<tr><td style="white-space: nowrap;"><b>ServiceRequest</b> ヘッダ</td><td><a href="StructureDefinition-fc-micro-order-header.html">FC_MicroOrderHeader</a></td><td></td><td></td></tr>
<tr><td style="white-space: nowrap;"><span style="white-space: pre; color: #888;">├ </span><b>ServiceRequest</b> 検体グループ、identifier = 1</td><td><a href="StructureDefinition-fc-micro-order-specimen-group.html">FC_MicroOrderSpecimenGroup</a></td><td><span style="white-space: nowrap;"><code>basedOn</code>&nbsp;→&nbsp;ヘッダ</span></td><td><code>orderDetail</code> = 目的菌(janis-organism)</td></tr>
<tr><td style="white-space: nowrap;"><span style="white-space: pre; color: #888;">│ ├ </span><b>Specimen</b> #specimen</td><td><a href="StructureDefinition-fc-micro-order-specimen.html">FC_MicroOrderSpecimen</a></td><td><span style="white-space: nowrap;">親の <code>contained</code></span></td><td><code>collection.collectedDateTime</code> / <code>collector</code> = 採取の記録</td></tr>
<tr><td style="white-space: nowrap;"><span style="white-space: pre; color: #888;">│ └ </span><b>ServiceRequest</b> 検査項目、identifier = 2〜</td><td><a href="StructureDefinition-fc-micro-order-item.html">FC_MicroOrderItem</a></td><td><span style="white-space: nowrap;"><code>basedOn</code>&nbsp;→&nbsp;検体グループ</span></td><td></td></tr>
<tr><td style="white-space: nowrap;"><span style="white-space: pre; color: #888;">├ </span><b>Task</b> micro-exam</td><td><a href="StructureDefinition-fc-micro-exam-task.html">FC_MicroExamTask</a></td><td><span style="white-space: nowrap;"><code>focus</code>&nbsp;→&nbsp;ヘッダ</span></td><td></td></tr>
<tr><td style="white-space: nowrap;"><span style="white-space: pre; color: #888;">├ </span><b>Specimen</b> 容器、ラベルごと</td><td><a href="StructureDefinition-fc-micro-container-specimen.html">FC_MicroContainerSpecimen</a></td><td><span style="white-space: nowrap;"><code>request[0]</code>&nbsp;→&nbsp;ヘッダ</span><br/><span style="white-space: nowrap;"><code>request[1]</code>&nbsp;→&nbsp;検体グループ</span></td><td>backend が作る。<code>identifier</code> = <code>micro-container</code>(検体グループか別容器の検査項目の id)、<code>accessionIdentifier</code> = <code>lab-label-number</code></td></tr>
<tr><td style="white-space: nowrap;"><span style="white-space: pre; color: #888;">└ </span><b>DiagnosticReport</b> 結果報告</td><td><a href="StructureDefinition-fc-micro-diagnostic-report.html">FC_MicroDiagnosticReport</a></td><td><span style="white-space: nowrap;"><code>basedOn</code>&nbsp;→&nbsp;ヘッダ</span></td><td></td></tr>
<tr><td style="white-space: nowrap;"><span style="white-space: pre; color: #888;">  ├ </span><b>Specimen</b></td><td><a href="StructureDefinition-fc-micro-result-specimen.html">FC_MicroResultSpecimen</a></td><td><span style="white-space: nowrap;">親の <code>specimen</code> から参照</span></td><td></td></tr>
<tr><td style="white-space: nowrap;"><span style="white-space: pre; color: #888;">  └ </span><b>Observation</b> 所見 / 分離菌 / 感受性</td><td></td><td><span style="white-space: nowrap;">親の <code>result</code> から参照</span></td><td></td></tr>
</tbody>
</table>

### オーダー

- ヘッダの拡張: `micro-prior-antimicrobial`(先行抗菌薬、自由記載)、`micro-exam-purpose`(diagnostic 診断目的 / surveillance 監視培養)。
- 検体グループの contained Specimen: `type` = JANIS 検体種別、`collection.bodySite` = 採取部位(`micro-collection-site`)+ 左右(`micro-laterality`)、`collection.method` = 採取方法。
- 検査項目の `code` = `micro-order-item`(培養・同定・感受性・塗抹など)。
- 中止すると、進捗 Task の cancelled と同じ transaction でヘッダの `status` が revoked になります。

### 採取の記録

採取した日時と採取者を記録します。検体グループ明細だけを読んだ版で PUT し(ヘッダは書き換えない)、contained Specimen の `collection.collectedDateTime` と `collection.collector`(記録した人が医療従事者のときだけ)に入れます。同時に採取部位・左右・採取方法を直せます。記録できるのは進捗が requested / accepted の間です。

### 進捗

部門の進捗は Task(`micro-exam`、[FC_MicroExamTask](StructureDefinition-fc-micro-exam-task.html))です: requested 依頼済 / accepted 受付済 / completed 報告済 / cancelled 中止。Task が無い = requested です。

- 検体到着確認で容器がすべて届くと、最後の容器の到着と同じ transaction で accepted になります(一覧の操作でも受け付けられる)。
- 結果の保存と同じ transaction で、最終報告なら completed、中間報告なら accepted に進めます。結果を消すと completed から accepted に戻します。中止(cancelled)は結果の保存では動かしません。中間報告の段階は Task に持たず、DiagnosticReport の `status`(preliminary 中間報告 / final 最終報告)で表します。

### 検体ラベルと到着確認

- 検体ラベルの発行時に backend が容器 1 つにつき 1 件の Specimen([FC_MicroContainerSpecimen](StructureDefinition-fc-micro-container-specimen.html))を batch で作ります。容器は、検体の容器 1 つ(検体と別の容器でない検査項目があるか、検査項目が 1 つも無いとき)と、検体と別の容器で出す検査項目(血液培養のボトル。院内マスタの区分)1 項目ずつです。
- `identifier`(`micro-container`)は検体の容器なら検体グループ明細の id、ボトルならその検査項目明細の id。`accessionIdentifier`(`lab-label-number`)は上流サーバーが採番するバーコードの番号(検体検査の採血管と同じ番号の体系)。`request` = [ヘッダ, 検体グループ明細]、`type` = 検体種別の写し、ボトルは `container[0].description` = 検査項目名です。
- 検体到着確認(検体検査と同じ画面)で `status = available`、`receivedTime`、`lab-arrival-recorder` が付きます。検査項目・検体を外して刷り直すと、当たらなくなった容器は `status = entered-in-error` に取り下げ、戻すと `status` を外して復帰します(番号は容器ごとに固定)。

### 結果

[検査結果・報告](results.html) の細菌検査を参照。

### 例

- [ヘッダ](ServiceRequest-example-micro-order-header.html)
- [検体グループ](ServiceRequest-example-micro-order-specimen-group.html)
- [検査項目](ServiceRequest-example-micro-order-item.html)
- [Task](Task-example-micro-exam-task.html) / [容器](Specimen-example-micro-container-specimen.html)
- [報告](DiagnosticReport-example-micro-diagnostic-report.html)
