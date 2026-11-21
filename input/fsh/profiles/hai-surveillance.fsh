// 医療関連感染サーベイランス: 手術部位感染(SSI)とデバイス関連感染(CLABSI / CAUTI / VAP)の判定の Observation。

Profile: FC_HaiObservation
Parent: Observation
Id: fc-hai-observation
Title: "医療関連感染の判定(共通)"
Description: """医療関連感染の判定 1 件(共通形)。対象 1 件に判定 1 件で、対象の Procedure を partOf で指す。オーダーには属さず、Provenance を持たない。

- status = final。category = 本 IG の observation-category#hai-surveillance(HL7 の system ではない)。code = hai-surveillance の感染の種別、text = 種別の名称。
- partOf = 対象の Procedure(手術部位感染は手術の実施記録のハブ、デバイス関連感染は留置)。対象からは `_revinclude=Observation:part-of` で判定を一緒に読む。
- encounter = 対象の Procedure の encounter(あるときだけ)。
- effectiveDateTime = 診断日(感染なしは判定日)。日付だけ(YYYY-MM-DD)で、対象の始まり(手術日・挿入日)から判定した日まで。
- valueCodeableConcept = 判定の結果(infected 感染あり / not-infected 感染なし)。
- performer[0] = 判定者(ログイン中の医療従事者。管理者ログインでは持たない)。更新しても登録した人のまま。
- note[0].text = コメント(判定の根拠。入力があるときだけ)。
- 登録は transaction の POST、更新はフォームから組み直して同じ id を PUT(If-Match に読んだ版)、削除は DELETE。"""
* insert FCMeta
* ^abstract = true
* status = #final
* category 1..1
* category = ObservationCategoryCS#hai-surveillance "医療関連感染"
* code 1..1
* code.coding 1..1
* code.coding.system 1..1
* code.coding.system = "http://fhir-client.local/CodeSystem/hai-surveillance"
* code.text 1..1
* subject 1..1
* subject only Reference(FC_Patient)
* partOf 1..1 MS
* effective[x] 1..1
* effective[x] only dateTime
* performer 0..1 MS
* performer only Reference(FC_Practitioner)
* value[x] 1..1
* value[x] only CodeableConcept
* valueCodeableConcept.coding 1..1
* valueCodeableConcept from HaiResultVS (required)
* note 0..1 MS

Profile: FC_HaiSsiObservation
Parent: FC_HaiObservation
Id: fc-hai-ssi-observation
Title: "手術部位感染の判定"
Description: """手術部位感染(SSI)の判定 1 件。partOf = 手術の実施記録のハブ([FC_SurgeryProcedure](StructureDefinition-fc-surgery-procedure.html))。code = hai-surveillance#ssi、text = 手術部位感染。

component は次の順に、あるものだけを持つ(code はいずれも hai-surveillance)。

- depth 感染部位: valueCodeableConcept = superficial 表層切開創 / deep 深部切開創 / organ-space 臓器・体腔。感染ありのときは必ずあり、感染なしでは持たない。
- implant 埋入物: valueBoolean = true。埋入物のある手術のときだけ(感染の有無によらない)。あれば観察期間を術後 90 日、無ければ 30 日として扱う。
- pathogen 起因菌: valueString = 菌名(入力欄の候補は術後の培養陽性の菌名。細菌検査結果への参照は持たない)。感染ありで入力があるときだけ。"""
* code = HaiSurveillanceCS#ssi "手術部位感染"
* code.text = "手術部位感染"
* encounter 0..1
* partOf only Reference(FC_SurgeryProcedure)
* component 0..3 MS
* component ^slicing.discriminator[0].type = #pattern
* component ^slicing.discriminator[0].path = "code"
* component ^slicing.rules = #closed
* component ^slicing.ordered = false
* component contains
    depth 0..1 MS and
    implant 0..1 MS and
    pathogen 0..1 MS
* component[depth].code = HaiSurveillanceCS#depth "感染部位"
* component[depth].value[x] 1..1
* component[depth].value[x] only CodeableConcept
* component[depth].valueCodeableConcept.coding 1..1
* component[depth].valueCodeableConcept from HaiSsiDepthVS (required)
* component[implant].code = HaiSurveillanceCS#implant "埋入物"
* component[implant].value[x] 1..1
* component[implant].value[x] only boolean
* component[implant].valueBoolean = true
* component[pathogen].code = HaiSurveillanceCS#pathogen "起因菌"
* component[pathogen].value[x] 1..1
* component[pathogen].value[x] only string

Profile: FC_HaiDeviceObservation
Parent: FC_HaiObservation
Id: fc-hai-device-observation
Title: "デバイス関連感染の判定"
Description: """デバイス関連感染の判定 1 件。partOf = 留置([FC_LineDrainProcedure](StructureDefinition-fc-line-drain-procedure.html))。種別は留置の区分(line-drain-kind)から決まり、vascular-central 中心静脈 → clabsi 中心ライン関連血流感染、urinary 尿路 → cauti カテーテル関連尿路感染、airway 気道 → vap 人工呼吸器関連肺炎。それ以外の区分の留置は対象にしない。

- code = hai-surveillance の clabsi / cauti / vap、text = 種別の名称。
- encounter = 留置の Procedure の入院(あるときだけ)。
- component は pathogen 起因菌(valueString = 菌名)だけで、感染ありで入力があるときだけ持つ。"""
* code from HaiDeviceInfectionTypeVS (required)
* encounter 0..1 MS
* encounter only Reference(FC_InpatientEncounter)
* partOf only Reference(FC_LineDrainProcedure)
* component 0..1 MS
* component ^slicing.discriminator[0].type = #pattern
* component ^slicing.discriminator[0].path = "code"
* component ^slicing.rules = #closed
* component contains pathogen 0..1 MS
* component[pathogen].code = HaiSurveillanceCS#pathogen "起因菌"
* component[pathogen].value[x] 1..1
* component[pathogen].value[x] only string
