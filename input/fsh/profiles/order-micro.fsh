// 細菌検査オーダー: ヘッダ + 検体グループ明細(1 件、contained Specimen)+ 検査項目明細(検体グループにぶら下がる)+ 容器の台帳(Specimen)。

Profile: FC_MicroOrderHeader
Parent: FC_OrderHeader
Id: fc-micro-order-header
Title: "細菌検査オーダー ヘッダ"
Description: """細菌検査オーダーのヘッダ。code は持たない。

- 依頼科・病棟(order-department / order-ward)と先行抗菌薬・検査目的の拡張を並べて持つ。
- 部門の進捗は Task(micro-exam、FC_MicroExamTask)。中止すると status = revoked(Task の cancelled と同じ transaction)。"""
* category[orderType] = $order-type#micro "細菌検査"
* priority 1..1 MS
* priority from FCPriorityRoutineUrgentVS (required)
* code 0..0
* occurrenceDateTime 1..1
* occurrenceDateTime ^short = "検査日"
* extension contains
    MicroPriorAntimicrobial named priorAntimicrobial 0..1 and
    MicroExamPurpose named examPurpose 0..1 MS

Profile: FC_MicroOrderSpecimenGroup
Parent: FC_OrderItem
Id: fc-micro-order-specimen-group
Title: "細菌検査オーダー 検体グループ"
Description: "検体 1 つに対する明細(identifier = 1)。code は text のみ。occurrenceDateTime は採取予定(無ければヘッダの日付)。contained Specimen に検体種別・採取部位・採取方法と採取の記録を持ち、orderDetail に目的菌を並べる。採取の記録はこの明細だけを読んだ版で PUT する(ヘッダは書き換えない)。"
* identifier.system = "http://fhir-client.local/IdSystem/micro-order-item-number"
* basedOn only Reference(FC_MicroOrderHeader)
* code 1..1
* code.text 1..1
* code.coding 0..0
* specimen 1..1 MS
* specimen only Reference(FC_MicroOrderSpecimen)
* orderDetail ^short = "目的菌(janis-organism)"
* orderDetail.coding.system = "http://fhir-client.local/CodeSystem/janis-organism"
* reasonReference only Reference(FC_Condition)
* reasonCode.text ^short = "臨床診断(自由記載)"

Profile: FC_MicroOrderItem
Parent: FC_OrderItem
Id: fc-micro-order-item
Title: "細菌検査オーダー 検査項目"
Description: "検査項目(培養・同定・感受性・塗抹など)の明細。basedOn は検体グループを指す。identifier は 2 以降。血液培養のボトルのように検体と別の容器で出す項目(院内マスタの区分)は、検体ラベルを 1 項目ごとに刷る。"
* identifier.system = "http://fhir-client.local/IdSystem/micro-order-item-number"
* basedOn only Reference(FC_MicroOrderSpecimenGroup)
* code 1..1 MS
* code.coding 1..1
* code.coding.system = "http://fhir-client.local/CodeSystem/micro-order-item"

Profile: FC_MicroOrderSpecimen
Parent: $JP_Specimen_Common
Id: fc-micro-order-specimen
Title: "細菌検査オーダーの検体(contained)"
Description: """検体グループ明細に contained で入る検体(id = specimen)。status は持たない。

- type = JANIS 検体種別、collection.bodySite = 採取部位 + 左右、collection.method = 採取方法。
- 採取の記録: collection.collectedDateTime = 採取した日時、collection.collector = 採取した職員(記録した人が医療従事者のときだけ)。記録するまでは無い。"""
* insert FCMeta
* status 0..0
* subject 1..1
* subject only Reference(FC_Patient)
* type 0..1 MS
* type.coding 1..1
* type.coding.system = "http://fhir-client.local/CodeSystem/janis-specimen-type"
* collection.bodySite.coding ^slicing.discriminator[0].type = #value
* collection.bodySite.coding ^slicing.discriminator[0].path = "system"
* collection.bodySite.coding ^slicing.rules = #open
* collection.bodySite.coding contains
    site 0..1 and
    laterality 0..1
* collection.bodySite.coding[site].system = "http://fhir-client.local/CodeSystem/micro-collection-site"
* collection.bodySite.coding[laterality] from MicroLateralityVS (required)
* collection.bodySite.coding[laterality].system = "http://fhir-client.local/CodeSystem/micro-laterality"
* collection.method.coding.system = "http://fhir-client.local/CodeSystem/micro-collection-method"
* collection.collected[x] only dateTime
* collection.collected[x] ^short = "採取した日時(採取の記録)"
* collection.collector only Reference(FC_Practitioner)
* collection.collector ^short = "採取した職員(採取の記録)"

Profile: FC_MicroContainerSpecimen
Parent: $JP_Specimen_Common
Id: fc-micro-container-specimen
Title: "細菌検査の容器(ラベルの台帳)"
Description: """検体ラベルの発行時に backend が容器 1 つにつき 1 件作る Specimen(検体検査のラベルと同じ番号の体系)。容器は、検体の容器 1 つ(検体と別の容器でない検査項目があるか、検査項目が 1 つも無いとき)と、検体と別の容器で出す検査項目(血液培養のボトル)1 項目ずつ。

- identifier(system = micro-container)= 検体の容器なら検体グループ明細の id、ボトルならその検査項目明細の id。容器を見分ける鍵で、作成は同じ識別子の条件付き作成(ifNoneExist)。
- accessionIdentifier.system = lab-label-number。値は上流サーバーが作成時に採番する(ラベルのバーコード)。
- request[0] = ヘッダ、request[1] = 検体グループ明細。subject = 患者。type = 検体グループの contained Specimen の type の写し(あるときだけ)。ボトルは container[0].description = 検査項目名。
- 検体到着確認で status = available、receivedTime、lab-arrival-recorder(記録した職員。医療従事者のときだけ)が付き、到着の取消でこの 3 つを外す。検査項目・検体を外してラベルを刷り直すと、当たらなくなった容器は entered-in-error に取り下げ、戻すと status を外して復帰する(番号は容器ごとに固定)。"""
* insert FCMeta
* identifier 1..1 MS
* identifier.system 1..1
* identifier.system = "http://fhir-client.local/IdSystem/micro-container"
* identifier.value 1..1
* identifier.value ^short = "検体グループ明細または別容器の検査項目明細の id"
* accessionIdentifier 1..1 MS
* accessionIdentifier.system 1..1
* accessionIdentifier.system = "http://fhir-client.local/IdSystem/lab-label-number"
* subject 1..1
* subject only Reference(FC_Patient)
* request 2..2 MS
* request only Reference(FC_MicroOrderHeader or FC_MicroOrderSpecimenGroup)
* request ^short = "[0] = ヘッダ、[1] = 検体グループ明細"
* type 0..1 MS
* type.coding.system = "http://fhir-client.local/CodeSystem/janis-specimen-type"
* container 0..1
* container.description ^short = "別容器の検査項目名(ボトルのときだけ)"
* receivedTime ^short = "到着確認日時"
* extension contains LabArrivalRecorder named arrivalRecorder 0..1
