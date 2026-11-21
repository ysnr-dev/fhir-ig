// 医療関連感染サーベイランス(手術部位感染・デバイス関連感染の判定)の CodeSystem と ValueSet。

CodeSystem: HaiSurveillanceCS
Id: hai-surveillance
Title: "医療関連感染の判定"
Description: "医療関連感染の判定 Observation の code(感染の種別: ssi / clabsi / cauti / vap)、valueCodeableConcept(判定の結果: infected / not-infected)、component.code(depth 感染部位 / implant 埋入物 / pathogen 起因菌)と、感染部位の値(superficial / deep / organ-space)。"
* insert EnumCS
* #ssi "手術部位感染"
* #clabsi "中心ライン関連血流感染"
* #cauti "カテーテル関連尿路感染"
* #vap "人工呼吸器関連肺炎"
* #infected "感染あり"
* #not-infected "感染なし"
* #depth "感染部位"
* #implant "埋入物"
* #pathogen "起因菌"
* #superficial "表層切開創"
* #deep "深部切開創"
* #organ-space "臓器・体腔"

ValueSet: HaiSurveillanceVS
Id: hai-surveillance-vs
Title: "医療関連感染の判定 ValueSet"
Description: "医療関連感染の判定 ValueSet。"
* insert AllOf(HaiSurveillanceCS)

ValueSet: HaiDeviceInfectionTypeVS
Id: hai-device-infection-type-vs
Title: "デバイス関連感染の種別 ValueSet"
Description: "デバイス関連感染の判定 Observation の code。留置の区分(line-drain-kind)から決まり、vascular-central 中心静脈 → clabsi、urinary 尿路 → cauti、airway 気道 → vap。"
* insert FCMeta
* HaiSurveillanceCS#clabsi "中心ライン関連血流感染"
* HaiSurveillanceCS#cauti "カテーテル関連尿路感染"
* HaiSurveillanceCS#vap "人工呼吸器関連肺炎"

ValueSet: HaiResultVS
Id: hai-result-vs
Title: "医療関連感染の判定の結果 ValueSet"
Description: "医療関連感染の判定 Observation の valueCodeableConcept。"
* insert FCMeta
* HaiSurveillanceCS#infected "感染あり"
* HaiSurveillanceCS#not-infected "感染なし"

ValueSet: HaiSsiDepthVS
Id: hai-ssi-depth-vs
Title: "手術部位感染の感染部位 ValueSet"
Description: "手術部位感染の判定 Observation の component(depth 感染部位)の valueCodeableConcept。"
* insert FCMeta
* HaiSurveillanceCS#superficial "表層切開創"
* HaiSurveillanceCS#deep "深部切開創"
* HaiSurveillanceCS#organ-space "臓器・体腔"
