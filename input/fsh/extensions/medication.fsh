// 薬剤(注射・与薬・持参薬・レジメン)の拡張。処方ヘッダの prescription-medication-request は order-common.fsh。

Extension: InjectionSeriesStart
Id: injection-series-start
Title: "注射シリーズの開始日"
Description: "連日注射を日ごとの ServiceRequest に展開したときの、シリーズ全体の開始日。"
Context: ServiceRequest
* insert FCMeta
* value[x] only date

Extension: InjectionSeriesSchedule
Id: injection-series-schedule
Title: "注射シリーズの間隔"
Description: "連日注射の間隔。無ければ毎日。隔日など: repeat.boundsPeriod + period N / periodUnit d。曜日指定: period 1 / periodUnit wk / dayOfWeek。シリーズを継続して日を足したときは、足した日だけが新しい boundsPeriod.end を持つ(既存の日は書き換えない)。"
Context: ServiceRequest
* insert FCMeta
* value[x] only Timing

Extension: InjectionUsageType
Id: injection-usage-type
Title: "投与形態(点滴 / ワンショット)"
Description: "投与形態(点滴 / ワンショット)。"
Context: MedicationRequest.dosageInstruction, ActivityDefinition.dosage
* insert FCMeta
* value[x] only CodeableConcept
* valueCodeableConcept from InjectionUsageTypeVS (required)

Extension: InjectionScheduledPeriod
Id: injection-scheduled-period
Title: "投与予定時間帯"
Description: "投与時刻ごとの開始・終了。終了が開始以前なら翌日に繰り上がる。timing.event に対応して繰り返す。"
Context: MedicationRequest.dosageInstruction
* insert FCMeta
* extension contains
    start 1..1 and
    end 1..1
* extension[start].value[x] only dateTime
* extension[end].value[x] only dateTime

Extension: MedicationScheduleSlot
Id: medication-schedule-slot
Title: "与薬予定の時刻"
Description: "この与薬記録がどの服用予定(用法コードから展開した時刻)に対するものか。"
Context: Procedure
* insert FCMeta
* value[x] only dateTime

Extension: BroughtMedicationInfo
Id: brought-medication-info
Title: "持参薬の情報(登録時)"
Description: "source = 情報源(本人 / 家族 / お薬手帳 / 薬剤情報提供書 / 紹介状)、prescriber = 処方元、broughtQuantity = 持参量。"
Context: MedicationStatement
* insert FCMeta
* extension contains
    source 0..1 and
    prescriber 0..1 and
    broughtQuantity 0..1
* extension[source].value[x] only string
* extension[prescriber].value[x] only string
* extension[broughtQuantity].value[x] only Quantity

Extension: BroughtMedicationIdentification
Id: brought-medication-identification
Title: "持参薬の鑑別(薬剤部)"
Description: "identifiedBy / identifiedAt = 鑑別者と日時、reportedName = 申告名、remainingDays = 残日数(d)、substitution = 院内採用薬の有無、substitute = 代替薬、comment = コメント。"
Context: MedicationStatement
* insert FCMeta
* extension contains
    identifiedBy 1..1 and
    identifiedAt 1..1 and
    reportedName 0..1 and
    remainingDays 0..1 and
    substitution 0..1 and
    substitute 0..1 and
    comment 0..1
* extension[identifiedBy].value[x] only Reference(Practitioner)
* extension[identifiedAt].value[x] only dateTime
* extension[reportedName].value[x] only string
* extension[remainingDays].value[x] only Quantity
* extension[remainingDays].valueQuantity.system = $ucum
* extension[remainingDays].valueQuantity.code = #d
* extension[substitution].value[x] only code
* extension[substitution].valueCode from BroughtMedicationSubstitutionVS (required)
* extension[substitute].value[x] only CodeableConcept
* extension[comment].value[x] only string

Extension: BroughtMedicationDecision
Id: brought-medication-decision
Title: "持参薬の判断(医師)"
Description: "decidedBy / decidedAt = 判断者と日時、convertedOrder = 継続で作った院内処方のヘッダ ServiceRequest。判断の内容は MedicationStatement.statusReason(brought-medication-decision CodeSystem)。"
Context: MedicationStatement
* insert FCMeta
* extension contains
    decidedBy 1..1 and
    decidedAt 1..1 and
    convertedOrder 0..1
* extension[decidedBy].value[x] only Reference(Practitioner)
* extension[decidedAt].value[x] only dateTime
* extension[convertedOrder].value[x] only Reference(ServiceRequest)

Extension: PrescriptionDoseBasis
Id: prescription-dose-basis
Title: "処方の用量の入力区分"
Description: "処方ヘッダに付く。用量を 1 回量で入力した処方だけが valueCode = single を持ち、編集・DO で同じ区分のフォームを開くのに使う。拡張の無い処方は 1 日量で入力したもの。保存される量の形(doseQuantity = 1 回量、rateRatio = 1 日量)は区分によらない。"
Context: ServiceRequest
* insert FCMeta
* value[x] only code
* valueCode from PrescriptionDoseBasisVS (required)

Extension: PromisedPrescription
Id: promised-prescription
Title: "約束処方の構成薬"
Description: "約束処方(院内で決めた薬剤の組み合わせと量に名前を付けたもの)の構成薬の薬剤行に付く。構成薬はそれぞれ通常の薬剤行として同じ RP に並び、code / name = 約束処方のコードと名称、group = RP 内の組の番号(同じ約束処方を 2 回入れても別の組)、amount = 約束処方としての量(内服は 1 日量、頓用は 1 回量、外用などは全量。量が空なら持たない)、ratio = この構成薬の量 ÷ 約束処方の量。請求・調剤・薬剤チェックは構成薬の行をそのまま読み、画面と処方箋は同じ組の行を「約束処方名 + 内訳」にまとめて出す。"
Context: MedicationRequest
* insert FCMeta
* extension contains
    code 1..1 and
    name 1..1 and
    group 1..1 and
    amount 0..1 and
    ratio 1..1
* extension[code].value[x] only string
* extension[name].value[x] only string
* extension[group].value[x] only integer
* extension[amount].value[x] only Quantity
* extension[amount].valueQuantity ^short = "{value, unit}(unit は約束処方マスタの単位名。UCUM の code を持たない)"
* extension[ratio].value[x] only decimal

Extension: Regimen
Id: regimen
Title: "レジメン適用の内容"
Description: "適用時のサイクル日数・治療日数・予定サイクル数、体表面積・身長・体重、中止・完了の記録。plannedCycles が無ければ継続(クール数を決めない)。"
Context: ServiceRequest
* insert FCMeta
* extension contains
    cycleDays 1..1 and
    treatmentDays 1..1 and
    plannedCycles 0..1 and
    bsa 0..1 and
    height 0..1 and
    weight 0..1 and
    discontinuationReason 0..1 and
    discontinuationNote 0..1 and
    discontinuedOn 0..1 and
    completedOn 0..1
* extension[cycleDays].value[x] only integer
* extension[treatmentDays].value[x] only integer
* extension[plannedCycles].value[x] only integer
* extension[bsa].value[x] only decimal
* extension[height].value[x] only decimal
* extension[weight].value[x] only decimal
* extension[discontinuationReason].value[x] only code
* extension[discontinuationReason].valueCode from RegimenDiscontinuationReasonVS (required)
* extension[discontinuationNote].value[x] only string
* extension[discontinuedOn].value[x] only date
* extension[completedOn].value[x] only date

Extension: RegimenOrder
Id: regimen-order
Title: "レジメンの日オーダーの印"
Description: "レジメン適用から出した日オーダー(注射・処方の ServiceRequest)に付く。regimen = 適用ヘッダ、cycle / day = サイクルと Day、code / name = レジメンコードと名前、reduction = 減量の記録、bsa / height / weight = そのクールの投与量の算出に使った体表面積・身長・体重(値のあるものだけ)。"
Context: ServiceRequest
* insert FCMeta
* extension contains
    regimen 1..1 and
    cycle 1..1 and
    day 1..1 and
    code 0..1 and
    name 0..1 and
    reduction 0..1 and
    bsa 0..1 and
    height 0..1 and
    weight 0..1
* extension[regimen].value[x] only Reference(ServiceRequest)
* extension[cycle].value[x] only integer
* extension[day].value[x] only integer
* extension[code].value[x] only string
* extension[name].value[x] only string
* extension[reduction].value[x] only string
* extension[bsa].value[x] only decimal
* extension[height].value[x] only decimal
* extension[weight].value[x] only decimal

Extension: RegimenDose
Id: regimen-dose
Title: "レジメンの薬剤の投与量計算"
Description: "日オーダーの各 MedicationRequest に付く。drug = レジメン薬剤 id(backend)、ratio = 投与率(%)、bsa = 登録したときの体表面積(累積投与量 mg/m² の積算に使う)、amount / unit = 計算した量、packs = 本数。"
Context: MedicationRequest
* insert FCMeta
* extension contains
    drug 1..1 and
    ratio 0..1 and
    bsa 0..1 and
    amount 0..1 and
    unit 0..1 and
    packs 0..1
* extension[drug].value[x] only integer
* extension[ratio].value[x] only decimal
* extension[bsa].value[x] only decimal
* extension[amount].value[x] only decimal
* extension[unit].value[x] only string
* extension[packs].value[x] only decimal

Extension: InsulinScale
Id: insulin-scale
Title: "インスリンのスケール指示"
Description: """インスリンの血糖・食事量・フリースケール。注射の薬剤行の dosageInstruction[0] に付く。

- kind = 種別(insulin-scale-kind)。set = 写した元のスケールセット(写したまま行を直していないときだけ)。
- row = スケールの 1 行(血糖・食事量は low の小さい順、フリーは入力した順)。low / high = 幅(両端を含む整数。片側は無くてよい)、condition = フリースケールの条件、dose = その行で施行する単位(UCUM [iU]。単位指定 + スケールでは基本量への上乗せ)、note = 「Dr コール」など。
- 単位指定 + スケールでは doseAndRate.doseQuantity が基本量。スケールのみでは doseQuantity を持たず、doseAndRate.doseRange に施行量の最小〜最大を入れる。dosageInstruction.text にはスケールの要約を足す。"""
Context: MedicationRequest.dosageInstruction
* insert FCMeta
* extension contains
    kind 1..1 and
    set 0..1 and
    row 1..*
* extension[kind].value[x] only Coding
* extension[kind].valueCoding from InsulinScaleKindVS (required)
* extension[set].value[x] only Coding
* extension[set].valueCoding.system = "http://fhir-client.local/CodeSystem/insulin-scale-set"
* extension[row].extension contains
    low 0..1 and
    high 0..1 and
    condition 0..1 and
    dose 0..1 and
    note 0..1
* extension[row].extension[low].value[x] only decimal
* extension[row].extension[high].value[x] only decimal
* extension[row].extension[condition].value[x] only string
* extension[row].extension[dose].value[x] only Quantity
* extension[row].extension[dose].valueQuantity.system = $ucum
* extension[row].extension[dose].valueQuantity.code = #[iU]
* extension[row].extension[note].value[x] only string

Extension: MedicationLotNumber
Id: medication-lot-number
Title: "薬剤のロット番号"
Description: "投与した薬剤のロット番号(特定生物由来製剤など、薬剤付加情報マスタでロット管理にした薬)。注射・処置・手術・内視鏡・放射線の実施入力と、ロット管理画面の後入力で付く。値は NFKC で正規化し前後の空白を落とす。Medication.batch は使わない(薬は medicationCodeableConcept に持ち contained Medication を作らないため)。輸血の製剤番号(transfusion-lot-number)と同じ作法で、上流サーバーの lot-number 検索は両方の拡張を引く。"
Context: MedicationAdministration
* insert FCMeta
* value[x] only string

Extension: InjectionVerification
Id: injection-verification
Title: "注射の3点認証の照合結果"
Description: """注射の実施入力の前に、患者番号(リストバンド・注射ラベル)と注射ラベルの RP バーコードを読んでオーダーと照合した結果。施設設定で照合を出すときだけ、実施のハブ(Procedure)に付く。実施者はログイン中の医療従事者で代替する。

- status = verified(照合済)/ skipped(スキップ)。patient = matched(患者番号が一致)/ not-scanned(読んでいない)。performer = login(実施者がログイン中の医療従事者)/ missing(ログインに医療従事者が紐づかない)。
- rp = 一致した RP 番号(1 件ごとに 1 要素、valueString)。
- reason = スキップの理由(injection-verification-skip-reason の coding + 補足の text。スキップで理由を選んだときだけ)。
- at = 照合を終えた・スキップした日時。"""
Context: Procedure
* insert FCMeta
* extension contains
    status 1..1 and
    patient 1..1 and
    performer 1..1 and
    rp 0..* and
    reason 0..1 and
    at 1..1
* extension[status].value[x] only code
* extension[status].valueCode from InjectionVerificationStatusVS (required)
* extension[patient].value[x] only code
* extension[patient].valueCode from InjectionVerificationPatientVS (required)
* extension[performer].value[x] only code
* extension[performer].valueCode from InjectionVerificationPerformerVS (required)
* extension[rp].value[x] only string
* extension[reason].value[x] only CodeableConcept
* extension[reason].valueCodeableConcept from InjectionVerificationSkipReasonVS (required)
* extension[at].value[x] only dateTime
