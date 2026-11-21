// 医療関連感染サーベイランスの判定の例。

Instance: example-hai-ssi-observation
InstanceOf: FC_HaiSsiObservation
Usage: #example
Title: "手術部位感染の判定の例(感染あり)"
Description: "手術部位感染の判定の例(感染あり。感染部位・埋入物・起因菌あり)。partOf が手術の実施記録のハブを指す。"
* status = #final
* category = ObservationCategoryCS#hai-surveillance "医療関連感染"
* code = HaiSurveillanceCS#ssi "手術部位感染"
* code.text = "手術部位感染"
* subject = Reference(Patient/example-patient)
* partOf = Reference(Procedure/example-surgery-procedure)
* effectiveDateTime = "2026-04-15"
* performer[0] = Reference(Practitioner/example-practitioner)
* performer[0].display = "山田 一郎"
* valueCodeableConcept = HaiSurveillanceCS#infected "感染あり"
* component[depth].code = HaiSurveillanceCS#depth "感染部位"
* component[depth].valueCodeableConcept = HaiSurveillanceCS#superficial "表層切開創"
* component[implant].code = HaiSurveillanceCS#implant "埋入物"
* component[implant].valueBoolean = true
* component[pathogen].code = HaiSurveillanceCS#pathogen "起因菌"
* component[pathogen].valueString = "MRSA"
* note[0].text = "創部発赤・排膿あり"

Instance: example-hai-device-observation
InstanceOf: FC_HaiDeviceObservation
Usage: #example
Title: "デバイス関連感染の判定の例(感染あり)"
Description: "カテーテル関連尿路感染の判定の例(感染あり。起因菌あり)。partOf が尿道留置カテーテルの留置を指す。"
* status = #final
* category = ObservationCategoryCS#hai-surveillance "医療関連感染"
* code = HaiSurveillanceCS#cauti "カテーテル関連尿路感染"
* code.text = "カテーテル関連尿路感染"
* subject = Reference(Patient/example-patient)
* encounter = Reference(Encounter/example-encounter)
* partOf = Reference(Procedure/example-line-drain-procedure-removed)
* effectiveDateTime = "2026-04-05"
* performer[0] = Reference(Practitioner/example-practitioner)
* performer[0].display = "山田 一郎"
* valueCodeableConcept = HaiSurveillanceCS#infected "感染あり"
* component[pathogen].code = HaiSurveillanceCS#pathogen "起因菌"
* component[pathogen].valueString = "E. coli"
* note[0].text = "尿培養 10^5 CFU/mL、発熱あり"

Instance: example-hai-device-observation-negative
InstanceOf: FC_HaiDeviceObservation
Usage: #example
Title: "デバイス関連感染の判定の例(感染なし)"
Description: "中心ライン関連血流感染の判定の例(感染なし。effectiveDateTime は判定日、component とコメントなし)。partOf が中心静脈カテーテルの留置を指す。"
* status = #final
* category = ObservationCategoryCS#hai-surveillance "医療関連感染"
* code = HaiSurveillanceCS#clabsi "中心ライン関連血流感染"
* code.text = "中心ライン関連血流感染"
* subject = Reference(Patient/example-patient)
* encounter = Reference(Encounter/example-encounter)
* partOf = Reference(Procedure/example-line-drain-procedure)
* effectiveDateTime = "2026-04-20"
* performer[0] = Reference(Practitioner/example-practitioner)
* performer[0].display = "山田 一郎"
* valueCodeableConcept = HaiSurveillanceCS#not-infected "感染なし"
