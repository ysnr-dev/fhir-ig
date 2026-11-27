// 患者・医療従事者・組織・場所・入院/外来・保険・病名・アレルギー・注意情報・来歴。

Profile: FC_Patient
Parent: $JP_Patient
Id: fc-patient
Title: "患者"
Description: """患者。

- identifier[0] は患者番号(system = urn:oid:1.2.392.100495.20.3.51)。空で登録すると上流サーバーが `Patient/$next-identifier` で採番する。
- name は 漢字(iso21090-EN-representation = IDE)→ カナ(SYL)の順。上流サーバーは先頭の name を索引する。旧姓は use = maiden(family のみ)、通称は use = nickname(text のみ)。
- telecom: 固定電話(system = phone、use = home)、携帯電話(phone、mobile)、メール(email)。address[0]: postalCode / state / city / line と、それらを連結した text。
- communication.language は BCP 47(ja / en / zh / ko / pt / es / vi / tl / und)。preferred = true は通訳が必要という意味。
- contact.relationship は v2-0131(C 緊急連絡先 / N 近親者 / BP 支払・保証人 / E 勤務先 / U 不明)。自由記載は text のみ。
- レセプトコンピュータからの取込(backend)は identifier で条件付き PUT する。取込分の name は漢字・カナとも use = official と text(姓 + 全角空白 + 名)を持ち、カナにだけ SYL の拡張が付く(漢字に IDE は付かない)。telecom は phone / use = home、address は use = home。
- 救急受付で仮登録した身元不明の患者は meta.tag = patient-tag#unidentified を持つ(氏名は「不明」+ 性別と来院時刻、カナは「フメイ」)。身元が分かったら氏名などを書き換えて tag を外す。"""
* insert FCMeta
* meta.tag ^short = "身元不明の仮登録は patient-tag#unidentified"
* identifier 1..* MS
* name 0..* MS
* name ^short = "漢字(IDE)→ カナ(SYL)。患者登録画面では氏名なしでも保存できる(新患受付では必須)"
* deceased[x] only dateTime
* generalPractitioner only Reference(FC_Practitioner or FC_Facility)

Profile: FC_Practitioner
Parent: $JP_Practitioner
Id: fc-practitioner
Title: "医療従事者"
Description: "医療従事者。name は漢字(IDE)とカナ(SYL)。医籍登録番号は qualification.identifier(system = medicalRegistrationNumber)、qualification.code = JP_MedicalLicenseCertificate_CS#medical-registration。研修医・学生は trainee-level 拡張(resident / student)を持つ(職種は医師などのまま)。"
* insert FCMeta
* name 1..* MS
* extension contains TraineeLevel named traineeLevel 0..1

Profile: FC_PractitionerBaseRole
Parent: $JP_PractitionerRole
Id: fc-practitioner-base-role
Title: "職種ロール(基本)"
Description: "1 人につき 1 件。code = 職種(practitioner-role)、organization = 所属の施設。職種と所属の少なくとも一方を入力したときに作られるので、どちらかは無いことがある。"
* insert FCMeta
* practitioner 1..1
* practitioner only Reference(FC_Practitioner)
* organization 0..1 MS
* organization only Reference(FC_Facility)
* code 0..1 MS
* code from PractitionerRoleVS (required)

Profile: FC_PractitionerDepartmentRole
Parent: $JP_PractitionerRole
Id: fc-practitioner-department-role
Title: "診療科ロール"
Description: "所属診療科ごとに 1 件(0 件以上)。organization = 診療科、specialty = SS-MIX2 診療科コード(コードを持たない院内独自の科では無し)。practitioner-role-primary-department 拡張が付いていることが診療科ロールの印で、true が既定の診療科。"
* insert FCMeta
* practitioner 1..1
* practitioner only Reference(FC_Practitioner)
* organization 1..1
* organization only Reference(FC_Department)
* specialty 0..1 MS
* specialty from Ssmix2DepartmentCodeVS (required)
* extension contains PractitionerRolePrimaryDepartment named primaryDepartment 1..1 MS

Profile: FC_Facility
Parent: $JP_Organization
Id: fc-facility
Title: "施設(自院・連携先)"
Description: "医療機関。identifier は保険医療機関番号(10 桁)。自院か連携先かは FHIR には持たず、backend の設定(self_organization_id)で決まる。連携先は partOf を持たない施設 Organization のうち自院以外。type は organization-type の種別に加え、検体検査の外注先(検査委託先)として選べる施設は別の要素に organization-role#clinical-lab を持つ。"
* insert FCMeta
* identifier[medicalInstitutionCode] MS
* identifier[medicalInstitutionCode] ^short = "保険医療機関番号(10 桁)"
* type ^slicing.discriminator[0].type = #pattern
* type ^slicing.discriminator[0].path = "$this"
* type ^slicing.rules = #open
* type contains
    kind 0..1 and
    role 0..1
* type[kind] from http://hl7.org/fhir/ValueSet/organization-type (required)
* type[kind] ^short = "施設の種別(organization-type)"
* type[role] = OrganizationRoleCS#clinical-lab "検査委託先"
* type[role] ^short = "検査委託先(外注先として選べる施設だけ)"
* name 1..1 MS
* partOf 0..0

Profile: FC_Department
Parent: $JP_Organization
Id: fc-department
Title: "診療科"
Description: "診療科。type = organization-type#dept、partOf = 施設(必須。これが診療科の定義)。identifier.system = SS-MIX2 診療科コード(2 桁または 3 桁)。院内独自の科はコードを持たず、identifier も無い。"
* insert FCMeta
* identifier MS
* identifier ^slicing.discriminator[0].type = #value
* identifier ^slicing.discriminator[0].path = "system"
* identifier ^slicing.rules = #open
* identifier contains departmentCode 0..1 MS
* identifier[departmentCode].system = $ssmix2-department
* type 1..*
* type = $organization-type#dept
* name 1..1 MS
* partOf 1..1 MS
* partOf only Reference(FC_Facility)

Profile: FC_Room
Parent: $JP_Location
Id: fc-room
Title: "部屋(診察室・検査室・手術室など)"
Description: "外来・検査・手術などの部屋。type は v3-RoleCode(OF 診察室 / RADDX 撮影室 / DX 検査・処置室 / ER 救急 / SU 手術室 / RHU リハビリ室)、physicalType = ro。partOf は持たない。病室は FC_HospitalRoom を使う。"
* insert FCMeta
* mode = #instance
* name 1..1 MS
* physicalType 1..1
* physicalType = $location-physical-type#ro
* managingOrganization only Reference(FC_Facility)
* extension contains LocationDisplayOrder named displayOrder 0..1

Profile: FC_Ward
Parent: $JP_Location
Id: fc-ward
Title: "病棟"
Description: "病棟。"
* insert FCMeta
* mode = #instance
* name 1..1 MS
* type 1..*
* type = $v3-RoleCode#HU
* physicalType 1..1
* physicalType = $location-physical-type#wa
* partOf 0..0

Profile: FC_HospitalRoom
Parent: $JP_Location
Id: fc-hospital-room
Title: "病室"
Description: "病室。type = room-class、physicalType = ro、partOf = 病棟。"
* insert FCMeta
* mode = #instance
* name 1..1 MS
* type 1..1
* type from RoomClassVS (required)
* physicalType 1..1
* physicalType = $location-physical-type#ro
* partOf 1..1
* partOf only Reference(FC_Ward)

Profile: FC_Bed
Parent: $JP_Location
Id: fc-bed
Title: "ベッド"
Description: "ベッド。name はベッド番号だけ。physicalType = bd、partOf = 病室。"
* insert FCMeta
* mode = #instance
* name 1..1 MS
* physicalType 1..1
* physicalType = $location-physical-type#bd
* partOf 1..1
* partOf only Reference(FC_HospitalRoom)

Profile: FC_InpatientEncounter
Parent: $JP_Encounter
Id: fc-inpatient-encounter
Title: "入院"
Description: """入院。

- class = v3-ActCode#IMP。status: planned 入院予定 / in-progress 入院中 / finished 退院 / entered-in-error 入院取消 / cancelled 予定取消。
- period.start = 入院日時、period.end = 退院日時。
- location: 入院中は先頭が現在のベッド(status = active)、転床した過去のベッドが status = completed + period.end で続く。入院予定では病棟・病室・ベッドを status = planned で持ち physicalType(wa / ro / bd)で区別する。
- 転科・転棟の実施で診療科も変えたときは、移動先の location に encounter-location-prior-department(移る前の serviceProvider)を付ける。直前の移動の取消は、先頭の location を外して 1 つ前の location を status = active(period.end を外す)に戻し、その拡張があれば serviceProvider を元の科に戻す(取り消した移動の記録は残さない)。
- serviceProvider = 診療科。participant は担当医(ATND)と担当看護師(encounter-participant-role#nurse)。
- encounter-leave(外出・外泊)の end は、帰院前は帰院予定、帰院実施後は実際に戻った日時で、returned = 帰院実施済みか(登録時は false、帰院実施で true)。
- hospitalization.dischargeDisposition = 退院先(discharge-disposition: home / other-hcf / snf / hosp / aadvice / exp / oth)。退院の実施(退院モーダル)で書き、退院時サマリー確定時にも同じ transaction で PUT する。
- 入院の経緯(任意。入院予定・入院登録・入院実施で入力し、DPC 様式1 の入院情報の初期値になる): hospitalization.admitSource = 入院経路(dpc-admission-route の 1 / 4 / 5 / 8 / 9)、priority = 予定・救急医療入院(dpc-admission-type)、拡張 encounter-referral / encounter-from-outpatient / encounter-ambulance(入院経路が 1 / 4 / 5 のとき 3 つとも持つ)と encounter-prior-home-care。
- 救急外来から作った入院予定は、admitSource に HL7 admit-source#emd の coding を並べ(入院経路の coding とは system で区別する)、encounter-origin-emergency 拡張で元の救急受診を指す。"""
* insert FCMeta
* class = $v3-ActCode#IMP
* subject 1..1
* subject only Reference(FC_Patient)
* serviceProvider only Reference(FC_Department)
* participant.individual only Reference(FC_Practitioner)
* location.location only Reference(FC_Ward or FC_HospitalRoom or FC_Bed)
* location.physicalType ^short = "入院予定のとき wa / ro / bd"
* location.extension contains EncounterLocationPriorDepartment named priorDepartment 0..1
* extension contains
    EncounterNote named note 0..1 and
    EncounterLeave named leave 0..* and
    EncounterTransferPlan named transferPlan 0..1 and
    EncounterDischargePlan named dischargePlan 0..1 and
    EncounterReferral named referral 0..1 and
    EncounterFromOutpatient named fromOutpatient 0..1 and
    EncounterAmbulance named ambulance 0..1 and
    EncounterPriorHomeCare named priorHomeCare 0..1 and
    EncounterOriginEmergency named originEmergency 0..1
* extension[originEmergency].valueReference only Reference(FC_EmergencyEncounter)
* hospitalization.admitSource.coding ^slicing.discriminator[0].type = #value
* hospitalization.admitSource.coding ^slicing.discriminator[0].path = "system"
* hospitalization.admitSource.coding ^slicing.rules = #open
* hospitalization.admitSource.coding contains
    route 0..1 and
    emergency 0..1
* hospitalization.admitSource.coding[route].system = "http://fhir-client.local/CodeSystem/dpc-admission-route"
* hospitalization.admitSource.coding[route] from DpcAdmissionRouteVS (required)
* hospitalization.admitSource.coding[route] ^short = "入院経路(DPC 様式1 のコード)"
* hospitalization.admitSource.coding[emergency].system = $admit-source
* hospitalization.admitSource.coding[emergency].code = #emd
* hospitalization.admitSource.coding[emergency] ^short = "救急外来からの入院"
* priority.coding.system = "http://fhir-client.local/CodeSystem/dpc-admission-type"
* priority from DpcAdmissionTypeVS (required)
* priority ^short = "予定・救急医療入院(DPC 様式1 のコード)"

Profile: FC_OutpatientEncounter
Parent: $JP_Encounter
Id: fc-outpatient-encounter
Title: "外来受診"
Description: "外来の診察。class = v3-ActCode#AMB。status: in-progress 診察中 / onleave 一時終了(当日の検査を受けに診察室を離れている)/ finished 診察終了 / entered-in-error。statusHistory = 一時終了をはさんだときの、過ぎた診察中・一時終了の期間(一時終了・診察再開のたびに 1 件積む)。appointment[0] = 受付の Appointment(一時終了の間も checked-in のまま)。location = 診察室。診察終了時に Appointment を fulfilled にする。serviceProvider は持たない。診察開始で待合表示板に呼び出さなかった(「呼出なし」)診察は outpatient-board-call 拡張(valueBoolean = false)を持つ。"
* insert FCMeta
* class = $v3-ActCode#AMB
* subject 1..1
* subject only Reference(FC_Patient)
* appointment 1..1
* appointment only Reference(FC_Appointment)
* participant.individual only Reference(FC_Practitioner)
* location.location only Reference(FC_Room)
* serviceProvider 0..0
* extension contains OutpatientBoardCall named boardCall 0..1

Profile: FC_EmergencyEncounter
Parent: $JP_Encounter
Id: fc-emergency-encounter
Title: "救急受診"
Description: """救急外来の受診。予約(Appointment)を持たず、来院した時点で 1 件建て、来院から転帰までをこの 1 件の status で追う。

- class = v3-ActCode#EMER。status: arrived 来院 / triaged トリアージ済 / in-progress 診察中 / finished 転帰確定 / entered-in-error 来院登録の取消。
- statusHistory = 過ぎた status とその期間。巻き戻し(診察開始の取消・転帰の取消)は末尾を 1 つ戻す。
- period.start = 来院日時、period.end = 退室日時(転帰確定で入れる)。end が無い間は滞在中。
- hospitalization.admitSource = 来院方法(emergency-arrival-mode)、hospitalization.dischargeDisposition = 転帰(emergency-disposition)。
- reasonCode[0].text = 主訴。location[0] = 救急の処置ベッド(type = v3-RoleCode#ER の部屋。滞在中は status = active、転帰確定で completed)。participant = 担当医(ATND)。
- emergency-triage-level 拡張 = JTAS の現在のレベル。判定のたびに FC_TriageObservation を 1 件作る(受付と同じ transaction、または Encounter の PUT と同じ transaction)。
- 転帰が入院のときは、入院予定(FC_InpatientEncounter、status = planned)を別に作り、encounter-origin-emergency 拡張でこの受診を指す。"""
* insert FCMeta
* class = $v3-ActCode#EMER
* subject 1..1
* subject only Reference(FC_Patient)
* period 1..1
* period.start 1..1
* participant.individual only Reference(FC_Practitioner)
* location.location only Reference(FC_Room)
* reasonCode.text ^short = "主訴"
* hospitalization.admitSource from EmergencyArrivalModeVS (required)
* hospitalization.dischargeDisposition from EmergencyDispositionVS (required)
* appointment 0..0
* serviceProvider 0..0
* extension contains EmergencyTriageLevel named triageLevel 0..1 MS

Profile: FC_Coverage
Parent: $JP_Coverage
Id: fc-coverage
Title: "保険(レセプトコンピュータ取込)"
Description: """レセプトコンピュータから backend が取り込む保険。フロントエンドは読むだけ。

- identifier.system = `http://fhir-client.local/integrations/receipt-computer/coverage`、value = "{患者番号}:{外部キー}"。identifier で条件付き PUT。
- status = active / cancelled。type は `.../integrations/receipt-computer/coverage-type`(ORCA の保険者クラス。動的)。
- payor は Organization を作らず identifier(保険者番号 urn:oid:1.2.392.100495.20.3.61)の論理参照 + display(保険者名)。保険者番号が無いもの(自費など)は display だけ。
- subscriberId = 公費の受給者番号、relationship = subscriber-relationship。type はレセコンの種別コードが無いとき text だけ。
- class: type = `.../integrations/receipt-computer/coverage-class#billing-set`、value = 保険組合せキー、name = 表示名。
- costToBeneficiary: type = coverage-copay-type#copaypct、valueQuantity = 負担割合(%)。order = 1 が主保険。
- 記号・番号・枝番は JP Core の JP_Coverage_InsuredPersonSymbol / Number / SubNumber。"""
* insert FCMeta
* identifier 1..* MS
* beneficiary only Reference(FC_Patient)
* payor.identifier 0..1
* payor.identifier.system = $JP_InsurerNumber

Profile: FC_Condition
Parent: $JP_Condition
Id: fc-condition
Title: "病名(共通)"
Description: """病名の共通形。用途により category が異なる(FC_Problem / FC_EncounterDiagnosis / FC_PastHistory)。

- code.coding は MEDIS 標準病名マスタ(master-disease-keyNumber / master-disease-exCode / masterB-disease / ICD10-2013-full)。自由記載は text のみ。
- 接頭語・接尾語は code.extension の JP_Condition_DiseasePrefixModifier / PostfixModifier(修飾語マスタ: master-disease-modKeyNumber / modExCode / masterZ-disease-modifier)。「の疑い」は 27000001 / 5395 / 8002 固定。
- clinicalStatus: active 継続 / remission 軽快 / resolved 治癒 / inactive 中止。verificationStatus: 「の疑い」があれば provisional、それ以外は confirmed。
- onsetDateTime / abatementDateTime は日付のみ。"""
* insert FCMeta
* ^abstract = true
* subject 1..1
* subject only Reference(FC_Patient)
* clinicalStatus 1..1 MS
* verificationStatus 1..1 MS
* category 1..* MS
* onset[x] only dateTime
* abatement[x] only dateTime

Profile: FC_Problem
Parent: FC_Condition
Id: fc-problem
Title: "プロブレム(問題リスト)"
Description: "POMR のプロブレム。category = condition-category#problem-list-item。番号・親子・後継の拡張を持つ。オーダーの reasonReference はこれを指す。"
* category 1..1
* category = $condition-category#problem-list-item
* extension contains
    ProblemNumber named problemNumber 0..1 MS and
    ProblemParent named problemParent 0..1 and
    ProblemSucceededBy named problemSucceededBy 0..*

Profile: FC_EncounterDiagnosis
Parent: FC_Condition
Id: fc-encounter-diagnosis
Title: "保険病名"
Description: "レセプト用の病名。category = condition-category#encounter-diagnosis。"
* category 1..1
* category = $condition-category#encounter-diagnosis

Profile: FC_PastHistory
Parent: FC_Condition
Id: fc-past-history
Title: "既往歴"
Description: "既往歴。category は problem-list-item と、本 IG の condition-category#past-history の 2 つ。"
* category 2..2
* category ^slicing.discriminator[0].type = #pattern
* category ^slicing.discriminator[0].path = "$this"
* category ^slicing.rules = #open
* category contains problem 1..1 and pastHistory 1..1
* category[problem] = $condition-category#problem-list-item
* category[pastHistory] = http://fhir-client.local/CodeSystem/condition-category#past-history

Profile: FC_NursingProblem
Parent: FC_Condition
Id: fc-nursing-problem
Title: "看護問題"
Description: """看護計画の対象の看護問題。病名と同じ Condition にし、看護計画(CarePlan.addresses)・目標(Goal.addresses)・計画から展開した看護指示(reasonReference)が指す。

- category は problem-list-item と condition-category#nursing-problem の 2 つ。problem-list-item を持つのでレセコン送信の保険病名から外れ、病名・プロブレムの一覧からは nursing-problem で外す(病名の検索は category:not)。
- code = 看護診断(nursing-diagnosis)+ text = 看護問題名。自由記載は text のみ。
- evidence = 選んだ診断指標・関連因子・危険因子(nursing-defining-characteristic / nursing-related-factor / nursing-risk-factor。自由記載は system だけの coding + text)。
- onsetDateTime = 立案日(日付のみ)。nursing-problem-priority = 優先度。新規のときだけ encounter(入院)・recorder・recordedDate を付ける。
- 解決で clinicalStatus = resolved + abatementDateTime(評価日)、取消で verificationStatus = entered-in-error。"""
* category 2..2
* category ^slicing.discriminator[0].type = #pattern
* category ^slicing.discriminator[0].path = "$this"
* category ^slicing.rules = #open
* category contains problem 1..1 and nursingProblem 1..1
* category[problem] = $condition-category#problem-list-item
* category[nursingProblem] = http://fhir-client.local/CodeSystem/condition-category#nursing-problem
* code 1..1
* code.coding.system = "http://fhir-client.local/CodeSystem/nursing-diagnosis"
* code.text 1..1
* onsetDateTime 1..1
* encounter only Reference(FC_InpatientEncounter)
* recorder only Reference(FC_Practitioner)
* extension contains NursingProblemPriority named priority 1..1 MS

Profile: FC_AllergyIntolerance
Parent: $JP_AllergyIntolerance
Id: fc-allergy-intolerance
Title: "アレルギー・不耐性"
Description: "アレルギー。code は J-FAGY(コード 3 文字目で系を選ぶ: F 食物 JP_JfagyFoodAllergen_CS / M 薬剤 YCM または GCM の JP_JfagyMedicationAllergen_CS / N 非食物非薬剤 JP_JfagyNonFoodNonMedicationAllergen_CS)。reaction[0].manifestation[0].text に症状。"
* insert FCMeta
* patient only Reference(FC_Patient)
* clinicalStatus 1..1 MS
* verificationStatus 1..1 MS

Profile: FC_Flag
Parent: Flag
Id: fc-flag
Title: "患者の注意情報"
Description: "患者の注意情報。JP Core に Flag プロファイルは無い。status: active 有効 / inactive 終了。category = flag-category、code = 注意区分マスタ(patient-caution)+ text 自由記載。"
* insert FCMeta
* subject only Reference(FC_Patient)
* category 1..1 MS
* category from FlagCategoryVS (required)
* code MS
* code.coding.system = "http://fhir-client.local/CodeSystem/patient-caution"
* author only Reference(FC_Practitioner)

Profile: FC_HealthMaintenanceFlag
Parent: Flag
Id: fc-health-maintenance-flag
Title: "定期検査・検診の延期・対象外"
Description: """施設の規則のうち定期項目(何を・どの間隔で)を持つもの(定期検査・検診)の、患者ごとの延期・対象外。有効なあいだはその規則の期限の警告(記録なし・期限超過)を出さない。診療上の注意の一覧と患者帯には出さない(注意の検索は category:not = health-maintenance で除く)。

- status: active 有効 / inactive 解除。解除で period.end が無ければ解除した日を入れる。
- category = flag-category#health-maintenance「定期検査・検診」。
- code.coding = 規則(advisory-rule、display = 規則の名称)。code.text = 理由(入力したときだけ)。
- period.start = 登録した日。延期は period.end = 延期の期限(過ぎると延期は効かない)。対象外は period.end を持たない。
- author = 登録した職員(医療従事者に紐付くアカウントのときだけ)。"""
* insert FCMeta
* subject only Reference(FC_Patient)
* category 1..1 MS
* category = FlagCategoryCS#health-maintenance "定期検査・検診"
* code.coding 1..1
* code.coding.system 1..1
* code.coding.system = "http://fhir-client.local/CodeSystem/advisory-rule"
* code.coding.code 1..1
* code.text MS
* code.text ^short = "延期・対象外の理由"
* period 1..1
* period.start 1..1
* period.end MS
* period.end ^short = "延期の期限(対象外は解除まで持たない)"
* author only Reference(FC_Practitioner)

Profile: FC_OrderProvenance
Parent: Provenance
Id: fc-order-provenance
Title: "オーダーの来歴"
Description: """オーダーの登録・変更・取消などの来歴。オーダーの transaction に必ず 1 件付く。

- target = ヘッダ ServiceRequest(同じ Bundle の MedicationRequest も含む。明細 ServiceRequest は含めない)。パス適用では根の CarePlan(フェーズ単位の追加適用では、そのフェーズ最初の病日の CarePlan)。
- ログイン中のアカウントに紐付く Practitioner が無いとき、またはヘッダに requester が無いときは来歴を作らない。中止・完了・休止・再開の来歴は、オーダーの更新とは別の transaction で `ServiceRequest/{id}` を target にして作ることがある。
- activity = v3-DataOperation(CREATE / UPDATE / CANCEL / REACTIVATE / COMPLETE / SUSPEND / RESUME)。
- agent: author(依頼医)、enterer(ログイン中の職員。onBehalfOf = 依頼医)。enterer ≠ author が代行入力で、オーダー承認の通知 Task が作られる(パス適用の来歴には作らない)。承認時に verifier が加わる。
- 研修医・学生(Practitioner に trainee-level)が自分を依頼医として入れた活動では、author.role = trainee-level#resident / #student(display 無し)を付ける。これも承認が要る活動で、指導医宛にオーダー承認の通知 Task が作られ、指導医の承認で verifier と signature が付く。代行入力(入力者 ≠ 依頼医)では付けない。
- signature は承認時のみ(type = urn:iso-astm:E1762-95:2013#1.2.840.10065.1.12.1.5 Verification Signature、when、who。data は無し)。"""
* insert FCMeta
* activity 1..1 MS
* activity.coding.system = $v3-DataOperation
* agent 1..* MS
* agent.type 1..1
* agent.type.coding.system = $provenance-participant-type
* agent.role from TraineeLevelVS (required)
* agent.role ^short = "研修医・学生の活動の author だけ"
* agent.who only Reference(FC_Practitioner)
* agent.onBehalfOf only Reference(FC_Practitioner)
* signature.type.system = $signature-type

Profile: FC_NoteProvenance
Parent: Provenance
Id: fc-note-provenance
Title: "診療記録の代行入力の来歴"
Description: """事務系の職種(clerk / medical-clerk)が診療記録を代行入力したときの、誰が入力したかの来歴。記録(category = clinical-note-category#proxy-entry)の保存と同じ transaction に 1 件付く。承認は来歴ではなく記録の署名(attester の legal)で表す。

- target = 診療記録 Composition(新規は同じ transaction の fullUrl)。
- activity = v3-DataOperation(新規は CREATE、編集は UPDATE)。
- agent: author(指示医師 = 記録の author)、enterer(入力した本人。who.display = 氏名、onBehalfOf = 指示医師)。
- 差戻しの通知(note-returned)は、最後の来歴の enterer にあてる。"""
* insert FCMeta
* target 1..1
* target only Reference(FC_ClinicalNote)
* recorded 1..1
* activity 1..1 MS
* activity from FCNoteProvenanceActivityVS (required)
* agent 2..2 MS
* agent.type 1..1
* agent.type.coding.system = $provenance-participant-type
* agent.who only Reference(FC_Practitioner)
* agent.onBehalfOf only Reference(FC_Practitioner)
* signature 0..0

ValueSet: FCNoteProvenanceActivityVS
Id: fc-note-provenance-activity-vs
Title: "診療記録の代行入力の活動"
Description: "CREATE 新規 / UPDATE 編集"
* insert FCMeta
* $v3-DataOperation#CREATE
* $v3-DataOperation#UPDATE

Profile: FC_AdvisoryOverrideProvenance
Parent: Provenance
Id: fc-advisory-override-provenance
Title: "警告の確認の来歴"
Description: """オーダーの警告(薬剤のアレルギー・重複・相互作用・用量・特定抗菌薬、造影剤・MRI の注意、レジメンの適応基準・体重・重複適用、施設が条件式で定義する規則、CDS Hooks のカードなど)のうち、確認を要するものを理由を添えて無視して登録・更新したときの来歴。処方・注射・放射線・生理検査・内視鏡・放射線治療・レジメン適用・食事の登録で、オーダーの来歴(FC_OrderProvenance)と同じ transaction に別の 1 件として付く(オーダーの来歴が作られないときは作らない)。

- target = オーダーの来歴と同じ(ヘッダ ServiceRequest と同じ Bundle の MedicationRequest)。
- activity = provenance-activity#override「警告の確認」。
- agent = enterer(無視した本人 = ログイン中の職員)だけ。author は持たない(代行入力の承認待ちと見分けるため)。
- reason = 無視した警告 1 件につき 1 要素。coding = 理由(advisory-override-reason。CDS Hooks のカードが理由を示したときはサービスの system と code)、text = 「警告の種類: 警告の文（補足）」。"""
* insert FCMeta
* activity 1..1
* activity = ProvenanceActivityCS#override
* reason 1..* MS
* reason.coding 1..1
* reason.text 1..1
* agent 1..1
* agent.type 1..1
* agent.type = $provenance-participant-type#enterer
* agent.who only Reference(FC_Practitioner)
* signature 0..0

Profile: FC_ReviewProvenance
Parent: Provenance
Id: fc-review-provenance
Title: "結果確認の来歴"
Description: "検査結果などを確認したことの来歴。verifier の agent と signature だけを持ち activity は持たない。"
* insert FCMeta
* activity 0..0
* agent 1..1
* agent.type 1..1
* agent.type = $provenance-participant-type#verifier
* agent.who only Reference(FC_Practitioner)
* signature 1..1
* signature.type.system = $signature-type

Profile: FC_DeleteProvenance
Parent: Provenance
Id: fc-delete-provenance
Title: "削除の来歴"
Description: """診療記録を消したときの、誰が・いつ・なぜ消したかの来歴。画面ではなく backend の中継(/fhir)が、削除を含む transaction に 1 件足す(単体の DELETE は、削除とこの来歴の transaction に組み直して上流へ送る)。

- 対象は `Type/id` を指す削除のうち Patient / Composition / ServiceRequest / MedicationRequest / MedicationAdministration / MedicationDispense / MedicationStatement / QuestionnaireResponse / Observation / DiagnosticReport / Specimen / Procedure / Condition / AllergyIntolerance / DocumentReference / Flag / CarePlan / Goal / Encounter / Appointment / ImagingStudy。条件付き削除と、Task などそれ以外の型の削除には付けない。
- target = その transaction で消したリソース(1 件ずつ。消した後なので参照先は削除済み)。recorded = 中継が書いた時刻(日本時間、ミリ秒まで)。
- activity = v3-DataOperation#DELETE。
- agent = enterer だけ。who = 消した職員。医療従事者に紐付くアカウントなら Practitioner の参照と display = 漢字氏名(姓 名)、それ以外(管理者など)は display = ログイン名だけ。
- reason[0].text = 削除の理由(画面で入力したときだけ。200 文字まで)。"""
* insert FCMeta
* target 1..*
* recorded 1..1
* activity 1..1
* activity = $v3-DataOperation#DELETE
* agent 1..1
* agent.type 1..1
* agent.type = $provenance-participant-type#enterer
* agent.who only Reference(FC_Practitioner)
* agent.who.display MS
* reason 0..1 MS
* reason.coding 0..0
* reason.text 1..1
* reason.text ^short = "削除の理由"
* signature 0..0
