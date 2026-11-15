// レジメン編集画面の「FHIR出力」(fhir-client の buildRegimenFhirBundle)の出力。CapeOX(注射 + 内服)。

Instance: regimen-900003
InstanceOf: FC_RegimenPlanDefinition
Usage: #example
Title: "化学療法レジメンの例(CapeOX)"
Description: "化学療法レジメンの例(CapeOX)"
// 参考文献(url の無い citation)を Publisher が空のリンクで描くので、narrative は手書きにする。
* text.status = #generated
* text.div = "<div xmlns=\"http://www.w3.org/1999/xhtml\"><p><b>CapeOX</b>(XELOX)レジメンコード 900003、下書き。1 クール 21 日(投与期間 14 日)× 8 クール、制吐リスク 中等度、治療目的 緩和。</p><ol><li>前投薬 Day 1 点滴 15 分: 大塚生食注 100mL 1 瓶、デキサート 6.6 mg/body、パロノセトロン 0.75 mg/body</li><li>オキサリプラチン Day 1 点滴 120 分: 大塚糖液5% 250mL 1 袋、オキサリプラチン 130 mg/m²</li><li>カペシタビン Day 1 から 14 日分 内服 1 日 2 回朝夕食後: カペシタビン 2000 mg/m²(1 日量)</li></ol><p>参考文献: 大腸癌治療ガイドライン 医師用 2024年版</p></div>"
* extension[emeticRisk].valueCoding = http://fhir-client.local/CodeSystem/regimen-emetic-risk#moderate "中等度"
* extension[labCriterion][0].extension[category].valueCoding = http://fhir-client.local/CodeSystem/regimen-lab-category#blood "血液検査"
* extension[labCriterion][0].extension[code].valueCodeableConcept.coding[0] = http://fhir-client.local/CodeSystem/jlac11-analyte#B1002 "白血球数"
* extension[labCriterion][0].extension[code].valueCodeableConcept.text = "白血球数"
* extension[labCriterion][0].extension[range].valueRange.low.value = 3000
* extension[labCriterion][0].extension[range].valueRange.low.unit = "/μL"
* extension[labCriterion][1].extension[category].valueCoding = http://fhir-client.local/CodeSystem/regimen-lab-category#blood "血液検査"
* extension[labCriterion][1].extension[code].valueCodeableConcept.coding[0] = http://fhir-client.local/CodeSystem/jlac11-analyte#B1003 "血小板数"
* extension[labCriterion][1].extension[code].valueCodeableConcept.text = "血小板数"
* extension[labCriterion][1].extension[range].valueRange.low.value = 100000
* extension[labCriterion][1].extension[range].valueRange.low.unit = "/μL"
* extension[labCriterion][2].extension[category].valueCoding = http://fhir-client.local/CodeSystem/regimen-lab-category#renal "腎機能"
* extension[labCriterion][2].extension[code].valueCodeableConcept.text = "CCr"
* extension[labCriterion][2].extension[range].valueRange.low.value = 30
* extension[labCriterion][2].extension[range].valueRange.low.unit = "mL/分"
* extension[labCriterion][2].extension[note].valueString = "CCr 30 mL/分未満はカペシタビン禁忌"
* extension[doseReductionCriteria].valueMarkdown = "カペシタビン: 手足症候群 Grade 2 の再発で 1 段階減量する"
* extension[discontinuationCriteria].valueMarkdown = "手足症候群 Grade 3、Grade 3 以上の非血液毒性、PD"
* extension[adverseEvent][0].extension[term].valueString = "手掌・足底発赤知覚不全症候群"
* extension[adverseEvent][0].extension[grade].valueInteger = 3
* extension[adverseEvent][0].extension[note].valueString = "手足症候群。保湿と減量で対応する"
* extension[adverseEvent][1].extension[term].valueString = "末梢性感覚ニューロパチー"
* extension[adverseEvent][1].extension[grade].valueInteger = 2
* extension[adverseEvent][1].extension[note].valueString = "オキサリプラチンによる"
* extension[adverseEvent][2].extension[term].valueString = "下痢"
* extension[adverseEvent][2].extension[grade].valueInteger = 3
* url = "http://fhir-client.local/regimen/900003"
* identifier[0].system = "http://fhir-client.local/CodeSystem/regimen"
* identifier[0].value = "900003"
* title = "CapeOX"
* subtitle = "XELOX"
* type.coding[0] = http://terminology.hl7.org/CodeSystem/plan-definition-type#clinical-protocol "Clinical Protocol"
* status = #draft
* date = "2026-09-06T23:09:13.197Z"
* useContext[0].code = http://terminology.hl7.org/CodeSystem/usage-context-type#focus "Clinical Focus"
* useContext[0].valueCodeableConcept.coding[0] = http://medis.or.jp/CodeSystem/master-disease-keyNumber#20059997 "結腸癌"
* useContext[0].valueCodeableConcept.coding[1] = http://jpfhir.jp/fhir/core/mhlw/CodeSystem/ICD10-2013-full#C189
* useContext[0].valueCodeableConcept.text = "結腸癌"
* useContext[1].code = http://terminology.hl7.org/CodeSystem/usage-context-type#focus "Clinical Focus"
* useContext[1].valueCodeableConcept.coding[0] = http://medis.or.jp/CodeSystem/master-disease-keyNumber#20070958 "直腸癌"
* useContext[1].valueCodeableConcept.coding[1] = http://jpfhir.jp/fhir/core/mhlw/CodeSystem/ICD10-2013-full#C20
* useContext[1].valueCodeableConcept.text = "直腸癌"
* useContext[2].code = http://terminology.hl7.org/CodeSystem/usage-context-type#venue "Clinical Venue"
* useContext[2].valueCodeableConcept.coding[0] = http://terminology.hl7.org/CodeSystem/v3-ActCode#AMB "ambulatory"
* usage = "切除不能進行・再発大腸癌の一次治療"
* relatedArtifact[0].type = #citation
* relatedArtifact[0].citation = "大腸癌治療ガイドライン 医師用 2024年版"
* goal[0].description.coding[0] = http://fhir-client.local/CodeSystem/regimen-purpose#palliative "緩和"
* goal[0].description.text = "緩和"
* action[0].id = "cycle"
* action[0].title = "1 クール"
* action[0].timingTiming.repeat.count = 8
* action[0].timingTiming.repeat.duration = 14
* action[0].timingTiming.repeat.durationUnit = #d
* action[0].timingTiming.repeat.frequency = 1
* action[0].timingTiming.repeat.period = 21
* action[0].timingTiming.repeat.periodUnit = #d
* action[0].groupingBehavior = #logical-group
* action[0].selectionBehavior = #all
* action[0].action[0].extension[daysOfCycle].extension[day][0].valueInteger = 1
* action[0].action[0].id = "step-1"
* action[0].action[0].prefix = "1"
* action[0].action[0].title = "前投薬"
* action[0].action[0].textEquivalent = "Day 1 点滴 静脈内 15分"
* action[0].action[0].groupingBehavior = #logical-group
* action[0].action[0].selectionBehavior = #all
* action[0].action[0].action[0].id = "step-1-drug-1"
* action[0].action[0].action[0].title = "大塚生食注　１００ｍＬ"
* action[0].action[0].action[0].code[0].coding[0] = http://fhir-client.local/CodeSystem/regimen-drug-role#fluid "補液・溶解液"
* action[0].action[0].action[0].definitionCanonical = "http://fhir-client.local/ActivityDefinition/regimen-900003-s1-d1"
* action[0].action[0].action[1].id = "step-1-drug-2"
* action[0].action[0].action[1].title = "デキサート注射液６．６ｍｇ　２ｍＬ"
* action[0].action[0].action[1].code[0].coding[0] = http://fhir-client.local/CodeSystem/regimen-drug-role#premedication "前投薬"
* action[0].action[0].action[1].definitionCanonical = "http://fhir-client.local/ActivityDefinition/regimen-900003-s1-d2"
* action[0].action[0].action[2].id = "step-1-drug-3"
* action[0].action[0].action[2].title = "パロノセトロン静注０．７５ｍｇ／５ｍＬ「タイホウ」"
* action[0].action[0].action[2].code[0].coding[0] = http://fhir-client.local/CodeSystem/regimen-drug-role#antiemetic "制吐剤"
* action[0].action[0].action[2].definitionCanonical = "http://fhir-client.local/ActivityDefinition/regimen-900003-s1-d3"
* action[0].action[1].extension[daysOfCycle].extension[day][0].valueInteger = 1
* action[0].action[1].id = "step-2"
* action[0].action[1].prefix = "2"
* action[0].action[1].title = "オキサリプラチン"
* action[0].action[1].description = "血管外漏出注意。冷感刺激を避ける"
* action[0].action[1].textEquivalent = "Day 1 点滴 静脈内 120分"
* action[0].action[1].groupingBehavior = #logical-group
* action[0].action[1].selectionBehavior = #all
* action[0].action[1].action[0].id = "step-2-drug-1"
* action[0].action[1].action[0].title = "大塚糖液５％　２５０ｍＬ"
* action[0].action[1].action[0].code[0].coding[0] = http://fhir-client.local/CodeSystem/regimen-drug-role#fluid "補液・溶解液"
* action[0].action[1].action[0].definitionCanonical = "http://fhir-client.local/ActivityDefinition/regimen-900003-s2-d1"
* action[0].action[1].action[1].id = "step-2-drug-2"
* action[0].action[1].action[1].title = "オキサリプラチン１００ｍｇ２０ｍＬ注射液"
* action[0].action[1].action[1].code[0].coding[0] = http://fhir-client.local/CodeSystem/regimen-drug-role#anticancer "抗がん剤"
* action[0].action[1].action[1].definitionCanonical = "http://fhir-client.local/ActivityDefinition/regimen-900003-s2-d2"
* action[0].action[2].extension[daysOfCycle].extension[day][0].valueInteger = 1
* action[0].action[2].id = "step-3"
* action[0].action[2].prefix = "3"
* action[0].action[2].title = "カペシタビン"
* action[0].action[2].description = "朝夕食後 30 分以内に服用する"
* action[0].action[2].textEquivalent = "Day 1 から 14 日分 内服 １日２回朝夕食後　服用"
* action[0].action[2].timingTiming.repeat.boundsDuration = 14 'd' "日"
* action[0].action[2].groupingBehavior = #logical-group
* action[0].action[2].selectionBehavior = #all
* action[0].action[2].action[0].id = "step-3-drug-1"
* action[0].action[2].action[0].title = "カペシタビン錠３００ｍｇ「トーワ」"
* action[0].action[2].action[0].code[0].coding[0] = http://fhir-client.local/CodeSystem/regimen-drug-role#anticancer "抗がん剤"
* action[0].action[2].action[0].definitionCanonical = "http://fhir-client.local/ActivityDefinition/regimen-900003-s3-d1"

Instance: regimen-900003-s1-d1
InstanceOf: FC_RegimenActivityDefinition
Usage: #example
Title: "レジメンの薬剤の例(CapeOX: 大塚生食注　１００ｍＬ)"
Description: "レジメンの薬剤の例(CapeOX: 大塚生食注　１００ｍＬ)"
* url = "http://fhir-client.local/ActivityDefinition/regimen-900003-s1-d1"
* title = "大塚生食注　１００ｍＬ"
* status = #draft
* date = "2026-09-06T23:09:13.197Z"
* kind = #MedicationRequest
* intent = #order
* productCodeableConcept.coding[receiptCode] = http://fhir-client.local/CodeSystem/medicine-code#643310225 "大塚生食注　１００ｍＬ"
* productCodeableConcept.coding[yjCode] = http://capstandard.jp/iyaku.info/CodeSystem/YJ-code#3311401A3111 "大塚生食注　１００ｍＬ"
* productCodeableConcept.text = "大塚生食注　１００ｍＬ"
* dosage[0].text = "点滴 静脈内 1 瓶 15分"
* dosage[0].extension[usageType].valueCodeableConcept.coding[0] = http://fhir-client.local/CodeSystem/injection-usage-type#drip "点滴"
* dosage[0].timing.repeat.duration = 15
* dosage[0].timing.repeat.durationUnit = #min
* dosage[0].route.coding[0] = http://jpfhir.jp/fhir/core/CodeSystem/route-codes#IV "静脈内"
* dosage[0].doseAndRate[0].type.coding[0] = http://fhir-client.local/CodeSystem/regimen-dose-basis#unit "製剤単位"
* dosage[0].doseAndRate[0].doseQuantity.value = 1
* dosage[0].doseAndRate[0].doseQuantity.unit = "瓶"

Instance: regimen-900003-s1-d2
InstanceOf: FC_RegimenActivityDefinition
Usage: #example
Title: "レジメンの薬剤の例(CapeOX: デキサート注射液６．６ｍｇ　２ｍＬ)"
Description: "レジメンの薬剤の例(CapeOX: デキサート注射液６．６ｍｇ　２ｍＬ)"
* url = "http://fhir-client.local/ActivityDefinition/regimen-900003-s1-d2"
* title = "デキサート注射液６．６ｍｇ　２ｍＬ"
* status = #draft
* date = "2026-09-06T23:09:13.197Z"
* kind = #MedicationRequest
* intent = #order
* productCodeableConcept.coding[receiptCode] = http://fhir-client.local/CodeSystem/medicine-code#620525701 "デキサート注射液６．６ｍｇ　２ｍＬ"
* productCodeableConcept.coding[yjCode] = http://capstandard.jp/iyaku.info/CodeSystem/YJ-code#2454405H5038 "デキサート注射液６．６ｍｇ　２ｍＬ"
* productCodeableConcept.text = "デキサート注射液６．６ｍｇ　２ｍＬ"
* dosage[0].text = "点滴 静脈内 6.6 mg/body 15分"
* dosage[0].extension[usageType].valueCodeableConcept.coding[0] = http://fhir-client.local/CodeSystem/injection-usage-type#drip "点滴"
* dosage[0].timing.repeat.duration = 15
* dosage[0].timing.repeat.durationUnit = #min
* dosage[0].route.coding[0] = http://jpfhir.jp/fhir/core/CodeSystem/route-codes#IV "静脈内"
* dosage[0].doseAndRate[0].type.coding[0] = http://fhir-client.local/CodeSystem/regimen-dose-basis#fixed "固定量"
* dosage[0].doseAndRate[0].doseQuantity = 6.6 'mg' "mg"

Instance: regimen-900003-s1-d3
InstanceOf: FC_RegimenActivityDefinition
Usage: #example
Title: "レジメンの薬剤の例(CapeOX: パロノセトロン静注０．７５ｍｇ／５ｍＬ「タイホウ」)"
Description: "レジメンの薬剤の例(CapeOX: パロノセトロン静注０．７５ｍｇ／５ｍＬ「タイホウ」)"
* url = "http://fhir-client.local/ActivityDefinition/regimen-900003-s1-d3"
* title = "パロノセトロン静注０．７５ｍｇ／５ｍＬ「タイホウ」"
* status = #draft
* date = "2026-09-06T23:09:13.197Z"
* kind = #MedicationRequest
* intent = #order
* productCodeableConcept.coding[receiptCode] = http://fhir-client.local/CodeSystem/medicine-code#622855701 "パロノセトロン静注０．７５ｍｇ／５ｍＬ「タイホウ」"
* productCodeableConcept.coding[yjCode] = http://capstandard.jp/iyaku.info/CodeSystem/YJ-code#2391404A1038 "パロノセトロン静注０．７５ｍｇ／５ｍＬ「タイホウ」"
* productCodeableConcept.text = "パロノセトロン静注０．７５ｍｇ／５ｍＬ「タイホウ」"
* dosage[0].text = "点滴 静脈内 0.75 mg/body 15分"
* dosage[0].extension[usageType].valueCodeableConcept.coding[0] = http://fhir-client.local/CodeSystem/injection-usage-type#drip "点滴"
* dosage[0].timing.repeat.duration = 15
* dosage[0].timing.repeat.durationUnit = #min
* dosage[0].route.coding[0] = http://jpfhir.jp/fhir/core/CodeSystem/route-codes#IV "静脈内"
* dosage[0].doseAndRate[0].type.coding[0] = http://fhir-client.local/CodeSystem/regimen-dose-basis#fixed "固定量"
* dosage[0].doseAndRate[0].doseQuantity = 0.75 'mg' "mg"

Instance: regimen-900003-s2-d1
InstanceOf: FC_RegimenActivityDefinition
Usage: #example
Title: "レジメンの薬剤の例(CapeOX: 大塚糖液５％　２５０ｍＬ)"
Description: "レジメンの薬剤の例(CapeOX: 大塚糖液５％　２５０ｍＬ)"
* url = "http://fhir-client.local/ActivityDefinition/regimen-900003-s2-d1"
* title = "大塚糖液５％　２５０ｍＬ"
* status = #draft
* date = "2026-09-06T23:09:13.197Z"
* kind = #MedicationRequest
* intent = #order
* productCodeableConcept.coding[receiptCode] = http://fhir-client.local/CodeSystem/medicine-code#643230411 "大塚糖液５％　２５０ｍＬ"
* productCodeableConcept.coding[yjCode] = http://capstandard.jp/iyaku.info/CodeSystem/YJ-code#3231401J6029 "大塚糖液５％　２５０ｍＬ"
* productCodeableConcept.text = "大塚糖液５％　２５０ｍＬ"
* dosage[0].text = "点滴 静脈内 1 袋 120分"
* dosage[0].extension[usageType].valueCodeableConcept.coding[0] = http://fhir-client.local/CodeSystem/injection-usage-type#drip "点滴"
* dosage[0].timing.repeat.duration = 120
* dosage[0].timing.repeat.durationUnit = #min
* dosage[0].route.coding[0] = http://jpfhir.jp/fhir/core/CodeSystem/route-codes#IV "静脈内"
* dosage[0].doseAndRate[0].type.coding[0] = http://fhir-client.local/CodeSystem/regimen-dose-basis#unit "製剤単位"
* dosage[0].doseAndRate[0].doseQuantity.value = 1
* dosage[0].doseAndRate[0].doseQuantity.unit = "袋"

Instance: regimen-900003-s2-d2
InstanceOf: FC_RegimenActivityDefinition
Usage: #example
Title: "レジメンの薬剤の例(CapeOX: オキサリプラチン１００ｍｇ２０ｍＬ注射液)"
Description: "レジメンの薬剤の例(CapeOX: オキサリプラチン１００ｍｇ２０ｍＬ注射液)"
* url = "http://fhir-client.local/ActivityDefinition/regimen-900003-s2-d2"
* title = "オキサリプラチン１００ｍｇ２０ｍＬ注射液"
* status = #draft
* date = "2026-09-06T23:09:13.197Z"
* kind = #MedicationRequest
* intent = #order
* productCodeableConcept.coding[receiptCode] = http://fhir-client.local/CodeSystem/medicine-code#622476900 "オキサリプラチン１００ｍｇ２０ｍＬ注射液"
* productCodeableConcept.text = "オキサリプラチン１００ｍｇ２０ｍＬ注射液"
* dosage[0].text = "点滴 静脈内 130 mg/m² 120分"
* dosage[0].extension[usageType].valueCodeableConcept.coding[0] = http://fhir-client.local/CodeSystem/injection-usage-type#drip "点滴"
* dosage[0].timing.repeat.duration = 120
* dosage[0].timing.repeat.durationUnit = #min
* dosage[0].route.coding[0] = http://jpfhir.jp/fhir/core/CodeSystem/route-codes#IV "静脈内"
* dosage[0].doseAndRate[0].type.coding[0] = http://fhir-client.local/CodeSystem/regimen-dose-basis#bsa "体表面積(/m²)"
* dosage[0].doseAndRate[0].doseQuantity = 130 'mg/m2' "mg/m2"

Instance: regimen-900003-s3-d1
InstanceOf: FC_RegimenActivityDefinition
Usage: #example
Title: "レジメンの薬剤の例(CapeOX: カペシタビン錠３００ｍｇ「トーワ」)"
Description: "レジメンの薬剤の例(CapeOX: カペシタビン錠３００ｍｇ「トーワ」)"
* url = "http://fhir-client.local/ActivityDefinition/regimen-900003-s3-d1"
* title = "カペシタビン錠３００ｍｇ「トーワ」"
* status = #draft
* date = "2026-09-06T23:09:13.197Z"
* kind = #MedicationRequest
* intent = #order
* productCodeableConcept.coding[receiptCode] = http://fhir-client.local/CodeSystem/medicine-code#622677701 "カペシタビン錠３００ｍｇ「トーワ」"
* productCodeableConcept.coding[yjCode] = http://capstandard.jp/iyaku.info/CodeSystem/YJ-code#4223005F1049 "カペシタビン錠３００ｍｇ「トーワ」"
* productCodeableConcept.text = "カペシタビン錠３００ｍｇ「トーワ」"
* dosage[0].text = "内服 １日２回朝夕食後　服用 2000 mg/m² (1 日量)"
* dosage[0].timing.code.coding[0] = http://fhir-client.local/CodeSystem/medicine-usage#1012040400000000 "１日２回朝夕食後　服用"
* dosage[0].timing.code.coding[1] = http://fhir-client.local/CodeSystem/medicine-usage-basic-category#1 "内服"
* dosage[0].timing.code.text = "１日２回朝夕食後　服用"
* dosage[0].doseAndRate[0].type.coding[0] = http://fhir-client.local/CodeSystem/regimen-dose-basis#bsa "体表面積(/m²)"
* dosage[0].doseAndRate[0].rateRatio.numerator = 2000 'mg/m2' "mg/m2"
* dosage[0].doseAndRate[0].rateRatio.denominator = 1 'd' "日"

