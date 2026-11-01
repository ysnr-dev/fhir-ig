### 構造

<div style="overflow: hidden;"><pre class="language-mermaid"><code class="language-mermaid">flowchart BT
  SR["ServiceRequest&lt;br/&gt;order header"]
  PH["Procedure&lt;br/&gt;item (hub)"] -- basedOn --> SR
  PA["Procedure&lt;br/&gt;add-on"] -- partOf --> PH
  PA -- basedOn --> SR
</code></pre></div>

<table class="grid" style="clear: both;">
<thead><tr><th>リソース</th><th>プロファイル</th><th>参照</th><th>主な要素・備考</th></tr></thead>
<tbody>
<tr><td style="white-space: nowrap;"><b>ServiceRequest</b> ヘッダ</td><td><a href="StructureDefinition-fc-medical-management-order.html">FC_MedicalManagementOrder</a></td><td></td><td><code>status</code> = completed(登録と同時)<br><code>code.text</code> = 項目名のまとめ<br><code>occurrenceDateTime</code> = 算定日<br><code>note</code> = 備考</td></tr>
<tr><td style="white-space: nowrap;"><span style="white-space: pre; color: #888;">└ </span><b>Procedure</b> 項目(ハブ)</td><td><a href="StructureDefinition-fc-medical-management-procedure.html">FC_MedicalManagementProcedure</a></td><td><span style="white-space: nowrap;"><code>basedOn</code>&nbsp;→&nbsp;ヘッダ</span></td><td><code>code</code> = レセ電算コード(medical-management-procedure-code)<br><code>performedDateTime</code> = 算定日<br><code>performer</code> = 指示医師</td></tr>
<tr><td style="white-space: nowrap;"><span style="white-space: pre; color: #888;">&nbsp;&nbsp;└ </span><b>Procedure</b> 加算</td><td><a href="StructureDefinition-fc-medical-management-procedure.html">FC_MedicalManagementProcedure</a></td><td><span style="white-space: nowrap;"><code>partOf</code>&nbsp;→&nbsp;項目</span><br><span style="white-space: nowrap;"><code>basedOn</code>&nbsp;→&nbsp;ヘッダ</span></td><td>項目と同じ形</td></tr>
</tbody>
</table>

- 医学管理料・在宅(特定疾患療養管理料、生活習慣病管理料など)を算定したことを医師が記録するオーダーです。部門が受けて実施する種別ではないので、ヘッダは登録と同時に `completed` にし、進捗 Task を作りません。明細 ServiceRequest も持ちません。
- 算定する項目ごとに実施記録(Procedure のハブ)を 1 件、項目に付ける加算はハブの子(`partOf`)にして、ヘッダと同じ transaction で書きます。加算も `basedOn` でヘッダを指します(1 本の `_revinclude` で一緒に引くため)。
- 項目は backend の指導・管理料マスタ(項目コード・名称・レセ電算コード・加算・入外・月の算定上限)から選び、実施記録にはレセ電算コードと名称だけを残します。月の上限を超える算定は、オーダーの警告(医学管理)として出します。
- 編集では同じコードの実施記録を PUT で使い回し(会計の送り直しで同じ剤と分かるように)、外した項目・加算は消します(子 → ハブの順)。オーダーの削除は実施記録と一緒に消します。
- 備考はヘッダの `note` にだけ置きます。実施記録の `note` は会計送信でフリーコメントとして送られるためです。
- 医事会計(レセコン連携)は他部門と同じく実施記録から剤を組みます(項目 1 つ = 1 剤)。
- オーダーセットに入れられます(算定日は外して保存)。

### 例

- [ヘッダ](ServiceRequest-example-medical-management-order.html)
- [実施記録](Procedure-example-medical-management-procedure.html)
