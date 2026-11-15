// 化学療法レジメンマスタ(PlanDefinition)の拡張。

Extension: RegimenEmeticRisk
Id: regimen-emetic-risk
Title: "レジメンの制吐リスク分類"
Description: "レジメンの制吐リスク分類(高度 / 中等度 / 軽度 / 最小度)。"
Context: PlanDefinition
* insert FCMeta
* value[x] only Coding
* valueCoding from RegimenEmeticRiskVS (required)
* valueCoding.system 1..1
* valueCoding.system = "http://fhir-client.local/CodeSystem/regimen-emetic-risk"

Extension: RegimenLabCriterion
Id: regimen-lab-criterion
Title: "レジメンの検査基準"
Description: "投与開始の基準になる検査値 1 件。code = 検査項目(JLAC11 分析物 5 桁。CCr のような計算値は coding を持たず text だけ)、range = 下限・上限(どちらか片方のこともある。単位は検査項目の単位で、UCUM の code は付かない)。"
Context: PlanDefinition
* insert FCMeta
* extension contains
    category 1..1 and
    code 1..1 and
    range 0..1 and
    note 0..1
* extension[category].value[x] only Coding
* extension[category].valueCoding from RegimenLabCategoryVS (required)
* extension[category] ^short = "分類(腎機能 / 肝機能 / 血液検査 / その他)"
* extension[code].value[x] only CodeableConcept
* extension[code].valueCodeableConcept.text 1..1
* extension[code] ^short = "検査項目(coding = jlac11-analyte、text = 項目名)"
* extension[range].value[x] only Range
* extension[range] ^short = "下限・上限"
* extension[note].value[x] only string
* extension[note] ^short = "備考"

Extension: RegimenDoseReductionCriteria
Id: regimen-dose-reduction-criteria
Title: "レジメンの減量基準"
Description: "減量基準(自由記述)。"
Context: PlanDefinition
* insert FCMeta
* value[x] only markdown

Extension: RegimenDiscontinuationCriteria
Id: regimen-discontinuation-criteria
Title: "レジメンの中止基準"
Description: "中止基準(自由記述)。"
Context: PlanDefinition
* insert FCMeta
* value[x] only markdown

Extension: RegimenAdverseEvent
Id: regimen-adverse-event
Title: "レジメンで想定する副作用"
Description: "想定する副作用 1 件。term = CTCAE の用語(文字列)、grade = 1〜5。"
Context: PlanDefinition
* insert FCMeta
* extension contains
    term 1..1 and
    grade 0..1 and
    note 0..1
* extension[term].value[x] only string
* extension[term] ^short = "CTCAE の用語"
* extension[grade].value[x] only integer
* extension[grade].valueInteger ^minValueInteger = 1
* extension[grade].valueInteger ^maxValueInteger = 5
* extension[grade] ^short = "Grade(1〜5)"
* extension[note].value[x] only string
* extension[note] ^short = "対応・備考"
