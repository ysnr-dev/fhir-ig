// 看護指示・食事・輸血・栄養指導のオーダー。輸血は出庫・自己血の採血と採血予定・バッグの投与・輸血に関わる患者の属性(Observation)も置く。

Profile: FC_NursingOrder
Parent: FC_OrderHeader
Id: fc-nursing-order
Title: "看護指示"
Description: """看護指示。指示 1 行ごとに 1 件の ServiceRequest で、ヘッダ・明細の区別は無い。

- category は nursing + inpatient(常に入院)。encounter = 入院(入院中でない患者にオーダーセット・パスから適用したときは付かない)。
- code は MEDIS 看護実践用語標準マスタ(看護行為: master-nursingAction-16digits + urn:oid:1.2.392.200119.4.704 の 8 桁管理番号、看護観察: master-nursingObservationKeyCode)、または text のみ。
- 同時に入力した指示は requisition(nursing-order-requisition)の uuid で束ねる。
- occurrenceDateTime = 開始日、nursing-order-end = 終了日、nursing-order-schedule = 頻度(Timing)。orderDetail[0].text = 条件。
- Task は登録時に requested で作り、指示受けで accepted(owner = 看護師)。
- 看護計画の行から展開した指示は nursing-care-plan-activity(plan = 看護計画、activity = 行の id)を持ち、reasonReference = 看護問題(FC_NursingProblem)。看護師が自分で出すので Task は最初から accepted(owner = 出した看護師)で作る。"""
* category[orderType] = $order-type#nursing "看護指示"
* category[setting] 1..1
* category[setting] = $prescription-setting#inpatient
* encounter 0..1 MS
* encounter only Reference(FC_InpatientEncounter)
* code 1..1 MS
* code.coding ^slicing.discriminator[0].type = #value
* code.coding ^slicing.discriminator[0].path = "system"
* code.coding ^slicing.rules = #open
* code.coding contains
    nursingAction 0..1 and
    nursingActionNumber 0..1 and
    nursingObservation 0..1
* code.coding[nursingAction].system = $medis-nursing-action
* code.coding[nursingActionNumber].system = $medis-nursing-action-oid
* code.coding[nursingObservation].system = $medis-nursing-observation
* requisition 1..1 MS
* requisition.system = "http://fhir-client.local/Identifier/nursing-order-requisition"
* occurrenceDateTime 1..1
* occurrenceDateTime ^short = "開始日"
* orderDetail 0..1
* orderDetail.text ^short = "条件"
* extension contains
    NursingOrderEnd named orderEnd 0..1 MS and
    NursingOrderSchedule named schedule 0..1 MS and
    NursingCarePlanActivity named planActivity 0..1

Profile: FC_MealOrder
Parent: FC_OrderHeader
Id: fc-meal-order
Title: "食事オーダー"
Description: """食事オーダー。明細 ServiceRequest も Task も無い。

- category は meal + inpatient。encounter = 入院(入院中でない患者にオーダーセット・パスから適用したときは付かない)。status は常に active で、取消はリソースを削除する。
- occurrenceDateTime = 開始日時(朝 08:00 / 昼 12:00 / 夕 18:00)、meal-order-end = 終了日時。
- code = 食種(meal-type)。orderDetail = 主食(meal-staple-food)と副食の形態(meal-side-dish-form)で、それぞれ meal-timing 拡張で朝 / 昼 / 夕を持つ。
- 欠食(1 食だけ出さない)は meal-skipped-timing(最大 3 件)。meal-fasting-reason は欠食と、食止めの食種で出したオーダーの理由。塩分制限は meal-salt-limit。
- 変更・再開・外泊食止めのつながりは meal-order-link、終了理由は meal-order-end-reason。入院の外出・外泊や退院の変更と同じ transaction で作られる。
- パターン食から展開したオーダーは meal-pattern でパターンと段階を持つ。
- supportingInfo = オーダーを出した時点の有効な食物アレルギー(AllergyIntolerance、display に名称)。SS-MIX2 の AL1 にあたる。"""
* category[orderType] = $order-type#meal "食事"
* category[setting] 1..1
* category[setting] = $prescription-setting#inpatient
* encounter 0..1 MS
* encounter only Reference(FC_InpatientEncounter)
* code 1..1 MS
* code.coding.system = "http://fhir-client.local/CodeSystem/meal-type"
* occurrenceDateTime 1..1
* occurrenceDateTime ^short = "開始日時(08 / 12 / 18 時)"
* orderDetail ^slicing.discriminator[0].type = #value
* orderDetail ^slicing.discriminator[0].path = "coding.system"
* orderDetail ^slicing.rules = #open
* orderDetail contains
    staple 0..* and
    sideDishForm 0..*
* orderDetail[staple].coding 1..1
* orderDetail[staple].coding.system = "http://fhir-client.local/CodeSystem/meal-staple-food"
* orderDetail[sideDishForm].coding 1..1
* orderDetail[sideDishForm].coding.system = "http://fhir-client.local/CodeSystem/meal-side-dish-form"
* orderDetail.extension contains MealTiming named timing 0..1
* extension contains
    MealSkippedTiming named skippedTiming 0..3 and
    MealSaltLimit named saltLimit 0..1 and
    MealFastingReason named fastingReason 0..1 and
    MealOrderEnd named orderEnd 0..1 MS and
    MealOrderLink named link 0..1 and
    MealOrderEndReason named endReason 0..1 and
    MealPattern named pattern 0..1
* supportingInfo MS
* supportingInfo only Reference(FC_AllergyIntolerance)
* supportingInfo.display 1..1

ValueSet: FCPriorityTransfusionVS
Id: fc-priority-transfusion-vs
Title: "優先度(輸血)"
Description: "routine 通常 / urgent レベルⅢ(準備 60 分)/ asap レベルⅡ(準備 30 分)/ stat レベルⅠ(準備 10 分)。危機的出血への対応の 3 段階を当てる。"
* insert FCMeta
* $request-priority#routine
* $request-priority#urgent
* $request-priority#asap
* $request-priority#stat

Profile: FC_TransfusionOrderHeader
Parent: FC_OrderHeader
Id: fc-transfusion-order-header
Title: "輸血オーダー ヘッダ"
Description: """輸血オーダーのヘッダ。

- code = 輸血前検査の種類(transfusion-test-type)+ text = 表示名。priority = 緊急度(routine 通常 / urgent・asap・stat = 危機的出血のレベルⅢ・Ⅱ・Ⅰ)。
- occurrenceDateTime = 投与予定日時(画面からの登録では必須)。
- locationReference = 使用場所(病棟・手術室・救急など、display = 名称)、reasonCode[0].text = 使用目的。どちらも未入力なら持たない。
- transfusion-abo / transfusion-rhd = オーダー時点の患者の型(検査で確定した型。確定していなければ unknown)。製剤を出す型は製剤明細の拡張に持つ。
- transfusion-consent = 同意書の確認(画面で必須なので、登録したオーダーは true を持つ)。
- 自己血の製剤を含むオーダーは、採血予定(FC_AutologousCollectionAppointment、basedOn = このヘッダ)を同じ transaction で書く。"""
* category[orderType] = $order-type#transfusion "輸血"
* priority 1..1 MS
* priority from FCPriorityTransfusionVS (required)
* code 1..1 MS
* code from TransfusionTestTypeVS (required)
* code.coding 1..1
* code.text 1..1
* occurrenceDateTime ^short = "投与予定日時"
* locationReference 0..1 MS
* locationReference only Reference(Location)
* locationReference ^short = "使用場所"
* reasonCode 0..1
* reasonCode.text 1..1
* reasonCode ^short = "使用目的"
* extension contains
    TransfusionAbo named abo 0..1 MS and
    TransfusionRhd named rhd 0..1 MS and
    TransfusionConsent named consent 0..1

Profile: FC_TransfusionOrderItem
Parent: FC_OrderItem
Id: fc-transfusion-order-item
Title: "輸血オーダー 製剤明細"
Description: "製剤ごとの ServiceRequest。code = 製剤マスタ(transfusion-product)+ text = 製剤名、quantityQuantity = 数量(unit = 製剤の単位名、system / code は持たない)。transfusion-abo / transfusion-rhd = その製剤を出す型(患者の型・製剤区分・緊急度から決めた適合する型。区分「その他」の製剤は持たない)。note[0].text = 製剤ごとのコメント。略称は付けない。"
* identifier.system = "http://fhir-client.local/IdSystem/transfusion-order-item-number"
* basedOn only Reference(FC_TransfusionOrderHeader)
* code 1..1 MS
* code.coding 1..1
* code.coding.system = "http://fhir-client.local/CodeSystem/transfusion-product"
* code.text 1..1
* quantity[x] only Quantity
* quantity[x] 1..1
* extension contains
    TransfusionAbo named abo 0..1 MS and
    TransfusionRhd named rhd 0..1 MS

Profile: FC_TransfusionDispenseProcedure
Parent: Procedure
Id: fc-transfusion-dispense-procedure
Title: "輸血 出庫記録"
Description: "輸血部門の出庫(払出)1 回のハブ。category = procedure-category#transfusion-dispense(実施記録の order-type と分ける)、code.text = 輸血出庫、basedOn = オーダー ヘッダ、performedDateTime = 出庫日時、performer[0].actor = 出庫者、note[0].text = コメント。払い出したバッグは FC_TransfusionDispense(partOf = このハブ)。出庫と同じ transaction で輸血 Task を in-progress(出庫済)にする。出庫取消ではバッグとハブを削除する。"
* insert FCMeta
* status = #completed
* category 1..1
* category = http://fhir-client.local/CodeSystem/procedure-category#transfusion-dispense "輸血出庫"
* code 1..1
* code.text 1..1
* code.text = "輸血出庫"
* subject only Reference(FC_Patient)
* basedOn 1..1
* basedOn only Reference(FC_TransfusionOrderHeader)
* performed[x] 1..1
* performed[x] only dateTime
* performer 0..1
* performer.actor only Reference(FC_Practitioner)

Profile: FC_TransfusionDispense
Parent: MedicationDispense
Id: fc-transfusion-dispense
Title: "輸血 出庫したバッグ"
Description: """出庫記録(FC_TransfusionDispenseProcedure)で払い出したバッグ 1 本。

- status = completed。medicationCodeableConcept = 製剤(transfusion-product)+ text。whenHandedOver = 出庫日時。
- identifier = 製剤番号(献血番号、blood-product-number。入力したときだけ)。quantity = 単位数(unit = 製剤の単位名)。
- supportingInformation = 対応する依頼の製剤明細。
- performer: function = transfusion-dispense-performer。dispenser(出庫者)は actor = Practitioner、crossmatch(適合試験者)は actor.display(名前)だけ。
- 拡張: transfusion-abo / transfusion-rhd = バッグの型、transfusion-expiry = 有効期限、transfusion-irradiated = 照射の有無(必ず付く)、transfusion-antigen-negative = 陰性を確認した抗原、transfusion-crossmatch = 交差適合試験の結果。"""
* insert FCMeta
* status = #completed
* medication[x] only CodeableConcept
* medicationCodeableConcept.coding 1..1
* medicationCodeableConcept.coding.system = "http://fhir-client.local/CodeSystem/transfusion-product"
* medicationCodeableConcept.text 1..1
* subject 1..1
* subject only Reference(FC_Patient)
* partOf 1..1
* partOf only Reference(FC_TransfusionDispenseProcedure)
* identifier 0..1 MS
* identifier.system = "http://fhir-client.local/IdSystem/blood-product-number"
* identifier.value 1..1
* identifier ^short = "製剤番号(献血番号)"
* quantity 0..1
* whenHandedOver 1..1
* supportingInformation 0..1
* supportingInformation only Reference(FC_TransfusionOrderItem)
* performer 0..2
* performer.function 1..1
* performer.function from TransfusionDispensePerformerVS (required)
* performer.actor only Reference(FC_Practitioner)
* extension contains
    TransfusionAbo named abo 0..1 MS and
    TransfusionRhd named rhd 0..1 MS and
    TransfusionExpiry named expiry 0..1 MS and
    TransfusionIrradiated named irradiated 1..1 MS and
    TransfusionAntigenNegative named antigenNegative 0..1 and
    TransfusionCrossmatch named crossmatch 0..1 MS

Profile: FC_AutologousCollectionProcedure
Parent: Procedure
Id: fc-autologous-collection-procedure
Title: "自己血 採血記録"
Description: "自己血(貯血式)の採血 1 回のハブ。category = procedure-category#autologous-collection、code.text = 自己血採血、basedOn = 輸血オーダー ヘッダ、performedDateTime = 採血日時、performer[0].actor = 採血者、note[0].text = コメント。採った血は FC_AutologousUnitDispense(partOf = このハブ)。採血予定に沿った採血は autologous-appointment で予定を指し、同じ transaction で予定を fulfilled にする。輸血 Task は動かさない。"
* insert FCMeta
* status = #completed
* category 1..1
* category = http://fhir-client.local/CodeSystem/procedure-category#autologous-collection "自己血採血"
* code 1..1
* code.text 1..1
* code.text = "自己血採血"
* subject only Reference(FC_Patient)
* basedOn 1..1
* basedOn only Reference(FC_TransfusionOrderHeader)
* performed[x] 1..1
* performed[x] only dateTime
* performer 0..1
* performer.actor only Reference(FC_Practitioner)
* extension contains AutologousAppointment named appointment 0..1 MS

Profile: FC_AutologousUnitDispense
Parent: MedicationDispense
Id: fc-autologous-unit-dispense
Title: "自己血 採血した血"
Description: "採血記録(FC_AutologousCollectionProcedure)で採った自己血 1 本。払い出していない保管中の血なので status = preparation、whenPrepared = 採血日時。medicationCodeableConcept = 自己血の製剤(transfusion-product)+ text。identifier = 製剤番号(blood-product-number。既定は「A-{患者番号}-{採血日 YYYYMMDD}-{回数}」)。quantity = 採血量(unit = mL)。transfusion-abo / transfusion-rhd = 患者の型、transfusion-expiry = 有効期限(採血日 + 製剤マスタの有効日数)。出庫では、本人の採血記録にある製剤番号だけを自己血のバッグとして出せる。"
* insert FCMeta
* status = #preparation
* medication[x] only CodeableConcept
* medicationCodeableConcept.coding 1..1
* medicationCodeableConcept.coding.system = "http://fhir-client.local/CodeSystem/transfusion-product"
* medicationCodeableConcept.text 1..1
* subject 1..1
* subject only Reference(FC_Patient)
* partOf 1..1
* partOf only Reference(FC_AutologousCollectionProcedure)
* identifier 1..1 MS
* identifier.system = "http://fhir-client.local/IdSystem/blood-product-number"
* identifier.value 1..1
* identifier ^short = "製剤番号"
* quantity 0..1
* whenPrepared 1..1
* whenHandedOver 0..0
* extension contains
    TransfusionAbo named abo 0..1 MS and
    TransfusionRhd named rhd 0..1 MS and
    TransfusionExpiry named expiry 0..1 MS

ValueSet: FCAppointmentStatusAutologousVS
Id: fc-appointment-status-autologous-vs
Title: "自己血の採血予定の状態"
Description: "booked 未採血 / fulfilled 採血済 / cancelled 取消。"
* insert FCMeta
* http://hl7.org/fhir/appointmentstatus#booked
* http://hl7.org/fhir/appointmentstatus#fulfilled
* http://hl7.org/fhir/appointmentstatus#cancelled

Profile: FC_AutologousCollectionAppointment
Parent: FC_Appointment
Id: fc-autologous-collection-appointment
Title: "自己血の採血予定"
Description: "自己血貯血の採血予定 1 回。予約枠(Slot)は使わず、日時だけを持つ。輸血オーダーの登録・更新と同じ transaction で書き、フォームから外した予定と、オーダーの削除・中止(輸血 Task を cancelled)で残っている予定は cancelled にする。採血記録の登録で fulfilled。serviceType = schedule-service-type#autologous(text = 自己血採血)、appointmentType = v2-0276#ROUTINE、start = 予定日時、end = start + 30 分、minutesDuration = 30、participant = 患者のみ、basedOn = 輸血オーダー ヘッダ、autologous-planned-volume = 予定量(入力したときだけ)。"
* status from FCAppointmentStatusAutologousVS (required)
* serviceType 1..1
* serviceType = http://fhir-client.local/CodeSystem/schedule-service-type#autologous "自己血採血"
* serviceType.text 1..1
* start 1..1
* end 1..1
* minutesDuration 1..1
* participant 1..1
* participant.actor only Reference(FC_Patient)
* slot 0..0
* basedOn 1..1
* basedOn only Reference(FC_TransfusionOrderHeader)
* extension contains AutologousPlannedVolume named plannedVolume 0..1 MS

ValueSet: FCMedicationAdministrationStatusTransfusionVS
Id: fc-medication-administration-status-transfusion-vs
Title: "輸血バッグの投与の状態"
Description: "completed 実施 / not-done 未実施・返却。"
* insert FCMeta
* http://terminology.hl7.org/CodeSystem/medication-admin-status#completed
* http://terminology.hl7.org/CodeSystem/medication-admin-status#not-done

Profile: FC_TransfusionMedicationAdministration
Parent: FC_MedicationAdministration
Id: fc-transfusion-medication-administration
Title: "輸血 バッグの投与"
Description: "輸血実施記録(FC_TransfusionProcedure)のバッグ 1 本。出庫したのに入れなかったバッグも status = not-done で残し、statusReason = transfusion-bag-outcome(not-given 未実施 / returned 返却)+ text。medicationCodeableConcept = 製剤(transfusion-product)+ text、effectivePeriod = バッグの開始・終了(入れていなければ輸血全体の時間帯)、dosage.dose = 単位数(実施したバッグだけ。unit は製剤の単位名)。transfusion-lot-number = 製剤番号、transfusion-abo / transfusion-rhd = バッグの型。医事・ロット管理は completed だけを投与として数える。"
* status from FCMedicationAdministrationStatusTransfusionVS (required)
* statusReason 0..1
* statusReason from TransfusionBagOutcomeVS (required)
* statusReason.coding 1..1
* statusReason.text 1..1
* medicationCodeableConcept.coding 1..1
* medicationCodeableConcept.coding.system = "http://fhir-client.local/CodeSystem/transfusion-product"
* medicationCodeableConcept.text 1..1
* partOf 1..1
* partOf only Reference(FC_TransfusionProcedure)
* effective[x] only Period
* effectivePeriod.start 1..1
* extension contains
    TransfusionLotNumber named transfusionLotNumber 0..1 MS and
    TransfusionAbo named abo 0..1 MS and
    TransfusionRhd named rhd 0..1 MS

Profile: FC_IrregularAntibodyObservation
Parent: Observation
Id: fc-irregular-antibody-observation
Title: "不規則抗体の特異性"
Description: "患者プロファイルで手入力する、同定した不規則抗体の特異性(抗 E・抗 c など)。出庫で抗原陰性血の確認に使う。category = exam(検査結果 laboratory と混ざらない)、code = transfusion-profile#irregular-antibody + text、valueCodeableConcept.text = 「抗E、抗c」(無ければ「なし」)、component = 抗体ごとに 1 件(code = red-cell-antigen、valueBoolean = true)、effectiveDateTime = 同定した日、note[0].text。編集は同じ id に PUT する。"
* insert FCMeta
* status = #final
* subject only Reference(FC_Patient)
* category 1..1
* category = $obs-category#exam
* code.coding 1..1
* code = http://fhir-client.local/CodeSystem/transfusion-profile#irregular-antibody
* code.text 1..1
* value[x] only CodeableConcept
* valueCodeableConcept 1..1
* valueCodeableConcept.coding 0..0
* valueCodeableConcept.text 1..1
* effective[x] only dateTime
* component.code.coding 1..1
* component.code.coding.system = "http://fhir-client.local/CodeSystem/red-cell-antigen"
* component.code from RedCellAntigenVS (required)
* component.value[x] only boolean
* component.valueBoolean = true

Profile: FC_TransplantBloodTypeObservation
Parent: Observation
Id: fc-transplant-blood-type-observation
Title: "造血幹細胞移植後の血液型"
Description: "患者プロファイルで手入力する、造血幹細胞移植後の血液型。輸血オーダーの製剤の型の既定と適合表に使い、赤血球製剤と血漿・血小板製剤で別の型を持つ。category = exam、code = transfusion-profile#transplant-blood-type + text、valueCodeableConcept.text = 「赤血球 O型 RhD＋ / 血漿・血小板 AB型 RhD＋」(未設定は「-」)、component = 入力した項目だけ(code = transplant-blood-type-component、valueCodeableConcept = transfusion-abo / transfusion-rhd)、effectiveDateTime = 移植日、note[0].text。"
* insert FCMeta
* status = #final
* subject only Reference(FC_Patient)
* category 1..1
* category = $obs-category#exam
* code.coding 1..1
* code = http://fhir-client.local/CodeSystem/transfusion-profile#transplant-blood-type
* code.text 1..1
* value[x] only CodeableConcept
* valueCodeableConcept 1..1
* valueCodeableConcept.coding 0..0
* valueCodeableConcept.text 1..1
* effective[x] only dateTime
* component.code.coding 1..1
* component.code from TransplantBloodTypeComponentVS (required)
* component.value[x] only CodeableConcept
* component.valueCodeableConcept.coding 1..1

Profile: FC_NutritionGuidanceOrder
Parent: FC_OrderHeader
Id: fc-nutrition-guidance-order
Title: "栄養指導オーダー"
Description: "栄養指導の依頼。明細 ServiceRequest は無い。code = 指導形式(個別 / 集団)、reasonCode[0].text = 目的。occurrenceDateTime = 開始日、nutrition-guidance-order-end = 終了日。対象疾患・病名・食種と目的テンプレートは拡張。各回の実施は Procedure(basedOn = このオーダー)。"
* category[orderType] = $order-type#nutrition-guidance "栄養指導"
* code 1..1 MS
* code from NutritionGuidanceFormatVS (required)
* occurrenceDateTime 1..1
* occurrenceDateTime ^short = "開始日"
* reasonCode 0..1
* reasonCode.text ^short = "指導目的"
* extension contains
    NutritionGuidanceOrderEnd named orderEnd 0..1 MS and
    NutritionGuidanceTargetDisease named targetDisease 0..1 and
    NutritionGuidanceTargetCondition named targetCondition 0..1 and
    NutritionGuidanceTargetDiet named targetDiet 0..1 and
    NutritionGuidancePurposeQuestionnaireResponse named purposeResponse 0..1
* extension[targetCondition].valueReference only Reference(FC_Condition)

Profile: FC_MedicationGuidanceOrder
Parent: FC_OrderHeader
Id: fc-medication-guidance-order
Title: "服薬指導オーダー"
Description: "医師から薬剤師への服薬指導の依頼。明細 ServiceRequest は無い。code = 指導区分(服薬指導 / 退院時指導)、orderDetail = 指導条件(複数、ハイリスク薬・麻薬など)、reasonCode[0].text = 指導してほしいこと、note = 薬剤部への連絡事項。occurrenceDateTime = 開始日、medication-guidance-order-end = 終了日(無ければ継続中)、medication-guidance-target-drugs = 対象薬剤。予約は持たない。各回の指導は Procedure(basedOn = このオーダー)。"
* category[orderType] = $order-type#medication-guidance "服薬指導"
* code 1..1 MS
* code from MedicationGuidanceKindVS (required)
* orderDetail 0..* MS
* orderDetail from MedicationGuidanceConditionVS (required)
* occurrenceDateTime 1..1
* occurrenceDateTime ^short = "開始日"
* reasonCode 0..1
* reasonCode.text ^short = "指導してほしいこと"
* note 0..1
* extension contains
    MedicationGuidanceOrderEnd named orderEnd 0..1 MS and
    MedicationGuidanceTargetDrugs named targetDrugs 0..1

Profile: FC_MedicalManagementOrder
Parent: FC_OrderHeader
Id: fc-medical-management-order
Title: "指導・管理料オーダー"
Description: "医学管理料・在宅の算定の記録。部門が受けて実施する種別ではなく、医師が「この日に算定した」ことを記録するので、登録と同時に status = completed にし、進捗 Task は作らない。明細 ServiceRequest は無く、算定する項目ごとの実施記録(Procedure のハブ、加算はハブの子)を同じ transaction で書く。code.text = 項目名のまとめ(「項目名」「項目名 ほかn件」)、occurrenceDateTime = 算定日、note = 備考(実施記録の note は会計でフリーコメントとして送られるので、備考はこのヘッダにだけ置く)。文書作成から算定したときは supportingInfo = 元になった文書(文書作成で作った DocumentReference、display = 文書名)で、文書の保存と同じ transaction で書く。編集では保存済みの supportingInfo を引き継ぐ。要件の文書が足りない項目を算定したときは、同じ transaction で指示医師あての文書作成の督促 Task(focus = このヘッダ)を作る。"
* category[orderType] = $order-type#medical-management "指導・管理料"
* status = #completed
* code 1..1 MS
* code.coding 0..0
* code.text 1..1
* occurrenceDateTime 1..1
* occurrenceDateTime ^short = "算定日"
* supportingInfo 0..1 MS
* supportingInfo only Reference(FC_PatientFile)
* supportingInfo ^short = "文書作成から算定したときの元の文書"
* note 0..1
