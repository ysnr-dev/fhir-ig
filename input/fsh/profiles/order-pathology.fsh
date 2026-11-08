// 病理検査オーダー: ヘッダ + 検体明細(contained Specimen)+ 容器の台帳(Specimen)。

Profile: FC_PathoOrderHeader
Parent: FC_OrderHeader
Id: fc-patho-order-header
Title: "病理検査オーダー ヘッダ"
Description: """病理検査オーダーのヘッダ。

- code = 検査区分(JAHIS LPATHO001: 組織診 / 細胞診 / 術中迅速)。occurrenceDateTime = 採取(予定)日時。
- 臨床情報・報告希望日・手術室・シェーマ画像は拡張。シェーマ画像の Binary とテンプレート記入の QuestionnaireResponse は同じ transaction で登録する。
- 病理受付で identifier に病理受付番号(system = patho-accession-number、値は上流の `ServiceRequest/$next-identifier` が払い出す連番)が加わる。受付は進捗 Task の accepted・受付番号・容器の到着を 1 つの transaction で書き、受付番号が既にあるオーダーは番号を変えない。オーダーの編集では受付番号を引き継ぐ。
- 中止すると status = revoked(進捗 Task の cancelled と同じ transaction)。"""
* category[orderType] = $order-type#pathology "病理検査"
* priority 1..1 MS
* priority from FCPriorityRoutineUrgentVS (required)
* code 1..1 MS
* code from JahisPathoExamCategoryVS (required)
* occurrenceDateTime 1..1
* occurrenceDateTime ^short = "採取(予定)日時"
* identifier ^short = "病理受付番号(system = http://fhir-client.local/IdSystem/patho-accession-number)。受付で加わる"
* extension contains
    PathoClinicalInfo named clinicalInfo 0..1 and
    PathoClinicalInfoQuestionnaireResponse named clinicalInfoResponse 0..1 and
    PathoReportDue named reportDue 0..1 and
    PathoOperatingRoom named operatingRoom 0..1 and
    PathoSchemaImage named schemaImage 0..*

Profile: FC_PathoOrderItem
Parent: FC_OrderItem
Id: fc-patho-order-item
Title: "病理検査オーダー 検体明細"
Description: "検体ごとの ServiceRequest(identifier = 検体番号)。code は text のみ(左右 + 臓器。臓器が無ければ検体タイプ)。contained Specimen に検体タイプ・臓器・左右・採取方法・検体個数・容器数と採取の記録を持つ。採取の記録は検体明細だけを読んだ版で PUT する(ヘッダは書き換えない)。"
* identifier.system = "http://fhir-client.local/IdSystem/patho-order-item-number"
* basedOn only Reference(FC_PathoOrderHeader)
* code 1..1
* code.text 1..1
* code.coding 0..0
* specimen 1..1 MS
* specimen only Reference(FC_PathoOrderSpecimen)
* note ^short = "検体のコメント"

Profile: FC_PathoOrderSpecimen
Parent: $JP_Specimen_Common
Id: fc-patho-order-specimen
Title: "病理検査オーダーの検体(contained)"
Description: """検体明細に contained で入る検体(id = specimen)。status は持たない。

- type = JAHIS 検体タイプ(LPATHO002)、collection.bodySite = 臓器(JAHIS)+ 左右(text = 「左右 臓器」)、collection.method = 採取方法(JAHIS)。
- collection.quantity = 検体個数(UCUM {piece}、unit = 個)。個数を入れたときだけ。
- collection.collectedDateTime = 実際に採取した日時(採取の記録。オーダー単位で記録するので全検体が同じ値)。記録するまでは無い。
- 拡張 patho-container-count = 容器数(必ず付く)。"""
* insert FCMeta
* status 0..0
* subject 1..1
* subject only Reference(FC_Patient)
* type 1..1 MS
* type from JahisPathoSpecimenTypeVS (required)
* extension contains PathoContainerCount named containerCount 1..1 MS
* collection.bodySite.coding ^slicing.discriminator[0].type = #value
* collection.bodySite.coding ^slicing.discriminator[0].path = "system"
* collection.bodySite.coding ^slicing.rules = #open
* collection.bodySite.coding contains
    organ 0..1 and
    laterality 0..1
* collection.bodySite.coding[organ].system = "http://fhir-client.local/CodeSystem/jahis-patho-organ"
* collection.bodySite.coding[laterality] from PathoLateralityVS (required)
* collection.bodySite.coding[laterality].system = "http://fhir-client.local/CodeSystem/patho-laterality"
* collection.method.coding.system = "http://fhir-client.local/CodeSystem/jahis-patho-collection-method"
* collection.quantity ^short = "検体個数"
* collection.quantity.system = $ucum
* collection.quantity.code = #"{piece}"
* collection.quantity.unit = "個"
* collection.collected[x] only dateTime
* collection.collected[x] ^short = "実際に採取した日時(採取の記録)"

Profile: FC_PathoContainerSpecimen
Parent: $JP_Specimen_Common
Id: fc-patho-container-specimen
Title: "病理検体の容器(ラベルの台帳)"
Description: """検体ラベルの発行時に backend が容器 1 つにつき 1 件作る Specimen(検体検査のラベルと同じ番号の体系)。

- identifier(system = patho-container)= 「検体明細の id:明細内の容器の順番(1 始まり)」。容器を見分ける鍵で、作成は同じ識別子の条件付き作成(ifNoneExist)。
- accessionIdentifier.system = lab-label-number。値は上流サーバーが作成時に採番する(ラベルのバーコード)。
- request[0] = ヘッダ、request[1] = 検体明細。subject = 患者。type・collection は持たない。
- status: 作成時は持たない。病理受付で available と receivedTime(到着の時刻)が加わる。採取の記録で容器数を減らした・検体を外したあとにラベルを刷り直すと、当たらなくなった容器は entered-in-error に取り下げ、戻ると status を外して復帰する(番号は容器ごとに固定)。"""
* insert FCMeta
* identifier 1..1 MS
* identifier.system 1..1
* identifier.system = "http://fhir-client.local/IdSystem/patho-container"
* identifier.value 1..1
* identifier.value ^short = "検体明細の id:明細内の容器の順番"
* accessionIdentifier 1..1 MS
* accessionIdentifier.system 1..1
* accessionIdentifier.system = "http://fhir-client.local/IdSystem/lab-label-number"
* subject 1..1
* subject only Reference(FC_Patient)
* request 2..2 MS
* request only Reference(FC_PathoOrderHeader or FC_PathoOrderItem)
* request ^short = "[0] = ヘッダ、[1] = 検体明細"
* receivedTime ^short = "病理受付で到着を記録した日時"
