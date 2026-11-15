// 化学療法レジメンマスタ(PlanDefinition / ActivityDefinition)の CodeSystem。

CodeSystem: RegimenPurposeCS
Id: regimen-purpose
Title: "レジメンの治療目的"
Description: "レジメンの PlanDefinition.goal.description。"
* insert EnumCS
* #neoadjuvant "術前補助"
* #adjuvant "術後補助"
* #curative "根治"
* #palliative "緩和"
* #other "その他"

ValueSet: RegimenPurposeVS
Id: regimen-purpose-vs
Title: "レジメンの治療目的 ValueSet"
Description: "レジメンの治療目的 ValueSet。"
* insert AllOf(RegimenPurposeCS)

CodeSystem: RegimenEmeticRiskCS
Id: regimen-emetic-risk
Title: "制吐リスク分類"
Description: "レジメンの制吐リスク分類(regimen-emetic-risk 拡張)。"
* insert EnumCS
* #high "高度"
* #moderate "中等度"
* #low "軽度"
* #minimal "最小度"

ValueSet: RegimenEmeticRiskVS
Id: regimen-emetic-risk-vs
Title: "制吐リスク分類 ValueSet"
Description: "制吐リスク分類 ValueSet。"
* insert AllOf(RegimenEmeticRiskCS)

CodeSystem: RegimenDrugRoleCS
Id: regimen-drug-role
Title: "レジメンの薬剤の種類"
Description: "レジメンの薬剤の action.code。"
* insert EnumCS
* #anticancer "抗がん剤"
* #fluid "補液・溶解液"
* #antiemetic "制吐剤"
* #premedication "前投薬"
* #supportive "支持療法"
* #other "その他"

ValueSet: RegimenDrugRoleVS
Id: regimen-drug-role-vs
Title: "レジメンの薬剤の種類 ValueSet"
Description: "レジメンの薬剤の種類 ValueSet。"
* insert AllOf(RegimenDrugRoleCS)

CodeSystem: RegimenDoseBasisCS
Id: regimen-dose-basis
Title: "レジメンの投与量の算出基準"
Description: "レジメンの ActivityDefinition.dosage.doseAndRate.type。基準量の単位は基準で決まる(bsa = 量/m2、weight = 量/kg、auc = 目標 AUC(mg.min/mL)、fixed = 1 回の量、unit = 製剤単位の数)。"
* insert EnumCS
* #bsa "体表面積(/m²)"
* #weight "体重(/kg)"
* #auc "AUC"
* #fixed "固定量"
* #unit "製剤単位"

ValueSet: RegimenDoseBasisVS
Id: regimen-dose-basis-vs
Title: "レジメンの投与量の算出基準 ValueSet"
Description: "レジメンの投与量の算出基準 ValueSet。"
* insert AllOf(RegimenDoseBasisCS)

CodeSystem: RegimenLabCategoryCS
Id: regimen-lab-category
Title: "レジメンの検査基準の分類"
Description: "regimen-lab-criterion 拡張の category。"
* insert EnumCS
* #renal "腎機能"
* #hepatic "肝機能"
* #blood "血液検査"
* #other "その他"

ValueSet: RegimenLabCategoryVS
Id: regimen-lab-category-vs
Title: "レジメンの検査基準の分類 ValueSet"
Description: "レジメンの検査基準の分類 ValueSet。"
* insert AllOf(RegimenLabCategoryCS)

CodeSystem: Jlac11AnalyteCS
Id: jlac11-analyte
Title: "JLAC11 分析物コード"
Description: "JLAC11 の先頭 5 桁(分析物)。材料・測定法の違いをまとめて検査項目を指す(例: C3002 クレアチニン)。院内マスタ master_jlac_items の jlac11_code の先頭 5 桁。"
* insert MasterCS
