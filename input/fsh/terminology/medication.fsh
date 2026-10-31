// 薬剤(処方・注射・持参薬・レジメン)の CodeSystem。

CodeSystem: MedicineCodeCS
Id: medicine-code
Title: "医薬品コード(レセプト電算)"
Description: "レセプト電算処理システムの医薬品コード(9 桁、先頭 6)。院内の医薬品マスタから転記し、YJ コード(http://capstandard.jp/iyaku.info/CodeSystem/YJ-code)と並べて入れる。"
* insert MasterCS

CodeSystem: MedicineUsageCS
Id: medicine-usage
Title: "用法コード(JAMI 16 桁)"
Description: "JAMI 標準用法コード(16 桁)。院内の用法マスタから転記する。3 桁目が 5 なら頓用(asNeededBoolean = true、timing.repeat.count = 回数)。"
* insert MasterCS

CodeSystem: MedicineUsageBasicCategoryCS
Id: medicine-usage-basic-category
Title: "用法の基本区分"
Description: "code = 用法マスタの basic_usage_category_code、display = 内服 / 外用 / 注射 / 注入。"
* insert MasterCS

CodeSystem: InjectionCategoryCS
Id: injection-category
Title: "注射区分"
Description: "注射オーダー ServiceRequest.category の 3 番目。入院は regular / temporary / emergency、外来は outpatient。"
* insert EnumCS
* #regular "定時"
* #temporary "臨時"
* #emergency "緊急"
* #outpatient "外来"

ValueSet: InjectionCategoryVS
Id: injection-category-vs
Title: "注射区分 ValueSet"
Description: "注射区分 ValueSet。"
* insert AllOf(InjectionCategoryCS)

CodeSystem: InjectionUsageTypeCS
Id: injection-usage-type
Title: "注射の投与形態"
Description: "注射の投与形態のコード。"
* insert EnumCS
* #drip "点滴"
* #one-shot "ワンショット"

ValueSet: InjectionUsageTypeVS
Id: injection-usage-type-vs
Title: "注射の投与形態 ValueSet"
Description: "注射の投与形態 ValueSet。"
* insert AllOf(InjectionUsageTypeCS)

CodeSystem: InjectionLineCS
Id: injection-line
Title: "注射ルート"
Description: "JP Core の JP_MedicationDosage_Line 拡張の valueCodeableConcept。"
* insert EnumCS
* #peripheral "末梢ルート"
* #peripheral-side "末梢ルート(側管)"
* #central "中心静脈ルート"
* #central-side "中心静脈ルート(側管)"

ValueSet: InjectionLineVS
Id: injection-line-vs
Title: "注射ルート ValueSet"
Description: "注射ルート ValueSet。"
* insert AllOf(InjectionLineCS)

CodeSystem: BroughtMedicationDecisionCS
Id: brought-medication-decision
Title: "持参薬の判断"
Description: "持参薬 MedicationStatement.statusReason。continue → status active、hold → on-hold、stop → stopped。"
* insert EnumCS
* #continue "継続"
* #hold "休止"
* #stop "中止"

ValueSet: BroughtMedicationDecisionVS
Id: brought-medication-decision-vs
Title: "持参薬の判断 ValueSet"
Description: "持参薬の判断 ValueSet。"
* insert AllOf(BroughtMedicationDecisionCS)

CodeSystem: RegimenCS
Id: regimen
Title: "化学療法レジメン(院内マスタ)"
Description: "code = backend のレジメンマスタの regimen_code。レジメン適用 ServiceRequest.code。"
* insert MasterCS

CodeSystem: InsulinScaleKindCS
Id: insulin-scale-kind
Title: "インスリンスケールの種別"
Description: "insulin-scale 拡張の kind。glucose = 血糖(mg/dL)、meal = 食事量(主食の摂取量 %)で、測った値で行が決まる。free = フリースケール(行ごとの条件を文で書き、実施入力で行を選ぶ)。"
* insert EnumCS
* #glucose "血糖"
* #meal "食事量"
* #free "フリー"

ValueSet: InsulinScaleKindVS
Id: insulin-scale-kind-vs
Title: "インスリンスケールの種別 ValueSet"
Description: "インスリンスケールの種別 ValueSet。"
* insert AllOf(InsulinScaleKindCS)

CodeSystem: InsulinScaleSetCS
Id: insulin-scale-set
Title: "インスリンスケールセット(院内マスタ)"
Description: "code = backend のスケールセットの id、display = セット名。insulin-scale 拡張の set(セットから写したまま行を直していないときだけ付く)。"
* insert MasterCS

CodeSystem: RxInquiryAnswerCS
Id: rx-inquiry-answer
Title: "疑義照会の回答区分"
Description: "疑義照会 Task(rx-inquiry)の output「回答区分」。"
* insert EnumCS
* #as-ordered "処方どおり"
* #pharmacy-change "薬剤部で変更してよい"
* #order-change "処方を変更する"

ValueSet: RxInquiryAnswerVS
Id: rx-inquiry-answer-vs
Title: "疑義照会の回答区分 ValueSet"
Description: "疑義照会の回答区分 ValueSet。"
* insert AllOf(RxInquiryAnswerCS)

CodeSystem: RxHoldReasonCS
Id: rx-hold-reason
Title: "調剤・注射の進捗を止めている理由"
Description: "調剤・注射の進捗 Task が on-hold のときの statusReason。inquiry = 疑義照会の回答待ち、order-change = 回答を受けた処方の変更待ち。"
* insert EnumCS
* #inquiry "照会中"
* #order-change "処方変更待ち"

ValueSet: RxHoldReasonVS
Id: rx-hold-reason-vs
Title: "調剤・注射の進捗を止めている理由 ValueSet"
Description: "調剤・注射の進捗を止めている理由 ValueSet。"
* insert AllOf(RxHoldReasonCS)

CodeSystem: SubstitutionNotAllowedReasonCS
Id: substitution-not-allowed-reason
Title: "後発品変更不可の理由"
Description: "処方の薬剤行 MedicationRequest.substitution.reason。処方箋(様式第2号)の「変更不可(医療上必要)」と「患者希望」の列のどちらか。substitution.allowedCodeableConcept は JP Core の変更可否コード 1(後発品変更不可)で、理由をこちらで区別する。"
* insert EnumCS
* #medical-necessity "医療上必要"
* #patient-request "患者希望"

ValueSet: SubstitutionNotAllowedReasonVS
Id: substitution-not-allowed-reason-vs
Title: "後発品変更不可の理由 ValueSet"
Description: "後発品変更不可の理由 ValueSet。"
* insert AllOf(SubstitutionNotAllowedReasonCS)

CodeSystem: InjectionVerificationSkipReasonCS
Id: injection-verification-skip-reason
Title: "注射の3点認証をスキップした理由"
Description: "injection-verification 拡張の reason。"
* insert EnumCS
* #emergency "緊急・急変"
* #no-wristband "リストバンド未装着・読取不可"
* #no-label "ラベル未発行・読取不可"
* #scanner-unavailable "リーダー不調"
* #no-practitioner "ログインに医療従事者が無い"
* #other "その他"

ValueSet: InjectionVerificationSkipReasonVS
Id: injection-verification-skip-reason-vs
Title: "注射の3点認証をスキップした理由 ValueSet"
Description: "注射の3点認証をスキップした理由 ValueSet。"
* insert AllOf(InjectionVerificationSkipReasonCS)

CodeSystem: RxVerificationResultCS
Id: rx-verification-result
Title: "処方監査の結果"
Description: "処方監査 Task(rx-verification)の output「監査結果」。"
* insert EnumCS
* #no-issue "問題なし"
* #intervened "介入あり"

ValueSet: RxVerificationResultVS
Id: rx-verification-result-vs
Title: "処方監査の結果 ValueSet"
Description: "処方監査の結果 ValueSet。"
* insert AllOf(RxVerificationResultCS)

CodeSystem: RxInterventionOutcomeCS
Id: rx-intervention-outcome
Title: "薬剤師の介入に対する処方医の対応"
Description: "処方監査 Task(rx-verification)の output「処方医の対応」。"
* insert EnumCS
* #order-changed "処方変更"
* #unchanged "変更なし"
* #cancelled "中止"

ValueSet: RxInterventionOutcomeVS
Id: rx-intervention-outcome-vs
Title: "薬剤師の介入に対する処方医の対応 ValueSet"
Description: "薬剤師の介入に対する処方医の対応 ValueSet。"
* insert AllOf(RxInterventionOutcomeCS)

CodeSystem: PharmacistInterventionTypeCS
Id: pharmacist-intervention-type
Title: "薬剤師の介入種別"
Description: "処方監査 Task(rx-verification)の output「介入種別」。backend のマスタ(pharmacist_intervention_types。seed は dose 用量 / interaction 相互作用 / duplication 重複投与 / renal 腎機能 / hepatic 肝機能 / allergy アレルギー・禁忌 / usage 用法・投与経路 / duration 投与期間・日数 / compatibility 配合変化 / other その他)で、code と display はマスタのコードと名称。"
* insert MasterCS
