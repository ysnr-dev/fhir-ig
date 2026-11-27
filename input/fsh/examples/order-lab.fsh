Instance: example-lab-order-header
InstanceOf: FC_LabOrderHeader
Usage: #example
Title: "検体検査オーダー ヘッダの例"
Description: "検体検査オーダー ヘッダの例"
* status = #active
* intent = #order
* priority = #routine
* category[orderType] = $order-type#lab "検体検査"
* category[setting] = $v3-ActCode#IMP "inpatient encounter"
* subject = Reference(Patient/example-patient)
* requester = Reference(Practitioner/example-practitioner)
* requester.display = "山田 一郎"
* authoredOn = "2026-04-01T09:00:00+09:00"
* occurrenceDateTime = "2026-04-02"
* reasonReference = Reference(Condition/example-condition)
* reasonReference.display = "#1 2型糖尿病"
* note.text = "空腹時採血"
* performer = Reference(Organization/example-lab-center)
* performer.display = "東都臨床検査センター"
* extension[orderDepartment].valueReference = Reference(Organization/example-department)
* extension[orderDepartment].valueReference.display = "内科"
* extension[orderWard].valueReference = Reference(Location/example-ward)
* extension[orderWard].valueReference.display = "東3階病棟"

Instance: example-lab-order-specimen
InstanceOf: FC_LabOrderSpecimen
Usage: #inline
* id = "specimen"
* subject = Reference(Patient/example-patient)
* type = http://fhir-client.local/CodeSystem/jlac11-specimen#023 "血清"
* container.type = http://fhir-client.local/CodeSystem/lab-container#SST "分離剤入り"

Instance: example-lab-order-item
InstanceOf: FC_LabOrderItem
Usage: #example
Title: "検体検査オーダー 明細の例"
Description: "検体検査オーダー 明細の例"
* status = #active
* intent = #order
* identifier.system = "http://fhir-client.local/IdSystem/lab-order-item-number"
* identifier.value = "1"
* basedOn = Reference(ServiceRequest/example-lab-order-header)
* subject = Reference(Patient/example-patient)
* authoredOn = "2026-04-01T09:00:00+09:00"
* occurrenceDateTime = "2026-04-02"
* code.coding[item] = http://fhir-client.local/CodeSystem/lab-order-item#0301 "HbA1c"
* code.coding[jlac11] = http://fhir-client.local/CodeSystem/jlac11#3D046000001906202
* code.coding[abbreviation] = $lab-item-abbreviation#HbA1c "HbA1c"
* code.text = "HbA1c"
* contained[0] = example-lab-order-specimen
* specimen = Reference(example-lab-order-specimen)

Instance: example-lab-order-item-outsourced
InstanceOf: FC_LabOrderItem
Usage: #example
Title: "検体検査オーダー 明細の例(外注)"
Description: "外注先に出す項目の明細。performer = 外注先。同じ血清でも院内の項目とは別の管になる。"
* status = #active
* intent = #order
* identifier.system = "http://fhir-client.local/IdSystem/lab-order-item-number"
* identifier.value = "2"
* basedOn = Reference(ServiceRequest/example-lab-order-header)
* subject = Reference(Patient/example-patient)
* authoredOn = "2026-04-01T09:00:00+09:00"
* occurrenceDateTime = "2026-04-02"
* code.coding[item] = http://fhir-client.local/CodeSystem/lab-order-item#0512 "TSH"
* code.coding[abbreviation] = $lab-item-abbreviation#TSH "TSH"
* code.text = "TSH"
* contained[0] = example-lab-order-specimen
* specimen = Reference(example-lab-order-specimen)
* performer = Reference(Organization/example-lab-center)
* performer.display = "東都臨床検査センター"

Instance: example-lab-label-specimen
InstanceOf: FC_LabLabelSpecimen
Usage: #example
Title: "検体ラベルの検体の例"
Description: "検体ラベルの検体の例"
* accessionIdentifier.system = "http://fhir-client.local/IdSystem/lab-label-number"
* accessionIdentifier.value = "00000001231"
* status = #available
* subject = Reference(Patient/example-patient)
* request = Reference(ServiceRequest/example-lab-order-header)
* type = http://fhir-client.local/CodeSystem/jlac11-specimen#023 "血清"
* container.type = http://fhir-client.local/CodeSystem/lab-container#SST "分離剤入り"
* receivedTime = "2026-04-02T08:30:00+09:00"
* extension[arrivalRecorder].valueReference = Reference(Practitioner/example-practitioner)

Instance: example-lab-outsource-label-specimen
InstanceOf: FC_LabLabelSpecimen
Usage: #example
Title: "検体ラベルの検体の例(外注に出す管)"
Description: "外注に出す管。identifier = lab-tube-destination(外注先の Organization.id)、外注先への提出で lab-outsource-shipped-at と記録者が付く。"
* identifier.system = "http://fhir-client.local/IdSystem/lab-tube-destination"
* identifier.value = "example-lab-center"
* accessionIdentifier.system = "http://fhir-client.local/IdSystem/lab-label-number"
* accessionIdentifier.value = "00000001249"
* status = #available
* subject = Reference(Patient/example-patient)
* request = Reference(ServiceRequest/example-lab-order-header)
* type = http://fhir-client.local/CodeSystem/jlac11-specimen#023 "血清"
* container.type = http://fhir-client.local/CodeSystem/lab-container#SST "分離剤入り"
* receivedTime = "2026-04-02T08:30:00+09:00"
* extension[arrivalRecorder].valueReference = Reference(Practitioner/example-practitioner)
* extension[shippedAt].valueDateTime = "2026-04-02T14:00:00+09:00"
* extension[shipmentRecorder].valueReference = Reference(Practitioner/example-practitioner)
* extension[shipmentRecorder].valueReference.display = "山田 一郎"
