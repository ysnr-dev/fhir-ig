// オーダー全種別で共有する拡張。

Extension: OrderDepartment
Id: order-department
Title: "依頼科"
Description: "依頼科(診療科 Organization)。オーダーのヘッダ ServiceRequest と MedicationRequest、検査報告 DiagnosticReport に付く。診療記録 Composition・テンプレートの記入 QuestionnaireResponse・バイタルとパスの評価の Observation では記録した診療科を表す。指導・管理料の実施記録 Procedure では依頼科、留置物の Procedure では登録した診療科を表す。標準要素に診療科を持つ場所が無いため拡張で持つ。"
Context: ServiceRequest, MedicationRequest, DiagnosticReport, Composition, QuestionnaireResponse, Observation, Procedure
* insert FCMeta
* value[x] only Reference(Organization)
* valueReference only Reference(FC_Department)

Extension: OrderWard
Id: order-ward
Title: "オーダー時の病棟"
Description: "入院オーダーを出した時点の病棟(Location)。外来オーダーには付かない。看護サマリー(Composition)では作成時の病棟で、病棟単位の承認一覧はこれで検索する。看護必要度の評価(Observation)では評価した日の届出単位で、病室単位の届出(ICU など)なら病室を指す。"
Context: ServiceRequest, MedicationRequest, Composition, Observation
* insert FCMeta
* value[x] only Reference(Location)
* valueReference only Reference(FC_Ward or FC_HospitalRoom)

Extension: OrderSet
Id: order-set
Title: "オーダーセットの印"
Description: "どのオーダーセットから出したか。valueCoding.code = セットのコード、display = セット名。同時に identifier(order-set-instance)と requisition に適用 1 回ぶんの uuid が入る。"
Context: ServiceRequest
* insert FCMeta
* value[x] only Coding
* valueCoding.system 1..1
* valueCoding.system = "http://fhir-client.local/CodeSystem/order-set"

Extension: PathwayOrder
Id: pathway-order
Title: "パス適用の印"
Description: "どのクリニカルパスの適用から出したか。valueCoding.code = パスコード、display = パス名。同時に identifier(pathway-instance)に適用 uuid が入り、requisition が空のオーダーには同じ identifier が requisition にも入る。"
Context: ServiceRequest
* insert FCMeta
* value[x] only Coding
* valueCoding.system 1..1
* valueCoding.system = "http://fhir-client.local/CodeSystem/pathway"

Extension: PrescriptionMedicationRequest
Id: prescription-medication-request
Title: "薬剤行への参照"
Description: "処方・注射のヘッダ ServiceRequest.orderDetail の各要素に付き、その行に対応する MedicationRequest を指す。orderDetail.text は \"RP{n}-{m}\"。"
Context: ServiceRequest.orderDetail
* insert FCMeta
* value[x] only Reference(MedicationRequest)
