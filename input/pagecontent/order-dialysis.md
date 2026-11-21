### 構造

<div style="overflow: hidden;"><pre class="language-mermaid"><code class="language-mermaid">flowchart BT
  SR["ServiceRequest&lt;br/&gt;dialysis order"]
  TK["Task&lt;br/&gt;dialysis"] -- focus --> SR
  AP["Appointment&lt;br/&gt;bed booking"] -- basedOn --> SR
  SL["Slot&lt;br/&gt;bed x day x shift"]:::ext
  SC["Schedule&lt;br/&gt;bed"]:::ext
  BD["Location&lt;br/&gt;bed"]:::ext
  UN["Location&lt;br/&gt;dialysis unit"]:::ext
  AP -- slot --> SL
  SL -- schedule --> SC
  SC -- actor --> BD
  AP -- participant --> BD
  BD -- partOf --> UN
  PH["Procedure&lt;br/&gt;session hub"] -- basedOn --> SR
  PH -- dialysis-appointment --> AP
  P2["Procedure&lt;br/&gt;additional procedure"] -- partOf --> PH
  OB["Observation&lt;br/&gt;measurement / blood pressure"] -- partOf --> PH
  MA["MedicationAdministration&lt;br/&gt;drug"] -- partOf --> PH
  CH["Procedure&lt;br/&gt;dialysis chart"] -- partOf --> PH
  CP["Observation&lt;br/&gt;chart point / event"] -- partOf --> CH
  CM["MedicationAdministration&lt;br/&gt;chart drug"] -- partOf --> CH
  classDef ext stroke-dasharray: 4 3
</code></pre></div>

<table class="grid" style="clear: both;">
<thead><tr><th>リソース</th><th>プロファイル</th><th>参照</th><th>主な要素・備考</th></tr></thead>
<tbody>
<tr><td style="white-space: nowrap;"><b>ServiceRequest</b> 透析オーダー</td><td><a href="StructureDefinition-fc-dialysis-order.html">FC_DialysisOrder</a></td><td></td><td><code>code</code> = 浄化方法<br><code>occurrenceDateTime</code> = 開始日<br><code>extension</code>: dialysis-order-end / dialysis-bedside / dialysis-schedule-pattern(0..*)/ dialysis-prescription</td></tr>
<tr><td style="white-space: nowrap;"><span style="white-space: pre; color: #888;">├ </span><b>Task</b> dialysis</td><td><a href="StructureDefinition-fc-dialysis-task.html">FC_DialysisTask</a></td><td><span style="white-space: nowrap;"><code>focus</code>&nbsp;→&nbsp;オーダー</span></td><td>期間中は accepted のまま。中断は on-hold + <code>statusReason.text</code></td></tr>
<tr><td style="white-space: nowrap;"><span style="white-space: pre; color: #888;">├ </span><b>Appointment</b> ベッドの予約</td><td><a href="StructureDefinition-fc-dialysis-appointment.html">FC_DialysisAppointment</a></td><td><span style="white-space: nowrap;"><code>basedOn</code>&nbsp;→&nbsp;オーダー</span><br><span style="white-space: nowrap;"><code>slot</code>&nbsp;→&nbsp;枠</span><br><span style="white-space: nowrap;"><code>participant</code>&nbsp;→&nbsp;患者・ベッド</span></td><td>1 回 = 1 件(別 transaction)<br><code>extension</code>: dialysis-shift</td></tr>
<tr><td style="white-space: nowrap;"><span style="white-space: pre; color: #888;">└ </span><b>Procedure</b> 実施記録ハブ(1 回)</td><td><a href="StructureDefinition-fc-dialysis-procedure.html">FC_DialysisProcedure</a></td><td><span style="white-space: nowrap;"><code>basedOn</code>&nbsp;→&nbsp;オーダー</span><br><span style="white-space: nowrap;"><code>dialysis-appointment</code>&nbsp;→&nbsp;予約</span></td><td><code>status</code>: preparation → in-progress → completed<br><code>usedCode</code> = 血液浄化器・特定保険医療材料(dialysis-material-quantity)</td></tr>
<tr><td style="white-space: nowrap;"><span style="white-space: pre; color: #888;">  ├ </span><b>Procedure</b> 追加の手技</td><td><a href="StructureDefinition-fc-dialysis-additional-procedure.html">FC_DialysisAdditionalProcedure</a></td><td><span style="white-space: nowrap;"><code>partOf</code>&nbsp;→&nbsp;ハブ</span><br><span style="white-space: nowrap;"><code>basedOn</code>&nbsp;→&nbsp;オーダー</span></td><td><code>code</code> = 診療行為コード(dialysis-procedure-code)</td></tr>
<tr><td style="white-space: nowrap;"><span style="white-space: pre; color: #888;">  ├ </span><b>Observation</b> 回の測定値</td><td><a href="StructureDefinition-fc-dialysis-measurement-observation.html">FC_DialysisMeasurementObservation</a></td><td><span style="white-space: nowrap;"><code>partOf</code>&nbsp;→&nbsp;ハブ</span></td><td>透析前後の体重・除水量・実透析時間・QB・QD</td></tr>
<tr><td style="white-space: nowrap;"><span style="white-space: pre; color: #888;">  ├ </span><b>Observation</b> 透析前後の血圧</td><td><a href="StructureDefinition-fc-dialysis-bp-observation.html">FC_DialysisBloodPressureObservation</a></td><td><span style="white-space: nowrap;"><code>partOf</code>&nbsp;→&nbsp;ハブ</span></td><td><code>category</code> = vital-signs + order-type#dialysis<br><code>extension</code>: dialysis-measurement-timing</td></tr>
<tr><td style="white-space: nowrap;"><span style="white-space: pre; color: #888;">  ├ </span><b>MedicationAdministration</b> 薬剤</td><td><a href="StructureDefinition-fc-dialysis-medication-administration.html">FC_DialysisMedicationAdministration</a></td><td><span style="white-space: nowrap;"><code>partOf</code>&nbsp;→&nbsp;ハブ</span></td><td><code>extension</code>: dialysis-bundled-medication / medication-lot-number</td></tr>
<tr><td style="white-space: nowrap;"><span style="white-space: pre; color: #888;">  └ </span><b>Procedure</b> 透析経過表</td><td><a href="StructureDefinition-fc-dialysis-chart-procedure.html">FC_DialysisChartProcedure</a></td><td><span style="white-space: nowrap;"><code>partOf</code>&nbsp;→&nbsp;ハブ</span></td><td><code>category</code> = order-type#dialysis-chart。<code>basedOn</code> は持たない</td></tr>
<tr><td style="white-space: nowrap;"><span style="white-space: pre; color: #888;">    ├ </span><b>Observation</b> 打点</td><td><a href="StructureDefinition-fc-dialysis-chart-observation.html">FC_DialysisChartObservation</a></td><td><span style="white-space: nowrap;"><code>partOf</code>&nbsp;→&nbsp;透析経過表</span></td><td>血圧・脈拍・SpO2・体温(LOINC)と装置の値(dialysis-measurement)</td></tr>
<tr><td style="white-space: nowrap;"><span style="white-space: pre; color: #888;">    ├ </span><b>Observation</b> イベント</td><td><a href="StructureDefinition-fc-dialysis-chart-event-observation.html">FC_DialysisChartEventObservation</a></td><td><span style="white-space: nowrap;"><code>partOf</code>&nbsp;→&nbsp;透析経過表</span></td><td><code>code</code> = dialysis-event</td></tr>
<tr><td style="white-space: nowrap;"><span style="white-space: pre; color: #888;">    └ </span><b>MedicationAdministration</b> 透析中の薬剤</td><td><a href="StructureDefinition-fc-dialysis-chart-medication-administration.html">FC_DialysisChartMedicationAdministration</a></td><td><span style="white-space: nowrap;"><code>partOf</code>&nbsp;→&nbsp;透析経過表</span></td><td>単回(completed)/ 持続(in-progress → completed)</td></tr>
<tr><td style="white-space: nowrap;"><b>Observation</b> ドライウェイト(患者単位)</td><td><a href="StructureDefinition-fc-dialysis-dry-weight-observation.html">FC_DialysisDryWeightObservation</a></td><td></td><td>partOf を持たない</td></tr>
<tr><td style="white-space: nowrap;"><b>QuestionnaireResponse</b> 患者メモ(患者単位)</td><td><a href="StructureDefinition-fc-questionnaire-response.html">FC_QuestionnaireResponse</a></td><td></td><td><code>meta.tag</code> = questionnaire-response-purpose#dialysis-memo</td></tr>
<tr><td style="white-space: nowrap;"><b>Location</b> 透析室</td><td><a href="StructureDefinition-fc-dialysis-unit.html">FC_DialysisUnit</a></td><td></td><td><code>type</code> = location-type#dialysis-unit、<code>physicalType</code> = ro</td></tr>
<tr><td style="white-space: nowrap;"><span style="white-space: pre; color: #888;">└ </span><b>Location</b> ベッド</td><td><a href="StructureDefinition-fc-dialysis-bed.html">FC_DialysisBed</a></td><td><span style="white-space: nowrap;"><code>partOf</code>&nbsp;→&nbsp;透析室</span></td><td><code>physicalType</code> = bd</td></tr>
<tr><td style="white-space: nowrap;"><span style="white-space: pre; color: #888;">  └ </span><b>Schedule</b> ベッドの枠表</td><td><a href="StructureDefinition-fc-dialysis-bed-schedule.html">FC_DialysisBedSchedule</a></td><td><span style="white-space: nowrap;"><code>actor</code>&nbsp;→&nbsp;ベッド</span></td><td><code>serviceType</code> = schedule-service-type#dialysis</td></tr>
<tr><td style="white-space: nowrap;"><span style="white-space: pre; color: #888;">    └ </span><b>Slot</b> 枠(日 × シフト)</td><td><a href="StructureDefinition-fc-dialysis-slot.html">FC_DialysisSlot</a></td><td><span style="white-space: nowrap;"><code>schedule</code>&nbsp;→&nbsp;枠表</span></td><td>定員 1</td></tr>
</tbody>
</table>

### オーダー

- リハビリと同じ期間継続型です。ヘッダ ServiceRequest 1 件が期間中続き、明細は持ちません。`occurrenceDateTime` = 開始日(日付のみ)、`dialysis-order-end` = 終了日(上流の `order-period` 検索で期間を引く)。
- `dialysis-schedule-pattern` は曜日(days-of-week)× シフト(dialysis-shift)の組で、曜日の並び順に繰り返します。シフトのコードは施設設定のもので、display は登録時のシフト名です(施設設定の名前を変えても登録済みのオーダーの表示は変わりません)。ICU・病棟のベッドサイドで行うときは `dialysis-bedside` を付け、曜日 × シフトを持ちません。
- `dialysis-prescription` は 1 回の透析の条件で、入力した項目だけを子の拡張に持ちます。

| 子の拡張 | 型 | 内容 |
|---|---|---|
| duration-minutes | integer | 透析時間(分) |
| qb / qd | Quantity(UCUM mL/min) | 血流量 / 透析液流量 |
| purifier(0..*) | CodeableConcept | 血液浄化器(blood-purifier + text) |
| anticoagulant | CodeableConcept | 抗凝固薬(medicine-code + YJ、text) |
| anticoagulant-initial-dose / -continuous-dose | Quantity(unit のみ) | 初回量(単位 / IU / mg)/ 持続量(その /h) |
| dialysate | CodeableConcept | 透析液(HD / HDF / I-HDF / CHDF / CHD) |
| substitution-fluid / substitution-volume | CodeableConcept / Quantity(UCUM L) | 補充液と補充液量(HDF / I-HDF / CHDF) |
| replacement-fluid / replacement-volume | CodeableConcept / Quantity(UCUM mL) | 置換液と置換液量(PE / DFPP) |
| access-type / access-site | code / string | バスキュラーアクセスの種類(avf / avg / catheter / other)と部位 |
| needle | string | 穿刺針 |

- 条件の変更は同じオーダーの更新(PUT)で行います。ドライウェイトはオーダーに持たず、患者単位の Observation に持ちます。

### 進捗

- Task の状態: requested 依頼済 / accepted 実施中 / on-hold 中断 / completed 終了 / cancelled 中止。日々の実施では Task を変えません。
- 終了は、Task を completed にする transaction に、オーダーの `dialysis-order-end` の書き込みと終了日の翌日以降の予約の取り消しを入れます。中止はオーダーを revoked にして当日以降の予約を取り消します。中断は `statusReason.text` = 「中断 {開始日}〜{再開予定日}」で、その期間(再開予定日が無ければ中断開始日以降すべて)の予約を取り消し、オーダーの期間は触りません。
- 退院では、入院(`category[setting]` = inpatient)の透析オーダーに退院日を終了日として書き、退院日の翌日以降の予約を取り消します。外来の維持透析は触りません。

### 透析室・ベッド・予約

- 透析室とベッドは Location で、どちらも `type` = location-type#dialysis-unit です(診察室・病棟と区別するため)。ベッドは病床ではないので入院の `Encounter.location` にはしません。
- ベッドを足すときは、ベッドの Location とそれを actor にする Schedule を 1 transaction で作ります。枠(Slot)は透析室の設定画面でシフトの開始・終了時刻から日 × シフトで作り、Schedule に `schedule-slot-pattern` を付けません。
- 予約はオーダーのパターンから N 週ぶんを 1 transaction で展開します(予約の POST と枠の busy 化の組)。予約の状態は入室・開始で arrived、終了で fulfilled、実施取消で booked に戻ります。

### 実施記録・透析経過表

- 1 回の透析 = 実施記録のハブ 1 件で、入室(preparation)→ 開始(in-progress、`performedPeriod.start`)→ 終了(completed、`performedPeriod.end`)と進みます。開始の入力で透析前の体重・血圧、終了の入力で透析後の体重・血圧・除水量・実透析時間・QB・QD・薬剤・器材・追加の手技を同じ transaction で書きます。
- 薬剤のうち人工腎臓の所定点数に含まれるものは記録に残しつつ `dialysis-bundled-medication` を付け、会計(レセプトコンピュータ連携)に送りません。
- 透析経過表は透析中の時系列記録で、実施記録のハブを partOf で指す別のハブにぶら下げます。回の終了の transaction で経過表のハブも completed にします。実施取消では経過表 → 子 → ハブの順に削除します。

### 患者メモ

- 消毒液・止血方法・導入年月日・シャントのシェーマなど、穿刺・止血のたびに見返す患者ごとの状態です。同梱の雛形テンプレート `http://fhir-client.local/Questionnaire/dialysis-memo-01`(name = HD_MEMO_01、版 1.0.0)の回答を患者 1 人に 1 件持ち、書き直しは同じ回答の更新にします。
- 入院に結び付かないので `meta.tag` = questionnaire-response-purpose#dialysis-memo で引き、カルテの時系列には出しません。テンプレートは施設が同じ url のまま版を上げて項目や台紙を直します。

| linkId | 型 | 項目 |
|---|---|---|
| intro_date | date | 導入年月日 |
| grp_puncture / disinfectant | choice | 消毒液(01 クロルヘキシジンアルコール / 02 ポビドンヨード / 03 消毒用エタノール / 09 その他) |
| grp_puncture / disinfectant_note | string | 消毒液の補足 |
| grp_hemostasis / hemostasis | choice(複数) | 止血方法(01 用手圧迫 / 02 止血ベルト / 03 止血パッド / 09 その他) |
| grp_hemostasis / hemostasis_minutes | integer | 止血時間(分) |
| grp_hemostasis / hemostasis_note | string | 止血の補足 |
| shunt_schema | display(シェーマ) | シャントのシェーマ(questionnaire-response-annotated-image) |
| remarks | text | 注意事項 |

### 例

- [透析オーダー(外来の維持透析)](ServiceRequest-example-dialysis-order.html)
- [透析オーダー(入院のベッドサイド CHDF)](ServiceRequest-example-dialysis-bedside-order.html)
- [Task(実施中)](Task-example-dialysis-task.html)、[Task(中断)](Task-example-dialysis-task-on-hold.html)
- [透析室](Location-example-dialysis-unit.html)、[ベッド](Location-example-dialysis-bed.html)、[枠表](Schedule-example-dialysis-bed-schedule.html)、[枠](Slot-example-dialysis-slot.html)、[予約](Appointment-example-dialysis-appointment.html)
- [実施記録](Procedure-example-dialysis-procedure.html)、[追加の手技](Procedure-example-dialysis-additional-procedure.html)
- [透析前体重](Observation-example-dialysis-pre-weight.html)、[実透析時間](Observation-example-dialysis-actual-minutes.html)、[透析後の血圧](Observation-example-dialysis-post-bp.html)、[ドライウェイト](Observation-example-dialysis-dry-weight.html)
- [薬剤](MedicationAdministration-example-dialysis-medication.html)
- [透析経過表](Procedure-example-dialysis-chart-procedure.html)、[打点](Observation-example-dialysis-chart-observation.html)、[イベント](Observation-example-dialysis-chart-event.html)、[透析中の薬剤](MedicationAdministration-example-dialysis-chart-medication.html)
- [患者メモ](QuestionnaireResponse-example-dialysis-memo.html)
