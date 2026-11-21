// 病理・細菌検査の容器の台帳、進捗、病理レポートの台帳(検査結果確認・患者説明)の例。

// ---- 病理: 容器の台帳 ----

Instance: example-patho-container-specimen
InstanceOf: FC_PathoContainerSpecimen
Usage: #example
Title: "病理検体の容器の例(受付済み)"
Description: "検体ラベルの発行で作られ、病理受付で到着を記録した容器。"
* identifier.system = "http://fhir-client.local/IdSystem/patho-container"
* identifier.value = "example-patho-order-item:1"
* accessionIdentifier.system = "http://fhir-client.local/IdSystem/lab-label-number"
* accessionIdentifier.value = "00000000116"
* status = #available
* subject = Reference(Patient/example-patient)
* request[0] = Reference(ServiceRequest/example-patho-order-header)
* request[1] = Reference(ServiceRequest/example-patho-order-item)
* receivedTime = "2026-04-10T13:00:00+09:00"

// ---- 病理: 細胞診の追加報告 ----

Instance: example-patho-cyto-order-header
InstanceOf: FC_PathoOrderHeader
Usage: #example
Title: "病理検査オーダー ヘッダの例(細胞診)"
Description: "細胞診のオーダー。"
* status = #active
* intent = #order
* priority = #routine
* category[orderType] = $order-type#pathology "病理検査"
* category[setting] = $v3-ActCode#IMP "inpatient encounter"
* code = http://fhir-client.local/CodeSystem/jahis-patho-exam-category#N004 "細胞診"
* code.text = "細胞診"
* identifier[0].system = "http://fhir-client.local/IdSystem/patho-accession-number"
* identifier[0].value = "2"
* subject = Reference(Patient/example-patient)
* requester = Reference(Practitioner/example-practitioner) "山田 一郎"
* authoredOn = "2026-04-08T09:00:00+09:00"
* occurrenceDateTime = "2026-04-08T10:00:00+09:00"
* extension[orderDepartment].valueReference = Reference(Organization/example-department)

Instance: example-patho-cyto-result-specimen
InstanceOf: FC_PathoResultSpecimen
Usage: #example
Title: "病理レポートの検体の例(細胞診)"
Description: "細胞診レポートの検体。"
* status = #available
* subject = Reference(Patient/example-patient)
* type = http://fhir-client.local/CodeSystem/jahis-patho-specimen-type#101 "細胞診材料"
* type.text = "細胞診材料"
* collection.collectedDateTime = "2026-04-08"
* collection.bodySite = http://fhir-client.local/CodeSystem/jahis-patho-organ#C16 "胃"
* collection.bodySite.text = "胃"

Instance: example-patho-cyto-diagnosis-observation
InstanceOf: FC_PathoFindingObservation
Usage: #example
Title: "病理レポートのセクション(細胞診の診断)の例"
Description: "細胞診の診断。判定は valueCodeableConcept、推定病変は component。追加報告のレポートなので status = amended。"
* status = #amended
* category = $obs-category#laboratory "Laboratory"
* code = $loinc#22637-3 "診断"
* code.text = "診断"
* subject = Reference(Patient/example-patient)
* effectiveDateTime = "2026-04-12"
* valueCodeableConcept = http://fhir-client.local/CodeSystem/patho-cyto-judgement#malignant "悪性"
* valueCodeableConcept.text = "悪性"
* component[0].code = http://fhir-client.local/CodeSystem/patho-result-item#estimated-lesion "推定病変"
* component[0].code.text = "推定病変"
* component[0].valueString = "腺癌"
* specimen = Reference(Specimen/example-patho-cyto-result-specimen) "胃（細胞診材料）"

Instance: example-patho-cyto-diagnostic-report
InstanceOf: FC_PathoDiagnosticReport
Usage: #example
Title: "病理診断レポートの例(細胞診の追加報告)"
Description: "確定後に追加報告(appended)で直した細胞診レポート。診断医 2 名、重要度 = 悪性、フォロー推奨あり。"
* status = #appended
* category[kind] = $v2-0074#CP "Cytopathology"
* category[setting] = $v3-ActCode#IMP "inpatient encounter"
* code = $loinc#11526-1 "Pathology study"
* code.text = "病理診断レポート"
* subject = Reference(Patient/example-patient)
* effectiveDateTime = "2026-04-12"
* basedOn = Reference(ServiceRequest/example-patho-cyto-order-header)
* specimen = Reference(Specimen/example-patho-cyto-result-specimen) "胃（細胞診材料）"
* result = Reference(Observation/example-patho-cyto-diagnosis-observation) "診断"
* resultsInterpreter[0] = Reference(Practitioner/example-practitioner) "山田 一郎"
* resultsInterpreter[1] = Reference(Practitioner/example-resident) "研修 太郎"
* extension[orderDepartment].valueReference = Reference(Organization/example-department) "内科"
* extension[importance].valueCoding = http://fhir-client.local/CodeSystem/patho-report-importance#malignant "悪性"
* extension[followUp].extension[recommendation].valueString = "3 か月後に上部内視鏡で再生検"
* extension[followUp].extension[due].valueDate = "2026-07-12"

Instance: example-patho-result-review-task
InstanceOf: FC_ResultReviewTask
Usage: #example
Title: "検査結果確認 通知の例(病理、重要度あり)"
Description: "重要度(悪性)のある病理の追加報告。priority = stat、input の印に重要度と報告区分が並ぶ。"
* status = #requested
* intent = #filler-order
* priority = #stat
* code = $task-code#result-review "検査結果確認"
* code.text = "検査結果確認"
* focus = Reference(DiagnosticReport/example-patho-cyto-diagnostic-report)
* basedOn = Reference(ServiceRequest/example-patho-cyto-order-header)
* for = Reference(Patient/example-patient)
* owner = Reference(Practitioner/example-practitioner) "山田 一郎"
* authoredOn = "2026-04-12T15:00:00+09:00"
* lastModified = "2026-04-13T11:00:00+09:00"
* description = "病理検査 2026-04-12 悪性 追加報告 胃（細胞診材料）"
* input[kind].type.text = "種別"
* input[kind].valueString = "patho"
* input[targetDate].type.text = "対象日"
* input[targetDate].valueDate = "2026-04-12"
* input[content].type.text = "内容"
* input[content].valueString = "胃（細胞診材料）"
* input[flag][0].type.text = "印"
* input[flag][0].valueString = "悪性"
* input[flag][1].type.text = "印"
* input[flag][1].valueString = "追加報告"

Instance: example-patho-result-explanation-task
InstanceOf: FC_ResultExplanationTask
Usage: #example
Title: "患者説明 Task の例(説明済み)"
Description: "病理の追加報告を患者に説明し、記録した。重要度があるので priority = urgent。"
* status = #completed
* intent = #filler-order
* priority = #urgent
* code = $task-code#result-explanation "患者説明"
* code.text = "患者説明"
* focus = Reference(DiagnosticReport/example-patho-cyto-diagnostic-report)
* basedOn = Reference(ServiceRequest/example-patho-cyto-order-header)
* for = Reference(Patient/example-patient)
* owner = Reference(Practitioner/example-practitioner) "山田 一郎"
* authoredOn = "2026-04-12T15:00:00+09:00"
* lastModified = "2026-04-14T10:00:00+09:00"
* description = "病理検査 2026-04-12 悪性 追加報告 胃（細胞診材料）"
* executionPeriod.start = "2026-04-12T15:00:00+09:00"
* executionPeriod.end = "2026-04-14T10:00:00+09:00"
* note.authorReference = Reference(Practitioner/example-practitioner) "山田 一郎"
* note.time = "2026-04-14T10:00:00+09:00"
* note.text = "患者への説明を記録しました。"
* input[kind].type.text = "種別"
* input[kind].valueString = "patho"
* input[targetDate].type.text = "対象日"
* input[targetDate].valueDate = "2026-04-12"
* input[content].type.text = "内容"
* input[content].valueString = "胃（細胞診材料）"
* input[importance].type.text = "重要度"
* input[importance].valueString = "悪性"
* input[reportStatus].type.text = "報告区分"
* input[reportStatus].valueString = "追加報告"
* output[resolution].type.text = "対応"
* output[resolution].valueCodeableConcept = ResultExplanationResolutionCS#explained "説明済"
* output[resolution].valueCodeableConcept.text = "説明済"
* output[explainedOn].type.text = "説明日"
* output[explainedOn].valueDate = "2026-04-14"

// ---- 細菌検査: 容器の台帳と進捗 ----

Instance: example-micro-container-specimen
InstanceOf: FC_MicroContainerSpecimen
Usage: #example
Title: "細菌検査の容器の例(到着済み)"
Description: "検体の容器(identifier = 検体グループ明細の id)。検体ラベルの発行で作られ、検体到着確認で到着を記録した。"
* identifier.system = "http://fhir-client.local/IdSystem/micro-container"
* identifier.value = "example-micro-order-specimen-group"
* accessionIdentifier.system = "http://fhir-client.local/IdSystem/lab-label-number"
* accessionIdentifier.value = "00000000147"
* status = #available
* subject = Reference(Patient/example-patient)
* request[0] = Reference(ServiceRequest/example-micro-order-header)
* request[1] = Reference(ServiceRequest/example-micro-order-specimen-group)
* type = http://fhir-client.local/CodeSystem/janis-specimen-type#SPT "喀痰"
* type.text = "喀痰"
* receivedTime = "2026-04-01T10:40:00+09:00"
* extension[arrivalRecorder].valueReference = Reference(Practitioner/example-practitioner) "山田 一郎"

Instance: example-micro-exam-task
InstanceOf: FC_MicroExamTask
Usage: #example
Title: "細菌検査 進捗 Task の例"
Description: "容器がすべて届いて受付済になった細菌検査。"
* status = #accepted
* intent = #filler-order
* priority = #routine
* code = $task-code#micro-exam "細菌検査"
* code.text = "細菌検査"
* focus = Reference(ServiceRequest/example-micro-order-header)
* for = Reference(Patient/example-patient)
* requester = Reference(Practitioner/example-practitioner)
* authoredOn = "2026-04-01T10:40:00+09:00"
* lastModified = "2026-04-01T10:40:00+09:00"
* executionPeriod.start = "2026-04-01T10:40:00+09:00"
