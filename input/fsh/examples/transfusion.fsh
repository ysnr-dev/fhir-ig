// 輸血の出庫・自己血・実施の子リソース・輸血に関わる患者の属性の例。
// オーダー ヘッダ・製剤明細は order-surgery-others.fsh、実施記録・投与・副作用は procedure.fsh、Task は task.fsh。

Instance: example-transfusion-dispense-procedure
InstanceOf: FC_TransfusionDispenseProcedure
Usage: #example
Title: "輸血 出庫記録の例"
Description: "輸血 出庫記録の例"
* status = #completed
* category = http://fhir-client.local/CodeSystem/procedure-category#transfusion-dispense "輸血出庫"
* code.text = "輸血出庫"
* subject = Reference(Patient/example-patient)
* basedOn = Reference(ServiceRequest/example-transfusion-order-header)
* performedDateTime = "2026-04-08T14:30:00+09:00"
* performer.actor = Reference(Practitioner/example-practitioner) "山田 一郎"

Instance: example-transfusion-dispense
InstanceOf: FC_TransfusionDispense
Usage: #example
Title: "輸血 出庫したバッグの例"
Description: "輸血 出庫したバッグの例(不規則抗体のある患者に抗原陰性を確認して出したバッグ)"
* status = #completed
* medicationCodeableConcept = http://fhir-client.local/CodeSystem/transfusion-product#E0382V00 "赤血球液-LR「日赤」2単位"
* medicationCodeableConcept.text = "赤血球液-LR「日赤」2単位"
* subject = Reference(Patient/example-patient)
* partOf = Reference(Procedure/example-transfusion-dispense-procedure)
* whenHandedOver = "2026-04-08T14:30:00+09:00"
* identifier.system = "http://fhir-client.local/IdSystem/blood-product-number"
* identifier.value = "A999926123456"
* quantity.value = 2
* quantity.unit = "単位"
* supportingInformation = Reference(ServiceRequest/example-transfusion-order-item)
* performer[0].function = http://fhir-client.local/CodeSystem/transfusion-dispense-performer#dispenser "出庫者"
* performer[0].actor = Reference(Practitioner/example-practitioner) "山田 一郎"
* performer[1].function = http://fhir-client.local/CodeSystem/transfusion-dispense-performer#crossmatch "適合試験者"
* performer[1].actor.display = "検査 花子"
* extension[abo].valueCodeableConcept = http://fhir-client.local/CodeSystem/transfusion-abo#A "A"
* extension[abo].valueCodeableConcept.text = "A型"
* extension[rhd].valueCodeableConcept = http://fhir-client.local/CodeSystem/transfusion-rhd#positive "＋"
* extension[rhd].valueCodeableConcept.text = "RhD＋"
* extension[expiry].valueDate = "2026-04-20"
* extension[irradiated].valueBoolean = true
* extension[antigenNegative].valueCodeableConcept = http://fhir-client.local/CodeSystem/red-cell-antigen#E "E"
* extension[antigenNegative].valueCodeableConcept.text = "E(-)"
* extension[crossmatch].valueCodeableConcept = http://fhir-client.local/CodeSystem/transfusion-crossmatch#compatible "適合"
* extension[crossmatch].valueCodeableConcept.text = "適合"

Instance: example-transfusion-administration-returned
InstanceOf: FC_TransfusionMedicationAdministration
Usage: #example
Title: "輸血 入れなかったバッグの例"
Description: "輸血 入れなかったバッグの例(返却)"
* status = #not-done
* statusReason = http://fhir-client.local/CodeSystem/transfusion-bag-outcome#returned "返却"
* statusReason.text = "返却"
* subject = Reference(Patient/example-patient)
* partOf = Reference(Procedure/example-transfusion-procedure)
* medicationCodeableConcept = http://fhir-client.local/CodeSystem/transfusion-product#E0382V00 "赤血球液-LR「日赤」2単位"
* medicationCodeableConcept.text = "赤血球液-LR「日赤」2単位"
* effectivePeriod.start = "2026-04-08T15:00:00+09:00"
* effectivePeriod.end = "2026-04-08T17:00:00+09:00"
* extension[transfusionLotNumber].valueString = "A999926123457"
* extension[abo].valueCodeableConcept = http://fhir-client.local/CodeSystem/transfusion-abo#A "A"
* extension[abo].valueCodeableConcept.text = "A型"
* extension[rhd].valueCodeableConcept = http://fhir-client.local/CodeSystem/transfusion-rhd#positive "＋"
* extension[rhd].valueCodeableConcept.text = "RhD＋"

Instance: example-transfusion-reaction-observation-delayed
InstanceOf: FC_TransfusionReactionObservation
Usage: #example
Title: "輸血副作用の例(遅発性)"
Description: "輸血副作用の例(実施後に追記した遅発性の副作用)"
* status = #final
* category = $order-type#transfusion "輸血"
* code = http://fhir-client.local/CodeSystem/transfusion-observation#reaction "輸血副作用"
* code.text = "輸血副作用"
* subject = Reference(Patient/example-patient)
* partOf = Reference(Procedure/example-transfusion-procedure)
* effectiveDateTime = "2026-04-10T09:00:00+09:00"
* valueCodeableConcept = http://fhir-client.local/CodeSystem/transfusion-reaction#present "あり"
* valueCodeableConcept.text = "あり"
* component[0].code = http://fhir-client.local/CodeSystem/transfusion-reaction-symptom#fever "発熱"
* component[0].valueBoolean = true
* component[1].code = http://fhir-client.local/CodeSystem/transfusion-reaction-symptom#hemoglobinuria "赤褐色尿(血色素尿)"
* component[1].valueBoolean = true
* note.text = "遅発性溶血の疑い"
* extension[timing].valueCode = #delayed

Instance: example-transfusion-vital-observation
InstanceOf: FC_VitalObservation
Usage: #example
Title: "輸血の観察(投与前の脈拍)の例"
Description: "輸血の実施入力で記録したバイタルの例"
* status = #final
* identifier.system = "http://fhir-client.local/vital-entry"
* identifier.value = "3fd2358f-428f-4641-be3f-d1ffbe3cbb36"
* category = $obs-category#vital-signs
* code = $loinc#8867-4 "Heart rate"
* subject = Reference(Patient/example-patient)
* effectiveDateTime = "2026-04-08T15:00:00+09:00"
* valueQuantity = 72 '/min' "/分"
* performer = Reference(Practitioner/example-practitioner) "山田 一郎"
* partOf = Reference(Procedure/example-transfusion-procedure)
* extension[transfusionPoint].valueCode = #before

Instance: example-autologous-order-header
InstanceOf: FC_TransfusionOrderHeader
Usage: #example
Title: "輸血オーダー ヘッダの例(自己血)"
Description: "自己血の製剤を含む輸血オーダー ヘッダの例"
* status = #active
* intent = #order
* priority = #routine
* category[orderType] = $order-type#transfusion "輸血"
* category[setting] = $v3-ActCode#IMP "inpatient encounter"
* code = http://fhir-client.local/CodeSystem/transfusion-test-type#crossmatch "交差適合試験"
* code.text = "交差適合試験"
* subject = Reference(Patient/example-patient)
* requester = Reference(Practitioner/example-practitioner)
* authoredOn = "2026-04-01T10:00:00+09:00"
* occurrenceDateTime = "2026-05-07T09:00:00+09:00"
* locationReference = Reference(Location/example-ward) "東3階病棟"
* extension[orderDepartment].valueReference = Reference(Organization/example-department)
* extension[orderWard].valueReference = Reference(Location/example-ward)
* extension[abo].valueCodeableConcept = http://fhir-client.local/CodeSystem/transfusion-abo#A "A"
* extension[abo].valueCodeableConcept.text = "A型"
* extension[rhd].valueCodeableConcept = http://fhir-client.local/CodeSystem/transfusion-rhd#positive "＋"
* extension[rhd].valueCodeableConcept.text = "RhD＋"
* extension[consent].valueBoolean = true

Instance: example-autologous-order-item
InstanceOf: FC_TransfusionOrderItem
Usage: #example
Title: "輸血オーダー 製剤明細の例(自己血)"
Description: "輸血オーダー 製剤明細の例(自己血)"
* status = #active
* intent = #order
* identifier.system = "http://fhir-client.local/IdSystem/transfusion-order-item-number"
* identifier.value = "1"
* basedOn = Reference(ServiceRequest/example-autologous-order-header)
* subject = Reference(Patient/example-patient)
* authoredOn = "2026-04-01T10:00:00+09:00"
* occurrenceDateTime = "2026-05-07T09:00:00+09:00"
* code = http://fhir-client.local/CodeSystem/transfusion-product#AUTO0001 "自己血(貯血式)"
* code.text = "自己血(貯血式)"
* quantityQuantity.value = 800
* quantityQuantity.unit = "mL"
* extension[abo].valueCodeableConcept = http://fhir-client.local/CodeSystem/transfusion-abo#A "A"
* extension[abo].valueCodeableConcept.text = "A型"
* extension[rhd].valueCodeableConcept = http://fhir-client.local/CodeSystem/transfusion-rhd#positive "＋"
* extension[rhd].valueCodeableConcept.text = "RhD＋"

Instance: example-autologous-collection-appointment
InstanceOf: FC_AutologousCollectionAppointment
Usage: #example
Title: "自己血の採血予定の例(採血済)"
Description: "自己血の採血予定の例(採血済)"
* status = #fulfilled
* appointmentType = $v2-0276#ROUTINE "通常"
* serviceType = http://fhir-client.local/CodeSystem/schedule-service-type#autologous "自己血採血"
* serviceType.text = "自己血採血"
* start = "2026-04-27T10:00:00+09:00"
* end = "2026-04-27T10:30:00+09:00"
* minutesDuration = 30
* participant[0].actor = Reference(Patient/example-patient)
* participant[0].required = #required
* participant[0].status = #accepted
* basedOn = Reference(ServiceRequest/example-autologous-order-header)
* extension[plannedVolume].valueQuantity.value = 400
* extension[plannedVolume].valueQuantity.unit = "mL"

Instance: example-autologous-collection-procedure
InstanceOf: FC_AutologousCollectionProcedure
Usage: #example
Title: "自己血 採血記録の例"
Description: "自己血 採血記録の例(採血予定に沿った採血)"
* status = #completed
* category = http://fhir-client.local/CodeSystem/procedure-category#autologous-collection "自己血採血"
* code.text = "自己血採血"
* subject = Reference(Patient/example-patient)
* basedOn = Reference(ServiceRequest/example-autologous-order-header)
* performedDateTime = "2026-04-27T10:05:00+09:00"
* performer.actor = Reference(Practitioner/example-practitioner) "山田 一郎"
* extension[appointment].valueReference = Reference(Appointment/example-autologous-collection-appointment)

Instance: example-autologous-unit-dispense
InstanceOf: FC_AutologousUnitDispense
Usage: #example
Title: "自己血 採血した血の例"
Description: "自己血 採血した血の例(保管中)"
* status = #preparation
* medicationCodeableConcept = http://fhir-client.local/CodeSystem/transfusion-product#AUTO0001 "自己血(貯血式)"
* medicationCodeableConcept.text = "自己血(貯血式)"
* subject = Reference(Patient/example-patient)
* partOf = Reference(Procedure/example-autologous-collection-procedure)
* identifier.system = "http://fhir-client.local/IdSystem/blood-product-number"
* identifier.value = "A-2-20260427-1"
* whenPrepared = "2026-04-27T10:05:00+09:00"
* quantity.value = 400
* quantity.unit = "mL"
* extension[abo].valueCodeableConcept = http://fhir-client.local/CodeSystem/transfusion-abo#A "A"
* extension[abo].valueCodeableConcept.text = "A型"
* extension[rhd].valueCodeableConcept = http://fhir-client.local/CodeSystem/transfusion-rhd#positive "＋"
* extension[rhd].valueCodeableConcept.text = "RhD＋"
* extension[expiry].valueDate = "2026-06-01"

Instance: example-transfusion-irregular-antibody-observation
InstanceOf: FC_IrregularAntibodyObservation
Usage: #example
Title: "不規則抗体の特異性の例"
Description: "不規則抗体の特異性の例"
* status = #final
* category = $obs-category#exam
* code = http://fhir-client.local/CodeSystem/transfusion-profile#irregular-antibody "不規則抗体の特異性"
* code.text = "不規則抗体の特異性"
* subject = Reference(Patient/example-patient)
* effectiveDateTime = "2026-04-01"
* valueCodeableConcept.text = "抗E"
* component[0].code = http://fhir-client.local/CodeSystem/red-cell-antigen#E "E"
* component[0].valueBoolean = true

Instance: example-transfusion-transplant-blood-type-observation
InstanceOf: FC_TransplantBloodTypeObservation
Usage: #example
Title: "造血幹細胞移植後の血液型の例"
Description: "造血幹細胞移植後の血液型の例(A 型の患者に O 型ドナーから移植)"
* status = #final
* category = $obs-category#exam
* code = http://fhir-client.local/CodeSystem/transfusion-profile#transplant-blood-type "造血幹細胞移植後の血液型"
* code.text = "造血幹細胞移植後の血液型"
* subject = Reference(Patient/example-patient)
* effectiveDateTime = "2026-03-15"
* valueCodeableConcept.text = "赤血球 O型 RhD＋ / 血漿・血小板 AB型 RhD＋"
* component[0].code = http://fhir-client.local/CodeSystem/transplant-blood-type-component#donor-abo "ドナー ABO"
* component[0].valueCodeableConcept = http://fhir-client.local/CodeSystem/transfusion-abo#O "O"
* component[1].code = http://fhir-client.local/CodeSystem/transplant-blood-type-component#donor-rhd "ドナー RhD"
* component[1].valueCodeableConcept = http://fhir-client.local/CodeSystem/transfusion-rhd#positive "＋"
* component[2].code = http://fhir-client.local/CodeSystem/transplant-blood-type-component#rbc-abo "赤血球製剤 ABO"
* component[2].valueCodeableConcept = http://fhir-client.local/CodeSystem/transfusion-abo#O "O"
* component[3].code = http://fhir-client.local/CodeSystem/transplant-blood-type-component#rbc-rhd "赤血球製剤 RhD"
* component[3].valueCodeableConcept = http://fhir-client.local/CodeSystem/transfusion-rhd#positive "＋"
* component[4].code = http://fhir-client.local/CodeSystem/transplant-blood-type-component#plasma-abo "血漿・血小板製剤 ABO"
* component[4].valueCodeableConcept = http://fhir-client.local/CodeSystem/transfusion-abo#AB "AB"
* component[5].code = http://fhir-client.local/CodeSystem/transplant-blood-type-component#plasma-rhd "血漿・血小板製剤 RhD"
* component[5].valueCodeableConcept = http://fhir-client.local/CodeSystem/transfusion-rhd#positive "＋"
