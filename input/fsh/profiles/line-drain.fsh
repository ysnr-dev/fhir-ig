// 留置物(ライン・ドレーン・カテーテル): 留置の Procedure、管の Device、刺入部観察の Observation。

Profile: FC_LineDrainProcedure
Parent: $JP_Procedure
Id: fc-line-drain-procedure
Title: "留置物(留置 1 件)"
Description: """患者の体に入っている管(ライン・ドレーン・カテーテル・チューブ)1 本の留置。挿入の Procedure 1 件が留置 1 件で、オーダーには属さない(basedOn も Provenance も持たない)。

- category = procedure-category#line-drain(オーダーの実施記録の order-type とは別の体系)。
- status: in-progress 留置中 / completed 抜去済 / entered-in-error 誤登録(削除しない)。
- performedPeriod.start = 挿入日時、end = 抜去日時(留置中は持たない。上流の date 検索が進行中として扱う)。
- code.coding = 種別(line-drain-type、院内マスタの code と登録時点の名称)と区分(line-drain-kind)の 2 つ、text = 種別の名称。
- focalDevice[0]: action = device-action#implanted、manipulated = 管の Device(display = 「製品名 サイズ」。どちらも無ければ display は持たない)。一覧・患者帯・経過表は Device を引き直さずこの display で描く。
- bodySite[0].text = 部位、performer[0].actor = 挿入者(ログイン中の医療従事者が既定。管理者ログインでは持たない)、reasonCode[0].text = 目的、note[0].text = 挿入時のコメント。いずれも入力があるときだけ。
- encounter = 入院中なら今の入院。order-department = 登録した診療科(あるときだけ)。
- 抜去は読んだ Procedure を書き換えて PUT する(status = completed、performedPeriod.end、outcome = line-drain-removal、抜去時のコメントは note[1].text)。抜去の取消は end・outcome・note[1] を外して in-progress に戻す。
- 新規登録は Device と Procedure を 1 つの transaction で POST する(Procedure は Device を fullUrl の urn:uuid で指す)。編集は Device と Procedure を同じ transaction で PUT し、状態・抜去・診療科・入院は元の値を引き継ぐ。
- 刺入部観察は Observation([FC_LineDrainSiteObservation](StructureDefinition-fc-line-drain-site-observation.html))が partOf でこの Procedure を指す。"""
* insert FCMeta
* status from LineDrainStatusVS (required)
* category 1..1 MS
* category.coding 1..*
* category.coding ^slicing.discriminator[0].type = #value
* category.coding ^slicing.discriminator[0].path = "system"
* category.coding ^slicing.rules = #open
* category.coding ^slicing.ordered = true
* category.coding contains procedureCategory 1..1 MS
* category.coding[procedureCategory].system = "http://fhir-client.local/CodeSystem/procedure-category"
* category.coding[procedureCategory] = ProcedureCategoryCS#line-drain "留置物"
* code 1..1
* code.text 1..1
* code.coding contains
    lineDrainType 1..1 MS and
    lineDrainKind 1..1 MS
* code.coding[lineDrainType].system = "http://fhir-client.local/CodeSystem/line-drain-type"
* code.coding[lineDrainType].code 1..1
* code.coding[lineDrainType].display 1..1
* code.coding[lineDrainKind].system = "http://fhir-client.local/CodeSystem/line-drain-kind"
* code.coding[lineDrainKind] from LineDrainKindVS (required)
* subject only Reference(FC_Patient)
* encounter 0..1 MS
* encounter only Reference(FC_InpatientEncounter)
* performed[x] 1..1
* performed[x] only Period
* performedPeriod.start 1..1
* bodySite 0..1 MS
* performer 0..1 MS
* performer.actor only Reference(FC_Practitioner)
* reasonCode 0..1
* outcome 0..1 MS
* outcome from LineDrainRemovalVS (required)
* note 0..2
* focalDevice 1..1 MS
* focalDevice.action 1..1
* focalDevice.action = http://hl7.org/fhir/device-action#implanted
* focalDevice.manipulated only Reference(FC_LineDrainDevice)
* extension contains OrderDepartment named orderDepartment 0..1 MS

Profile: FC_LineDrainDevice
Parent: http://jpfhir.jp/fhir/core/StructureDefinition/JP_Device
Id: fc-line-drain-device
Title: "留置物の管"
Description: """留置物の管の実体(種別・製品・サイズ・ロット)。挿入ごとに 1 件作り、留置の Procedure の focalDevice.manipulated が指す。

- status = active(抜去後も変えない。留置の状態は Procedure が持つ)。
- type = line-drain-type(留置の Procedure の code.coding の先頭と同じ)。patient = 患者。
- deviceName[0] = 製品名(type = user-friendly-name)、lotNumber = ロット、property[0] = サイズ(type.text = サイズ、valueCode[0].text = 「7Fr」などの文字列)。いずれも入力があるときだけ。"""
* insert FCMeta
* status 1..1
* status = #active
* type 1..1
* type.coding 1..1
* type.coding.system 1..1
* type.coding.system = "http://fhir-client.local/CodeSystem/line-drain-type"
* type.coding.code 1..1
* patient 1..1
* patient only Reference(FC_Patient)
* deviceName 0..1
* deviceName.type = #user-friendly-name
* property 0..1
* property.type.text = "サイズ"
* property.valueCode 1..1
* property.valueCode.text 1..1

Profile: FC_LineDrainSiteObservation
Parent: Observation
Id: fc-line-drain-site-observation
Title: "留置物の刺入部観察"
Description: """留置物 1 本の刺入部観察 1 回。看護指示を経ず、留置の台帳から直接書く。

- status = final。category = 本 IG の observation-category#line-drain-site(HL7 の system ではない)。code = line-drain-site-finding#site-check、text = 刺入部観察。
- partOf = 留置の Procedure(留置との結び付きはこれだけ)。encounter = 留置の Procedure の入院(あるときだけ)。effectiveDateTime = 観察日時。performer = 観察者(既定はログイン中の医療従事者。管理者ログインでは持たない)。
- component は入力した項目だけ(code・値とも line-drain-site-finding)。発赤 redness・腫脹 swelling・疼痛 pain・滲出液 exudate は none / mild / marked、固定 fixation は ok / loose / detached、開通性 patency は ok / sluggish / occluded(区分が血管・尿路・消化管・ドレーンの管だけ)を valueCodeableConcept に、ドレッシング交換 dressing は valueBoolean = true。
- note[0].text = 所見・処置。component と note のどちらか 1 つは必ずある。
- 書き直しは同じ id の PUT、削除は DELETE。"""
* insert FCMeta
* status = #final
* category 1..1
* category = ObservationCategoryCS#line-drain-site "刺入部観察"
* code 1..1
* code.coding 1..1
* code = LineDrainSiteFindingCS#site-check "刺入部観察"
* code.text 1..1
* subject 1..1
* subject only Reference(FC_Patient)
* encounter 0..1 MS
* encounter only Reference(FC_InpatientEncounter)
* partOf 1..1 MS
* partOf only Reference(FC_LineDrainProcedure)
* effective[x] 1..1
* effective[x] only dateTime
* performer 0..1 MS
* performer only Reference(FC_Practitioner)
* value[x] 0..0
* component 0..7 MS
* component.code.coding 1..1
* component.code from LineDrainSiteItemVS (required)
* component.value[x] 1..1
* component.value[x] only CodeableConcept or boolean
* component.valueCodeableConcept.coding 1..1
* component.valueCodeableConcept from LineDrainSiteValueVS (required)
* note 0..1
