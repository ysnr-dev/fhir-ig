### 構造

<div style="overflow: hidden;"><pre class="language-mermaid"><code class="language-mermaid">flowchart BT
  SR["ServiceRequest&lt;br/&gt;order header"]
  IT["ServiceRequest&lt;br/&gt;product item"] -- basedOn --> SR
  TK["Task&lt;br/&gt;transfusion"] -- focus --> SR
  AP["Appointment&lt;br/&gt;autologous collection plan"] -- basedOn --> SR
  CH["Procedure&lt;br/&gt;autologous collection hub"] -- basedOn --> SR
  CH -- autologous-appointment --> AP
  CU["MedicationDispense&lt;br/&gt;collected autologous unit"] -- partOf --> CH
  DH["Procedure&lt;br/&gt;dispense hub"] -- basedOn --> SR
  DB["MedicationDispense&lt;br/&gt;dispensed bag"] -- partOf --> DH
  DB -- supportingInformation --> IT
  DB -. blood-product-number .-> CU
  PH["Procedure&lt;br/&gt;record hub"] -- basedOn --> SR
  MA["MedicationAdministration&lt;br/&gt;per bag"] -- partOf --> PH
  MA -. lot number .-> DB
  OB["Observation&lt;br/&gt;transfusion reaction"] -- partOf --> PH
  VS["Observation&lt;br/&gt;vital sign"] -- partOf --> PH
  IA["Observation&lt;br/&gt;irregular antibody"]:::ext
  TB["Observation&lt;br/&gt;transplant blood type"]:::ext
  DB -. antigen-negative .-> IA
  IT -. blood type .-> TB
  classDef ext stroke-dasharray: 4 3
</code></pre></div>

<table class="grid" style="clear: both;">
<thead><tr><th>リソース</th><th>プロファイル</th><th>参照</th><th>主な要素・備考</th></tr></thead>
<tbody>
<tr><td style="white-space: nowrap;"><b>ServiceRequest</b> ヘッダ</td><td><a href="StructureDefinition-fc-transfusion-order-header.html">FC_TransfusionOrderHeader</a></td><td></td><td><code>code</code> = 輸血前検査の種類<br><code>priority</code> = 緊急度<br><code>locationReference</code> = 使用場所、<code>reasonCode[0].text</code> = 使用目的<br><code>extension</code>: transfusion-abo / transfusion-rhd(オーダー時点の患者の型)/ transfusion-consent</td></tr>
<tr><td style="white-space: nowrap;"><span style="white-space: pre; color: #888;">├ </span><b>ServiceRequest</b> 製剤明細</td><td><a href="StructureDefinition-fc-transfusion-order-item.html">FC_TransfusionOrderItem</a></td><td><span style="white-space: nowrap;"><code>basedOn</code>&nbsp;→&nbsp;ヘッダ</span></td><td><code>code</code> = 製剤、<code>quantityQuantity</code> = 数量<br><code>extension</code>: transfusion-abo / transfusion-rhd(出す型)</td></tr>
<tr><td style="white-space: nowrap;"><span style="white-space: pre; color: #888;">├ </span><b>Task</b> transfusion</td><td><a href="StructureDefinition-fc-transfusion-task.html">FC_TransfusionTask</a></td><td><span style="white-space: nowrap;"><code>focus</code>&nbsp;→&nbsp;ヘッダ</span></td><td></td></tr>
<tr><td style="white-space: nowrap;"><span style="white-space: pre; color: #888;">├ </span><b>Appointment</b> 自己血の採血予定</td><td><a href="StructureDefinition-fc-autologous-collection-appointment.html">FC_AutologousCollectionAppointment</a></td><td><span style="white-space: nowrap;"><code>basedOn</code>&nbsp;→&nbsp;ヘッダ</span></td><td>予定 1 回ごと。<code>serviceType</code> = autologous<br><code>status</code>: booked 未採血 / fulfilled 採血済 / cancelled 取消<br><code>extension</code>: autologous-planned-volume</td></tr>
<tr><td style="white-space: nowrap;"><span style="white-space: pre; color: #888;">├ </span><b>Procedure</b> 自己血の採血記録ハブ</td><td><a href="StructureDefinition-fc-autologous-collection-procedure.html">FC_AutologousCollectionProcedure</a></td><td><span style="white-space: nowrap;"><code>basedOn</code>&nbsp;→&nbsp;ヘッダ</span><br><span style="white-space: nowrap;"><code>autologous-appointment</code>&nbsp;→&nbsp;採血予定</span></td><td>採血 1 回ごと。<code>category</code> = procedure-category#autologous-collection</td></tr>
<tr><td style="white-space: nowrap;"><span style="white-space: pre; color: #888;">│ └ </span><b>MedicationDispense</b> 採血した血</td><td><a href="StructureDefinition-fc-autologous-unit-dispense.html">FC_AutologousUnitDispense</a></td><td><span style="white-space: nowrap;"><code>partOf</code>&nbsp;→&nbsp;採血記録ハブ</span></td><td><code>status</code> = preparation、<code>identifier</code> = 製剤番号<br><code>extension</code>: transfusion-abo / transfusion-rhd / transfusion-expiry</td></tr>
<tr><td style="white-space: nowrap;"><span style="white-space: pre; color: #888;">├ </span><b>Procedure</b> 出庫記録ハブ</td><td><a href="StructureDefinition-fc-transfusion-dispense-procedure.html">FC_TransfusionDispenseProcedure</a></td><td><span style="white-space: nowrap;"><code>basedOn</code>&nbsp;→&nbsp;ヘッダ</span></td><td>出庫 1 回ごと。<code>category</code> = procedure-category#transfusion-dispense</td></tr>
<tr><td style="white-space: nowrap;"><span style="white-space: pre; color: #888;">│ └ </span><b>MedicationDispense</b> 出庫したバッグ</td><td><a href="StructureDefinition-fc-transfusion-dispense.html">FC_TransfusionDispense</a></td><td><span style="white-space: nowrap;"><code>partOf</code>&nbsp;→&nbsp;出庫記録ハブ</span><br><span style="white-space: nowrap;"><code>supportingInformation</code>&nbsp;→&nbsp;製剤明細</span></td><td>バッグ 1 本ごと。<code>identifier</code> = 製剤番号<br><code>performer.function</code> = 出庫者 / 適合試験者<br><code>extension</code>: transfusion-abo / transfusion-rhd / transfusion-expiry / transfusion-irradiated / transfusion-antigen-negative / transfusion-crossmatch</td></tr>
<tr><td style="white-space: nowrap;"><span style="white-space: pre; color: #888;">└ </span><b>Procedure</b> 実施記録ハブ</td><td><a href="StructureDefinition-fc-transfusion-procedure.html">FC_TransfusionProcedure</a></td><td><span style="white-space: nowrap;"><code>basedOn</code>&nbsp;→&nbsp;ヘッダ</span></td><td><code>performedPeriod</code> = 開始・終了<br><code>performer.function</code> = 実施者 / 確認者<br><code>extension</code>: transfusion-verification</td></tr>
<tr><td style="white-space: nowrap;"><span style="white-space: pre; color: #888;">  ├ </span><b>MedicationAdministration</b> バッグごと</td><td><a href="StructureDefinition-fc-transfusion-medication-administration.html">FC_TransfusionMedicationAdministration</a></td><td><span style="white-space: nowrap;"><code>partOf</code>&nbsp;→&nbsp;ハブ</span></td><td><code>status</code>: completed / not-done(<code>statusReason</code> = 未実施 / 返却)<br><code>extension</code>: transfusion-lot-number / transfusion-abo / transfusion-rhd</td></tr>
<tr><td style="white-space: nowrap;"><span style="white-space: pre; color: #888;">  ├ </span><b>Observation</b> 輸血副作用</td><td><a href="StructureDefinition-fc-transfusion-reaction-observation.html">FC_TransfusionReactionObservation</a></td><td><span style="white-space: nowrap;"><code>partOf</code>&nbsp;→&nbsp;ハブ</span></td><td><code>component</code> = 症状項目<br><code>extension</code>: transfusion-reaction-timing(即時 / 遅発性)</td></tr>
<tr><td style="white-space: nowrap;"><span style="white-space: pre; color: #888;">  └ </span><b>Observation</b> 観察時点のバイタル</td><td><a href="StructureDefinition-fc-vital-observation.html">FC_VitalObservation</a> / <a href="StructureDefinition-fc-jcs-observation.html">FC_JcsObservation</a></td><td><span style="white-space: nowrap;"><code>partOf</code>&nbsp;→&nbsp;ハブ</span></td><td><code>extension</code>: transfusion-observation-point(投与前 / 5 分後 / 15 分後 / 終了時)</td></tr>
</tbody>
</table>

- `occurrenceDateTime` = 投与予定日時(画面からの登録では必須)。製剤明細・採血予定はヘッダと同じ transaction で書く。
- 緊急度(`priority`): routine 通常 / urgent レベルⅢ(準備 60 分)/ asap レベルⅡ(準備 30 分)/ stat レベルⅠ(準備 10 分)。輸血前検査の種類(`code`): 交差適合試験 / T&S / コンピュータクロスマッチ / 生食法 / 交差試験なし。
- 血液型は `transfusion-abo` / `transfusion-rhd` の拡張で、付く場所ごとに意味が違います。ヘッダ = オーダー時点の患者の型(検査結果の 2 回一致で確定した型。確定していなければ `unknown`「不明」)、製剤明細 = その製剤を出す型(患者の型と製剤区分・緊急度から適合する型)、出庫・自己血・投与のバッグ = バッグの型。値の CodeSystem は患者プロファイルの血液型 Observation(LOINC 883-9 / 10331-7)と共通です。
- 造血幹細胞移植後の患者は、[FC_TransplantBloodTypeObservation](StructureDefinition-fc-transplant-blood-type-observation.html) の赤血球製剤・血漿・血小板製剤の型が製剤明細の型の既定になります。不規則抗体の特異性([FC_IrregularAntibodyObservation](StructureDefinition-fc-irregular-antibody-observation.html))のある患者に出す赤血球製剤は、出庫したバッグの `transfusion-antigen-negative` に陰性を確認した抗原を持ちます。どちらもオーダーからは参照しません。
- 出庫は出庫記録ハブとバッグ(MedicationDispense)を作り、同じ transaction で Task を in-progress(出庫済)にします。自己血のバッグは、本人の採血記録にある製剤番号(`blood-product-number`)だけを出せます。出庫取消ではバッグとハブを削除します。
- 自己血の採血は Task を変えません。採血予定に沿った採血は、同じ transaction で予定を fulfilled にします。オーダーの更新で外した予定と、オーダーの削除・中止(Task を cancelled)で残っている予定は cancelled にします。
- 実施は実施記録一式と Task の completed を 1 つの transaction にまとめます。出庫したのに入れなかったバッグも status = not-done で残し、医事・ロット管理は completed だけを投与として数えます。投与時の照合を施設設定で出すときは、照合の結果(一致した製剤番号、またはスキップの理由)を実施記録ハブの `transfusion-verification` に持ちます。副作用は「なし」も Observation で記録し(Observation が無い = 未観察)、実施後に分かった遅発性の副作用は同じ code で `transfusion-reaction-timing` = delayed の Observation を足します。
- 実施取消・出庫取消では、その記録一式を削除します(取り消した輸血の記録を残さない)。
- Task の状態: requested 依頼済 / accepted 受付済 / in-progress 出庫済 / completed 実施済 / cancelled 中止。

### 例

- [ヘッダ](ServiceRequest-example-transfusion-order-header.html) / [製剤明細](ServiceRequest-example-transfusion-order-item.html)
- [Task](Task-example-transfusion-task.html)
- [出庫記録](Procedure-example-transfusion-dispense-procedure.html) / [出庫したバッグ](MedicationDispense-example-transfusion-dispense.html)
- [実施記録](Procedure-example-transfusion-procedure.html) / [バッグの投与](MedicationAdministration-example-transfusion-medication-administration.html) / [入れなかったバッグ](MedicationAdministration-example-transfusion-administration-returned.html) / [輸血副作用(即時)](Observation-example-transfusion-reaction-observation.html) / [輸血副作用(遅発性)](Observation-example-transfusion-reaction-observation-delayed.html) / [観察時点のバイタル](Observation-example-transfusion-vital-observation.html)
- 自己血: [ヘッダ](ServiceRequest-example-autologous-order-header.html) / [製剤明細](ServiceRequest-example-autologous-order-item.html) / [採血予定](Appointment-example-autologous-collection-appointment.html) / [採血記録](Procedure-example-autologous-collection-procedure.html) / [採血した血](MedicationDispense-example-autologous-unit-dispense.html)
- 患者の属性: [不規則抗体の特異性](Observation-example-transfusion-irregular-antibody-observation.html) / [造血幹細胞移植後の血液型](Observation-example-transfusion-transplant-blood-type-observation.html)
