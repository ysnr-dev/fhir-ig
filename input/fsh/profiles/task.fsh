// Task: 部門進捗 Task(オーダーの部門側の進捗)と通知 Task(担当者宛の通知)。

// ---- status の部分集合 ----

ValueSet: FCTaskStatusBasicVS
Id: fc-task-status-basic-vs
Title: "部門 Task の状態(基本 4 状態)"
Description: "requested 依頼済 / accepted 受付済 / completed 実施済 / cancelled 中止"
* insert FCMeta
* $task-status#requested
* $task-status#accepted
* $task-status#completed
* $task-status#cancelled

ValueSet: FCTaskStatusInProgressVS
Id: fc-task-status-in-progress-vs
Title: "部門 Task の状態(作業中あり)"
Description: "requested / accepted / in-progress / completed / cancelled。in-progress の意味は種別ごと(手術: 入室中、輸血: 出庫済、調剤: 調剤済、注射: 払出済)。"
* insert FCMeta
* $task-status#requested
* $task-status#accepted
* $task-status#in-progress
* $task-status#completed
* $task-status#cancelled

ValueSet: FCTaskStatusRadiotherapyVS
Id: fc-task-status-radiotherapy-vs
Title: "放射線治療 Task の状態"
Description: "requested 処方済 / accepted 計画中 / in-progress 治療中 / on-hold 休止 / completed 終了 / cancelled 中止"
* insert FCMeta
* $task-status#requested
* $task-status#accepted
* $task-status#in-progress
* $task-status#on-hold
* $task-status#completed
* $task-status#cancelled

ValueSet: FCTaskStatusRxVS
Id: fc-task-status-rx-vs
Title: "調剤・注射 Task の状態"
Description: "調剤・注射の進捗 Task の状態。作業中(in-progress)に加えて、疑義照会の間の on-hold(照会中・処方変更待ち)がある。"
* insert FCMeta
* $task-status#requested
* $task-status#accepted
* $task-status#on-hold
* $task-status#in-progress
* $task-status#completed
* $task-status#cancelled

ValueSet: FCTaskStatusNursingVS
Id: fc-task-status-nursing-vs
Title: "看護指示 Task の状態"
Description: "requested 指示受け待ち / accepted 指示受け済 / cancelled 中止"
* insert FCMeta
* $task-status#requested
* $task-status#accepted
* $task-status#cancelled

ValueSet: FCTaskStatusNotificationVS
Id: fc-task-status-notification-vs
Title: "通知 Task の状態"
Description: "requested 未対応 / completed 対応済 / cancelled 取消"
* insert FCMeta
* $task-status#requested
* $task-status#completed
* $task-status#cancelled

ValueSet: FCTaskStatusReviewVS
Id: fc-task-status-review-vs
Title: "持参薬鑑別 Task の状態"
Description: "requested / in-progress 鑑別中 / completed / cancelled"
* insert FCMeta
* $task-status#requested
* $task-status#in-progress
* $task-status#completed
* $task-status#cancelled

ValueSet: FCTaskStatusRegimenDecisionVS
Id: fc-task-status-regimen-decision-vs
Title: "化学療法の投与可否 Task の状態"
Description: "completed 実施可 / cancelled 取消"
* insert FCMeta
* $task-status#completed
* $task-status#cancelled

// ---- 部門進捗 Task ----

Profile: FC_DepartmentTask
Parent: Task
Id: fc-department-task
Title: "部門進捗 Task(共通)"
Description: """オーダー(focus)の部門側の進捗。

- Task が存在しない = requested。最初の状態変更で作られる(看護指示は登録時に requested で作る。放射線検査の即時実施・処置の即実施・日程未定のまま入室した手術は、最初から completed / in-progress で作る)。
- intent = filler-order。code = Task 種別(task-code)。focus = ヘッダ ServiceRequest(同じ Bundle で登録するときは urn:uuid)。for = 患者。
- priority / requester はオーダーから複製。authoredOn / lastModified を持つ。
- executionPeriod: accepted / in-progress / on-hold で start(最初に受け付けた時刻を保つ)、completed で end が加わる。requested / cancelled では持たない。
- 部門一覧で中止(cancelled)にするときは、同じ transaction でヘッダ ServiceRequest の status を active → revoked にする(処方・注射は薬剤行の MedicationRequest も active → cancelled)。中止取消など cancelled 以外へ動かすと active に戻す。中止したオーダーを編集しても revoked(薬剤行は cancelled)のまま書く。
- owner は看護指示と服薬指導(担当薬剤師)以外は持たない。businessStatus / input / 拡張は持たない。"""
* insert FCMeta
* ^abstract = true
* intent = #filler-order
* code 1..1 MS
* code from TaskCodeVS (required)
* code.coding 1..1
* focus 1..1 MS
* focus only Reference(ServiceRequest)
* for 1..1 MS
* for only Reference(FC_Patient)
* authoredOn 1..1
* lastModified 1..1
* requester only Reference(FC_Practitioner)
* owner only Reference(FC_Practitioner)
* executionPeriod MS
* input 0..0
* businessStatus 0..0

Profile: FC_LabExamTask
Parent: FC_DepartmentTask
Id: fc-lab-exam-task
Title: "検体検査 進捗 Task"
Description: "検体検査 進捗 Task。"
* code = $task-code#lab-exam "検体検査"
* status from FCTaskStatusBasicVS (required)
* focus only Reference(FC_LabOrderHeader)

Profile: FC_RadExamTask
Parent: FC_DepartmentTask
Id: fc-rad-exam-task
Title: "放射線検査 進捗 Task"
Description: "放射線検査の進捗。実施登録と同時に completed になる。「即時実施」(検査を実施してから登録)では completed の Task がオーダーと同じ transaction で作られ、focus は urn:uuid。"
* code = $task-code#rad-exam "放射線検査"
* status from FCTaskStatusBasicVS (required)
* focus only Reference(FC_RadOrderHeader)

Profile: FC_RadiotherapyTask
Parent: FC_DepartmentTask
Id: fc-radiotherapy-task
Title: "放射線治療 進捗 Task"
Description: "放射線治療の進捗。状態変更は処方 ServiceRequest.status(active / on-hold / completed / revoked)と同じ transaction で行う。"
* code = $task-code#radiotherapy "放射線治療"
* status from FCTaskStatusRadiotherapyVS (required)
* focus only Reference(FC_RadiotherapyOrder)

Profile: FC_EndoscopyExamTask
Parent: FC_DepartmentTask
Id: fc-endoscopy-exam-task
Title: "内視鏡 進捗 Task"
Description: "内視鏡 進捗 Task。"
* code = $task-code#endoscopy-exam "内視鏡"
* status from FCTaskStatusBasicVS (required)
* focus only Reference(FC_EndoscopyOrderHeader)

Profile: FC_PhysioExamTask
Parent: FC_DepartmentTask
Id: fc-physio-exam-task
Title: "生理検査 進捗 Task"
Description: "生理検査 進捗 Task。"
* code = $task-code#physio-exam "生理検査"
* status from FCTaskStatusBasicVS (required)
* focus only Reference(FC_PhysioOrderHeader)

Profile: FC_PathoExamTask
Parent: FC_DepartmentTask
Id: fc-patho-exam-task
Title: "病理検査 進捗 Task"
Description: "病理検査の進捗。requested 依頼済 / accepted 受付済 / completed 検査済 / cancelled 中止。accepted へは病理受付で進め、オーダーへの病理受付番号の付与と容器(FC_PathoContainerSpecimen)の到着の記録と同じ transaction で書く。"
* code = $task-code#patho-exam "病理検査"
* status from FCTaskStatusBasicVS (required)
* focus only Reference(FC_PathoOrderHeader)

Profile: FC_MicroExamTask
Parent: FC_DepartmentTask
Id: fc-micro-exam-task
Title: "細菌検査 進捗 Task"
Description: "細菌検査の進捗。requested 依頼済 / accepted 受付済 / completed 報告済 / cancelled 中止。検体到着確認で容器(FC_MicroContainerSpecimen)がすべて届くと、最後の容器の到着と同じ transaction で accepted にする(一覧の操作でも受け付けられる)。結果の保存と同じ transaction で、最終報告なら completed、中間報告なら accepted に進め、結果を消すと completed から accepted に戻す(cancelled は結果の保存では動かさない)。中間報告の段階は Task に持たず、結果の DiagnosticReport.status で表す。"
* code = $task-code#micro-exam "細菌検査"
* status from FCTaskStatusBasicVS (required)
* focus only Reference(FC_MicroOrderHeader)

Profile: FC_SurgeryTask
Parent: FC_DepartmentTask
Id: fc-surgery-task
Title: "手術 進捗 Task"
Description: "requested 申込済 / accepted 受付済 / in-progress 入室中 / completed 実施済 / cancelled 中止。"
* code = $task-code#surgery "手術"
* status from FCTaskStatusInProgressVS (required)
* focus only Reference(FC_SurgeryOrderHeader)

Profile: FC_TreatmentTask
Parent: FC_DepartmentTask
Id: fc-treatment-task
Title: "処置 進捗 Task"
Description: "処置の進捗。実施登録と同時に completed になる。「即実施」(オーダー登録と同時に実施を入力)では、オーダー・実施記録・completed の Task を同じ transaction で作り、focus は urn:uuid。実施入力をしない項目だけのオーダーでは実施記録を作らず Task だけ completed にする。"
* code = $task-code#treatment "処置"
* status from FCTaskStatusBasicVS (required)
* focus only Reference(FC_TreatmentOrderHeader)

Profile: FC_RehabTask
Parent: FC_DepartmentTask
Id: fc-rehab-task
Title: "リハビリ 進捗 Task"
Description: "requested 依頼済 / accepted 実施中(期間中はこのまま)/ completed 終了 / cancelled 中止。"
* code = $task-code#rehab "リハビリ"
* status from FCTaskStatusBasicVS (required)
* focus only Reference(FC_RehabOrder)

Profile: FC_ConsultTask
Parent: FC_DepartmentTask
Id: fc-consult-task
Title: "他科依頼 進捗 Task"
Description: "requested 依頼済 / accepted 対応中 / completed 回答済 / cancelled 取消。他科依頼 ServiceRequest.status と連動する。"
* code = $task-code#consult "他科依頼"
* status from FCTaskStatusBasicVS (required)
* focus only Reference(FC_ConsultOrder)

Profile: FC_NursingTask
Parent: FC_DepartmentTask
Id: fc-nursing-task
Title: "看護指示 Task(指示受け)"
Description: "看護指示の指示受け。登録時に requested で作られ、指示受けで accepted。owner = 指示受けした看護師。看護計画から展開した指示は登録時から accepted(owner = 出した看護師)。"
* code = $task-code#nursing "看護指示"
* status from FCTaskStatusNursingVS (required)
* focus only Reference(FC_NursingOrder)
* owner MS

Profile: FC_TransfusionTask
Parent: FC_DepartmentTask
Id: fc-transfusion-task
Title: "輸血 進捗 Task"
Description: "requested 依頼済 / accepted 受付済 / in-progress 出庫済 / completed 実施済 / cancelled 中止。"
* code = $task-code#transfusion "輸血"
* status from FCTaskStatusInProgressVS (required)
* focus only Reference(FC_TransfusionOrderHeader)

Profile: FC_NutritionGuidanceTask
Parent: FC_DepartmentTask
Id: fc-nutrition-guidance-task
Title: "栄養指導 進捗 Task"
Description: "requested 依頼済 / accepted 実施中 / completed 終了 / cancelled 中止。"
* code = $task-code#nutrition-guidance "栄養指導"
* status from FCTaskStatusBasicVS (required)
* focus only Reference(FC_NutritionGuidanceOrder)

Profile: FC_MedicationGuidanceTask
Parent: FC_DepartmentTask
Id: fc-medication-guidance-task
Title: "服薬指導 進捗 Task"
Description: "薬剤部の受け入れ状態。requested 依頼済 / accepted 実施中(期間中ずっとこの状態で指導が積み上がる)/ completed 終了 / cancelled 中止。owner = 担当薬剤師(受け持つ人。実施した人は Procedure.performer で別人のこともある)。担当を決めたときに Task が無ければ requested のまま作る。"
* code = $task-code#medication-guidance "服薬指導"
* status from FCTaskStatusBasicVS (required)
* focus only Reference(FC_MedicationGuidanceOrder)
* owner 0..1 MS

Profile: FC_RxDispenseTask
Parent: FC_DepartmentTask
Id: fc-rx-dispense-task
Title: "調剤 進捗 Task"
Description: "処方の調剤進捗。requested 依頼済 / accepted 受付済(処方箋発行)/ on-hold 照会中・処方変更待ち / in-progress 調剤済 / completed 実施済 / cancelled 中止。疑義照会は通知 Task(rx-inquiry)で持ち、回答を待つ間は on-hold にする(statusReason = rx-hold-reason)。executionPeriod.start は最初に受付または調剤した時刻で、end は completed のときだけ持つ(受付済・照会中・調剤済では start だけ)。statusReason.text = レジメンの日オーダーを中止した理由(cancelled のとき)。"
* code = $task-code#rx-dispense "調剤"
* status from FCTaskStatusRxVS (required)
* focus only Reference(FC_PrescriptionOrder)
* note ^short = "疑義照会の記録(疑義照会の通知を使う前に書かれたもの。読むだけ)"
* statusReason ^short = "on-hold では止めている理由(rx-hold-reason)、cancelled ではレジメンの日オーダーを中止した理由(text だけ。中止取消で消える)"
* statusReason.coding from RxHoldReasonVS (required)

Profile: FC_InjectionTask
Parent: FC_DepartmentTask
Id: fc-injection-task
Title: "注射 進捗 Task"
Description: "注射(1 日分の ServiceRequest)の進捗。requested 依頼済 / accepted 受付済 / on-hold 照会中・処方変更待ち / in-progress 払出済 / completed 実施済 / cancelled 中止。実施記録の数が timing.event の数に達したら completed。疑義照会の回答を待つ間は on-hold(statusReason = rx-hold-reason)。statusReason.text = レジメンの日オーダーを中止した理由(cancelled のとき)。"
* code = $task-code#injection "注射"
* status from FCTaskStatusRxVS (required)
* focus only Reference(FC_InjectionOrder)
* note ^short = "疑義照会の記録(疑義照会の通知を使う前に書かれたもの。読むだけ)"
* statusReason ^short = "on-hold では止めている理由(rx-hold-reason)、cancelled ではレジメンの日オーダーを中止した理由(text だけ。中止取消で消える)"
* statusReason.coding from RxHoldReasonVS (required)

Profile: FC_BroughtMedReviewTask
Parent: Task
Id: fc-brought-med-review-task
Title: "持参薬鑑別 Task"
Description: "薬剤部の持参薬鑑別の作業 Task。intent = order。focus と encounter = 入院 Encounter。input: 病棟(valueString)、入院日(valueDate)。owner = 薬剤師。入院中に持参薬を登録すると作られる。"
* insert FCMeta
* intent = #order
* code 1..1
* code = $task-code#brought-med-review "持参薬鑑別"
* status from FCTaskStatusReviewVS (required)
* focus 1..1
* focus only Reference(FC_InpatientEncounter)
* encounter 1..1
* encounter only Reference(FC_InpatientEncounter)
* for 1..1
* for only Reference(FC_Patient)
* owner only Reference(FC_Practitioner)
* insert TaskInputSlicing
* input contains
    ward 0..1 and
    admissionDate 0..1
* input[ward].type.text = "病棟"
* input[ward].value[x] only string
* input[admissionDate].type.text = "入院日"
* input[admissionDate].value[x] only date

// ---- 通知 Task ----

Profile: FC_NotificationTask
Parent: Task
Id: fc-notification-task
Title: "通知 Task(共通)"
Description: """担当者宛の通知。

- status: requested 未対応 / completed 対応済 / cancelled 取消。intent = filler-order。
- priority は重要度(alert → stat、caution → urgent、info → routine)。
- code = 通知種別(task-code)。focus = 通知の対象、for = 患者、owner = 宛先の職員(宛先が決まらなければ無し)、requester = 発生させた職員、basedOn = 関連するオーダー。
- authoredOn = 最初に作った時刻、lastModified = 最後に書いた時刻(内容が変わって未対応に戻したときも更新する)。
- input[] は type.text をキーにした付帯情報(種別ごとに定義)。restriction.period.end = 期限。
- 対応済みにするとき executionPeriod と note(authorReference / time / text)が付く。"""
* insert FCMeta
* ^abstract = true
* intent = #filler-order
* status from FCTaskStatusNotificationVS (required)
* priority 1..1 MS
* code 1..1 MS
* code from TaskCodeVS (required)
* code.coding 1..1
* focus 1..1 MS
* for 1..1 MS
* for only Reference(FC_Patient)
* owner 0..1 MS
* owner only Reference(FC_Practitioner)
* owner ^short = "宛先の職員。宛先が決まらないとき(オーダーに紐付かない結果の緊急異常値・検査結果確認、主治医のいない入院の持参薬鑑別済)は無し"
* requester only Reference(FC_Practitioner)
* authoredOn 1..1
* lastModified 1..1
* description MS
* restriction.period.end ^short = "期限"

// input を type.text でスライスする(具象プロファイルごとに宣言する。親で宣言して子で contains すると
// IG Publisher のスナップショット生成が壊れる)。
RuleSet: TaskInputSlicing
* input ^slicing.discriminator[0].type = #value
* input ^slicing.discriminator[0].path = "type.text"
* input ^slicing.rules = #open

Profile: FC_OrderApprovalTask
Parent: FC_NotificationTask
Id: fc-order-approval-task
Title: "オーダー承認 通知"
Description: "承認(確認)が要るオーダーの承認依頼。代行入力では owner = 依頼医(承認者)の 1 件。研修医・学生が自分の指示として入れたオーダー(来歴の author に trainee-level の role)では、その人が仰ぐ指導医ごとに 1 件ずつ作り(指導医が登録されていなければ作らない)、誰かが承認すると残りを取り下げる(cancelled)。focus = オーダーの Provenance、requester = 入力者、basedOn = ヘッダ ServiceRequest。description = 「種別の活動（入力: 氏名）」、研修医の活動は「（研修医: 氏名）」。input: 活動(valueCode = Provenance.activity)、種別(valueCode、複数)、対象オーダー(valueReference、複数)、開始日 / 依頼 / セット(valueString)、研修医(valueString、研修医・学生の活動だけ)。backend の backfill(notifications.rake)も同じ形で作る。"
* code = $task-code#order-approval "オーダー承認"
* focus only Reference(FC_OrderProvenance)
* basedOn only Reference(ServiceRequest)
* insert TaskInputSlicing
* input contains
    activity 0..1 and
    kind 0..* and
    order 0..* and
    startDate 0..1 and
    request 0..1 and
    orderSet 0..1 and
    trainee 0..1
* input[activity].type.text = "活動"
* input[activity].value[x] only code
* input[kind].type.text = "種別"
* input[kind].value[x] only code
* input[order].type.text = "対象オーダー"
* input[order].value[x] only Reference(ServiceRequest)
* input[startDate].type.text = "開始日"
* input[startDate].value[x] only string
* input[request].type.text = "依頼"
* input[request].value[x] only string
* input[orderSet].type.text = "セット"
* input[orderSet].value[x] only string
* input[trainee].type.text = "研修医"
* input[trainee].value[x] only string

Profile: FC_BroughtMedIdentifiedTask
Parent: FC_NotificationTask
Id: fc-brought-med-identified-task
Title: "持参薬鑑別済 通知"
Description: "薬剤部の鑑別が終わったことを入院の主治医に知らせる(主治医がいなければ owner 無し)。focus と encounter = 入院。description = 「持参薬 N 剤の鑑別が済みました(判断待ち M 剤)」。input: 入院(valueReference)、入院日(valueDate)、剤数(valueInteger)、判断待ち(valueInteger)。"
* code = $task-code#brought-med-identified "持参薬鑑別済"
* focus only Reference(FC_InpatientEncounter)
* encounter only Reference(FC_InpatientEncounter)
* insert TaskInputSlicing
* input contains
    admission 0..1 and
    admissionDate 0..1 and
    drugCount 0..1 and
    pendingCount 0..1
* input[admission].type.text = "入院"
* input[admission].value[x] only Reference(Encounter)
* input[admissionDate].type.text = "入院日"
* input[admissionDate].value[x] only date
* input[drugCount].type.text = "剤数"
* input[drugCount].value[x] only integer
* input[pendingCount].type.text = "判断待ち"
* input[pendingCount].value[x] only integer

Profile: FC_DocumentDueTask
Parent: FC_NotificationTask
Id: fc-document-due-task
Title: "文書作成 督促"
Description: """文書作成の督促。restriction.period.end = 期限(日付のみ)。文書の種類は input の 文書(valueCode)で分ける。

- 退院時サマリー(discharge-summary): 退院の transaction で作る。focus と encounter = 入院、owner = 主治医。input: 文書名、入院(valueReference)、退院日 / 期限(valueDate)。サマリーの確定で completed。
- 指導・管理料の要件の文書(document-template): 要件の文書が足りない項目を算定した transaction で、項目ごとに作る。focus = 指導・管理料のヘッダ(encounter は持たない)、owner = 指示医師。description = 「{文書名} 未作成({算定項目} {算定日}、期限 {期限})」。input: 文書名、テンプレート(valueString、待っている文書テンプレートの code。要件のテンプレートの数だけ)、算定項目(valueString、名称)、算定コード(valueString、レセ電算コード)、算定日 / 期限(valueDate)。期限は算定日 + 施設設定の日数。そのテンプレートの文書を文書作成で作った transaction で completed。"""
* code = $task-code#document-due "文書作成"
* focus only Reference(FC_InpatientEncounter or FC_MedicalManagementOrder)
* encounter only Reference(FC_InpatientEncounter)
* insert TaskInputSlicing
* input contains
    document 1..1 and
    documentName 0..1 and
    template 0..* and
    feeItem 0..1 and
    feeCode 0..1 and
    billingDate 0..1 and
    admission 0..1 and
    dischargeDate 0..1 and
    dueDate 0..1
* input[document].type.text = "文書"
* input[document].value[x] only code
* input[documentName].type.text = "文書名"
* input[documentName].value[x] only string
* input[template].type.text = "テンプレート"
* input[template].value[x] only string
* input[feeItem].type.text = "算定項目"
* input[feeItem].value[x] only string
* input[feeCode].type.text = "算定コード"
* input[feeCode].value[x] only string
* input[billingDate].type.text = "算定日"
* input[billingDate].value[x] only date
* input[admission].type.text = "入院"
* input[admission].value[x] only Reference(Encounter)
* input[dischargeDate].type.text = "退院日"
* input[dischargeDate].value[x] only date
* input[dueDate].type.text = "期限"
* input[dueDate].value[x] only date

Profile: FC_DpcRecodingDueTask
Parent: FC_NotificationTask
Id: fc-dpc-recoding-due-task
Title: "DPC 再判定 督促"
Description: "転棟で病棟が変わったとき、診断群分類を決め直すよう入院の主治医に知らせる(主治医がいなければ owner 無し)。転科・転棟の実施の transaction に入り、その入院に未対応の督促があれば作らない。focus と encounter = 入院。description = 「転棟(転棟日 転棟元 → 転棟先)の診断群分類が未判定」。input: 入院(valueReference)、転棟日(valueDate)、転棟元 / 転棟先(valueString、病棟名)。転棟時・退院時の決定の保存で completed、入院取消で cancelled。"
* code = $task-code#dpc-recoding-due "DPC再判定"
* focus only Reference(FC_InpatientEncounter)
* encounter 1..1
* encounter only Reference(FC_InpatientEncounter)
* insert TaskInputSlicing
* input contains
    admission 1..1 and
    transferDate 1..1 and
    fromWard 1..1 and
    toWard 1..1
* input[admission].type.text = "入院"
* input[admission].value[x] only Reference(Encounter)
* input[transferDate].type.text = "転棟日"
* input[transferDate].value[x] only date
* input[fromWard].type.text = "転棟元"
* input[fromWard].value[x] only string
* input[toWard].type.text = "転棟先"
* input[toWard].value[x] only string

Profile: FC_LabPanicTask
Parent: FC_NotificationTask
Id: fc-lab-panic-task
Title: "緊急異常値 通知"
Description: """検体検査結果のパニック値。

- priority = stat。focus = DiagnosticReport。description = 「検体採取日 項目と値の要約」。報告区分に関係なく(preliminary でも)作る。
- input: 検体採取日(valueDate)と、パニック値の項目ごとに type.coding = [lab-result-item(system と display だけで code 無し), v3-ObservationInterpretation の HH / LL]、type.text = 項目名、valueQuantity = {value, unit, system = UCUM}(code 無し)。
- 訂正で値が変わると本文を更新して未対応に戻し、パニック値が無くなると未対応の通知を cancelled にする。
- 宛先が決まらない(オーダーに紐付かない結果で依頼医が居ない)ときは owner を持たない。"""
* code = $task-code#lab-panic "緊急異常値"
* priority = #stat
* focus only Reference(FC_LabDiagnosticReport)
* insert TaskInputSlicing
* input contains collectedDate 0..1
* input[collectedDate].type.text = "検体採取日"
* input[collectedDate].value[x] only date

Profile: FC_ResultReviewTask
Parent: FC_NotificationTask
Id: fc-result-review-task
Title: "検査結果確認 通知"
Description: """検査結果が届いたことを依頼医に知らせる。

- 中間報告(preliminary)・下書き(registered)・partial でない報告で作られる。ただし同じ報告の緊急異常値・重要所見の通知が未対応で残っている間は作らず、既にある未対応の検査結果確認は cancelled にする(1 つの結果に通知を 1 件にする)。
- priority = routine。病理レポートに重要度(patho-report-importance)があるときは stat。
- focus = DiagnosticReport、basedOn = オーダーのヘッダ(オーダーに紐付かない結果では無く、owner も無い)。description = 「種別名 対象日 印… 内容」。
- input: 種別(valueString、lab / micro / patho / rad / physio / endoscopy)、対象日(valueDate)、内容(valueString)、印(valueString、0..*。病理レポートの重要度の表示名「悪性」「悪性疑い」と、訂正・追加報告の「訂正報告」「追加報告」をこの順に)。
- 確認すると結果確認の Provenance(verifier + signature)が付く。緊急異常値・重要所見の通知を確認したときも、報告が final / corrected なら同じ Provenance を書き、未対応の検査結果確認を completed にする。"""
* code = $task-code#result-review "検査結果確認"
* focus only Reference(DiagnosticReport)
* basedOn only Reference(ServiceRequest)
* insert TaskInputSlicing
* input contains
    kind 0..1 and
    targetDate 0..1 and
    content 0..1 and
    flag 0..*
* input[kind].type.text = "種別"
* input[kind].value[x] only string
* input[targetDate].type.text = "対象日"
* input[targetDate].value[x] only date
* input[content].type.text = "内容"
* input[content].value[x] only string
* input[flag].type.text = "印"
* input[flag].value[x] only string

Profile: FC_RadCriticalFindingTask
Parent: FC_NotificationTask
Id: fc-rad-critical-finding-task
Title: "重要所見 通知"
Description: "読影レポートの重要所見。priority = stat。focus = 読影 DiagnosticReport。input: 撮影日(valueDate)/ 撮影内容 / 要点(valueString)。"
* code = $task-code#rad-critical-finding "重要所見"
* priority = #stat
* focus only Reference(FC_RadDiagnosticReport)
* insert TaskInputSlicing
* input contains
    examDate 0..1 and
    examContent 0..1 and
    summary 0..1
* input[examDate].type.text = "撮影日"
* input[examDate].value[x] only date
* input[examContent].type.text = "撮影内容"
* input[examContent].value[x] only string
* input[summary].type.text = "要点"
* input[summary].value[x] only string

Profile: FC_PhysioCriticalFindingTask
Parent: FC_NotificationTask
Id: fc-physio-critical-finding-task
Title: "重要所見(生理検査) 通知"
Description: "生理検査の所見レポートの重要所見。priority = stat。focus = 生理検査 DiagnosticReport。input: 検査日(valueDate)/ 検査内容 / 要点(valueString)。"
* code = $task-code#physio-critical-finding "重要所見(生理検査)"
* priority = #stat
* focus only Reference(FC_PhysioDiagnosticReport)
* insert TaskInputSlicing
* input contains
    examDate 0..1 and
    examContent 0..1 and
    summary 0..1
* input[examDate].type.text = "検査日"
* input[examDate].value[x] only date
* input[examContent].type.text = "検査内容"
* input[examContent].value[x] only string
* input[summary].type.text = "要点"
* input[summary].value[x] only string

Profile: FC_EndoscopyCriticalFindingTask
Parent: FC_NotificationTask
Id: fc-endoscopy-critical-finding-task
Title: "重要所見(内視鏡) 通知"
Description: "内視鏡の所見レポートの重要所見。priority = stat。focus = 内視鏡 DiagnosticReport。input: 検査日(valueDate)/ 検査内容 / 要点(valueString)。"
* code = $task-code#endoscopy-critical-finding "重要所見(内視鏡)"
* priority = #stat
* focus only Reference(FC_EndoscopyDiagnosticReport)
* insert TaskInputSlicing
* input contains
    examDate 0..1 and
    examContent 0..1 and
    summary 0..1
* input[examDate].type.text = "検査日"
* input[examDate].value[x] only date
* input[examContent].type.text = "検査内容"
* input[examContent].value[x] only string
* input[summary].type.text = "要点"
* input[summary].value[x] only string

Profile: FC_PathwayVarianceTask
Parent: FC_NotificationTask
Id: fc-pathway-variance-task
Title: "パスのバリアンス 通知"
Description: "クリニカルパスの評価で未達成が出たことの通知。priority = urgent。focus = 評価 Observation、basedOn = OAT 単位の CarePlan、requester = 評価を記録した職員。description = 「パス名 病日の表示 アウトカム名 未達成」。input: パス名 / 適用(適用 CarePlan の id)/ 病日(病日 CarePlan の id)/ 病日の表示 / アウトカム(valueString)、対象日(valueDate)。主治医のいない入院や入院外では owner を持たない。"
* code = $task-code#pathway-variance "パスのバリアンス"
* priority = #urgent
* focus only Reference(FC_PathwayEvaluationObservation)
* basedOn only Reference(FC_PathwayUnitCarePlan)
* insert TaskInputSlicing
* input contains
    pathway 0..1 and
    apply 0..1 and
    event 0..1 and
    eventLabel 0..1 and
    targetDate 0..1 and
    outcome 0..1
* input[pathway].type.text = "パス名"
* input[pathway].value[x] only string
* input[apply].type.text = "適用"
* input[apply].value[x] only string
* input[event].type.text = "病日"
* input[event].value[x] only string
* input[eventLabel].type.text = "病日の表示"
* input[eventLabel].value[x] only string
* input[targetDate].type.text = "対象日"
* input[targetDate].value[x] only date
* input[outcome].type.text = "アウトカム"
* input[outcome].value[x] only string

Profile: FC_RadiotherapyReviewDueTask
Parent: FC_NotificationTask
Id: fc-radiotherapy-review-due-task
Title: "放射線治療の診察 通知"
Description: "治療中の週次診察が期限を迎えたことの通知。focus = 放射線治療処方。input: 治療コース(valueString。「第 n コース 部位」)/ 前回の診察(valueDate。一度も診察していなければ input ごと無い)。"
* code = $task-code#radiotherapy-review-due "放射線治療の診察"
* focus only Reference(FC_RadiotherapyOrder)
* insert TaskInputSlicing
* input contains
    course 0..1 and
    lastReview 0..1
* input[course].type.text = "治療コース"
* input[course].value[x] only string
* input[lastReview].type.text = "前回の診察"
* input[lastReview].value[x] only date

Profile: FC_NursingSummaryReturnedTask
Parent: FC_NotificationTask
Id: fc-nursing-summary-returned-task
Title: "看護サマリー差戻し 通知"
Description: "承認者が看護サマリーを却下したときの通知。priority = routine。focus = 看護サマリー、owner = サマリーの作成者(author[0])、requester = 却下した承認者、encounter = 入院。description = 「看護サマリー(区分) 差戻し: 理由」。input: 看護サマリ(valueString。「看護サマリー(区分)」)/ 理由(valueString)。作成者が確定し直すと completed になる(note = 確定し直したこと)。"
* code = $task-code#nursing-summary-returned "看護サマリー差戻し"
* priority = #routine
* focus only Reference(FC_NursingSummary)
* encounter only Reference(FC_InpatientEncounter)
* insert TaskInputSlicing
* input contains
    summary 0..1 and
    reason 0..1
* input[summary].type.text = "看護サマリ"
* input[summary].value[x] only string
* input[reason].type.text = "理由"
* input[reason].value[x] only string

Profile: FC_NoteCountersignTask
Parent: FC_NotificationTask
Id: fc-note-countersign-task
Title: "カルテ承認 通知"
Description: """確定した診療記録の承認依頼。

- 研修医・学生の記録(category = clinical-note-category#countersign)のカウンターサイン: 指導医ごとに 1 件(指導医が登録されていなければ作らない)。owner = 指導医、requester = 研修医。description = 「タイトル（日付） のカウンターサイン（研修医: 氏名）」。input: 記録 / 研修医。
- 代行入力の記録(category = clinical-note-category#proxy-entry)の承認: 指示医師(記録の author)あてに 1 件。owner = 指示医師、requester = 入力した本人。description = 「タイトル（日付） の承認（入力: 氏名）」。input: 記録 / 入力者。代行入力で直して確定し直すと、前の Task を閉じて出し直す。
- priority = routine。focus = 診療記録(新規は同じ transaction の fullUrl)、encounter = 記録の入院(あれば)。input はいずれも valueString(記録は「タイトル（YYYY-MM-DD）」)。
- 承認する人のコメントは note に積み、task-note-comment 拡張(true)で対応済みの記録と見分ける。誰かが承認・差戻しすると、その人の Task を completed(コメントを残して対応の note を足す。note は「記録を承認しました。」、代行入力は「代行入力を承認しました。」)、残りの Task を cancelled にする。"""
* code = $task-code#note-countersign "カルテ承認"
* priority = #routine
* focus only Reference(FC_ClinicalNote)
* owner only Reference(FC_Practitioner)
* note.extension contains TaskNoteComment named comment 0..1
* insert TaskInputSlicing
* input contains
    note 0..1 and
    trainee 0..1 and
    enterer 0..1
* input[note].type.text = "記録"
* input[note].value[x] only string
* input[trainee].type.text = "研修医"
* input[trainee].value[x] only string
* input[enterer].type.text = "入力者"
* input[enterer].value[x] only string

Profile: FC_NoteReturnedTask
Parent: FC_NotificationTask
Id: fc-note-returned-task
Title: "カルテ差戻し 通知"
Description: "指導医が研修医・学生の診療記録を、または指示医師が代行入力の記録を差し戻したときの通知。priority = routine。focus = 診療記録、owner = 記録の作成者(author[0]。代行入力の記録では最後に入力した本人 = 最後の来歴の enterer)、requester = 差し戻した人、encounter = 記録の入院(あれば)。description = 「タイトル（日付） 差戻し: 理由」。input: 記録(valueString)/ 理由(valueString)。記録した本人が確定し直すと completed になる(note = 確定し直したこと)。"
* code = $task-code#note-returned "カルテ差戻し"
* priority = #routine
* focus only Reference(FC_ClinicalNote)
* insert TaskInputSlicing
* input contains
    note 0..1 and
    reason 0..1
* input[note].type.text = "記録"
* input[note].value[x] only string
* input[reason].type.text = "理由"
* input[reason].value[x] only string

Profile: FC_RxInquiryTask
Parent: FC_NotificationTask
Id: fc-rx-inquiry-task
Title: "疑義照会 通知"
Description: "薬剤部から処方医への疑義照会(処方・注射)。照会 1 件が通知 1 件。priority = urgent(回答があるまで調剤・払出を止めるため)。focus と basedOn = オーダーのヘッダ ServiceRequest、owner = オーダーの依頼医、requester = 照会した薬剤師。description = 「疑義照会: 照会内容」。input: 照会内容 / オーダー種別(prescription / injection)/ オーダー(一覧に出す要約)(いずれも valueString)。処方医が回答すると completed になり、output に回答区分(rx-inquiry-answer)と回答(文があるときだけ)が付く(note = 回答したこと)。薬剤部が取り下げると cancelled。同じ transaction で進捗 Task(rx-dispense / injection)を on-hold にし、回答で受付済へ戻す(「処方を変更する」なら処方医がオーダーを保存するまで on-hold のまま)。"
* code = $task-code#rx-inquiry "疑義照会"
* priority = #urgent
* focus only Reference(FC_PrescriptionOrder or FC_InjectionOrder)
* basedOn only Reference(FC_PrescriptionOrder or FC_InjectionOrder)
* insert TaskInputSlicing
* input contains
    question 1..1 and
    orderKind 1..1 and
    orderLabel 1..1
* input[question].type.text = "照会内容"
* input[question].value[x] only string
* input[orderKind].type.text = "オーダー種別"
* input[orderKind].value[x] only string
* input[orderLabel].type.text = "オーダー"
* input[orderLabel].value[x] only string
* output ^slicing.discriminator[0].type = #value
* output ^slicing.discriminator[0].path = "type.text"
* output ^slicing.rules = #open
* output contains
    answer 0..1 and
    answerText 0..1
* output[answer].type.text = "回答区分"
* output[answer].value[x] only CodeableConcept
* output[answer].valueCodeableConcept from RxInquiryAnswerVS (required)
* output[answerText].type.text = "回答"
* output[answerText].value[x] only string

Profile: FC_RxInquiryAnsweredTask
Parent: FC_NotificationTask
Id: fc-rx-inquiry-answered-task
Title: "疑義照会回答 通知"
Description: "処方医が疑義照会に回答したときの、照会した薬剤師宛の通知。priority = routine。focus と basedOn = オーダーのヘッダ ServiceRequest、owner = 照会した薬剤師(照会の requester)、requester = 回答した医師。description = 「疑義照会の回答: 回答区分 回答」。input: 照会内容 / オーダー種別 / オーダー / 回答区分(表示名)/ 回答(文があるときだけ)(いずれも valueString)。調剤登録・払出登録で completed になる(note = 回答を受けて調剤したこと)。"
* code = $task-code#rx-inquiry-answered "疑義照会回答"
* priority = #routine
* focus only Reference(FC_PrescriptionOrder or FC_InjectionOrder)
* basedOn only Reference(FC_PrescriptionOrder or FC_InjectionOrder)
* insert TaskInputSlicing
* input contains
    question 1..1 and
    orderKind 1..1 and
    orderLabel 1..1 and
    answer 1..1 and
    answerText 0..1
* input[question].type.text = "照会内容"
* input[question].value[x] only string
* input[orderKind].type.text = "オーダー種別"
* input[orderKind].value[x] only string
* input[orderLabel].type.text = "オーダー"
* input[orderLabel].value[x] only string
* input[answer].type.text = "回答区分"
* input[answer].value[x] only string
* input[answerText].type.text = "回答"
* input[answerText].value[x] only string

Profile: FC_MealAllergyCheckTask
Parent: FC_NotificationTask
Id: fc-meal-allergy-check-task
Title: "食事のアレルギー確認 通知"
Description: "食物アレルギーが登録(または有効化)されたとき、進行中の食事オーダーがそのアレルギーを写していなければ、オーダーの依頼医に知らせる。アレルギーの保存と同じ transaction で、オーダー 1 件 × アレルギー 1 件につき 1 通知。priority = stat(重篤化リスクが高いアレルギー)/ urgent(それ以外)。focus と basedOn = 食事オーダー、encounter = オーダーの入院(あるときだけ)、owner = オーダーの依頼医、requester = アレルギーを登録した職員。description = 「食物アレルギー「アレルゲン」が登録されました。食事オーダー(食種 開始〜)に反映されていません」。input: アレルギー(valueReference)、アレルゲン / 食事オーダー(valueString)、開始日(valueDate、オーダーに開始日時があるときだけ)。食事オーダーを保存し直してアレルギーが写ると completed、アレルギーが解消・否定・削除されると cancelled。"
* code = $task-code#meal-allergy-check "食事のアレルギー確認"
* priority from FCPriorityStatUrgentVS (required)
* focus only Reference(FC_MealOrder)
* basedOn only Reference(FC_MealOrder)
* encounter only Reference(FC_InpatientEncounter)
* insert TaskInputSlicing
* input contains
    allergy 1..1 and
    allergen 1..1 and
    order 1..1 and
    startDate 0..1
* input[allergy].type.text = "アレルギー"
* input[allergy].value[x] only Reference(FC_AllergyIntolerance)
* input[allergen].type.text = "アレルゲン"
* input[allergen].value[x] only string
* input[order].type.text = "食事オーダー"
* input[order].value[x] only string
* input[startDate].type.text = "開始日"
* input[startDate].value[x] only date

Profile: FC_EwsAlertTask
Parent: FC_NotificationTask
Id: fc-ews-alert-task
Title: "早期警告 通知"
Description: "入院中の患者のバイタル測定から算出した NEWS2 の区分が、施設設定の下限(既定は中)以上になったとき、入院の主治医に知らせる。測定の transaction で作り、同じ入院に未対応の通知があれば同じ Task を書き換えて出し直す(新しい Task は増やさない)。下限を下回る・算出できない測定では未対応の通知を cancelled にする。priority = stat(区分が高)/ urgent(中・低〜中)。focus = NEWS2 の Observation(同じ transaction の urn:uuid。測定セットは保存のたびに作り直すので、出し直しのたびに新しい NEWS2 を指す)、encounter = 入院、owner = 入院の主治医(いなければ無し)、requester = 測定者。description = 「NEWS2 合計点(区分) 点数のある項目 欠測: 項目」。input: 合計(valueInteger)、区分(valueCode = early-warning-band)、項目(valueString、点数のある項目があるときだけ)、欠測(valueString、欠測があるときだけ)、測定日時(valueDateTime)。確認すると completed(note = 早期警告を確認しました。)。"
* code = $task-code#ews-alert "早期警告"
* priority from FCPriorityStatUrgentVS (required)
* focus only Reference(FC_EarlyWarningObservation)
* encounter 1..1
* encounter only Reference(FC_InpatientEncounter)
* insert TaskInputSlicing
* input contains
    total 1..1 and
    band 1..1 and
    items 0..1 and
    missing 0..1 and
    measuredAt 1..1
* input[total].type.text = "合計"
* input[total].value[x] only integer
* input[band].type.text = "区分"
* input[band].value[x] only code
* input[band].valueCode from EarlyWarningBandVS (required)
* input[items].type.text = "項目"
* input[items].value[x] only string
* input[missing].type.text = "欠測"
* input[missing].value[x] only string
* input[measuredAt].type.text = "測定日時"
* input[measuredAt].value[x] only dateTime

Profile: FC_AntimicrobialNotificationTask
Parent: FC_NotificationTask
Id: fc-antimicrobial-notification-task
Title: "特定抗菌薬の届出 通知"
Description: "届出制・許可制の特定抗菌薬(薬剤マスタの抗菌薬区分。backend のマスタで、FHIR には持たない)を含む処方・注射を登録したとき、依頼医に届出書の提出を求める。オーダーの登録・更新と同じ transaction で、処方は 1 オーダーに 1 件、注射は同じ束(requisition)の日オーダーに 1 件作る(同じオーダー・束の Task が状態を問わず既にあれば作らない)。priority = urgent。focus = 最も早いオーダー、basedOn = 束のオーダーすべて(実施日時順)、owner と requester = オーダーの依頼医、encounter = オーダーの入院(あるときだけ)。description = 「特定抗菌薬(届出制 / 許可制) 薬剤名、…」。input: 区分(valueCode = notify 届出制 / approve 許可制。1 剤でも許可制なら approve)、薬剤 / 種別(処方 / 注射)(valueString)、開始日(valueDate、オーダーに実施日時があるときだけ)、束(valueString、注射だけ)。届出書(AST_NOTIFY_01 の QuestionnaireResponse、basedOn = focus のオーダー)を保存する transaction で input に 届出書(valueReference)を足し、届出制は completed(note = 届出書を提出しました。)、許可制は requested のまま(許可待ち)。AST の構成員が許可すると completed(note = 特定抗菌薬の使用を許可しました。)。オーダーを削除すると一緒に消える。"
* code = $task-code#antimicrobial-notification "特定抗菌薬の届出"
* priority = #urgent
* focus only Reference(FC_PrescriptionOrder or FC_InjectionOrder)
* basedOn 1..* MS
* basedOn only Reference(FC_PrescriptionOrder or FC_InjectionOrder)
* encounter only Reference(Encounter)
* insert TaskInputSlicing
* input contains
    category 1..1 and
    medicines 1..1 and
    orderKind 1..1 and
    startDate 0..1 and
    series 0..1 and
    form 0..1
* input[category].type.text = "区分"
* input[category].value[x] only code
* input[category].valueCode from AntimicrobialCategoryVS (required)
* input[medicines].type.text = "薬剤"
* input[medicines].value[x] only string
* input[orderKind].type.text = "種別"
* input[orderKind].value[x] only string
* input[startDate].type.text = "開始日"
* input[startDate].value[x] only date
* input[series].type.text = "束"
* input[series].value[x] only string
* input[form].type.text = "届出書"
* input[form].value[x] only Reference(FC_QuestionnaireResponse)

Profile: FC_FollowUpRecommendationTask
Parent: FC_NotificationTask
Id: fc-followup-recommendation-task
Title: "フォロー推奨 通知"
Description: "放射線・生理検査・内視鏡の所見レポートと病理診断レポートにフォロー推奨(rad-follow-up / physio-follow-up / endoscopy-follow-up / patho-follow-up)が書かれたとき、依頼医の台帳(検査結果フォロー)に載せる。通知のベルには出さない。レポートの保存と同じ transaction で、報告が確定(final / amended / corrected / appended)していて推奨と期限があれば作る(取り消した Task があれば書き換えて戻す)。推奨・期限が変わると書き換えて未対応に戻し(output / note / executionPeriod を消す)、推奨を外すと未対応なら cancelled(対応済は残す)。レポートを削除すると未対応なら cancelled。priority = routine。focus = DiagnosticReport(新規は同じ transaction の urn:uuid)、basedOn = オーダー(あるときだけ)、owner = オーダーの依頼医(あるときだけ)。requester と encounter は持たない。description = 「検査日 検査内容 推奨 期限 期限日」。restriction.period.end = 期限。input: 種別(valueString、rad / physio / endoscopy / patho)、検査日(valueDate。病理は報告日)、検査内容 / 推奨(valueString。病理の検査内容は検体の表示)。対応すると completed になり、output に 対応(followup-resolution)と 対応オーダー(valueReference、オーダーを選んだときだけ)、note(メモ、無ければ「フォロー推奨に対応しました。」)が付く。対応を取り消すと requested に戻し、output / note / executionPeriod を消す。"
* code = $task-code#followup-recommendation "フォロー推奨"
* priority = #routine
* focus only Reference(FC_RadDiagnosticReport or FC_PhysioDiagnosticReport or FC_EndoscopyDiagnosticReport or FC_PathoDiagnosticReport)
* basedOn 0..1
* basedOn only Reference(ServiceRequest)
* restriction.period.end 1..1
* insert TaskInputSlicing
* input contains
    kind 1..1 and
    examDate 0..1 and
    examContent 0..1 and
    recommendation 1..1
* input[kind].type.text = "種別"
* input[kind].value[x] only string
* input[examDate].type.text = "検査日"
* input[examDate].value[x] only date
* input[examContent].type.text = "検査内容"
* input[examContent].value[x] only string
* input[recommendation].type.text = "推奨"
* input[recommendation].value[x] only string
* output ^slicing.discriminator[0].type = #value
* output ^slicing.discriminator[0].path = "type.text"
* output ^slicing.rules = #open
* output contains
    resolution 0..1 and
    order 0..1
* output[resolution].type.text = "対応"
* output[resolution].value[x] only CodeableConcept
* output[resolution].valueCodeableConcept from FollowUpResolutionVS (required)
* output[order].type.text = "対応オーダー"
* output[order].value[x] only Reference(ServiceRequest)

Profile: FC_ResultExplanationTask
Parent: FC_NotificationTask
Id: fc-result-explanation-task
Title: "患者説明 Task"
Description: """検査結果を患者に説明したかを追う依頼医の台帳(検査結果フォロー)。いまの対象は病理診断レポート。通知のベルには出さない。

- レポートの保存と同じ transaction で、報告が確定(final / amended / appended)していれば作る。確定後に保存し直すと、説明済みでも書き換えて未対応(requested)に戻す(output / note / executionPeriod を消す)。レポートを削除すると未対応なら cancelled。
- priority = routine。重要度(patho-report-importance)があれば urgent。focus = DiagnosticReport(新規は同じ transaction の urn:uuid)、basedOn = オーダー(あるときだけ)、owner = オーダーの依頼医(あるときだけ)。requester は持たない。
- description = 「種別名 対象日 重要度 報告区分 内容」(重要度・報告区分は無ければ省く)。
- input: 種別(valueString、patho)、対象日(valueDate、報告日)、内容(valueString、検体の表示)、重要度(valueString、重要度の表示名。あるときだけ)、報告区分(valueString、「訂正報告」「追加報告」。確定後に直した報告だけ)。
- 説明を記録すると completed になり、output に 対応(result-explanation-resolution)と 説明日(valueDate、説明不要以外で日付を入れたとき)、note(メモ、無ければ「患者への説明を記録しました。」)が付く。記録を取り消すと requested に戻し、output / note / executionPeriod を消す。"""
* code = $task-code#result-explanation "患者説明"
* priority from FCPriorityRoutineUrgentVS (required)
* focus only Reference(FC_PathoDiagnosticReport)
* basedOn 0..1
* basedOn only Reference(ServiceRequest)
* requester 0..0
* insert TaskInputSlicing
* input contains
    kind 1..1 and
    targetDate 1..1 and
    content 1..1 and
    importance 0..1 and
    reportStatus 0..1
* input[kind].type.text = "種別"
* input[kind].value[x] only string
* input[targetDate].type.text = "対象日"
* input[targetDate].value[x] only date
* input[content].type.text = "内容"
* input[content].value[x] only string
* input[importance].type.text = "重要度"
* input[importance].value[x] only string
* input[reportStatus].type.text = "報告区分"
* input[reportStatus].value[x] only string
* output ^slicing.discriminator[0].type = #value
* output ^slicing.discriminator[0].path = "type.text"
* output ^slicing.rules = #open
* output contains
    resolution 0..1 and
    explainedOn 0..1
* output[resolution].type.text = "対応"
* output[resolution].value[x] only CodeableConcept
* output[resolution].valueCodeableConcept from ResultExplanationResolutionVS (required)
* output[explainedOn].type.text = "説明日"
* output[explainedOn].value[x] only date

Profile: FC_RxVerificationTask
Parent: FC_NotificationTask
Id: fc-rx-verification-task
Title: "処方監査 Task"
Description: """院内の処方と注射を確定したとき(登録・編集の transaction)に作り、薬剤師が監査して completed にする。院外処方・持参の処方(prescription-category#brought)は対象外。宛先は個人ではなく職種で、owner を持たずに performerType = practitioner-role#pharmacist「薬剤師」にし、通知の対応表には載せず「処方監査」一覧で追う。

- 処方はオーダー 1 件に 1 件。注射は束ね(requisition = injection-series)に 1 件で、groupIdentifier = 束ねの uuid(injection-series)、focus と basedOn = 束ねの最初の日。最初の日を消すと残りの日に付け替える。化学療法の日オーダーは処方・注射とも日オーダー 1 件に 1 件(束ねず、groupIdentifier を持たない)。
- priority = オーダーの priority(無ければ routine)。requester = オーダーの requester。description = 「処方(入外区分・区分) 薬剤名 ほか n 剤」。
- input: 種別(valueCode = prescription / injection)、処方日(valueDate。注射の束ねは期間の最初の日)、入外区分 / 区分(valueString。区分は外来の注射のように入外区分と同じ表示なら無し)、薬剤(valueString、薬剤ごと)、期間(valuePeriod、連日の注射で 2 日以上のときだけ)、診療科(valueReference = 診療科 Organization)。
- 監査済にすると completed、owner = 監査した薬剤師、note = 「監査しました。」。output: 監査結果(rx-verification-result)、介入ありのときだけ 介入種別(pharmacist-intervention-type、種別ごと)/ 介入内容(valueString)/ 処方医の対応(rx-intervention-outcome)。
- 監査済・再監査待ちのオーダーを編集すると同じ Task を requested に戻し、output を消して note = 「処方が変更されたため再監査」(time のみ)を付ける。"""
* code = $task-code#rx-verification "処方監査"
* focus only Reference(FC_PrescriptionOrder or FC_InjectionOrder)
* basedOn 1..1
* basedOn only Reference(FC_PrescriptionOrder or FC_InjectionOrder)
* owner ^short = "監査した薬剤師(監査済のときだけ)"
* performerType 1..1
* performerType = http://fhir-client.local/CodeSystem/practitioner-role#pharmacist "薬剤師"
* groupIdentifier 0..1 MS
* groupIdentifier.system = "http://fhir-client.local/Identifier/injection-series"
* groupIdentifier ^short = "注射の束ね(requisition)の uuid"
* insert TaskInputSlicing
* input contains
    kind 1..1 and
    orderDate 1..1 and
    setting 0..1 and
    category 0..1 and
    medicine 0..* and
    period 0..1 and
    department 0..1
* input[kind].type.text = "種別"
* input[kind].value[x] only code
* input[kind] ^short = "prescription / injection"
* input[orderDate].type.text = "処方日"
* input[orderDate].value[x] only date
* input[setting].type.text = "入外区分"
* input[setting].value[x] only string
* input[category].type.text = "区分"
* input[category].value[x] only string
* input[medicine].type.text = "薬剤"
* input[medicine].value[x] only string
* input[period].type.text = "期間"
* input[period].value[x] only Period
* input[department].type.text = "診療科"
* input[department].value[x] only Reference(FC_Department)
* output ^slicing.discriminator[0].type = #value
* output ^slicing.discriminator[0].path = "type.text"
* output ^slicing.rules = #open
* output contains
    result 0..1 and
    interventionType 0..* and
    interventionContent 0..1 and
    outcome 0..1
* output[result].type.text = "監査結果"
* output[result].value[x] only CodeableConcept
* output[result].valueCodeableConcept from RxVerificationResultVS (required)
* output[interventionType].type.text = "介入種別"
* output[interventionType].value[x] only CodeableConcept
* output[interventionType].valueCodeableConcept.coding.system = "http://fhir-client.local/CodeSystem/pharmacist-intervention-type"
* output[interventionContent].type.text = "介入内容"
* output[interventionContent].value[x] only string
* output[outcome].type.text = "処方医の対応"
* output[outcome].value[x] only CodeableConcept
* output[outcome].valueCodeableConcept from RxInterventionOutcomeVS (required)

Profile: FC_RegimenDecisionTask
Parent: Task
Id: fc-regimen-decision-task
Title: "化学療法の投与可否 Task"
Description: """化学療法の日オーダー(注射・処方のヘッダ)1 件に対する、投与日の「実施可」の記録。医師が検査値・体調を見て記録し、化学療法室・薬剤部はそれを見て投与・調製に進む。見合わせ(No-go)は Task にせず、延期は投与日の移動、取りやめは中止で記録する。

- intent = order。status = completed(実施可)/ cancelled(取消。記録は残し状態だけ戻す)。確認し直すときは同じ Task を書き直す。
- focus と basedOn = 日オーダー、for = 患者、owner = 確認した医師、requester = 日オーダーの requester。
- authoredOn = 最初に記録した時刻、lastModified と executionPeriod(start = end)= 確認した時刻。description = 「レジメン名 C{クール} Day{日} 実施可」。
- input: 投与日(valueDate)、オーダー版(valueString = 確認した時点の日オーダーの meta.versionId)、レジメン(valueString = 「レジメン名 C{クール} Day{日}」)。アプリは日オーダーの版が「オーダー版」と違えば(移動・編集された)確認を無効として扱う。
- output: 投与前チェック(valueString。レジメンの検査値の基準 1 件ごとに「項目 値(基準) 日付 判定」)。note = 医師のコメント(authorReference / time / text、あるときだけ)。"""
* insert FCMeta
* intent = #order
* status from FCTaskStatusRegimenDecisionVS (required)
* code 1..1
* code = $task-code#chemo-go "投与可否"
* focus 1..1
* focus only Reference(FC_InjectionOrder or FC_PrescriptionOrder)
* basedOn 1..1
* basedOn only Reference(FC_InjectionOrder or FC_PrescriptionOrder)
* for 1..1
* for only Reference(FC_Patient)
* owner 1..1
* owner only Reference(FC_Practitioner)
* requester only Reference(FC_Practitioner)
* authoredOn 1..1
* lastModified 1..1
* executionPeriod 1..1
* description 1..1
* insert TaskInputSlicing
* input contains
    date 1..1 and
    version 0..1 and
    regimen 0..1
* input[date].type.text = "投与日"
* input[date].value[x] only date
* input[version].type.text = "オーダー版"
* input[version].value[x] only string
* input[regimen].type.text = "レジメン"
* input[regimen].value[x] only string
* output ^slicing.discriminator[0].type = #value
* output ^slicing.discriminator[0].path = "type.text"
* output ^slicing.rules = #open
* output contains check 0..*
* output[check].type.text = "投与前チェック"
* output[check].value[x] only string
