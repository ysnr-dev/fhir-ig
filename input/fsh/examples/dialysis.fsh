// 透析(血液浄化)の例。

// ---- オーダー ----

Instance: example-dialysis-order
InstanceOf: FC_DialysisOrder
Usage: #example
Title: "透析オーダーの例(外来の維持透析)"
Description: "月水金の午前に HD を行う外来の維持透析。透析条件に透析時間・QB・QD・血液浄化器・抗凝固薬・透析液・バスキュラーアクセス・穿刺針を持つ。"
* status = #active
* intent = #order
* category[orderType] = $order-type#dialysis "透析"
* category[setting] = $prescription-setting#outpatient "外来"
* code = DialysisModalityCS#hd "血液透析(HD)"
* code.text = "血液透析(HD)"
* subject = Reference(Patient/example-patient)
* requester = Reference(Practitioner/example-practitioner)
* requester.display = "山田 一郎"
* authoredOn = "2026-04-06T15:00:00+09:00"
* occurrenceDateTime = "2026-04-13"
* reasonReference = Reference(Condition/example-condition)
* reasonReference.display = "#1 末期腎不全"
* extension[orderDepartment].valueReference = Reference(Organization/example-department)
* extension[orderDepartment].valueReference.display = "内科"
* extension[schedulePattern][0].extension[dayOfWeek].valueCode = #mon
* extension[schedulePattern][0].extension[shift].valueCoding = DialysisShiftCS#am "午前"
* extension[schedulePattern][1].extension[dayOfWeek].valueCode = #wed
* extension[schedulePattern][1].extension[shift].valueCoding = DialysisShiftCS#am "午前"
* extension[schedulePattern][2].extension[dayOfWeek].valueCode = #fri
* extension[schedulePattern][2].extension[shift].valueCoding = DialysisShiftCS#am "午前"
* extension[prescription].extension[duration-minutes].valueInteger = 240
* extension[prescription].extension[qb].valueQuantity = 200 'mL/min' "mL/min"
* extension[prescription].extension[qd].valueQuantity = 500 'mL/min' "mL/min"
* extension[prescription].extension[purifier][0].valueCodeableConcept = BloodPurifierCS#000001 "検証ダイアライザ 15(PS 1.5㎡)"
* extension[prescription].extension[purifier][0].valueCodeableConcept.text = "検証ダイアライザ 15(PS 1.5㎡)"
* extension[prescription].extension[anticoagulant].valueCodeableConcept.coding[0] = $medicine-code#620004186 "ヘパリンＮａ透析２００Ｕ／ｍＬシリンジ２０ｍＬ「フソー」　４千Ｕ"
* extension[prescription].extension[anticoagulant].valueCodeableConcept.coding[1] = $YJ-code#3334402P1030
* extension[prescription].extension[anticoagulant].valueCodeableConcept.text = "ヘパリンＮａ透析２００Ｕ／ｍＬシリンジ２０ｍＬ「フソー」　４千Ｕ"
* extension[prescription].extension[anticoagulant-initial-dose].valueQuantity.value = 1000
* extension[prescription].extension[anticoagulant-initial-dose].valueQuantity.unit = "単位"
* extension[prescription].extension[anticoagulant-continuous-dose].valueQuantity.value = 500
* extension[prescription].extension[anticoagulant-continuous-dose].valueQuantity.unit = "単位/h"
* extension[prescription].extension[dialysate].valueCodeableConcept.coding[0] = $medicine-code#620008808 "キンダリー透析剤３Ｅ　２袋"
* extension[prescription].extension[dialysate].valueCodeableConcept.coding[1] = $YJ-code#3410523D2033
* extension[prescription].extension[dialysate].valueCodeableConcept.text = "キンダリー透析剤３Ｅ　２袋"
* extension[prescription].extension[access-type].valueCode = #avf
* extension[prescription].extension[access-site].valueString = "左前腕"
* extension[prescription].extension[needle].valueString = "16G"

Instance: example-dialysis-bedside-order
InstanceOf: FC_DialysisOrder
Usage: #example
Title: "透析オーダーの例(入院のベッドサイド CHDF)"
Description: "ICU のベッドサイドで行う CHDF。dialysis-bedside を持ち、曜日 × シフトを持たない。補充液と補充液量、終了日を持つ。"
* status = #active
* intent = #order
* category[orderType] = $order-type#dialysis "透析"
* category[setting] = $prescription-setting#inpatient "入院"
* code = DialysisModalityCS#chdf "持続的血液濾過透析(CHDF)"
* code.text = "持続的血液濾過透析(CHDF)"
* subject = Reference(Patient/example-patient)
* requester = Reference(Practitioner/example-practitioner)
* requester.display = "山田 一郎"
* authoredOn = "2026-04-08T18:20:00+09:00"
* occurrenceDateTime = "2026-04-08"
* note.text = "血圧低下時は QB を 80 に下げる"
* extension[orderDepartment].valueReference = Reference(Organization/example-department)
* extension[orderDepartment].valueReference.display = "内科"
* extension[orderWard].valueReference = Reference(Location/example-ward)
* extension[orderWard].valueReference.display = "東3階病棟"
* extension[orderEnd].valueDate = "2026-04-12"
* extension[bedside].valueBoolean = true
* extension[prescription].extension[duration-minutes].valueInteger = 1440
* extension[prescription].extension[qb].valueQuantity = 100 'mL/min' "mL/min"
* extension[prescription].extension[qd].valueQuantity = 10 'mL/min' "mL/min"
* extension[prescription].extension[substitution-fluid].valueCodeableConcept.coding[0] = $medicine-code#620009544 "サブラッド血液ろ過用補充液ＢＳＧ　２，０２０ｍＬ"
* extension[prescription].extension[substitution-fluid].valueCodeableConcept.coding[1] = $YJ-code#3410538G2028
* extension[prescription].extension[substitution-fluid].valueCodeableConcept.text = "サブラッド血液ろ過用補充液ＢＳＧ　２，０２０ｍＬ"
* extension[prescription].extension[substitution-volume].valueQuantity = 14 'L' "L"
* extension[prescription].extension[access-type].valueCode = #catheter
* extension[prescription].extension[access-site].valueString = "右内頸静脈"

// ---- 進捗 Task ----

Instance: example-dialysis-task
InstanceOf: FC_DialysisTask
Usage: #example
Title: "透析 進捗 Task の例(実施中)"
Description: "透析 進捗 Task の例(実施中)"
* status = #accepted
* intent = #filler-order
* code = $task-code#dialysis "透析"
* code.text = "透析"
* focus = Reference(ServiceRequest/example-dialysis-order)
* for = Reference(Patient/example-patient)
* requester = Reference(Practitioner/example-practitioner)
* requester.display = "山田 一郎"
* authoredOn = "2026-04-07T10:00:00+09:00"
* lastModified = "2026-04-07T10:00:00+09:00"
* executionPeriod.start = "2026-04-07T10:00:00+09:00"

Instance: example-dialysis-task-on-hold
InstanceOf: FC_DialysisTask
Usage: #example
Title: "透析 進捗 Task の例(中断)"
Description: "他疾患での入院の間、外来の維持透析を中断した Task。statusReason.text に中断の期間を持つ。"
* status = #on-hold
* intent = #filler-order
* code = $task-code#dialysis "透析"
* code.text = "透析"
* focus = Reference(ServiceRequest/example-dialysis-order)
* for = Reference(Patient/example-patient)
* requester = Reference(Practitioner/example-practitioner)
* requester.display = "山田 一郎"
* authoredOn = "2026-04-07T10:00:00+09:00"
* lastModified = "2026-05-11T09:30:00+09:00"
* executionPeriod.start = "2026-04-07T10:00:00+09:00"
* statusReason.text = "中断 2026-05-11〜2026-05-24"

// ---- 透析室・ベッド・枠表・枠・予約 ----

Instance: example-dialysis-unit
InstanceOf: FC_DialysisUnit
Usage: #example
Title: "透析室の例"
Description: "透析室の例"
* status = #active
* name = "透析室"
* mode = #instance
* type = LocationTypeCS#dialysis-unit "透析室"
* physicalType = $location-physical-type#ro "Room"

Instance: example-dialysis-bed
InstanceOf: FC_DialysisBed
Usage: #example
Title: "透析ベッドの例"
Description: "透析ベッドの例"
* status = #active
* name = "1"
* mode = #instance
* type = LocationTypeCS#dialysis-unit "透析室"
* physicalType = $location-physical-type#bd "Bed"
* partOf = Reference(Location/example-dialysis-unit)

Instance: example-dialysis-bed-schedule
InstanceOf: FC_DialysisBedSchedule
Usage: #example
Title: "透析ベッドの枠表の例"
Description: "透析ベッドの枠表の例"
* active = true
* actor = Reference(Location/example-dialysis-bed)
* actor.display = "透析室 1"
* serviceType = http://fhir-client.local/CodeSystem/schedule-service-type#dialysis "透析"
* serviceType.text = "透析室 1"

Instance: example-dialysis-slot
InstanceOf: FC_DialysisSlot
Usage: #example
Title: "透析ベッドの枠の例"
Description: "透析ベッドの枠の例(午前のシフト、予約済み)"
* schedule = Reference(Schedule/example-dialysis-bed-schedule)
* status = #busy
* start = "2026-04-13T09:00:00+09:00"
* end = "2026-04-13T13:30:00+09:00"
* appointmentType = $v2-0276#ROUTINE "通常"

Instance: example-dialysis-appointment
InstanceOf: FC_DialysisAppointment
Usage: #example
Title: "透析の予約の例(終了)"
Description: "透析の予約の例(終了)"
* status = #fulfilled
* appointmentType = $v2-0276#ROUTINE "通常"
* serviceType = http://fhir-client.local/CodeSystem/schedule-service-type#dialysis "透析"
* serviceType.text = "透析室 1"
* description = "透析室 1"
* start = "2026-04-13T09:00:00+09:00"
* end = "2026-04-13T13:30:00+09:00"
* minutesDuration = 270
* slot = Reference(Slot/example-dialysis-slot)
* basedOn = Reference(ServiceRequest/example-dialysis-order)
* participant[0].actor = Reference(Patient/example-patient)
* participant[0].actor.display = "テスト 太郎"
* participant[0].required = #required
* participant[0].status = #accepted
* participant[1].actor = Reference(Location/example-dialysis-bed)
* participant[1].actor.display = "透析室 1"
* participant[1].required = #required
* participant[1].status = #accepted
* extension[shift].valueCoding = DialysisShiftCS#am "午前"

// ---- 実施記録 ----

Instance: example-dialysis-procedure
InstanceOf: FC_DialysisProcedure
Usage: #example
Title: "透析 実施記録の例(終了)"
Description: "1 回の透析の実施記録のハブ。血液浄化器 1 本を usedCode に持ち、予約を指す。"
* meta.profile[0] = "http://jpfhir.jp/fhir/core/StructureDefinition/JP_Procedure"
* status = #completed
* category.coding[orderType] = $order-type#dialysis "透析"
* code = DialysisModalityCS#hd "血液透析(HD)"
* code.text = "血液透析(HD)"
* subject = Reference(Patient/example-patient)
* basedOn = Reference(ServiceRequest/example-dialysis-order)
* performedPeriod.start = "2026-04-13T09:05:00+09:00"
* performedPeriod.end = "2026-04-13T13:10:00+09:00"
* performer.actor = Reference(Practitioner/example-practitioner)
* performer.actor.display = "山田 一郎"
* usedCode[0].coding = BloodPurifierCS#000001 "検証ダイアライザ 15(PS 1.5㎡)"
* usedCode[0].text = "検証ダイアライザ 15(PS 1.5㎡)"
* usedCode[0].extension[quantity].valueQuantity.value = 1
* usedCode[0].extension[quantity].valueQuantity.unit = "本"
* note.text = "穿刺 1 回で成功"
* extension[appointment].valueReference = Reference(Appointment/example-dialysis-appointment)

Instance: example-dialysis-additional-procedure
InstanceOf: FC_DialysisAdditionalProcedure
Usage: #example
Title: "透析の追加の手技の例"
Description: "透析の回に行った加算の手技。"
* meta.profile[0] = "http://jpfhir.jp/fhir/core/StructureDefinition/JP_Procedure"
* status = #completed
* category.coding[orderType] = $order-type#dialysis "透析"
* code = DialysisProcedureCodeCS#140062870 "透析時運動指導等加算（人工腎臓）"
* code.text = "透析時運動指導等加算（人工腎臓）"
* subject = Reference(Patient/example-patient)
* basedOn = Reference(ServiceRequest/example-dialysis-order)
* partOf = Reference(Procedure/example-dialysis-procedure)
* performedDateTime = "2026-04-13T09:05:00+09:00"

Instance: example-dialysis-pre-weight
InstanceOf: FC_DialysisMeasurementObservation
Usage: #example
Title: "透析前体重の例"
Description: "透析前体重の例(開始の時刻)"
* status = #final
* category = $order-type#dialysis "透析"
* code = DialysisMeasurementCS#pre-weight "透析前体重"
* code.text = "透析前体重"
* subject = Reference(Patient/example-patient)
* effectiveDateTime = "2026-04-13T09:05:00+09:00"
* valueQuantity = 62.4 'kg' "kg"
* partOf = Reference(Procedure/example-dialysis-procedure)
* performer = Reference(Practitioner/example-practitioner)
* performer.display = "山田 一郎"

Instance: example-dialysis-actual-minutes
InstanceOf: FC_DialysisMeasurementObservation
Usage: #example
Title: "実透析時間の例"
Description: "実透析時間の例(開始〜終了の分数、終了の時刻)"
* status = #final
* category = $order-type#dialysis "透析"
* code = DialysisMeasurementCS#actual-minutes "実透析時間"
* code.text = "実透析時間"
* subject = Reference(Patient/example-patient)
* effectiveDateTime = "2026-04-13T13:10:00+09:00"
* valueQuantity = 245 'min' "分"
* partOf = Reference(Procedure/example-dialysis-procedure)
* performer = Reference(Practitioner/example-practitioner)
* performer.display = "山田 一郎"

Instance: example-dialysis-post-bp
InstanceOf: FC_DialysisBloodPressureObservation
Usage: #example
Title: "透析後の血圧の例"
Description: "透析後の血圧の例"
* status = #final
* category[vitalSigns] = $obs-category#vital-signs
* category[orderType] = $order-type#dialysis "透析"
* code = $loinc#85354-9 "Blood pressure panel"
* subject = Reference(Patient/example-patient)
* effectiveDateTime = "2026-04-13T13:10:00+09:00"
* component[0].code = $loinc#8480-6 "Systolic blood pressure"
* component[0].valueQuantity = 138 'mm[Hg]' "mmHg"
* component[1].code = $loinc#8462-4 "Diastolic blood pressure"
* component[1].valueQuantity = 78 'mm[Hg]' "mmHg"
* partOf = Reference(Procedure/example-dialysis-procedure)
* performer = Reference(Practitioner/example-practitioner)
* performer.display = "山田 一郎"
* extension[timing].valueCode = #post

Instance: example-dialysis-dry-weight
InstanceOf: FC_DialysisDryWeightObservation
Usage: #example
Title: "ドライウェイトの例"
Description: "終了の入力で見直したドライウェイト。"
* status = #final
* category = $order-type#dialysis "透析"
* code = DialysisMeasurementCS#dry-weight "ドライウェイト"
* code.text = "ドライウェイト"
* subject = Reference(Patient/example-patient)
* effectiveDateTime = "2026-04-13T13:10:00+09:00"
* valueQuantity = 60.0 'kg' "kg"
* performer = Reference(Practitioner/example-practitioner)
* performer.display = "山田 一郎"

Instance: example-dialysis-medication
InstanceOf: FC_DialysisMedicationAdministration
Usage: #example
Title: "透析の薬剤の例(所定点数に含まれる抗凝固薬)"
Description: "維持透析の抗凝固薬。dialysis-bundled-medication を持ち、会計に送らない。"
* status = #completed
* medicationCodeableConcept.coding[0] = $medicine-code#620004186 "ヘパリンＮａ透析２００Ｕ／ｍＬシリンジ２０ｍＬ「フソー」　４千Ｕ"
* medicationCodeableConcept.coding[1] = $YJ-code#3334402P1030
* medicationCodeableConcept.text = "ヘパリンＮａ透析２００Ｕ／ｍＬシリンジ２０ｍＬ「フソー」　４千Ｕ"
* subject = Reference(Patient/example-patient)
* effectiveDateTime = "2026-04-13T09:05:00+09:00"
* partOf = Reference(Procedure/example-dialysis-procedure)
* dosage.dose.value = 1
* dosage.dose.unit = "筒"
* dosage.route = $JP_route-codes#IV "静脈内"
* extension[bundled].valueBoolean = true

// ---- 透析経過表 ----

Instance: example-dialysis-chart-procedure
InstanceOf: FC_DialysisChartProcedure
Usage: #example
Title: "透析経過表の例"
Description: "回の終了で閉じた透析経過表。"
* meta.profile[0] = "http://jpfhir.jp/fhir/core/StructureDefinition/JP_Procedure"
* status = #completed
* category.coding = $order-type#dialysis-chart "透析経過表"
* code.text = "透析経過表"
* subject = Reference(Patient/example-patient)
* partOf = Reference(Procedure/example-dialysis-procedure)
* performedPeriod.start = "2026-04-13T09:30:00+09:00"
* performedPeriod.end = "2026-04-13T13:10:00+09:00"
* performer.actor = Reference(Practitioner/example-practitioner)
* performer.actor.display = "山田 一郎"

Instance: example-dialysis-chart-observation
InstanceOf: FC_DialysisChartObservation
Usage: #example
Title: "透析経過表の打点の例(静脈圧)"
Description: "透析経過表の打点の例(静脈圧)"
* status = #final
* category = $order-type#dialysis-chart "透析経過表"
* code = DialysisMeasurementCS#venous-pressure "静脈圧"
* subject = Reference(Patient/example-patient)
* partOf = Reference(Procedure/example-dialysis-chart-procedure)
* effectiveDateTime = "2026-04-13T09:30:00+09:00"
* valueQuantity = 118 'mm[Hg]' "mmHg"

Instance: example-dialysis-chart-event
InstanceOf: FC_DialysisChartEventObservation
Usage: #example
Title: "透析経過表のイベントの例(補液)"
Description: "透析経過表のイベントの例(補液。量をメモに書く)"
* status = #final
* category = $order-type#dialysis-chart "透析経過表"
* code = DialysisEventCS#fluid-bolus "補液"
* code.text = "補液"
* subject = Reference(Patient/example-patient)
* partOf = Reference(Procedure/example-dialysis-chart-procedure)
* effectiveDateTime = "2026-04-13T11:20:00+09:00"
* note.text = "生理食塩液 100mL"

Instance: example-dialysis-chart-medication
InstanceOf: FC_DialysisChartMedicationAdministration
Usage: #example
Title: "透析経過表の薬剤の例(持続、終了済み)"
Description: "透析経過表の薬剤の例(持続、終了済み)"
* status = #completed
* category = $order-type#dialysis-chart "透析経過表"
* medicationCodeableConcept.coding[0] = $medicine-code#620000237 "生理食塩液　１．３Ｌ"
* medicationCodeableConcept.text = "生理食塩液　１．３Ｌ"
* subject = Reference(Patient/example-patient)
* partOf = Reference(Procedure/example-dialysis-chart-procedure)
* effectivePeriod.start = "2026-04-13T11:20:00+09:00"
* effectivePeriod.end = "2026-04-13T11:50:00+09:00"
* dosage.rateQuantity.value = 200
* dosage.rateQuantity.unit = "mL/h"
* dosage.route = $JP_route-codes#IV "静脈内"

// ---- 患者メモ ----

Instance: example-dialysis-memo
InstanceOf: FC_QuestionnaireResponse
Usage: #example
Title: "透析の患者メモの例"
Description: "透析の患者メモ(dialysis-memo-01)の記入。meta.tag の用途の印で引き、患者 1 人に 1 件。シャントのシェーマは描き込んだ画像を Binary に持つ。"
* meta.tag = http://fhir-client.local/CodeSystem/questionnaire-response-purpose#dialysis-memo "透析の患者メモ"
* identifier.value = "1311234567^00000001^404b785c-8b4b-4579-bfee-62d30bc6e288"
* questionnaire = "http://fhir-client.local/Questionnaire/dialysis-memo-01|1.0.0"
* status = #completed
* subject = Reference(Patient/example-patient)
* authored = "2026-04-13T13:40:00+09:00"
* contained[0] = example-questionnaire-response-practitioner
* author = Reference(example-questionnaire-response-practitioner)
* item[0].linkId = "intro_date"
* item[0].text = "導入年月日"
* item[0].answer.valueDate = "2021-04-15"
* item[1].linkId = "grp_puncture"
* item[1].text = "穿刺"
* item[1].item[0].linkId = "disinfectant"
* item[1].item[0].text = "消毒液"
* item[1].item[0].answer.valueCoding.code = #01
* item[1].item[0].answer.valueCoding.display = "クロルヘキシジンアルコール"
* item[2].linkId = "grp_hemostasis"
* item[2].text = "止血"
* item[2].item[0].linkId = "hemostasis"
* item[2].item[0].text = "止血方法"
* item[2].item[0].answer[0].valueCoding.code = #01
* item[2].item[0].answer[0].valueCoding.display = "用手圧迫"
* item[2].item[0].answer[1].valueCoding.code = #02
* item[2].item[0].answer[1].valueCoding.display = "止血ベルト"
* item[2].item[1].linkId = "hemostasis_minutes"
* item[2].item[1].text = "止血時間(分)"
* item[2].item[1].answer.valueInteger = 15
* item[3].linkId = "shunt_schema"
* item[3].text = "シャントのシェーマ"
* item[3].extension[annotatedImage].valueAttachment.contentType = #image/png
* item[3].extension[annotatedImage].valueAttachment.url = "Binary/example-dialysis-shunt-schema"
* item[4].linkId = "remarks"
* item[4].text = "注意事項"
* item[4].answer.valueString = "シャント肢での採血・血圧測定は禁止"
* extension[orderDepartment].valueReference = Reference(Organization/example-department)
* extension[orderDepartment].valueReference.display = "内科"
