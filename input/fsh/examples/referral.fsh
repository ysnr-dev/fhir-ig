// 地域連携の紹介台帳の例。

Instance: example-lab-center
InstanceOf: FC_Facility
Usage: #example
Title: "施設(検査委託先)の例"
Description: "検体検査の外注先として登録した連携先。type の 2 つ目の要素に organization-role#clinical-lab を持つ。"
* active = true
* name = "東都臨床検査センター"
* type[0] = $organization-type#other "その他"
* type[1] = http://fhir-client.local/CodeSystem/organization-role#clinical-lab "検査委託先"
* telecom[0].system = #phone
* telecom[0].value = "03-3456-7890"

Instance: example-partner-organization
InstanceOf: FC_Facility
Usage: #example
Title: "施設(連携先)の例"
Description: "施設(連携先)の例"
* active = true
* name = "さくら内科クリニック"
* identifier[medicalInstitutionCode].system = $JP_InsuranceMedicalInstitutionNo
* identifier[medicalInstitutionCode].value = "1312345678"
* type = $organization-type#prov "医療提供施設"
* telecom[0].system = #phone
* telecom[0].value = "03-2345-6789"
* telecom[1].system = #fax
* telecom[1].value = "03-2345-6790"

Instance: example-referral-inbound
InstanceOf: FC_ReferralInbound
Usage: #example
Title: "紹介受の例(最終報告まで記録して完了)"
Description: "紹介受の例(最終報告まで記録して完了)"
* status = #completed
* intent = #order
* category[orderType] = $order-type#referral "紹介"
* category[direction] = ReferralDirectionCS#inbound "紹介受"
* category[kind] = ReferralKindCS#visit "診察"
* subject = Reference(Patient/example-patient)
* authoredOn = "2026-04-01T00:00:00+09:00"
* occurrenceDateTime = "2026-04-03T00:00:00+09:00"
* requester = Reference(Organization/example-partner-organization)
* requester.display = "さくら内科クリニック"
* performer = Reference(Practitioner/example-practitioner)
* performer.display = "山田 一郎"
* reasonCode.text = "胃癌疑い 精査加療依頼"
* supportingInfo = Reference(DocumentReference/example-patient-file)
* supportingInfo.display = "紹介状.pdf"
* note.text = "家族同伴で来院予定"
* extension[orderDepartment].valueReference = Reference(Organization/example-department)
* extension[orderDepartment].valueReference.display = "内科"
* extension[partnerPractitioner].valueString = "佐藤 花子"
* extension[visitDate].valueDate = "2026-04-03"
* extension[reply][0].extension[date].valueDate = "2026-04-03"
* extension[reply][0].extension[kind].valueCode = #visit-report
* extension[reply][0].extension[recorder].valueReference = Reference(Practitioner/example-practitioner)
* extension[reply][0].extension[recorder].valueReference.display = "山田 一郎"
* extension[reply][1].extension[date].valueDate = "2026-04-20"
* extension[reply][1].extension[kind].valueCode = #final-report
* extension[reply][1].extension[note].valueString = "内視鏡治療後、経過観察を依頼"
* extension[reply][1].extension[recorder].valueReference = Reference(Practitioner/example-practitioner)
* extension[reply][1].extension[recorder].valueReference.display = "山田 一郎"
* extension[reply][1].extension[document].valueReference = Reference(DocumentReference/example-patient-document)
* extension[reply][1].extension[document].valueReference.display = "診断書.docx"

Instance: example-referral-outbound
InstanceOf: FC_ReferralOutbound
Usage: #example
Title: "紹介の例(逆紹介、返書待ち)"
Description: "紹介の例(逆紹介、返書待ち)"
* status = #active
* intent = #order
* category[orderType] = $order-type#referral "紹介"
* category[direction] = ReferralDirectionCS#outbound "紹介"
* category[kind] = ReferralKindCS#counter-referral "逆紹介"
* subject = Reference(Patient/example-patient)
* authoredOn = "2026-04-25T00:00:00+09:00"
* occurrenceDateTime = "2026-05-07T00:00:00+09:00"
* requester = Reference(Practitioner/example-practitioner)
* requester.display = "山田 一郎"
* performer = Reference(Organization/example-partner-organization)
* performer.display = "さくら内科クリニック"
* reasonCode.text = "症状安定 かかりつけ医で継続加療"
* extension[orderDepartment].valueReference = Reference(Organization/example-department)
* extension[orderDepartment].valueReference.display = "内科"
* extension[partnerPractitioner].valueString = "佐藤 花子"
