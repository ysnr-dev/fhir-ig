// 輸血(オーダー・出庫・自己血・実施)の拡張。

Extension: TransfusionAbo
Id: transfusion-abo
Title: "ABO 血液型(輸血)"
Description: """ABO 血液型。付く場所で意味が違う。

- 輸血オーダー ヘッダ = オーダー時点の患者の型。検査で確定した型を写し、確定していなければ unknown(text = 不明)。
- 製剤明細 = その製剤を出す型。
- 出庫・自己血・投与のバッグ(MedicationDispense / MedicationAdministration)= バッグの型。

coding は transfusion-abo 1 件、text = 「A型」(unknown は「不明」)。"""
Context: ServiceRequest, MedicationDispense, MedicationAdministration
* insert FCMeta
* value[x] only CodeableConcept
* valueCodeableConcept from TransfusionAboVS (required)
* valueCodeableConcept.coding 1..1
* valueCodeableConcept.text 1..1

Extension: TransfusionRhd
Id: transfusion-rhd
Title: "RhD 血液型(輸血)"
Description: "RhD 血液型。付く場所と意味は transfusion-abo と同じ。coding は transfusion-rhd 1 件、text = 「RhD＋」(unknown は「RhD不明」)。"
Context: ServiceRequest, MedicationDispense, MedicationAdministration
* insert FCMeta
* value[x] only CodeableConcept
* valueCodeableConcept from TransfusionRhdVS (required)
* valueCodeableConcept.coding 1..1
* valueCodeableConcept.text 1..1

Extension: TransfusionConsent
Id: transfusion-consent
Title: "輸血同意"
Description: "同意取得済みなら true。"
Context: ServiceRequest
* insert FCMeta
* value[x] only boolean

Extension: TransfusionLotNumber
Id: transfusion-lot-number
Title: "製剤のロット番号"
Description: "投与した製剤(バッグ)の製剤番号。MedicationAdministration に付く。"
Context: MedicationAdministration
* insert FCMeta
* value[x] only string

Extension: TransfusionExpiry
Id: transfusion-expiry
Title: "製剤の有効期限"
Description: "出庫したバッグ・採血した自己血の有効期限(日付)。自己血は採血日 + 製剤マスタの有効日数。"
Context: MedicationDispense
* insert FCMeta
* value[x] only date

Extension: TransfusionIrradiated
Id: transfusion-irradiated
Title: "照射の有無"
Description: "出庫したバッグが放射線照射済みなら true。出庫したバッグには必ず付く。"
Context: MedicationDispense
* insert FCMeta
* value[x] only boolean

Extension: TransfusionCrossmatch
Id: transfusion-crossmatch
Title: "交差適合試験の結果"
Description: "出庫したバッグの交差適合試験の結果。coding は transfusion-crossmatch 1 件、text = 表示名。"
Context: MedicationDispense
* insert FCMeta
* value[x] only CodeableConcept
* valueCodeableConcept from TransfusionCrossmatchVS (required)
* valueCodeableConcept.coding 1..1
* valueCodeableConcept.text 1..1

Extension: TransfusionAntigenNegative
Id: transfusion-antigen-negative
Title: "抗原陰性を確認した抗原"
Description: "不規則抗体のある患者に出すバッグで、陰性を確認した赤血球抗原。coding は確認した抗原ごとに 1 件(red-cell-antigen)、text = 「E(-) c(-)」。"
Context: MedicationDispense
* insert FCMeta
* value[x] only CodeableConcept
* valueCodeableConcept from RedCellAntigenVS (required)
* valueCodeableConcept.coding 1..*
* valueCodeableConcept.text 1..1

Extension: TransfusionVerification
Id: transfusion-verification
Title: "輸血の投与時の照合結果"
Description: """輸血の実施入力の前に、患者番号(リストバンド)と製剤ラベルの献血番号を読んでオーダーと照合した結果。施設設定で照合を出すときだけ、実施記録のハブ(Procedure)に付く。

- status = verified(照合済)/ skipped(照合スキップ)。patient = matched(患者番号が一致)/ not-scanned(読んでいない)。
- bag = 一致した製剤番号(1 件ごとに 1 要素、valueString)。
- reason = スキップの理由(transfusion-verification-skip-reason の coding + 補足の text。スキップで理由を選んだときだけ)。
- at = 照合を終えた・スキップした日時。"""
Context: Procedure
* insert FCMeta
* extension contains
    status 1..1 and
    patient 1..1 and
    bag 0..* and
    reason 0..1 and
    at 1..1
* extension[status].value[x] only code
* extension[status].valueCode from TransfusionVerificationStatusVS (required)
* extension[patient].value[x] only code
* extension[patient].valueCode from TransfusionVerificationPatientVS (required)
* extension[bag].value[x] only string
* extension[reason].value[x] only CodeableConcept
* extension[reason].valueCodeableConcept from TransfusionVerificationSkipReasonVS (required)
* extension[at].value[x] only dateTime

Extension: TransfusionReactionTiming
Id: transfusion-reaction-timing
Title: "輸血副作用の時期"
Description: "輸血副作用 Observation の時期。immediate = 実施入力で記録(輸血中〜直後)、delayed = 実施後に追記した遅発性の副作用。"
Context: Observation
* insert FCMeta
* value[x] only code
* valueCode from TransfusionReactionTimingVS (required)

Extension: TransfusionObservationPoint
Id: transfusion-observation-point
Title: "輸血の観察時点"
Description: "輸血の実施入力で記録したバイタル(Observation)の観察時点。投与前・5 分後・15 分後・終了時。"
Context: Observation
* insert FCMeta
* value[x] only code
* valueCode from TransfusionObservationPointVS (required)

Extension: AutologousAppointment
Id: autologous-appointment
Title: "自己血の採血予定"
Description: "自己血の採血記録ハブ(Procedure)から、沿って採血した採血予定(Appointment)への参照。予定に無い臨時の採血には付かない。"
Context: Procedure
* insert FCMeta
* value[x] only Reference
* valueReference only Reference(FC_AutologousCollectionAppointment)

Extension: AutologousPlannedVolume
Id: autologous-planned-volume
Title: "自己血の予定採血量"
Description: "採血予定(Appointment)の予定量。unit = mL(UCUM の system / code は持たない)。"
Context: Appointment
* insert FCMeta
* value[x] only Quantity
* valueQuantity.value 1..1
* valueQuantity.unit 1..1
* valueQuantity.unit = "mL"
