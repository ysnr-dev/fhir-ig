// 留置物(ライン・ドレーン・カテーテル)と麻酔科術前診察の例。

Instance: example-line-drain-device
InstanceOf: FC_LineDrainDevice
Usage: #example
Title: "留置物の管の例(中心静脈カテーテル)"
Description: "留置物の管の例(中心静脈カテーテル)"
* status = #active
* type.coding = http://fhir-client.local/CodeSystem/line-drain-type#cvc "中心静脈カテーテル"
* deviceName[0].name = "トリプルルーメン CVC キット"
* deviceName[0].type = #user-friendly-name
* lotNumber = "LOT2611A"
* property[0].type.text = "サイズ"
* property[0].valueCode[0].text = "7.5Fr"
* patient = Reference(Patient/example-patient)

Instance: example-line-drain-procedure
InstanceOf: FC_LineDrainProcedure
Usage: #example
Title: "留置物の例(留置中)"
Description: "留置物の例(留置中の中心静脈カテーテル)"
* status = #in-progress
* category.coding[procedureCategory] = ProcedureCategoryCS#line-drain "留置物"
* code.coding[lineDrainType] = http://fhir-client.local/CodeSystem/line-drain-type#cvc "中心静脈カテーテル"
* code.coding[lineDrainKind] = LineDrainKindCS#vascular-central "中心静脈"
* code.text = "中心静脈カテーテル"
* subject = Reference(Patient/example-patient)
* encounter = Reference(Encounter/example-encounter)
* performedPeriod.start = "2026-04-04T10:30:00+09:00"
* bodySite[0].text = "右内頸"
* focalDevice[0].action = http://hl7.org/fhir/device-action#implanted
* focalDevice[0].manipulated = Reference(Device/example-line-drain-device)
* focalDevice[0].manipulated.display = "トリプルルーメン CVC キット 7.5Fr"
* performer[0].actor = Reference(Practitioner/example-practitioner)
* performer[0].actor.display = "山田 一郎"
* reasonCode[0].text = "高カロリー輸液"
* extension[orderDepartment].valueReference = Reference(Organization/example-department)
* extension[orderDepartment].valueReference.display = "内科"

Instance: example-line-drain-device-removed
InstanceOf: FC_LineDrainDevice
Usage: #example
Title: "留置物の管の例(尿道留置カテーテル)"
Description: "留置物の管の例(尿道留置カテーテル。製品名・ロットの入力なし)"
* status = #active
* type.coding = http://fhir-client.local/CodeSystem/line-drain-type#foley "尿道留置カテーテル"
* property[0].type.text = "サイズ"
* property[0].valueCode[0].text = "16Fr"
* patient = Reference(Patient/example-patient)

Instance: example-line-drain-procedure-removed
InstanceOf: FC_LineDrainProcedure
Usage: #example
Title: "留置物の例(抜去済)"
Description: "留置物の例(計画抜去した尿道留置カテーテル)"
* status = #completed
* category.coding[procedureCategory] = ProcedureCategoryCS#line-drain "留置物"
* code.coding[lineDrainType] = http://fhir-client.local/CodeSystem/line-drain-type#foley "尿道留置カテーテル"
* code.coding[lineDrainKind] = LineDrainKindCS#urinary "尿路"
* code.text = "尿道留置カテーテル"
* subject = Reference(Patient/example-patient)
* encounter = Reference(Encounter/example-encounter)
* performedPeriod.start = "2026-04-01T09:00:00+09:00"
* performedPeriod.end = "2026-04-06T10:00:00+09:00"
* bodySite[0].text = "尿道"
* focalDevice[0].action = http://hl7.org/fhir/device-action#implanted
* focalDevice[0].manipulated = Reference(Device/example-line-drain-device-removed)
* focalDevice[0].manipulated.display = "16Fr"
* performer[0].actor = Reference(Practitioner/example-practitioner)
* performer[0].actor.display = "山田 一郎"
* outcome = LineDrainRemovalCS#planned "計画抜去"
* note[0].text = "膀胱留置カテーテル 固定水 10mL"
* note[1].text = "自尿あり"
* extension[orderDepartment].valueReference = Reference(Organization/example-department)
* extension[orderDepartment].valueReference.display = "内科"

Instance: example-line-drain-site-observation
InstanceOf: FC_LineDrainSiteObservation
Usage: #example
Title: "刺入部観察の例"
Description: "刺入部観察の例(中心静脈カテーテル)"
* status = #final
* category = ObservationCategoryCS#line-drain-site "刺入部観察"
* code = LineDrainSiteFindingCS#site-check "刺入部観察"
* code.text = "刺入部観察"
* subject = Reference(Patient/example-patient)
* encounter = Reference(Encounter/example-encounter)
* partOf = Reference(Procedure/example-line-drain-procedure)
* effectiveDateTime = "2026-04-07T12:37:00+09:00"
* performer[0] = Reference(Practitioner/example-practitioner)
* performer[0].display = "山田 一郎"
* component[0].code = LineDrainSiteFindingCS#redness "発赤"
* component[0].valueCodeableConcept = LineDrainSiteFindingCS#mild "軽度"
* component[1].code = LineDrainSiteFindingCS#exudate "滲出液"
* component[1].valueCodeableConcept = LineDrainSiteFindingCS#none "なし"
* component[2].code = LineDrainSiteFindingCS#patency "開通性"
* component[2].valueCodeableConcept = LineDrainSiteFindingCS#ok "良"
* component[3].code = LineDrainSiteFindingCS#dressing "ドレッシング交換"
* component[3].valueBoolean = true
* note[0].text = "刺入部清拭、フィルム交換"

Instance: example-anes-preop-response
InstanceOf: FC_QuestionnaireResponse
Usage: #example
Title: "麻酔科術前診察の記入の例"
Description: "麻酔科術前診察(sur-anes-preop-01)の記入の例。basedOn が手術オーダーのヘッダを指す。"
* identifier.value = "1311234567^00000001^0a0d8793-27c3-4fef-b74c-92059a3290a4"
* questionnaire = "http://fhir-client.local/Questionnaire/sur-anes-preop-01|1.0.0"
* status = #completed
* subject = Reference(Patient/example-patient)
* basedOn = Reference(ServiceRequest/example-surgery-order-header)
* authored = "2026-04-06T16:21:34+09:00"
* contained[0] = example-questionnaire-response-practitioner
* author = Reference(example-questionnaire-response-practitioner)
* item[0].linkId = "grp-plan"
* item[0].text = "予定"
* item[0].item[0].linkId = "planned-date"
* item[0].item[0].text = "手術予定日"
* item[0].item[0].answer.valueDate = "2026-04-08"
* item[0].item[1].linkId = "planned-procedure"
* item[0].item[1].text = "予定術式"
* item[0].item[1].answer.valueString = "鼠径ヘルニア手術"
* item[0].item[2].linkId = "planned-anesthesia"
* item[0].item[2].text = "申込の麻酔方法"
* item[0].item[2].answer.valueString = "全身麻酔(吸入)"
* item[1].linkId = "grp-history"
* item[1].text = "術前評価"
* item[1].item[0].linkId = "height"
* item[1].item[0].text = "身長(cm)"
* item[1].item[0].answer.valueDecimal = 170
* item[1].item[1].linkId = "weight"
* item[1].item[1].text = "体重(kg)"
* item[1].item[1].answer.valueDecimal = 64.4
* item[1].item[2].linkId = "anes_asa"
* item[1].item[2].text = "ASA-PS"
* item[1].item[2].answer.valueCoding.code = #2
* item[1].item[2].answer.valueCoding.display = "2"
* item[1].item[3].linkId = "anes_asa-e"
* item[1].item[3].text = "緊急(E)"
* item[1].item[3].answer.valueCoding.code = #no
* item[1].item[3].answer.valueCoding.display = "なし"
* item[1].item[4].linkId = "anes_nyha"
* item[1].item[4].text = "NYHA"
* item[1].item[4].answer.valueCoding.code = #2
* item[1].item[4].answer.valueCoding.display = "II"
* item[2].linkId = "grp-airway"
* item[2].text = "気道"
* item[2].item[0].linkId = "anes_mallampati"
* item[2].item[0].text = "Mallampati"
* item[2].item[0].answer.valueCoding.code = #3
* item[2].item[0].answer.valueCoding.display = "III"
* item[2].item[1].linkId = "anes_difficult-airway"
* item[2].item[1].text = "予測困難気道"
* item[2].item[1].answer.valueCoding.code = #yes
* item[2].item[1].answer.valueCoding.display = "あり"
* item[3].linkId = "grp-room"
* item[3].text = "手術室への指示"
* item[3].item[0].linkId = "method"
* item[3].item[0].text = "麻酔法"
* item[3].item[0].answer.valueCoding.code = #inhalation
* item[3].item[0].answer.valueCoding.display = "全身麻酔(吸入)"
* item[3].item[1].linkId = "airway-plan"
* item[3].item[1].text = "気道確保"
* item[3].item[1].answer.valueCoding.code = #videolaryngoscope
* item[3].item[1].answer.valueCoding.display = "ビデオ喉頭鏡"
* item[3].item[2].linkId = "postop-destination"
* item[3].item[2].text = "術後管理先"
* item[3].item[2].answer.valueCoding.code = #ward
* item[3].item[2].answer.valueCoding.display = "病棟"
* item[4].linkId = "grp-ward"
* item[4].text = "病棟への指示"
* item[4].item[0].linkId = "last-food"
* item[4].item[0].text = "最終摂食"
* item[4].item[0].answer.valueString = "前日 21:00"
* item[4].item[1].linkId = "last-water"
* item[4].item[1].text = "最終飲水"
* item[4].item[1].answer.valueString = "当日 06:00"
* item[4].item[2].linkId = "entry-method"
* item[4].item[2].text = "入室方法"
* item[4].item[2].answer.valueCoding.code = #stretcher
* item[4].item[2].answer.valueCoding.display = "ストレッチャー"
* item[5].linkId = "grp-consent"
* item[5].text = "説明"
* item[5].item[0].linkId = "explained"
* item[5].item[0].text = "麻酔の説明"
* item[5].item[0].answer.valueCoding.code = #done
* item[5].item[0].answer.valueCoding.display = "実施済"
* extension[orderDepartment].valueReference = Reference(Organization/example-department)
* extension[orderDepartment].valueReference.display = "内科"
