// 手術・リハビリ・他科依頼・看護指示・食事・輸血・栄養指導のオーダーの例。

Instance: example-surgery-room
InstanceOf: FC_Room
Usage: #example
Title: "手術室の例"
Description: "手術室の例"
* status = #active
* name = "手術室 1"
* mode = #instance
* type = $v3-RoleCode#SU "手術室"
* physicalType = $location-physical-type#ro
* managingOrganization = Reference(Organization/example-organization)
* extension[displayOrder].valueInteger = 1

Instance: example-surgery-order-header
InstanceOf: FC_SurgeryOrderHeader
Usage: #example
Title: "手術オーダー ヘッダの例"
Description: "手術オーダー ヘッダの例"
* status = #active
* intent = #order
* priority = #routine
* category[orderType] = $order-type#surgery "手術"
* category[setting] = $prescription-setting#inpatient "入院"
* subject = Reference(Patient/example-patient)
* requester = Reference(Practitioner/example-practitioner)
* authoredOn = "2026-04-01T15:00:00+09:00"
* occurrenceDateTime = "2026-04-08T09:00:00+09:00"
* extension[orderDepartment].valueReference = Reference(Organization/example-department)
* extension[orderWard].valueReference = Reference(Location/example-ward)
* extension[duration].valueQuantity.value = 120
* extension[duration].valueQuantity.unit = "分"
* extension[room].valueReference = Reference(Location/example-surgery-room)
* extension[department].valueReference = Reference(Organization/example-department)
* extension[position].valueCoding = http://fhir-client.local/CodeSystem/surgery-position#supine "仰臥位"
* extension[estimatedBloodLoss].valueQuantity.value = 100
* extension[estimatedBloodLoss].valueQuantity.unit = "mL"
* extension[staff][0].extension[role].valueCoding = http://fhir-client.local/CodeSystem/surgery-staff-role#surgeon "執刀医"
* extension[staff][0].extension[member].valueReference = Reference(Practitioner/example-practitioner)
* extension[anesthesiaMethod][0].valueCoding = http://fhir-client.local/CodeSystem/surgery-anesthesia-method#general-inhalation "全身麻酔(吸入)"
* extension[anesthesiaManagement].valueCoding = http://fhir-client.local/CodeSystem/surgery-anesthesia-management#anesthesiologist "麻酔科管理"
* extension[bloodPreparation].extension[type].valueCoding = http://fhir-client.local/CodeSystem/surgery-blood-preparation#type-screen "T&S"
* extension[equipment][0].valueCoding = http://fhir-client.local/CodeSystem/surgery-equipment#stapler "自動縫合器"
* extension[specimenPlan][0].valueCoding = http://fhir-client.local/CodeSystem/surgery-specimen-plan#permanent "永久標本"
* extension[consent][0].valueCoding = http://fhir-client.local/CodeSystem/surgery-consent#surgery "手術同意書"
* extension[consent][1].valueCoding = http://fhir-client.local/CodeSystem/surgery-consent#anesthesia "麻酔同意書"
* extension[preopInstruction].valueString = "前日 21 時以降絶食"

Instance: example-surgery-order-item
InstanceOf: FC_SurgeryOrderItem
Usage: #example
Title: "手術オーダー 術式明細の例"
Description: "手術オーダー 術式明細の例"
* status = #active
* intent = #order
* identifier.system = "http://fhir-client.local/IdSystem/surgery-order-item-number"
* identifier.value = "1"
* basedOn = Reference(ServiceRequest/example-surgery-order-header)
* subject = Reference(Patient/example-patient)
* authoredOn = "2026-04-01T15:00:00+09:00"
* occurrenceDateTime = "2026-04-08T09:00:00+09:00"
* code.coding[item] = http://fhir-client.local/CodeSystem/surgery-order-item#150323510 "腹腔鏡下胃切除術（悪性腫瘍手術）"
* code.coding[procedureCode] = http://fhir-client.local/CodeSystem/surgery-procedure-code#150323510
* code.text = "腹腔鏡下胃切除術（悪性腫瘍手術）"
* reasonReference = Reference(Condition/example-condition)
* extension[approach].valueCoding = http://fhir-client.local/CodeSystem/surgery-approach#laparoscopic "腹腔鏡"

Instance: example-rehab-order
InstanceOf: FC_RehabOrder
Usage: #example
Title: "リハビリオーダーの例"
Description: "リハビリオーダーの例"
* status = #active
* intent = #order
* category[orderType] = $order-type#rehab "リハビリ"
* category[setting] = $prescription-setting#inpatient "入院"
* code = http://fhir-client.local/CodeSystem/rehab-disease-category#musculoskeletal "運動器リハビリテーション"
* orderDetail[0] = http://fhir-client.local/CodeSystem/rehab-therapy-type#pt "理学療法(PT)"
* orderDetail[1] = http://fhir-client.local/CodeSystem/rehab-therapy-type#ot "作業療法(OT)"
* quantityQuantity.value = 2
* quantityQuantity.unit = "単位"
* subject = Reference(Patient/example-patient)
* requester = Reference(Practitioner/example-practitioner)
* authoredOn = "2026-04-09T10:00:00+09:00"
* occurrenceDateTime = "2026-04-10"
* extension[orderDepartment].valueReference = Reference(Organization/example-department)
* extension[orderWard].valueReference = Reference(Location/example-ward)
* extension[orderEnd].valueDate = "2026-05-09"
* extension[onsetDate].valueDate = "2026-04-08"
* extension[targetDisease].valueString = "術後廃用"
* extension[frequencyPerWeek].valueInteger = 5

Instance: example-consult-order
InstanceOf: FC_ConsultOrder
Usage: #example
Title: "他科依頼の例"
Description: "他科依頼の例"
* status = #active
* intent = #order
* priority = #routine
* category[orderType] = $order-type#consult "他科依頼"
* category[setting] = $prescription-setting#inpatient "入院"
* code = http://fhir-client.local/CodeSystem/consult-request-type#consult "診察依頼"
* subject = Reference(Patient/example-patient)
* requester = Reference(Practitioner/example-practitioner)
* performer[department] = Reference(Organization/example-department)
* authoredOn = "2026-04-02T09:00:00+09:00"
* occurrenceDateTime = "2026-04-03"
* reasonCode.text = "血糖コントロールについてご高診ください"
* extension[orderDepartment].valueReference = Reference(Organization/example-department)

Instance: example-nursing-order
InstanceOf: FC_NursingOrder
Usage: #example
Title: "看護指示の例(観察)"
Description: "看護指示の例(観察)"
* status = #active
* intent = #order
* category[orderType] = $order-type#nursing "看護指示"
* category[setting] = $prescription-setting#inpatient "入院"
* code.coding[nursingObservation] = $medis-nursing-observation#31000525 "努力呼吸"
* code.text = "努力呼吸"
* subject = Reference(Patient/example-patient)
* encounter = Reference(Encounter/example-encounter)
* requester = Reference(Practitioner/example-practitioner)
* requisition.system = "http://fhir-client.local/Identifier/nursing-order-requisition"
* requisition.value = "3f0d2f2e-8b7f-4b6e-9a1c-2d3e4f5a6b7c"
* authoredOn = "2026-04-01T11:00:00+09:00"
* occurrenceDateTime = "2026-04-01"
* orderDetail.text = "努力呼吸があれば報告"
* extension[orderEnd].valueDate = "2026-04-10"
* extension[schedule].valueTiming.repeat.frequency = 3
* extension[schedule].valueTiming.repeat.period = 1
* extension[schedule].valueTiming.repeat.periodUnit = #d
* extension[schedule].valueTiming.repeat.timeOfDay[0] = "09:00:00"
* extension[schedule].valueTiming.repeat.timeOfDay[1] = "14:00:00"
* extension[schedule].valueTiming.repeat.timeOfDay[2] = "20:00:00"

Instance: example-nursing-action-order
InstanceOf: FC_NursingOrder
Usage: #example
Title: "看護指示の例(行為)"
Description: "看護指示の例(行為)"
* status = #active
* intent = #order
* category[orderType] = $order-type#nursing "看護指示"
* category[setting] = $prescription-setting#inpatient "入院"
* code.coding[nursingAction] = $medis-nursing-action#A001B001C008D005 "日常生活ケア・清潔ケア・清拭・全身"
* code.coding[nursingActionNumber] = $medis-nursing-action-oid#11000026 "日常生活ケア・清潔ケア・清拭・全身"
* code.text = "全身清拭"
* subject = Reference(Patient/example-patient)
* encounter = Reference(Encounter/example-encounter)
* requester = Reference(Practitioner/example-practitioner)
* requisition.system = "http://fhir-client.local/Identifier/nursing-order-requisition"
* requisition.value = "3f0d2f2e-8b7f-4b6e-9a1c-2d3e4f5a6b7c"
* authoredOn = "2026-04-01T11:00:00+09:00"
* occurrenceDateTime = "2026-04-01"
* extension[schedule].valueTiming.repeat.timeOfDay[0] = "10:00:00"

Instance: example-nursing-plan-order
InstanceOf: FC_NursingOrder
Usage: #example
Title: "看護指示の例(看護計画から展開)"
Description: "看護指示の例(看護計画の行から展開。reasonReference = 看護問題)"
* status = #active
* intent = #order
* category[orderType] = $order-type#nursing "看護指示"
* category[setting] = $prescription-setting#inpatient "入院"
* code.coding[nursingAction] = $medis-nursing-action#A001B006C051D031 "低床ベッドへ交換"
* code.coding[nursingActionNumber] = $medis-nursing-action-oid#12000956 "低床ベッドへ交換"
* code.text = "低床ベッドへ交換する"
* subject = Reference(Patient/example-patient)
* encounter = Reference(Encounter/example-encounter)
* requester = Reference(Practitioner/example-nurse)
* reasonReference = Reference(Condition/example-nursing-problem)
* reasonReference.display = "転倒転落の危険がある状態"
* requisition.system = "http://fhir-client.local/Identifier/nursing-order-requisition"
* requisition.value = "5b6c7d8e-9f01-4a23-8b45-c6d7e8f90a1b"
* authoredOn = "2026-04-02T10:10:00+09:00"
* occurrenceDateTime = "2026-04-02"
* extension[planActivity].extension[plan].valueReference = Reference(CarePlan/example-nursing-care-plan)
* extension[planActivity].extension[activity].valueString = "7a2d3b4c-5e6f-4071-8b82-ac1d2e3f4051"

Instance: example-meal-order
InstanceOf: FC_MealOrder
Usage: #example
Title: "食事オーダーの例"
Description: "食事オーダーの例"
* status = #active
* intent = #order
* category[orderType] = $order-type#meal "食事"
* category[setting] = $prescription-setting#inpatient "入院"
* code = http://fhir-client.local/CodeSystem/meal-type#DM1600 "糖尿病食 1600kcal"
* orderDetail[staple][0] = http://fhir-client.local/CodeSystem/meal-staple-food#RICE "米飯"
* orderDetail[staple][0].extension[timing].valueCode = #breakfast
* orderDetail[sideDishForm][0] = http://fhir-client.local/CodeSystem/meal-side-dish-form#NORMAL "常菜"
* subject = Reference(Patient/example-patient)
* encounter = Reference(Encounter/example-encounter)
* requester = Reference(Practitioner/example-practitioner)
* authoredOn = "2026-04-01T11:30:00+09:00"
* occurrenceDateTime = "2026-04-01T18:00:00+09:00"
* extension[orderDepartment].valueReference = Reference(Organization/example-department)
* extension[orderWard].valueReference = Reference(Location/example-ward)
* extension[saltLimit].valueQuantity = 6 'g' "g"
* extension[link].extension[kind].valueCode = #start

Instance: example-meal-order-pattern
InstanceOf: FC_MealOrder
Usage: #example
Title: "パターン食から展開した食事オーダーの例"
Description: "術後食上げ(5 段階)の 2 段階目。前の段階からの変更で、終了日時を持つ。"
* status = #active
* intent = #order
* category[orderType] = $order-type#meal "食事"
* category[setting] = $prescription-setting#inpatient "入院"
* code = http://fhir-client.local/CodeSystem/meal-type#A00125 "三分粥食800kcal"
* code.text = "三分粥食800kcal"
* orderDetail[staple][0] = http://fhir-client.local/CodeSystem/meal-staple-food#105AN "三分粥"
* orderDetail[staple][0].text = "三分粥"
* orderDetail[staple][0].extension[timing].valueCode = #breakfast
* orderDetail[staple][1] = http://fhir-client.local/CodeSystem/meal-staple-food#105AN "三分粥"
* orderDetail[staple][1].text = "三分粥"
* orderDetail[staple][1].extension[timing].valueCode = #lunch
* orderDetail[staple][2] = http://fhir-client.local/CodeSystem/meal-staple-food#105AN "三分粥"
* orderDetail[staple][2].text = "三分粥"
* orderDetail[staple][2].extension[timing].valueCode = #dinner
* subject = Reference(Patient/example-patient)
* encounter = Reference(Encounter/example-encounter)
* requester = Reference(Practitioner/example-practitioner)
* authoredOn = "2026-04-03T09:00:00+09:00"
* occurrenceDateTime = "2026-04-05T08:00:00+09:00"
* extension[orderDepartment].valueReference = Reference(Organization/example-department)
* extension[orderWard].valueReference = Reference(Location/example-ward)
* extension[orderEnd].valueDateTime = "2026-04-06T18:00:00+09:00"
* extension[link].extension[kind].valueCode = #change
* extension[pattern].extension[code].valueCode = #P00001
* extension[pattern].extension[name].valueString = "術後食上げ"
* extension[pattern].extension[step].valueInteger = 2
* extension[pattern].extension[count].valueInteger = 5
* supportingInfo = Reference(AllergyIntolerance/example-allergy-intolerance) "そば"

Instance: example-transfusion-order-header
InstanceOf: FC_TransfusionOrderHeader
Usage: #example
Title: "輸血オーダー ヘッダの例"
Description: "輸血オーダー ヘッダの例"
* status = #active
* intent = #order
* priority = #urgent
* category[orderType] = $order-type#transfusion "輸血"
* category[setting] = $prescription-setting#inpatient "入院"
* code = http://fhir-client.local/CodeSystem/transfusion-test-type#crossmatch "交差適合試験"
* code.text = "交差適合試験"
* subject = Reference(Patient/example-patient)
* requester = Reference(Practitioner/example-practitioner)
* authoredOn = "2026-04-08T12:00:00+09:00"
* occurrenceDateTime = "2026-04-08T15:00:00+09:00"
* reasonCode.text = "術前貧血"
* locationReference = Reference(Location/example-ward) "東3階病棟"
* extension[orderDepartment].valueReference = Reference(Organization/example-department)
* extension[orderWard].valueReference = Reference(Location/example-ward)
* extension[abo].valueCodeableConcept = http://fhir-client.local/CodeSystem/transfusion-abo#A "A"
* extension[abo].valueCodeableConcept.text = "A型"
* extension[rhd].valueCodeableConcept = http://fhir-client.local/CodeSystem/transfusion-rhd#positive "＋"
* extension[rhd].valueCodeableConcept.text = "RhD＋"
* extension[consent].valueBoolean = true

Instance: example-transfusion-order-item
InstanceOf: FC_TransfusionOrderItem
Usage: #example
Title: "輸血オーダー 製剤明細の例"
Description: "輸血オーダー 製剤明細の例"
* status = #active
* intent = #order
* identifier.system = "http://fhir-client.local/IdSystem/transfusion-order-item-number"
* identifier.value = "1"
* basedOn = Reference(ServiceRequest/example-transfusion-order-header)
* subject = Reference(Patient/example-patient)
* authoredOn = "2026-04-08T12:00:00+09:00"
* occurrenceDateTime = "2026-04-08T15:00:00+09:00"
* code = http://fhir-client.local/CodeSystem/transfusion-product#E0382V00 "赤血球液-LR「日赤」2単位"
* code.text = "赤血球液-LR「日赤」2単位"
* quantityQuantity.value = 2
* quantityQuantity.unit = "単位"
* extension[abo].valueCodeableConcept = http://fhir-client.local/CodeSystem/transfusion-abo#A "A"
* extension[abo].valueCodeableConcept.text = "A型"
* extension[rhd].valueCodeableConcept = http://fhir-client.local/CodeSystem/transfusion-rhd#positive "＋"
* extension[rhd].valueCodeableConcept.text = "RhD＋"

Instance: example-nutrition-guidance-order
InstanceOf: FC_NutritionGuidanceOrder
Usage: #example
Title: "栄養指導オーダーの例"
Description: "栄養指導オーダーの例"
* status = #active
* intent = #order
* category[orderType] = $order-type#nutrition-guidance "栄養指導"
* category[setting] = $prescription-setting#outpatient "外来"
* code = http://fhir-client.local/CodeSystem/nutrition-guidance-format#individual "個別指導"
* subject = Reference(Patient/example-patient)
* requester = Reference(Practitioner/example-practitioner)
* authoredOn = "2026-04-01T10:00:00+09:00"
* occurrenceDateTime = "2026-04-05"
* reasonCode.text = "糖尿病の食事指導"
* extension[orderDepartment].valueReference = Reference(Organization/example-department)
* extension[orderEnd].valueDate = "2026-06-30"
* extension[targetDisease].valueString = "2型糖尿病"
* extension[targetCondition].valueReference = Reference(Condition/example-condition)
* extension[targetCondition].valueReference.display = "2型糖尿病"
* extension[targetDiet].valueCoding = http://fhir-client.local/CodeSystem/meal-type#DM1600 "糖尿病食 1600kcal"

Instance: example-medication-guidance-order
InstanceOf: FC_MedicationGuidanceOrder
Usage: #example
Title: "服薬指導オーダーの例"
Description: "服薬指導オーダーの例(入院・終了日あり)"
* status = #active
* intent = #order
* category[orderType] = $order-type#medication-guidance "服薬指導"
* category[setting] = $prescription-setting#inpatient "入院"
* code = http://fhir-client.local/CodeSystem/medication-guidance-kind#inpatient "服薬指導"
* code.text = "服薬指導"
* orderDetail[0] = http://fhir-client.local/CodeSystem/medication-guidance-condition#high-risk "ハイリスク薬"
* orderDetail[0].text = "ハイリスク薬"
* orderDetail[1] = http://fhir-client.local/CodeSystem/medication-guidance-condition#device "吸入・自己注射の手技"
* orderDetail[1].text = "吸入・自己注射の手技"
* subject = Reference(Patient/example-patient)
* requester = Reference(Practitioner/example-practitioner)
* authoredOn = "2026-04-01T10:00:00+09:00"
* occurrenceDateTime = "2026-04-02"
* reasonCode.text = "インスリン自己注射の手技確認"
* note.text = "視力低下あり、拡大鏡を使用"
* extension[orderDepartment].valueReference = Reference(Organization/example-department)
* extension[orderEnd].valueDate = "2026-04-30"
* extension[targetDrugs].valueString = "インスリン アスパルト注 フレックスペン"

Instance: example-medical-management-order
InstanceOf: FC_MedicalManagementOrder
Usage: #example
Title: "指導・管理料オーダーの例"
Description: "外来で特定疾患療養管理料を算定した記録。登録と同時に completed。"
* status = #completed
* intent = #order
* category[orderType] = $order-type#medical-management "指導・管理料"
* category[setting] = $prescription-setting#outpatient "外来"
* code.text = "特定疾患療養管理料"
* subject = Reference(Patient/example-patient)
* requester = Reference(Practitioner/example-practitioner)
* requester.display = "山田 一郎"
* authoredOn = "2026-04-10T10:40:00+09:00"
* occurrenceDateTime = "2026-04-10"
* reasonReference = Reference(Condition/example-condition)
* extension[orderDepartment].valueReference = Reference(Organization/example-department)
* extension[orderDepartment].valueReference.display = "内科"

Instance: example-medical-management-order-document
InstanceOf: FC_MedicalManagementOrder
Usage: #example
Title: "指導・管理料オーダーの例(文書作成から算定)"
Description: "文書作成で生活習慣病療養計画書を作るのと同じ transaction で、生活習慣病管理料を算定した記録。supportingInfo が元になった文書を指す。"
* status = #completed
* intent = #order
* category[orderType] = $order-type#medical-management "指導・管理料"
* category[setting] = $prescription-setting#outpatient "外来"
* code.text = "生活習慣病管理料１（糖尿病）"
* subject = Reference(Patient/example-patient)
* requester = Reference(Practitioner/example-practitioner)
* requester.display = "山田 一郎"
* authoredOn = "2026-04-10T10:40:00+09:00"
* occurrenceDateTime = "2026-04-10"
* supportingInfo = Reference(DocumentReference/example-lifestyle-plan-document)
* supportingInfo.display = "生活習慣病療養計画書"
* extension[orderDepartment].valueReference = Reference(Organization/example-department)
* extension[orderDepartment].valueReference.display = "内科"

Instance: example-medical-management-procedure
InstanceOf: FC_MedicalManagementProcedure
Usage: #example
Title: "指導・管理料 実施記録の例"
Description: "算定する項目 1 つの実施記録(ハブ)。"
* status = #completed
* category.coding[orderType] = $order-type#medical-management "指導・管理料"
* code.coding = http://fhir-client.local/CodeSystem/medical-management-procedure-code#113002010 "特定疾患療養管理料"
* code.text = "特定疾患療養管理料"
* subject = Reference(Patient/example-patient)
* basedOn = Reference(ServiceRequest/example-medical-management-order)
* performedDateTime = "2026-04-10"
* performer.actor = Reference(Practitioner/example-practitioner)
* performer.actor.display = "山田 一郎"
* extension[orderDepartment].valueReference = Reference(Organization/example-department)
* extension[orderDepartment].valueReference.display = "内科"
