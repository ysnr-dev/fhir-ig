// 透析(血液浄化)オーダー: オーダー・進捗 Task・実施記録・透析経過表・透析室とベッド・予約。

// ---- オーダー ----

Profile: FC_DialysisOrder
Parent: FC_OrderHeader
Id: fc-dialysis-order
Title: "透析オーダー"
Description: """透析(血液浄化)の指示。明細 ServiceRequest は無い。リハビリと同じ期間継続型で、ヘッダ 1 件が期間中続き、各回の予約と実施がこれを指す。

- code = 浄化方法(dialysis-modality)。occurrenceDateTime = 開始日(日付のみ)。dialysis-order-end = 終了日(無ければ継続中。上流の order-period で検索)。
- dialysis-schedule-pattern = 曜日 × シフト(1 つ以上)。ベッドサイドで行うときは dialysis-bedside を付け、曜日 × シフトを持たない。
- dialysis-prescription = 透析条件(透析時間・QB・QD・血液浄化器・抗凝固薬・液・バスキュラーアクセス・穿刺針)。1 回の透析の属性なので明細にしない。
- 条件の変更は同じオーダーの更新(PUT)で行い、展開済みの予約の basedOn はそのまま。ドライウェイトは患者の状態値として Observation に持ち、オーダーには持たない。
- 部門一覧の「終了」は Task を completed にし、同じ transaction で dialysis-order-end を書き、終了日の翌日以降の予約を取り消す。「中止」は Task を cancelled にし、オーダーを revoked にして当日以降の予約を取り消す。
- 退院では、入院(category[setting] = inpatient)の透析オーダーに退院日を終了日として書き、退院日の翌日以降の予約を取り消す。外来の維持透析は入院・退院をまたいで続くので触らない。"""
* category[orderType] = $order-type#dialysis "透析"
* code 1..1 MS
* code from DialysisModalityVS (required)
* code.coding 1..1
* code.text 1..1
* occurrence[x] only dateTime
* occurrenceDateTime 1..1
* occurrenceDateTime ^short = "開始日(日付のみ)"
* extension contains
    DialysisOrderEnd named orderEnd 0..1 MS and
    DialysisBedside named bedside 0..1 MS and
    DialysisSchedulePattern named schedulePattern 0..* MS and
    DialysisPrescription named prescription 0..1 MS
* extension[schedulePattern] ^short = "曜日 × シフト(ベッドサイドでは持たない)"

// ---- 進捗 Task ----

ValueSet: FCTaskStatusDialysisVS
Id: fc-task-status-dialysis-vs
Title: "透析 Task の状態"
Description: "requested 依頼済 / accepted 実施中 / on-hold 中断 / completed 終了 / cancelled 中止"
* insert FCMeta
* $task-status#requested
* $task-status#accepted
* $task-status#on-hold
* $task-status#completed
* $task-status#cancelled

Profile: FC_DialysisTask
Parent: FC_DepartmentTask
Id: fc-dialysis-task
Title: "透析 進捗 Task"
Description: """透析室の受け入れ状態。日々の実施では動かさない。

- requested 依頼済 / accepted 実施中(期間中ずっとこの状態で、予約の展開と実施はこの状態でだけ行う)/ on-hold 中断 / completed 終了 / cancelled 中止。
- on-hold は他疾患での入院などで外来の維持透析をしばらく行わないときに使い、statusReason.text = 「中断 {開始日}〜{再開予定日}」(再開予定日が無ければ「〜」で終わる)。中断の期間(再開予定日が無ければ中断開始日以降すべて)の予約を同じ transaction で取り消し、オーダーの期間は触らない。on-hold 以外の状態では statusReason を持たない。
- 終了取消・中止取消・再開では予約を戻さない。"""
* code = $task-code#dialysis "透析"
* status from FCTaskStatusDialysisVS (required)
* focus only Reference(FC_DialysisOrder)
* statusReason 0..1 MS
* statusReason.text 1..1
* statusReason.text ^short = "中断 YYYY-MM-DD〜YYYY-MM-DD(再開予定日は省略可)"

// ---- 実施記録 ----

ValueSet: FCDialysisProcedureStatusVS
Id: fc-dialysis-procedure-status-vs
Title: "透析の実施記録の状態"
Description: "preparation 入室 / in-progress 透析中 / completed 終了"
* insert FCMeta
* http://hl7.org/fhir/event-status#preparation
* http://hl7.org/fhir/event-status#in-progress
* http://hl7.org/fhir/event-status#completed

Profile: FC_DialysisProcedure
Parent: FC_ProcedureHub
Id: fc-dialysis-procedure
Title: "透析 実施記録"
Description: """1 回の透析(ハブ)。期間中に回の数だけ積み上がる。

- status: preparation(入室)→ in-progress(開始)→ completed(終了)。入室・開始を飛ばして終了の入力で一度に記録したときは最初から completed。
- code = オーダーの code の複製(浄化方法)。performedPeriod = 開始〜終了(入室の段階では持たない)。performer = 記録した職員(ログイン中の職員が医療従事者のときだけ)。
- usedCode = 血液浄化器(blood-purifier、数量の unit = 本)と特定保険医療材料(medical-material)。text は常にあり、マスタに無い名称の手入力は text だけ。数量は dialysis-material-quantity。
- dialysis-appointment = 対応する予約(ベッドサイドは無し)。予約は入室・開始で arrived、終了で fulfilled にする(同じ transaction)。
- 測定値・血圧・薬剤・追加の手技は partOf でぶら下がる。ドライウェイトは見直したときだけ患者単位の Observation(partOf を持たない)を同じ transaction で足す。
- Task は変えない。実施取消は経過表 → 子 → ハブの順に削除し、予約を booked に戻す(ドライウェイトは消さない)。
- 会計(レセプトコンピュータ連携)は、維持透析(HD / HDF / I-HDF)は performedPeriod の長さの区分(4 時間未満 / 4 時間以上 5 時間未満 / 5 時間以上)、急性血液浄化は浄化方法ごとにコードを当て、追加の手技はそのコードで送る。"""
* category.coding[orderType] = $order-type#dialysis "透析"
* status from FCDialysisProcedureStatusVS (required)
* basedOn 1..1
* basedOn only Reference(FC_DialysisOrder)
* code 1..1 MS
* code from DialysisModalityVS (required)
* performed[x] only Period
* performed[x] MS
* performer 0..1 MS
* usedCode MS
* usedCode.text 1..1
* usedCode.coding 0..1
* usedCode.extension contains DialysisMaterialQuantity named quantity 0..1
* partOf 0..0
* note 0..1
* note ^short = "note[0].text = 終了時のコメント"
* extension contains DialysisAppointment named appointment 0..1 MS

Profile: FC_DialysisAdditionalProcedure
Parent: FC_ProcedureHub
Id: fc-dialysis-additional-procedure
Title: "透析の追加の手技"
Description: "透析の回で行った追加の手技(加算など)。終了の入力で、手技 1 つにつき 1 件。code = レセプト電算の診療行為コード(dialysis-procedure-code)+ text = 名称。partOf = 回のハブ、basedOn = オーダー(カルテの詳細はオーダーの _revinclude で読む)。performedDateTime = 回の開始時刻。performer は持たない。"
* category.coding[orderType] = $order-type#dialysis "透析"
* status = #completed
* basedOn 1..1
* basedOn only Reference(FC_DialysisOrder)
* partOf 1..1 MS
* partOf only Reference(FC_DialysisProcedure)
* code 1..1
* code.coding 1..1
* code.coding.system = "http://fhir-client.local/CodeSystem/dialysis-procedure-code"
* code.text 1..1
* performed[x] only dateTime
* performer 0..0

Profile: FC_DialysisMeasurementObservation
Parent: Observation
Id: fc-dialysis-measurement-observation
Title: "透析の回の測定値"
Description: "回の測定値(透析前体重・透析後体重・除水量・実透析時間・QB・QD)。category = order-type#dialysis、code = dialysis-measurement + text、valueQuantity は UCUM(実透析時間の unit は「分」、code = min)。透析前体重は開始の時刻(開始の入力で記録済みなら書き直さない)、それ以外は終了の時刻で、終了の入力で値を入れたものだけ作る。実透析時間は開始〜終了の分数。partOf = 回のハブ。"
* insert FCMeta
* status = #final
* category 1..1
* category = $order-type#dialysis "透析"
* code from DialysisSessionMeasurementVS (required)
* code.coding 1..1
* code.text 1..1
* subject 1..1
* subject only Reference(FC_Patient)
* effective[x] only dateTime
* effective[x] 1..1
* value[x] only Quantity
* value[x] 1..1
* valueQuantity.system = $ucum
* partOf 1..1
* partOf only Reference(FC_DialysisProcedure)
* performer 0..1 MS
* performer only Reference(FC_Practitioner)

Profile: FC_DialysisBloodPressureObservation
Parent: Observation
Id: fc-dialysis-bp-observation
Title: "透析前後の血圧"
Description: "透析前(開始の時刻)と透析後(終了の時刻)の血圧。経過表にそのまま出るよう category の先頭を vital-signs にし、2 番目に order-type#dialysis を置く。code = LOINC 85354-9(component 8480-6 収縮期 / 8462-4 拡張期、mm[Hg])。dialysis-measurement-timing = pre / post。partOf = 回のハブ。"
* insert FCMeta
* status = #final
* category 2..2
* category ^slicing.discriminator[0].type = #pattern
* category ^slicing.discriminator[0].path = "$this"
* category ^slicing.rules = #closed
* category ^slicing.ordered = true
* category contains
    vitalSigns 1..1 and
    orderType 1..1
* category[vitalSigns] = $obs-category#vital-signs
* category[orderType] = $order-type#dialysis "透析"
* code = $loinc#85354-9
* code.coding 1..1
* subject 1..1
* subject only Reference(FC_Patient)
* effective[x] only dateTime
* effective[x] 1..1
* value[x] 0..0
* component 2..2
* component.code.coding.system = $loinc
* component.value[x] only Quantity
* component.valueQuantity.system = $ucum
* component.valueQuantity.code = #mm[Hg]
* partOf 1..1
* partOf only Reference(FC_DialysisProcedure)
* performer 0..1 MS
* performer only Reference(FC_Practitioner)
* extension contains DialysisMeasurementTiming named timing 1..1 MS

Profile: FC_DialysisDryWeightObservation
Parent: Observation
Id: fc-dialysis-dry-weight-observation
Title: "ドライウェイト"
Description: "患者単位のドライウェイト(kg)。終了の入力で直近の値から変えたときだけ 1 件足す(effectiveDateTime = 回の終了時刻)。partOf を持たない。最新の値は code = dialysis-measurement|dry-weight を _sort=-date で 1 件引く。"
* insert FCMeta
* status = #final
* category 1..1
* category = $order-type#dialysis "透析"
* code = DialysisMeasurementCS#dry-weight "ドライウェイト"
* code.coding 1..1
* code.text 1..1
* subject 1..1
* subject only Reference(FC_Patient)
* effective[x] only dateTime
* effective[x] 1..1
* value[x] only Quantity
* value[x] 1..1
* valueQuantity = $ucum#kg "kg"
* partOf 0..0
* performer 0..1 MS
* performer only Reference(FC_Practitioner)

Profile: FC_DialysisMedicationAdministration
Parent: FC_MedicationAdministration
Id: fc-dialysis-medication-administration
Title: "透析の薬剤"
Description: "回で使った薬剤(ESA・鉄・ヘパリンなど)。終了の入力で 1 薬剤 1 件、effectiveDateTime = 回の開始時刻。初期値はオーダーの抗凝固薬・液(維持透析の透析液と補充液は所定点数に含まれ送らないので除く)と透析経過表の薬剤。dosage.dose = 量(製剤単位。unit は院内の単位名)、dosage.route = route-codes(IV 静脈内 / SC 皮下 / IM 筋肉内 / PO 経口)。所定点数に含まれる薬剤は dialysis-bundled-medication を付けて会計に送らない。medication-lot-number = ロット番号。"
* status = #completed
* partOf 1..1
* partOf only Reference(FC_DialysisProcedure)
* medicationCodeableConcept.text 1..1
* effective[x] only dateTime
* extension contains DialysisBundledMedication named bundled 0..1 MS

// ---- 透析経過表 ----

ValueSet: FCDialysisChartStatusVS
Id: fc-dialysis-chart-status-vs
Title: "透析経過表の状態"
Description: "in-progress 記録中 / completed 回の終了で閉じた"
* insert FCMeta
* http://hl7.org/fhir/event-status#in-progress
* http://hl7.org/fhir/event-status#completed

Profile: FC_DialysisChartProcedure
Parent: $JP_Procedure
Id: fc-dialysis-chart-procedure
Title: "透析経過表"
Description: """透析中の時系列記録のハブ。1 回の透析につき 1 件で、最初の打点と同じ transaction で作る(urn:uuid で結ぶ)。

- category = order-type#dialysis-chart、code.text = 透析経過表。partOf = 回のハブ(実施記録)。basedOn は持たない(カルテの詳細の _revinclude に打点を乗せないため)。
- status: in-progress(記録中)→ completed(回の終了の transaction で閉じ、performedPeriod.end = 回の終了時刻)。回が終わってから作るときは最初から completed。
- 打点・イベント・薬剤が partOf でぶら下がる。回の開始・終了は実施記録のハブが正本で、イベントには持たない。
- 経過表の取消と回の実施取消では、打点・イベント・薬剤 → ハブの順に削除する。"""
* insert FCMeta
* category 1..1 MS
* category.coding 1..1
* category.coding = $order-type#dialysis-chart "透析経過表"
* status from FCDialysisChartStatusVS (required)
* code 1..1
* code.text = "透析経過表"
* subject only Reference(FC_Patient)
* basedOn 0..0
* partOf 1..1 MS
* partOf only Reference(FC_DialysisProcedure)
* performed[x] only Period
* performed[x] 1..1
* performedPeriod.start 1..1
* performer 0..1 MS
* performer.actor only Reference(FC_Practitioner)

Profile: FC_DialysisChartObservation
Parent: Observation
Id: fc-dialysis-chart-observation
Title: "透析経過表の打点"
Description: "1 時点で入力した項目ごとに 1 件(同じ時点の組は 1 transaction)。category = order-type#dialysis-chart。code はバイタル(LOINC 85354-9 血圧パネル(component 8480-6 / 8462-4)/ 8867-4 脈拍 / 2708-6 SpO2 / 8310-5 体温)か装置の値(dialysis-measurement の qb / qd / uf-rate / ultrafiltration(累積除水)/ venous-pressure / arterial-pressure / tmp)。code.text は持たない。valueQuantity は UCUM。partOf = 透析経過表。performer は持たない。"
* insert FCMeta
* status = #final
* category 1..1
* category = $order-type#dialysis-chart "透析経過表"
* code ^short = "LOINC(85354-9 / 8867-4 / 2708-6 / 8310-5)か dialysis-measurement の装置の値"
* code.coding 1..1
* subject 1..1
* subject only Reference(FC_Patient)
* effective[x] only dateTime
* effective[x] 1..1
* value[x] only Quantity
* valueQuantity.system = $ucum
* component.code.coding.system = $loinc
* component.value[x] only Quantity
* partOf 1..1
* partOf only Reference(FC_DialysisChartProcedure)
* performer 0..0

Profile: FC_DialysisChartEventObservation
Parent: Observation
Id: fc-dialysis-chart-event-observation
Title: "透析経過表のイベント"
Description: "穿刺・除水停止・除水再開・血圧低下・補液・回路交換・返血・止血確認・その他。category = order-type#dialysis-chart、code = dialysis-event + text、effectiveDateTime、note = メモ(その他の内容・補液の量など。入力したときだけ)。値は持たない。partOf = 透析経過表。"
* insert FCMeta
* status = #final
* category 1..1
* category = $order-type#dialysis-chart "透析経過表"
* code from DialysisEventVS (required)
* code.coding 1..1
* code.text 1..1
* subject 1..1
* subject only Reference(FC_Patient)
* effective[x] only dateTime
* effective[x] 1..1
* value[x] 0..0
* note 0..1
* partOf 1..1
* partOf only Reference(FC_DialysisChartProcedure)
* performer 0..0

ValueSet: FCDialysisChartDrugStatusVS
Id: fc-dialysis-chart-drug-status-vs
Title: "透析経過表の薬剤の状態"
Description: "completed 単回の投与・持続の終了 / in-progress 持続の投与中"
* insert FCMeta
* http://terminology.hl7.org/CodeSystem/medication-admin-status#completed
* http://terminology.hl7.org/CodeSystem/medication-admin-status#in-progress

Profile: FC_DialysisChartMedicationAdministration
Parent: MedicationAdministration
Id: fc-dialysis-chart-medication-administration
Title: "透析経過表の薬剤"
Description: "透析中の補液・昇圧薬などの時刻つきの記録。category = order-type#dialysis-chart、medicationCodeableConcept = medicine-code(display = 名称)+ YJ(あれば)、text = 名称。単回は completed + effectiveDateTime + dosage.dose、持続は in-progress + effectivePeriod.start + dosage.rateQuantity(unit は自由記載)で作り、終了で completed + effectivePeriod.end にする。dosage.route = route-codes(IV / SC / IM / PO)。partOf = 透析経過表。会計に送るのは実施記録の薬剤(FC_DialysisMedicationAdministration)で、経過表の薬剤は終了の入力の初期値になる。"
* insert FCMeta
* status from FCDialysisChartDrugStatusVS (required)
* category 1..1
* category = $order-type#dialysis-chart "透析経過表"
* subject 1..1
* subject only Reference(FC_Patient)
* medication[x] only CodeableConcept
* medicationCodeableConcept.coding 1..*
* medicationCodeableConcept.text 1..1
* partOf 1..1
* partOf only Reference(FC_DialysisChartProcedure)
* performer 0..0

// ---- 透析室・ベッド・枠表・枠・予約 ----

Profile: FC_DialysisUnit
Parent: $JP_Location
Id: fc-dialysis-unit
Title: "透析室"
Description: "透析室。type = location-type#dialysis-unit、physicalType = ro、partOf は持たない。status: active / inactive(無効にした透析室のベッドはボードに出さない)。"
* insert FCMeta
* status 1..1
* mode = #instance
* name 1..1 MS
* type 1..1
* type = LocationTypeCS#dialysis-unit "透析室"
* physicalType 1..1
* physicalType = $location-physical-type#ro
* partOf 0..0

Profile: FC_DialysisBed
Parent: $JP_Location
Id: fc-dialysis-bed
Title: "透析ベッド"
Description: "透析室のベッド。type = location-type#dialysis-unit、physicalType = bd、partOf = 透析室。name = ベッド名(追加時は既存の数字の名前の最大の次から連番)。病床ではないので入院の Encounter.location にはしない。ベッドの追加は Location と枠表(FC_DialysisBedSchedule)を同じ transaction で作る。名前・有効の変更は枠表の名前と active も揃える。"
* insert FCMeta
* status 1..1
* mode = #instance
* name 1..1 MS
* type 1..1
* type = LocationTypeCS#dialysis-unit "透析室"
* physicalType 1..1
* physicalType = $location-physical-type#bd
* partOf 1..1
* partOf only Reference(FC_DialysisUnit)

Profile: FC_DialysisBedSchedule
Parent: Schedule
Id: fc-dialysis-bed-schedule
Title: "透析ベッドの枠表"
Description: "透析ベッド 1 台につき 1 件。actor = ベッド(display = 透析室名 + ベッド名)、serviceType = schedule-service-type#dialysis + text = 透析室名 + ベッド名。active はベッドの有効と揃える。枠はシフト(施設設定)から透析室の設定画面で作るので schedule-slot-pattern を持たない。specialty は持たない。"
* insert FCMeta
* active 1..1
* actor 1..1
* actor only Reference(FC_DialysisBed)
* actor.display 1..1
* serviceType 1..1 MS
* serviceType.coding 1..1
* serviceType.coding = http://fhir-client.local/CodeSystem/schedule-service-type#dialysis "透析"
* serviceType.text 1..1
* serviceType.text ^short = "透析室名 + ベッド名"
* specialty 0..0

Profile: FC_DialysisSlot
Parent: Slot
Id: fc-dialysis-slot
Title: "透析ベッドの枠"
Description: "ベッド × 日 × シフトで 1 件(定員 1)。start / end = シフトの開始・終了時刻。休日も作る。同じ日 × シフトの開始に枠があれば作らない。appointmentType = v2-0276#ROUTINE。予約で busy にする。"
* insert FCMeta
* schedule only Reference(FC_DialysisBedSchedule)
* appointmentType 1..1
* appointmentType.coding 1..1
* appointmentType.coding.system = $v2-0276
* appointmentType.coding.code = #ROUTINE

Profile: FC_DialysisAppointment
Parent: Appointment
Id: fc-dialysis-appointment
Title: "透析の予約"
Description: """透析ベッドの予約。1 回 = 1 件。

- 曜日 × シフトのパターンから N 週ぶんを 1 transaction で作る(予約の POST と枠の busy 化の組を件数ぶん)。臨時は 1 件。枠の PUT には読んだ版の If-Match が付き、先に取られた枠があると transaction 全体が 412 になる。
- basedOn = 透析オーダー。participant = 患者(先頭)とベッド(Location)、いずれも required = required、status = accepted。slot = ベッドの枠。serviceType はベッドの枠表から複製し、description = 枠表の名前。appointmentType = v2-0276#ROUTINE。
- dialysis-shift = シフト(display = 予約時のシフト名)。
- status: booked(予約済)→ arrived(入室・開始)→ fulfilled(終了)。実施取消で booked に戻す。オーダーの終了・中止・中断・退院での打ち切りでは対象の予約を cancelled にし、枠を free に戻す。
- 予約の移動は別のベッド・日・シフトの枠へ移し、元の枠を空きに戻す。ボードのドラッグで同じ日 × シフトの 2 件のベッドを入れ替えるときは、枠・ベッド・時刻・description を交換する(枠は busy のまま)。"""
* insert FCMeta
* basedOn 1..1 MS
* basedOn only Reference(FC_DialysisOrder)
* appointmentType 1..1
* appointmentType.coding.system = $v2-0276
* serviceType 1..1
* serviceType.coding = http://fhir-client.local/CodeSystem/schedule-service-type#dialysis "透析"
* start 1..1
* end 1..1
* slot 1..1
* slot only Reference(FC_DialysisSlot)
* participant 2..2
* participant.actor 1..1
* participant.actor only Reference(FC_Patient or FC_DialysisBed)
* participant.required = #required
* participant.status = #accepted
* extension contains DialysisShift named shift 1..1 MS
