// 透析(血液浄化)の拡張。

Extension: DialysisOrderEnd
Id: dialysis-order-end
Title: "透析の終了日"
Description: "透析オーダーの期間の終了日。無ければ継続中。部門一覧の「終了」と、入院の透析オーダーの退院での打ち切りで書く。上流サーバーは order-period 検索パラメータでこれを索引する。"
Context: ServiceRequest
* insert FCMeta
* value[x] only date

Extension: DialysisBedside
Id: dialysis-bedside
Title: "ベッドサイドで行う透析"
Description: "ICU・病棟のベッドサイドで行う(透析室のベッドを取らない)ときだけ valueBoolean = true で付く。付いたオーダーは曜日 × シフト(dialysis-schedule-pattern)を持たず、実施記録も予約を指さない。"
Context: ServiceRequest
* insert FCMeta
* value[x] only boolean
* valueBoolean = true

Extension: DialysisSchedulePattern
Id: dialysis-schedule-pattern
Title: "透析の曜日 × シフト"
Description: "透析を行う曜日とシフトの組 1 つ。曜日の並び順に繰り返す。予約(Appointment)を展開する材料で、予約の正本は Appointment。"
Context: ServiceRequest
* insert FCMeta
* extension contains
    dayOfWeek 1..1 and
    shift 1..1
* extension[dayOfWeek] ^short = "曜日(mon〜sun)"
* extension[dayOfWeek].value[x] only code
* extension[dayOfWeek].valueCode from http://hl7.org/fhir/ValueSet/days-of-week (required)
* extension[shift] ^short = "シフト(display = 登録時のシフト名)"
* extension[shift].value[x] only Coding
* extension[shift].valueCoding.system 1..1
* extension[shift].valueCoding.system = "http://fhir-client.local/CodeSystem/dialysis-shift"
* extension[shift].valueCoding.code 1..1
* extension[shift].valueCoding.display 1..1

Extension: DialysisPrescription
Id: dialysis-prescription
Title: "透析条件"
Description: """1 回の透析の条件。入力の無い項目は子の拡張ごと持たず、何も無ければこの拡張ごと持たない。

- 薬(anticoagulant / dialysate / substitution-fluid / replacement-fluid)は医薬品マスタの medicine-code(display = 名称)+ YJ コード(あれば)、text = 名称。マスタに無い名称の手入力は text だけ(抗凝固薬はマスタから選んだものだけ)。
- dialysate は透析液を使う浄化方法(HD / HDF / I-HDF / CHDF / CHD)、substitution-* は補充液を使う浄化方法(HDF / I-HDF / CHDF)、replacement-* は置換液を使う浄化方法(PE / DFPP)だけで書く。
- 抗凝固薬の量の unit は「単位」「IU」「mg」(持続量はその「/h」)で、UCUM の system / code を持たない。"""
Context: ServiceRequest
* insert FCMeta
* extension contains
    duration-minutes 0..1 and
    qb 0..1 and
    qd 0..1 and
    purifier 0..* and
    anticoagulant 0..1 and
    anticoagulant-initial-dose 0..1 and
    anticoagulant-continuous-dose 0..1 and
    dialysate 0..1 and
    substitution-fluid 0..1 and
    substitution-volume 0..1 and
    replacement-fluid 0..1 and
    replacement-volume 0..1 and
    access-type 0..1 and
    access-site 0..1 and
    needle 0..1
* extension[duration-minutes] ^short = "透析時間(分、30〜1440)"
* extension[duration-minutes].value[x] only integer
* extension[qb] ^short = "血流量 QB(mL/min)"
* extension[qb].value[x] only Quantity
* extension[qb].valueQuantity.system = $ucum
* extension[qb].valueQuantity.code = #mL/min
* extension[qd] ^short = "透析液流量 QD(mL/min)"
* extension[qd].value[x] only Quantity
* extension[qd].valueQuantity.system = $ucum
* extension[qd].valueQuantity.code = #mL/min
* extension[purifier] ^short = "血液浄化器(DFPP など複数使う浄化方法がある)"
* extension[purifier].value[x] only CodeableConcept
* extension[purifier].valueCodeableConcept.coding 0..1
* extension[purifier].valueCodeableConcept.coding.system = "http://fhir-client.local/CodeSystem/blood-purifier"
* extension[purifier].valueCodeableConcept.text 1..1
* extension[anticoagulant] ^short = "抗凝固薬"
* extension[anticoagulant].value[x] only CodeableConcept
* extension[anticoagulant].valueCodeableConcept.text 1..1
* extension[anticoagulant-initial-dose] ^short = "抗凝固薬の初回量"
* extension[anticoagulant-initial-dose].value[x] only Quantity
* extension[anticoagulant-continuous-dose] ^short = "抗凝固薬の持続量(時間あたり)"
* extension[anticoagulant-continuous-dose].value[x] only Quantity
* extension[dialysate] ^short = "透析液"
* extension[dialysate].value[x] only CodeableConcept
* extension[dialysate].valueCodeableConcept.text 1..1
* extension[substitution-fluid] ^short = "補充液"
* extension[substitution-fluid].value[x] only CodeableConcept
* extension[substitution-fluid].valueCodeableConcept.text 1..1
* extension[substitution-volume] ^short = "補充液量(L)"
* extension[substitution-volume].value[x] only Quantity
* extension[substitution-volume].valueQuantity.system = $ucum
* extension[substitution-volume].valueQuantity.code = #L
* extension[replacement-fluid] ^short = "置換液"
* extension[replacement-fluid].value[x] only CodeableConcept
* extension[replacement-fluid].valueCodeableConcept.text 1..1
* extension[replacement-volume] ^short = "置換液量(mL)"
* extension[replacement-volume].value[x] only Quantity
* extension[replacement-volume].valueQuantity.system = $ucum
* extension[replacement-volume].valueQuantity.code = #mL
* extension[access-type] ^short = "バスキュラーアクセスの種類"
* extension[access-type].value[x] only code
* extension[access-type].valueCode from DialysisAccessTypeVS (required)
* extension[access-site] ^short = "バスキュラーアクセスの部位"
* extension[access-site].value[x] only string
* extension[needle] ^short = "穿刺針"
* extension[needle].value[x] only string

Extension: DialysisAppointment
Id: dialysis-appointment
Title: "透析の予約"
Description: "実施記録のハブが対応する予約(ベッドの Appointment)。ベッドサイドの回は持たない。同じ日に 2 回目の臨時の透析があっても予約で回を突き合わせる。"
Context: Procedure
* insert FCMeta
* value[x] only Reference(Appointment)

Extension: DialysisMaterialQuantity
Id: dialysis-material-quantity
Title: "使用材料の数量(透析)"
Description: "透析の実施記録 Procedure.usedCode の数量。血液浄化器は unit = 本、特定保険医療材料は院内の単位名(UCUM ではない)。会計(レセプトコンピュータ連携)が読む。"
Context: Procedure.usedCode
* insert FCMeta
* value[x] only Quantity
* valueQuantity.value 1..1

Extension: DialysisBundledMedication
Id: dialysis-bundled-medication
Title: "所定点数に含まれる薬剤"
Description: "人工腎臓の所定点数に含まれる薬剤(維持透析の抗凝固薬など)に valueBoolean = true で付く。記録には残し、会計(レセプトコンピュータ連携)には送らない。"
Context: MedicationAdministration
* insert FCMeta
* value[x] only boolean
* valueBoolean = true

Extension: DialysisMeasurementTiming
Id: dialysis-measurement-timing
Title: "透析の血圧の測定時点"
Description: "透析の実施記録にぶら下がる血圧が透析前か後か。体重はコードで前後を分けるが、血圧は LOINC のパネル 1 つなので拡張で区別する。"
Context: Observation
* insert FCMeta
* value[x] only code
* valueCode from DialysisTimingVS (required)

Extension: DialysisShift
Id: dialysis-shift
Title: "透析の予約のシフト"
Description: "予約したシフト(display = 予約時のシフト名)。ボードの列は開始時刻から施設設定のシフトを当て、当たらないときにこの拡張を使う。"
Context: Appointment
* insert FCMeta
* value[x] only Coding
* valueCoding.system 1..1
* valueCoding.system = "http://fhir-client.local/CodeSystem/dialysis-shift"
* valueCoding.code 1..1
* valueCoding.display 1..1
