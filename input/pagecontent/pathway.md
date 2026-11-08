### ePath との関係

クリニカルパスは [ePath R4 実装ガイド](https://e-path.jp/fhir/ePath/) に倣った CarePlan の木で表します。ePath の拡張・CodeSystem・IdSystem は本 IG のパッケージ依存にせず、URL で参照します(ePath のパッケージは JP Core 1.1.2 に依存しており、本 IG の JP Core 1.2.0 と衝突するため)。

### 木の構造

<div style="overflow: hidden;"><pre class="language-mermaid"><code class="language-mermaid">flowchart BT
  AP["CarePlan&lt;br/&gt;application (root)"]
  EV["CarePlan&lt;br/&gt;day"] -- partOf --> AP
  UN["CarePlan&lt;br/&gt;OAT unit"] -- partOf --> AP
  UN -- partOf --> EV
  UN -- goal --> OG["Goal&lt;br/&gt;outcome"]
  AS["CarePlan&lt;br/&gt;assessment"] -- partOf --> AP
  AS -- partOf --> EV
  AS -- partOf --> UN
  AS -- goal --> AG["Goal&lt;br/&gt;assessment"]
  TP["Procedure&lt;br/&gt;task"] -- basedOn --> AS
  TP -- basedOn --> OH["ServiceRequest&lt;br/&gt;order header"]:::ext
  EV -- "pathway-major-event-task" --> TP
  RO["Observation&lt;br/&gt;result"] -- basedOn --> AS
  EO["Observation&lt;br/&gt;outcome evaluation"] -- basedOn --> UN
  OG -- outcomeReference --> EO
  DA["Observation&lt;br/&gt;day assessment"] -- basedOn --> EV
  VT["Task&lt;br/&gt;pathway-variance"] -- focus --> EO
  VT -- basedOn --> UN
  EG["Goal&lt;br/&gt;application end"] -. "identifier (apply-goal-id)" .- AP
  classDef ext stroke-dasharray: 4 3
</code></pre></div>

<table class="grid" style="clear: both;">
<thead><tr><th>リソース</th><th>プロファイル</th><th>参照</th><th>主な要素・備考</th></tr></thead>
<tbody>
<tr><td style="white-space: nowrap;"><b>CarePlan</b> 適用 = 根</td><td><a href="StructureDefinition-fc-pathway-apply-care-plan.html">FC_PathwayApplyCarePlan</a></td><td><span style="white-space: nowrap;"><code>partOf</code>&nbsp;無し(part-of:missing&nbsp;= true)</span></td><td></td></tr>
<tr><td style="white-space: nowrap;"><span style="white-space: pre; color: #888;">├ </span><b>CarePlan</b> 病日</td><td><a href="StructureDefinition-fc-pathway-event-care-plan.html">FC_PathwayEventCarePlan</a></td><td><span style="white-space: nowrap;"><code>partOf</code>&nbsp;=&nbsp;[適用]</span><br><span style="white-space: nowrap;"><code>pathway-major-event-task</code>&nbsp;→&nbsp;タスク</span></td><td>主要イベント(<code>pathway-major-event</code>)</td></tr>
<tr><td style="white-space: nowrap;"><span style="white-space: pre; color: #888;">│ ├ </span><b>CarePlan</b> OAT 単位</td><td><a href="StructureDefinition-fc-pathway-unit-care-plan.html">FC_PathwayUnitCarePlan</a></td><td><span style="white-space: nowrap;"><code>partOf</code>&nbsp;=&nbsp;[適用, 病日]</span><br><span style="white-space: nowrap;"><code>goal</code>&nbsp;→&nbsp;アウトカム Goal</span></td><td></td></tr>
<tr><td style="white-space: nowrap;"><span style="white-space: pre; color: #888;">│ │ ├ </span><b>CarePlan</b> アセスメント</td><td><a href="StructureDefinition-fc-pathway-assessment-care-plan.html">FC_PathwayAssessmentCarePlan</a></td><td><span style="white-space: nowrap;"><code>partOf</code>&nbsp;=&nbsp;[適用, 病日, 単位]</span><br><span style="white-space: nowrap;"><code>goal</code>&nbsp;→&nbsp;アセスメント Goal</span></td><td></td></tr>
<tr><td style="white-space: nowrap;"><span style="white-space: pre; color: #888;">│ │ │ ├ </span><b>Procedure</b> タスク</td><td><a href="StructureDefinition-fc-pathway-task-procedure.html">FC_PathwayTaskProcedure</a></td><td><span style="white-space: nowrap;"><code>basedOn</code>&nbsp;=&nbsp;[アセスメント, 出したオーダーのヘッダ]</span></td><td></td></tr>
<tr><td style="white-space: nowrap;"><span style="white-space: pre; color: #888;">│ │ │ └ </span><b>Observation</b> 実測値</td><td><a href="StructureDefinition-fc-pathway-result-observation.html">FC_PathwayResultObservation</a></td><td><span style="white-space: nowrap;"><code>basedOn</code>&nbsp;→&nbsp;アセスメント</span></td><td>記録ごとに 1 件</td></tr>
<tr><td style="white-space: nowrap;"><span style="white-space: pre; color: #888;">│ │ └ </span><b>Observation</b> アウトカム評価</td><td><a href="StructureDefinition-fc-pathway-evaluation-observation.html">FC_PathwayEvaluationObservation</a></td><td><span style="white-space: nowrap;"><code>basedOn</code>&nbsp;→&nbsp;単位</span></td><td>記録ごとに 1 件。アウトカム Goal の <code>outcomeReference</code> がすべてを指す</td></tr>
<tr><td style="white-space: nowrap;"><span style="white-space: pre; color: #888;">│ │   └ </span><b>Task</b> pathway-variance 通知</td><td><a href="StructureDefinition-fc-pathway-variance-task.html">FC_PathwayVarianceTask</a></td><td><span style="white-space: nowrap;"><code>focus</code>&nbsp;→&nbsp;評価</span><br><span style="white-space: nowrap;"><code>basedOn</code>&nbsp;→&nbsp;単位</span></td><td>重要アウトカムが未達成のとき</td></tr>
<tr><td style="white-space: nowrap;"><span style="white-space: pre; color: #888;">│ └ </span><b>Observation</b> 病日の総合評価</td><td><a href="StructureDefinition-fc-pathway-day-assessment-observation.html">FC_PathwayDayAssessmentObservation</a></td><td><span style="white-space: nowrap;"><code>basedOn</code>&nbsp;→&nbsp;病日</span></td><td>病日に 1 件(上書き)</td></tr>
<tr><td style="white-space: nowrap;"><span style="white-space: pre; color: #888;">└ </span><b>Goal</b> 適用の終了</td><td><a href="StructureDefinition-fc-pathway-apply-goal.html">FC_PathwayApplyGoal</a></td><td></td><td>終了 / 中止のとき</td></tr>
</tbody>
</table>

- `partOf` は根から自分の親までの祖先すべてを持ちます(上流の `part-of` 検索で木を引くため)。
- `category[0]` は 1 つの CodeableConcept に coding を 2 つ持ちます: `care-plan-type#clinical-pathway`(パスの印)と階層(`pathway-level`: apply / event / oat-unit / assessment)。display は付けません。OAT 単位とアセスメントは `category[1]` 以降に ePath の分類を追加で持ちます。
- `pathway-display-order` で定義どおりの並びを保ちます(上流の id は uuid で並びを持たない)。OAT 単位・アセスメントの CarePlan とタスクの Procedure に付きます(適用と病日には付きません)。
- アウトカムの評価は記録のたびに評価 Observation(と、値が変わった観察項目の実測値 Observation)を新しく作り、前の記録は書き換えも削除もしません。1 病日に複数回の評価がすべて残ります。アウトカム Goal は最初の評価で作り、以後は最新の達成状況で書き換え、`outcomeReference` に記録すべてを記録順に持ちます。
- 観察項目に適正値か基準があれば、適用の時点でアセスメント Goal を作ります(`target[0].detailString` = 適正値の表記、続く target に数値の範囲 `detailRange` か許容値ごとの `detailCodeableConcept.text`)。評価で実測値を基準に当てた判定(1 達成 / 2 未達成)を `achievementStatus` に書きます。
- 病日の総合評価(ePath の compAssessment)は病日に 1 件で、書き直すと上書きし、本文を空にすると削除します。
- バリアンス通知は、重要アウトカム(EPathCarePlanCriticalIndicator = Y)を未達成と評価したときだけ作り、未達成でなくなれば cancelled にします。

### 識別子(ePath IdSystem)

| 階層 | system | value |
|---|---|---|
| 適用 | `.../IdSystem/apply-id` | `{施設番号}.{uuid}` |
| 病日 | `.../IdSystem/event-id` | 適用の値 + `.{経過日数}[-{pathStep}]` |
| OAT 単位 | `.../IdSystem/oat-unit-id` | 病日の値 + `.{unitKey}[-{repeatNo}]` |
| アセスメント | `.../IdSystem/assessment-id` | OAT 単位の値 + `.{assessmentKey}` |
| タスク | `.../IdSystem/task-id` | アセスメントの値 + `.{taskKey}` |
| 適用終了の Goal | `apply-goal-id` | 適用の値と同じ |
| アウトカムの Goal | `outcome-goal-id` | OAT 単位の値と同じ |
| 評価 Observation | `observation-evaluation-id` | OAT 単位の値 + `.{記録番号}` |
| アセスメントの Goal | `assessment-goal-id` | アセスメントの値と同じ |
| 実測値 Observation | `observation-result-id` | アセスメントの値 + `.{記録番号}` |
| 病日の総合評価 Observation | `observation-comp-assessment-id` | 病日の値と同じ |

記録番号は OAT 単位ごとの評価の記録の通し番号(1, 2, …)で、同じ回に記録した評価と実測値は同じ番号を持ちます。観察項目に結んでいないタスクは、assessmentKey = `ZZZZZZZZZZ` の「タスクのみの観察項目」のアセスメントで包みます。

値は親の値にピリオドで連結した全体を持ちます(例: `1311234567.4c1d2e3f-….1.u1.a1`)。

### ePath の拡張・CodeSystem

- 拡張(`http://e-path.jp/fhir/ePath/StructureDefinition/`): 適用に EPathCarePlanAdaptiveCriteriaConfirmation / EPathCarePlanAdaptiveCriteriaText / EPathCarePlanScheduledDays、病日に EPathCarePlanEventElapsedDays / EPathCarePlanPathStep / EPathCarePlanPathStepName / EPathCarePlanPathStepInpatientOutpatientType(I / O)、OAT 単位に EPathCarePlanStatusTypeWhenOccured(常に 12)/ EPathCarePlanCriticalIndicator(Y / N)/ EPathCarePlanUnplannedKind(Y / N)、アセスメントに EPathCarePlanStatusTypeWhenOccured、タスクの Procedure に EPathProcedureTaskPlannedDateTime(valueDate)、適用終了の Goal に EPathGoalStatusReason。
- CodeSystem(`http://e-path.jp/fhir/ePath/CodeSystem/`): アウトカムの区分(EPathBOMOutcomeCategoryCS: G 患者目標 / H 患者状態 / K 知識・教育・理解 / F 生活動作・リハビリ。ローカルコードのパスでも同じ)、BOM の中分類(EPathBOMOutcomeSubCategoryCS。BOM のアウトカムだけ)とコード(EPathBOMOutcomeCodeCS / EPathLocalOutcomeCodeCS、コード体系だけ選んだときは EPathLocalOutcomeCategoryCS)、アセスメント分類(EPathBOMAssessmentCategoryCS / EPathBOMAssessmentCodeCS、EPathLocalAssessmentCategoryCS / EPathLocalAssessmentCodeCS、コードが無ければ EPathAssessmentCodeEmptyCS#ZZZZZZZZZZ)、タスク分類(EPathTaskCategoryLv1CS: TP / EX / ML / NO / NC / EG / AL / MD、EPathTaskCategoryLv2CS(ePath に無い EGMG 服薬指導を足している。服薬指導オーダーの雛形を置く)、タスクコードは EPathLocalTaskCodeCS)、EPathPathClosingTypeCS(1 終了 / 2 中止)、EPathEvaluationItemCS(judgement 評価 / S / O / A / P / comp-assessment 総合評価。comp-assessment はアウトカム評価の自由記載の component と、病日の総合評価の code に使う)、EPathStateOfAchievementCS(1 達成 / 2 未達成（バリアンス）/ 3 未評価)。

### 本 IG の拡張

- `pathway-version`(適用した施設パスの版。版のあるパスだけ、適用の CarePlan に付く)。
- `pathway-major-event`(病日の主要イベントの名前)と `pathway-major-event-task`(主要イベントに選んだその日のタスクの Procedure)。病日の CarePlan に付きます。主要イベントの実施日時は、そのタスクの `basedOn` が指すオーダーの実施記録から読みます。
- `pathway-phase`(病日がどのフェーズか、code = phase_key)と `pathway-phase-note`(分岐を選んだ記録)。フェーズ分岐のあるパスはフェーズ単位で段階的に適用します。
- `pathway-evaluation-template`(評価の S / O / A / P をテンプレートで記入したときの QuestionnaireResponse、Observation.component 上)。
- `order-department`(評価・総合評価を記録した診療科。評価は記録ごと、総合評価は新規のときに付ける)。
- パスから出したオーダーのヘッダには `pathway-instance` identifier と `pathway-order` 拡張([オーダーセット・パス適用の印](order-set-pathway.html))。

### 例

- [適用](CarePlan-example-pathway-apply-care-plan.html) / [病日](CarePlan-example-pathway-event-care-plan.html) / [OAT 単位](CarePlan-example-pathway-unit-care-plan.html) / [アセスメント](CarePlan-example-pathway-assessment-care-plan.html)
- 主要イベントのある病日: [病日](CarePlan-example-pathway-surgery-event-care-plan.html) / [OAT 単位(BOM)](CarePlan-example-pathway-surgery-unit-care-plan.html) / [タスクのみの観察項目](CarePlan-example-pathway-task-only-assessment-care-plan.html) / [タスク](Procedure-example-pathway-surgery-task-procedure.html)
- [アウトカム Goal](Goal-example-pathway-outcome-goal.html) / [アセスメント Goal](Goal-example-pathway-assessment-goal.html) / [適用の終了](Goal-example-pathway-apply-goal.html)
- [タスク](Procedure-example-pathway-task-procedure.html) / [評価](Observation-example-pathway-evaluation-observation.html) / [実測値](Observation-example-pathway-result-observation.html) / [病日の総合評価](Observation-example-pathway-day-assessment-observation.html) / [バリアンス通知](Task-example-pathway-variance-task.html)
