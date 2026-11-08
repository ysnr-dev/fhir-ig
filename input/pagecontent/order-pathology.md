### 構造

<div style="overflow: hidden;"><pre class="language-mermaid"><code class="language-mermaid">flowchart BT
  SR["ServiceRequest&lt;br/&gt;order header"]
  IT["ServiceRequest&lt;br/&gt;specimen item"] -- basedOn --> SR
  IT -. contained .-> CS["Specimen&lt;br/&gt;contained specimen"]
  SR -. "patho-schema-image (url)" .-> BI["Binary&lt;br/&gt;schema image"]
  SR -- patho-clinical-info-questionnaire-response --> CQ["QuestionnaireResponse&lt;br/&gt;clinical information"]
  TK["Task&lt;br/&gt;patho-exam"] -- focus --> SR
  CT["Specimen&lt;br/&gt;container (per label)"] -- "request[0]" --> SR
  CT -- "request[1]" --> IT
  DR["DiagnosticReport&lt;br/&gt;pathology report"] -- basedOn --> SR
  DR -- patho-diagnosis-response --> DQ["QuestionnaireResponse&lt;br/&gt;diagnosis template"]
  DR -- specimen --> RS["Specimen"]
  DR -- result --> OB["Observation&lt;br/&gt;per section"]
  RV["Task&lt;br/&gt;result-review"]:::ext -- focus --> DR
  EX["Task&lt;br/&gt;result-explanation"]:::ext -- focus --> DR
  FU["Task&lt;br/&gt;followup-recommendation"]:::ext -- focus --> DR
  classDef ext stroke-dasharray: 4 3
</code></pre></div>

<table class="grid" style="clear: both;">
<thead><tr><th>リソース</th><th>プロファイル</th><th>参照</th><th>主な要素・備考</th></tr></thead>
<tbody>
<tr><td style="white-space: nowrap;"><b>ServiceRequest</b> ヘッダ</td><td><a href="StructureDefinition-fc-patho-order-header.html">FC_PathoOrderHeader</a></td><td></td><td><code>identifier</code>: 病理受付番号(<code>patho-accession-number</code>、受付で加わる)。<code>extension</code>: patho-clinical-info / patho-clinical-info-questionnaire-response / patho-report-due / patho-operating-room / patho-schema-image(0..*)</td></tr>
<tr><td style="white-space: nowrap;"><span style="white-space: pre; color: #888;">├ </span><b>ServiceRequest</b> 検体明細</td><td><a href="StructureDefinition-fc-patho-order-item.html">FC_PathoOrderItem</a></td><td><span style="white-space: nowrap;"><code>basedOn</code>&nbsp;→&nbsp;ヘッダ</span></td><td></td></tr>
<tr><td style="white-space: nowrap;"><span style="white-space: pre; color: #888;">│ └ </span><b>Specimen</b> #specimen</td><td><a href="StructureDefinition-fc-patho-order-specimen.html">FC_PathoOrderSpecimen</a></td><td><span style="white-space: nowrap;">親の <code>contained</code></span></td><td><code>extension</code>: patho-container-count(容器数、必ず付く)。<code>collection.quantity</code> = 検体個数、<code>collection.collectedDateTime</code> = 採取の記録</td></tr>
<tr><td style="white-space: nowrap;"><span style="white-space: pre; color: #888;">├ </span><b>Binary</b> シェーマ画像</td><td></td><td></td><td>ヘッダと同じ transaction</td></tr>
<tr><td style="white-space: nowrap;"><span style="white-space: pre; color: #888;">├ </span><b>QuestionnaireResponse</b> 臨床情報テンプレート</td><td><a href="StructureDefinition-fc-questionnaire-response.html">FC_QuestionnaireResponse</a></td><td></td><td>ヘッダと同じ transaction</td></tr>
<tr><td style="white-space: nowrap;"><span style="white-space: pre; color: #888;">├ </span><b>Task</b> patho-exam</td><td><a href="StructureDefinition-fc-patho-exam-task.html">FC_PathoExamTask</a></td><td><span style="white-space: nowrap;"><code>focus</code>&nbsp;→&nbsp;ヘッダ</span></td><td></td></tr>
<tr><td style="white-space: nowrap;"><span style="white-space: pre; color: #888;">├ </span><b>Specimen</b> 容器、ラベルごと</td><td><a href="StructureDefinition-fc-patho-container-specimen.html">FC_PathoContainerSpecimen</a></td><td><span style="white-space: nowrap;"><code>request[0]</code>&nbsp;→&nbsp;ヘッダ</span><br/><span style="white-space: nowrap;"><code>request[1]</code>&nbsp;→&nbsp;検体明細</span></td><td>backend が作る。<code>identifier</code> = <code>patho-container</code>、<code>accessionIdentifier</code> = <code>lab-label-number</code></td></tr>
<tr><td style="white-space: nowrap;"><span style="white-space: pre; color: #888;">└ </span><b>DiagnosticReport</b> 病理診断レポート</td><td><a href="StructureDefinition-fc-patho-diagnostic-report.html">FC_PathoDiagnosticReport</a></td><td><span style="white-space: nowrap;"><code>basedOn</code>&nbsp;→&nbsp;ヘッダ</span></td><td><code>resultsInterpreter</code> = 診断医。<code>extension</code>: patho-report-image / patho-diagnosis-response(診断のテンプレート回答)/ patho-report-importance / patho-follow-up</td></tr>
<tr><td style="white-space: nowrap;"><span style="white-space: pre; color: #888;">  ├ </span><b>QuestionnaireResponse</b> 診断のテンプレート</td><td><a href="StructureDefinition-fc-questionnaire-response.html">FC_QuestionnaireResponse</a></td><td><span style="white-space: nowrap;">親の <code>patho-diagnosis-response</code> から参照</span></td><td>シノプティックレポート、レポートと同じ transaction</td></tr>
<tr><td style="white-space: nowrap;"><span style="white-space: pre; color: #888;">  ├ </span><b>Specimen</b></td><td><a href="StructureDefinition-fc-patho-result-specimen.html">FC_PathoResultSpecimen</a></td><td><span style="white-space: nowrap;">親の <code>specimen</code> から参照</span></td><td></td></tr>
<tr><td style="white-space: nowrap;"><span style="white-space: pre; color: #888;">  ├ </span><b>Observation</b> セクションごと</td><td><a href="StructureDefinition-fc-patho-finding-observation.html">FC_PathoFindingObservation</a></td><td><span style="white-space: nowrap;">親の <code>result</code> から参照</span></td><td></td></tr>
<tr><td style="white-space: nowrap;"><span style="white-space: pre; color: #888;">  ├ </span><b>Task</b> result-review</td><td><a href="StructureDefinition-fc-result-review-task.html">FC_ResultReviewTask</a></td><td><span style="white-space: nowrap;"><code>focus</code>&nbsp;→&nbsp;レポート</span></td><td>確定した報告で作る通知</td></tr>
<tr><td style="white-space: nowrap;"><span style="white-space: pre; color: #888;">  ├ </span><b>Task</b> result-explanation</td><td><a href="StructureDefinition-fc-result-explanation-task.html">FC_ResultExplanationTask</a></td><td><span style="white-space: nowrap;"><code>focus</code>&nbsp;→&nbsp;レポート</span></td><td>患者説明の台帳</td></tr>
<tr><td style="white-space: nowrap;"><span style="white-space: pre; color: #888;">  └ </span><b>Task</b> followup-recommendation</td><td><a href="StructureDefinition-fc-followup-recommendation-task.html">FC_FollowUpRecommendationTask</a></td><td><span style="white-space: nowrap;"><code>focus</code>&nbsp;→&nbsp;レポート</span></td><td>フォロー推奨があるときだけ</td></tr>
</tbody>
</table>

### オーダー

- ヘッダの `code` = 検査区分(JAHIS LPATHO001: N000 組織診 / N004 細胞診 / N003 術中迅速)。`occurrenceDateTime` = 採取(予定)日時。
- 検体明細は `identifier` = 検体番号、`code.text` のみ。contained Specimen は `type` = JAHIS 検体タイプ(LPATHO002)、`collection.bodySite` = 臓器(`jahis-patho-organ`、JAHIS 付録 533 件)+ 左右(`patho-laterality`)、`collection.method` = 採取方法、`collection.quantity` = 検体個数(UCUM `{piece}`、unit = 個。入れたときだけ)、拡張 `patho-container-count` = 容器数(必ず付く)。
- シェーマ画像は `patho-schema-image`(valueAttachment、url = Binary)。
- 中止すると、進捗 Task の cancelled と同じ transaction でヘッダの `status` が revoked になります。

### 採取の記録

採取した日時をオーダー単位で記録します。検体明細だけを読んだ版で PUT し(ヘッダは書き換えない)、contained Specimen の `collection.collectedDateTime` に入れます。同時に検体個数・容器数・臓器・左右を直せます。記録できるのは部門が受け付ける前(Task が requested)だけです。

### 検体ラベルと病理受付

- 検体ラベルの発行時に backend が容器 1 つにつき 1 件の Specimen([FC_PathoContainerSpecimen](StructureDefinition-fc-patho-container-specimen.html))を batch で作ります。容器の数は検体明細ごとの容器数の和で、`identifier`(`patho-container`)= `{検体明細の id}:{明細内の容器の順番}`、`accessionIdentifier`(`lab-label-number`)= 上流サーバーが採番するバーコードの番号(検体検査の採血管と同じ番号の体系)、`request` = [ヘッダ, 検体明細] です。
- 容器数を減らした・検体を外したあとに刷り直すと、当たらなくなった容器は `status = entered-in-error` に取り下げ、戻ると `status` を外して復帰します(番号は容器ごとに固定)。
- 病理受付では、届いた容器のラベルを全部読んでオーダーの容器と揃ったときに、進捗 Task を accepted に、ヘッダの `identifier` に病理受付番号(`patho-accession-number`。上流の `ServiceRequest/$next-identifier` が払い出す連番)を、読んだ容器に `status = available` と `receivedTime` を、1 つの transaction で書きます。受付番号が既にあるオーダーは番号を変えません。照合せずに受け付けたときも受付番号は振られます(容器は書かない)。

### レポート

JAHIS 病理診断レポート構造化記述規約のセクション構成に合わせ、セクションごとの Observation(LOINC 22634-0 肉眼所見 / 22635-7 顕微鏡所見 / 22637-3 診断 / 10157-6 採取法・検体処理法)を `result` に並べます。細胞診の診断は `valueCodeableConcept`(`patho-cyto-judgement`)と component 推定病変です。

- `status`: registered 下書き(一時保存)/ preliminary 中間報告 / final 最終報告。確定後に直すときは amended 訂正報告か appended 追加報告です。
- 診断医は `resultsInterpreter`(最大 3 名)、重要度(悪性 / 悪性疑い)は `patho-report-importance`、フォロー推奨は `patho-follow-up`。
- 確定した報告では、検査結果確認・患者説明・フォロー推奨の Task が同じ transaction で作られます。詳細は [検査結果・報告](results.html)。

### 例

- [ヘッダ](ServiceRequest-example-patho-order-header.html) / [検体明細](ServiceRequest-example-patho-order-item.html)
- [Task](Task-example-patho-exam-task.html) / [容器](Specimen-example-patho-container-specimen.html)
- [レポート](DiagnosticReport-example-patho-diagnostic-report.html) / [細胞診の追加報告](DiagnosticReport-example-patho-cyto-diagnostic-report.html) / [細胞診の診断](Observation-example-patho-cyto-diagnosis-observation.html)
- [検査結果確認(重要度あり)](Task-example-patho-result-review-task.html) / [患者説明](Task-example-patho-result-explanation-task.html)
