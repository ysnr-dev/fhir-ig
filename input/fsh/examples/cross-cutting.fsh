// 領域をまたぐ例: 定期検査・検診の延期、削除の来歴、チームあての通知の引受け、転科・転棟した入院。

Instance: example-health-maintenance-flag
InstanceOf: FC_HealthMaintenanceFlag
Usage: #example
Title: "定期検査・検診の延期の例"
Description: "施設の規則「糖尿病の HbA1c 未検査」を期限つきで延期した Flag。"
* status = #active
* category = http://fhir-client.local/CodeSystem/flag-category#health-maintenance "定期検査・検診"
* code = http://fhir-client.local/CodeSystem/advisory-rule#diabetes-hba1c-due "糖尿病の HbA1c 未検査"
* code.text = "他院で測定予定"
* subject = Reference(Patient/example-patient)
* period.start = "2026-04-03"
* period.end = "2026-10-02"
* author = Reference(Practitioner/example-practitioner)

Instance: example-delete-provenance
InstanceOf: FC_DeleteProvenance
Usage: #example
Title: "削除の来歴の例"
Description: "診療記録を理由を添えて消したときに、backend の中継が削除の transaction に足す来歴。"
* target = Reference(Composition/example-clinical-note)
* recorded = "2026-04-05T10:15:00.000+09:00"
* activity = $v3-DataOperation#DELETE
* agent.type = $provenance-participant-type#enterer
* agent.who = Reference(Practitioner/example-practitioner) "山田 一郎"
* reason.text = "別の患者のカルテに記載したため"

Instance: example-team-request-task-claimed
InstanceOf: FC_TeamRequestTask
Usage: #example
Title: "チーム依頼 進捗 Task の例(メンバーが引受け済み)"
Description: "チームあての通知をメンバーが引き受けた依頼済の Task。owner = 引き受けた職員、元の宛先のチームは notification-team 拡張。"
* extension[team].valueReference = Reference(CareTeam/example-care-team) "NST"
* status = #requested
* intent = #filler-order
* priority = #routine
* code = $task-code#team-request "チーム依頼"
* code.text = "チーム依頼"
* focus = Reference(ServiceRequest/example-team-request-order)
* for = Reference(Patient/example-patient)
* requester = Reference(Practitioner/example-practitioner)
* owner = Reference(Practitioner/example-nurse) "看護 花子"
* authoredOn = "2026-04-02T09:00:00+09:00"
* lastModified = "2026-04-02T10:30:00+09:00"
* description = "食事摂取量低下、Alb 2.8。栄養評価と介入をお願いします"
* input[desiredDate].type.text = "希望日"
* input[desiredDate].valueDate = "2026-04-02"

Instance: example-department-surgery
InstanceOf: FC_Department
Usage: #example
Title: "診療科の例(外科)"
Description: "診療科の例(外科)"
* identifier[departmentCode].system = $ssmix2-department
* identifier[departmentCode].value = "10"
* active = true
* type = $organization-type#dept "部門・診療科"
* name = "外科"
* partOf = Reference(Organization/example-organization)

Instance: example-bed-2
InstanceOf: FC_Bed
Usage: #example
Title: "ベッドの例(2 番)"
Description: "ベッドの例(2 番)"
* status = #active
* name = "2"
* mode = #instance
* physicalType = $location-physical-type#bd
* partOf = Reference(Location/example-room)

Instance: example-transferred-encounter
InstanceOf: FC_InpatientEncounter
Usage: #example
Title: "入院の例(転科・転棟の実施後、帰院済みの外泊あり)"
Description: "内科から外科へ転科してベッドを移した入院。移動先の location に移る前の診療科(encounter-location-prior-department)を持つ。外泊は帰院実施済み(returned = true)。"
* extension[leave].extension[id].valueString = "6f1c2a4e-8b3d-4e5f-9a7b-1c2d3e4f5a6b"
* extension[leave].extension[start].valueDateTime = "2026-04-04T10:00:00+09:00"
* extension[leave].extension[end].valueDateTime = "2026-04-05T16:30:00+09:00"
* extension[leave].extension[reason].valueString = "家族行事のため"
* extension[leave].extension[returned].valueBoolean = true
* status = #in-progress
* class = $v3-ActCode#IMP "inpatient encounter"
* subject = Reference(Patient/example-patient)
* subject.display = "テスト 太郎"
* period.start = "2026-04-01T10:00:00+09:00"
* location[0].extension[priorDepartment].valueReference = Reference(Organization/example-department) "内科"
* location[0].location = Reference(Location/example-bed-2) "301号室 ベッド2"
* location[0].status = #active
* location[0].period.start = "2026-04-07"
* location[1].location = Reference(Location/example-bed) "301号室 ベッド1"
* location[1].status = #completed
* location[1].period.end = "2026-04-07"
* serviceProvider = Reference(Organization/example-department-surgery) "外科"
* participant[0].type = $v3-ParticipationType#ATND "attender"
* participant[0].individual = Reference(Practitioner/example-practitioner)
