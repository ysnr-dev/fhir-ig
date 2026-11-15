// 化学療法レジメンマスタ。backend のマスタを FHIR の定義リソースに写したもの(上流サーバーには書かない)。

Profile: FC_RegimenPlanDefinition
Parent: PlanDefinition
Id: fc-regimen-plan-definition
Title: "化学療法レジメン(定義)"
Description: """backend のレジメンマスタ 1 件を写した PlanDefinition。レジメン編集画面の「FHIR出力」が collection の Bundle(先頭がこの PlanDefinition、続いて薬剤ごとの ActivityDefinition)として書き出す。上流サーバーには保存しない。

- url = `http://fhir-client.local/regimen/{レジメンコード}`(レジメン適用 ServiceRequest の instantiatesUri と同じ)。identifier = レジメンコード(regimen)。
- status: draft = 下書き、active = 承認済、retired = 廃止。approvalDate = 承認日、effectivePeriod = 有効期間。
- useContext: focus = 適応疾患(病名管理番号 + ICD10)、user = 診療科(SS-MIX2 診療科コード)、venue = 実施区分(AMB / IMP。外来・入院の両方なら 2 件)。
- action は「1 クール → 投与ステップ → 薬剤」の入れ子。1 クールの timingTiming に予定クール数(count)・投与期間(duration)・1 クールの日数(period)。投与ステップは注射の RP(混注)に相当し、投与日を timing-daysOfCycle 拡張で持つ。薬剤は definitionCanonical で ActivityDefinition を指す。
- 制吐リスク・検査基準・減量 / 中止基準・副作用は拡張。承認者と内部の備考は持たない。"""
* insert FCMeta
* extension contains
    RegimenEmeticRisk named emeticRisk 0..1 MS and
    RegimenLabCriterion named labCriterion 0..* MS and
    RegimenDoseReductionCriteria named doseReductionCriteria 0..1 MS and
    RegimenDiscontinuationCriteria named discontinuationCriteria 0..1 MS and
    RegimenAdverseEvent named adverseEvent 0..* MS
* url 1..1 MS
* url ^short = "http://fhir-client.local/regimen/{レジメンコード}"
* identifier 1..1 MS
* identifier.system 1..1
* identifier.system = "http://fhir-client.local/CodeSystem/regimen"
* identifier.value 1..1
* title 1..1 MS
* title ^short = "レジメン名"
* subtitle MS
* subtitle ^short = "略称"
* type 1..1
* type = http://terminology.hl7.org/CodeSystem/plan-definition-type#clinical-protocol "Clinical Protocol"
* status MS
* status ^short = "draft = 下書き、active = 承認済、retired = 廃止"
* date 1..1 MS
* date ^short = "最終更新日時"
* useContext MS
* usage MS
* usage ^short = "適応の補足"
* approvalDate MS
* effectivePeriod MS
* effectivePeriod ^short = "有効期間"
* relatedArtifact MS
* relatedArtifact ^short = "citation = 参考文献、derived-from = 複製元のレジメン"
* goal 0..1 MS
* goal.description.coding 1..1
* goal.description.coding.system 1..1
* goal.description.coding.system = "http://fhir-client.local/CodeSystem/regimen-purpose"
* goal.description from RegimenPurposeVS (required)
* goal.description ^short = "治療目的"
* action 1..1 MS
* action.id 1..1
* action.id = "cycle"
* action.title = "1 クール"
* action.timing[x] only Timing
* action.timing[x] ^short = "repeat: count = 予定クール数(無ければ継続)、duration = 投与期間(日)、period = 1 クールの日数"
* action.action MS
* action.action ^short = "投与ステップ(並び = 投与順)"
* action.action.extension contains http://hl7.org/fhir/StructureDefinition/timing-daysOfCycle|4.0.1 named daysOfCycle 0..1 MS
* action.action.id 1..1
* action.action.prefix 1..1
* action.action.prefix ^short = "投与順(1 始まり)"
* action.action.title ^short = "見出し"
* action.action.description ^short = "投与時注意"
* action.action.textEquivalent 1..1
* action.action.textEquivalent ^short = "投与日・用法の要約"
* action.action.timing[x] only Timing
* action.action.timing[x] ^short = "内服だけ: repeat.boundsDuration = 各投与日からの日数"
* action.action.action MS
* action.action.action ^short = "薬剤"
* action.action.action.id 1..1
* action.action.action.title 1..1
* action.action.action.description ^short = "薬剤のコメント"
* action.action.action.code 1..1
* action.action.action.code from RegimenDrugRoleVS (required)
* action.action.action.definition[x] 1..1
* action.action.action.definition[x] only canonical
* action.action.action.definitionCanonical only Canonical(FC_RegimenActivityDefinition)

Profile: FC_RegimenActivityDefinition
Parent: ActivityDefinition
Id: fc-regimen-activity-definition
Title: "化学療法レジメンの薬剤(定義)"
Description: """レジメンの投与ステップの中の薬剤 1 件([FC_RegimenPlanDefinition](StructureDefinition-fc-regimen-plan-definition.html) の薬剤の action が指す)。適用すると注射・処方の MedicationRequest になる。

- url = `http://fhir-client.local/ActivityDefinition/regimen-{レジメンコード}-s{ステップ}-d{薬剤}`。status は PlanDefinition と同じ。
- productCodeableConcept = 医薬品(medicine-code + YJ コード)。
- dosage: 注射は injection-usage-type・JP_MedicationDosage_Line 拡張、route・method(注射オーダーと同じコード体系)、timing.repeat.duration = 点滴時間(分)、additionalInstruction = 器材。内服は timing.code = 用法(medicine-usage + medicine-usage-basic-category)。
- doseAndRate[0].type = 算出基準(regimen-dose-basis)。基準量は計算前の値で、注射は doseQuantity、内服は rateRatio(1 日量 / 1 d)。体表面積あたりは mg/m2、体重あたりは mg/kg、AUC は目標 AUC(mg.min/mL)。UCUM の system / code は mg・g・ug・mL・L とその派生だけに付き、瓶・袋などは unit の文字だけ。点滴速度は doseAndRate[1].rateQuantity(mL/h)。
- 上限量: 注射は maxDosePerAdministration、内服は maxDosePerPeriod(1 日)。"""
* insert FCMeta
* url 1..1 MS
* title 1..1 MS
* title ^short = "薬剤名"
* date 1..1
* kind 1..1
* kind = #MedicationRequest
* intent 1..1
* intent = #order
* product[x] 1..1 MS
* product[x] only CodeableConcept
* productCodeableConcept.coding ^slicing.discriminator[0].type = #value
* productCodeableConcept.coding ^slicing.discriminator[0].path = "system"
* productCodeableConcept.coding ^slicing.rules = #open
* productCodeableConcept.coding contains
    receiptCode 1..1 and
    yjCode 0..1
* productCodeableConcept.coding[receiptCode].system = $medicine-code
* productCodeableConcept.coding[yjCode].system = $YJ-code
* productCodeableConcept.text 1..1
* dosage 1..1 MS
* dosage.extension contains
    InjectionUsageType named usageType 0..1 MS and
    $JP_MedicationDosage_Line named line 0..1 MS
* dosage.text MS
* dosage.timing MS
* dosage.route MS
* dosage.method MS
* dosage.doseAndRate 1..2 MS
* dosage.doseAndRate.type from RegimenDoseBasisVS (required)
* dosage.doseAndRate.type ^short = "算出基準(1 件目だけ)"
* dosage.maxDosePerAdministration MS
* dosage.maxDosePerPeriod MS
