// 診療記録・退院時サマリー(Composition)、Questionnaire / QuestionnaireResponse、ファイル、画像。

Profile: FC_ClinicalNote
Parent: Composition
Id: fc-clinical-note
Title: "診療記録"
Description: """診療記録(SOAP 等)。

- type = LOINC 11506-3 Progress note。他科依頼への回答は 11488-4 Consult note で、event.code = consult-note-event#reply、event.detail = 依頼の ServiceRequest。
- チーム依頼の回診記録は Progress note のまま category = clinical-note-category#team-round、event.code = consult-note-event#round、event.detail = チーム依頼の ServiceRequest。
- status: preliminary / final / amended(final の記録を編集すると必ず amended)。final 以降は attester(mode legal、time、party)。
- author 1..*(上流サーバーが必須にする)。title は診療記録タイトルマスタの文字列(既定「診療記録」)。order-department。
- section: 任意の問題セクション(LOINC 11450-4、entry = Condition)と本文セクション(61150-9 S / 61149-1 O / 51848-0 A / 18776-5 P / 51847-2 A/P / 77599-9 自由記載)。本文は text.status = additional の XHTML で、画像は data URI で埋め込む。
- テンプレートで書いたセクションは clinical-note-section-questionnaire-response が QuestionnaireResponse を指す(QR・Binary・抽出 Observation は同じ transaction)。
- category = clinical-note-category#nursing は看護職が書いた記録、#countersign は研修医・学生が書いた記録(どちらも新規保存のときに付け、編集では保存済みの値を引き継ぐ。両方を持つことがある)、#proxy-entry は代行入力の記録。
- カウンターサイン(category = #countersign の記録): 承認待ち = final / amended + attester(legal = 研修医)で professional が無い / 承認済 = attester に professional(指導医、time)を足す(内容は変えない)/ 差戻し = preliminary に戻して attester を外し、理由は note-returned 通知 Task に持つ / 研修医が確定し直すと legal だけになり、また承認待ちになる。承認待ちの通知は note-countersign。
- 代行入力(category = #proxy-entry の記録): 事務系の職種(clerk / medical-clerk)が指示医師の記録として書く。新規は author = 指示医師。入力した本人は署名せず、同じ transaction の来歴([FC_NoteProvenance](StructureDefinition-fc-note-provenance.html))の enterer に残る。代行入力で書いた・直した記録に付け、以後は外れない。承認待ち = final / amended で attester が無い / 承認済 = attester に legal(指示医師 = author、time)を足す(内容は変えない。指示医師本人が直して確定しても付く)/ 差戻し = preliminary に戻して attester を外し、note-returned 通知 Task は最後に入力した本人あて。承認待ちの通知は指示医師あての note-countersign。"""
* insert FCMeta
* subject 1..1
* subject only Reference(FC_Patient)
* type.coding 1..1
* type.coding.system = $loinc
* category 0..4
* category from ClinicalNoteCategoryVS (required)
* author 1..*
* author only Reference(FC_Practitioner)
* attester.party only Reference(FC_Practitioner)
* event.code.coding.system = "http://fhir-client.local/CodeSystem/consult-note-event"
* event.detail only Reference(FC_ConsultOrder or FC_TeamRequestOrder)
* section.code.coding.system = $loinc
* section.entry only Reference(FC_Condition)
* section.extension contains ClinicalNoteSectionQuestionnaireResponse named questionnaireResponse 0..1
* extension contains OrderDepartment named orderDepartment 0..1

Profile: FC_DischargeSummary
Parent: Composition
Id: fc-discharge-summary
Title: "退院時サマリー"
Description: """退院時サマリー。入院(Encounter)ごとに 1 件。

- type = LOINC 18842-5。encounter = 入院 Encounter(必須)。title = 退院時サマリー。status / attester / author / order-department は診療記録と同じ。テンプレートで書いた本文セクションは clinical-note-section-questionnaire-response を持つ。
- section は固定: 11535-2 退院時診断(entry = Condition)/ 8648-8 入院経過 / 47519-4 手術・処置(entry = ヘッダ ServiceRequest)/ 30954-2 検査 / 10183-2 退院時処方(entry = MedicationRequest)/ 10184-0 退院時状態 / 18776-5 方針 / 48765-2 アレルギー(entry = AllergyIntolerance)。entry を持つセクションは text.status = generated で、空なら「なし」。
- 退院先は Encounter.hospitalization.dischargeDisposition に同じ transaction で PUT する。確定で document-due 督促 Task が completed になる。"""
* insert FCMeta
* subject 1..1
* subject only Reference(FC_Patient)
* type = $loinc#18842-5
* encounter 1..1 MS
* encounter only Reference(FC_InpatientEncounter)
* author 1..*
* author only Reference(FC_Practitioner)
* attester.party only Reference(FC_Practitioner)
* section ^slicing.discriminator[0].type = #pattern
* section ^slicing.discriminator[0].path = "code"
* section ^slicing.rules = #open
* section contains
    diagnosis 0..1 and
    course 0..1 and
    procedures 0..1 and
    tests 0..1 and
    medications 0..1 and
    conditionAtDischarge 0..1 and
    plan 0..1 and
    allergies 0..1
* section[diagnosis].code = $loinc#11535-2
* section[diagnosis].entry only Reference(FC_Condition)
* section[course].code = $loinc#8648-8
* section[procedures].code = $loinc#47519-4
* section[procedures].entry only Reference(ServiceRequest)
* section[tests].code = $loinc#30954-2
* section[medications].code = $loinc#10183-2
* section[medications].entry only Reference(FC_PrescriptionMedicationRequest)
* section[conditionAtDischarge].code = $loinc#10184-0
* section[plan].code = $loinc#18776-5
* section[allergies].code = $loinc#48765-2
* section[allergies].entry only Reference(FC_AllergyIntolerance)
* section.extension contains ClinicalNoteSectionQuestionnaireResponse named questionnaireResponse 0..1
* extension contains OrderDepartment named orderDepartment 0..1

Profile: FC_NursingSummary
Parent: Composition
Id: fc-nursing-summary
Title: "看護サマリー"
Description: """看護サマリー(中間・転棟・退院)。受け持ち看護師が作り、病棟の看護職が承認する。器は退院時サマリーと同じ Composition。

- type = document-type#nursing-summary(一致する LOINC を確認できていないのでローカルのコードだけ)。category = 区分(nursing-summary-kind)。title = 「看護サマリー(区分)」。
- encounter = 入院(必須)。event[0].period = 対象期間(日付のみ)。order-ward = 作成時の病棟(病棟単位の承認一覧はこれで検索する)。
- 状態: 作成中 = preliminary / 承認待ち = final + attester(legal = 確定した人)/ 承認済 = attester に official(承認者)を足す / 差戻し = preliminary に戻して attester を外し、理由は nursing-summary-returned 通知 Task に持つ。承認待ち以降に作成者が直して確定し直すと amended、承認者が直して承認すると amended で legal を残して official を足す。
- section は固定で、この順に並ぶ: basic 基本情報 / LOINC 11348-0 既往歴 / conditions 病名(entry = Condition)/ nursing-problems 看護問題・計画(entry = 看護計画 CarePlan、display = 看護問題の要約)/ nursing-course 看護経過 / current-status 現在の状態 / continuing-care 継続看護。本文セクションは text.status = additional(空のセクションは書かない)、entry のセクションは text.status = generated で常に書き、選択が無ければ「なし」。テンプレートで書いた本文セクションは clinical-note-section-questionnaire-response を持つ。"""
* insert FCMeta
* subject 1..1
* subject only Reference(FC_Patient)
* type = http://fhir-client.local/CodeSystem/document-type#nursing-summary
* category 1..1
* category from NursingSummaryKindVS (required)
* category.coding 1..1
* encounter 1..1 MS
* encounter only Reference(FC_InpatientEncounter)
* event 1..1
* event.period 1..1
* author 1..*
* author only Reference(FC_Practitioner)
* attester.party only Reference(FC_Practitioner)
* section ^slicing.discriminator[0].type = #pattern
* section ^slicing.discriminator[0].path = "code"
* section ^slicing.rules = #open
* section contains
    basic 0..1 and
    pastHistory 0..1 and
    conditions 1..1 and
    nursingProblems 1..1 and
    course 0..1 and
    currentStatus 0..1 and
    continuingCare 0..1
* section[basic].code = http://fhir-client.local/CodeSystem/nursing-summary-section#basic
* section[pastHistory].code = $loinc#11348-0
* section[conditions].code = http://fhir-client.local/CodeSystem/nursing-summary-section#conditions
* section[conditions].entry only Reference(FC_Problem)
* section[nursingProblems].code = http://fhir-client.local/CodeSystem/nursing-summary-section#nursing-problems
* section[nursingProblems].entry only Reference(FC_NursingCarePlan)
* section[course].code = http://fhir-client.local/CodeSystem/nursing-summary-section#nursing-course
* section[currentStatus].code = http://fhir-client.local/CodeSystem/nursing-summary-section#current-status
* section[continuingCare].code = http://fhir-client.local/CodeSystem/nursing-summary-section#continuing-care
* section.extension contains ClinicalNoteSectionQuestionnaireResponse named questionnaireResponse 0..1
* extension contains OrderWard named orderWard 0..1 MS

Profile: FC_Questionnaire
Parent: Questionnaire
Id: fc-questionnaire
Title: "テンプレート(Questionnaire)"
Description: """診療記録・オーダー・報告書などで使うテンプレート。アプリは meta.profile に JASPEHR の jaspehr-questionnaire を付け、上流サーバーは JASPEHR の不変条件で検証する。JASPEHR パッケージは公開レジストリに無く、IG Publisher でのスナップショット生成にも問題があるため、本 IG では base から派生し JASPEHR への準拠は本文で述べる。

- url / version / name / title / status / subjectType = Patient。url は `http://fhir-client.local/Questionnaire/{id}` など。
- 標準拡張: questionnaire-itemControl、choiceOrientation、hidden、maxOccurs、minValue、maxValue、maxDecimalPlaces、questionnaire-unit、regex、designNote、variable、questionnaire-itemMedia(Binary)。SDC: initialExpression、calculatedExpression、sdc-questionnaire-observationExtract、sdc-questionnaire-observation-extract-category。
- 本 IG の拡張: questionnaire-template-category(分類)、item に questionnaire-organization-field / questionnaire-practitioner-field / questionnaire-practitioner-role-default / questionnaire-login-autofill(いずれもグループ直下の項目にだけ付く。role-default と login-autofill は practitioner-field と組で使う)。
- item.code = observation-item や JP_ObservationSocialHistoryCode_CS(抽出 Observation の code になる)。
- 上流サーバーは JASPEHR の不変条件(choice には itemControl、repeats には maxOccurs など)を検証する。"""
* insert FCMeta
* url 1..1
* version 1..1
* title 1..1
* extension contains QuestionnaireTemplateCategory named templateCategory 0..1 MS
* item.extension contains
    QuestionnaireOrganizationField named organizationField 0..1 and
    QuestionnairePractitionerField named practitionerField 0..1 and
    QuestionnairePractitionerRoleDefault named practitionerRoleDefault 0..1 and
    QuestionnaireLoginAutofill named loginAutofill 0..1

Profile: FC_QuestionnaireResponse
Parent: QuestionnaireResponse
Id: fc-questionnaire-response
Title: "テンプレートの記入(QuestionnaireResponse)"
Description: """テンプレートの記入。アプリは meta.profile に JASPEHR の jaspehr-questionnaireresponse を付ける(本 IG では base から派生)。

- questionnaire = テンプレートの canonical(url|version)。status: completed / amended、in-progress = 下書き保存(カルテのテンプレートの記入と様式文書。必須の項目が空でも保存できる。開き直して「登録」すると completed)。authored。
- source = 下書きを保存した医療従事者(Practitioner。下書きで保存したときだけ付き、更新では保存済みの値を引き継ぐ)。未完了記録一覧で下書きの担当者に使う。
- contained Practitioner(id = practitioner、name.text = 記入者名のみ)を author で参照する。
- identifier.value = \"{施設番号}^{患者ID}^{uuid}\"(system 無し)。
- basedOn = 関連するオーダー(放射線治療の週次診察など。麻酔科術前診察は手術オーダーのヘッダ ServiceRequest で、手術オーダー 1 件につき回答 1 件)。partOf = この回答が一部をなす記録(NCD の症例登録は手術の実施記録のハブ Procedure。更新では保存済みの値を引き継ぐ)。
- encounter = 回答が属する入院(看護プロファイル。施設設定で並べたテンプレートの区画ごとに 1 入院 1 件で、書き直しは同じ回答の更新)。encounter を持つ回答は入院単位の書類として扱い、カルテの時系列には出さない。更新では保存済みの値を引き継ぐ。
- questionnaire-response-problem = 対象プロブレム。order-department = 記録した診療科(カルテ・テンプレートの記入で付く。更新では元の値を引き継ぐ)。item の questionnaire-response-annotated-image = シェーマに書き込んだ画像(Binary)。
- Web 問診の取り込み: intake-source(valueCode = patient)を先頭に付け、authored = 患者が答えた日時、status = completed(既定)。
- meta.tag = 用途の印(questionnaire-response-purpose。透析の患者メモなど、用途で引く回答だけ)。印のある回答はカルテの時系列に出さない。更新では保存済みの値を引き継ぐ。
- 診療記録のセクション、オーダーの検査目的・特別指示・臨床情報・術前指示・依頼目的、読影レポート、栄養指導記録、パスの評価から参照される。"""
* insert FCMeta
* subject only Reference(FC_Patient)
* questionnaire 1..1
* identifier.value 1..1
* encounter 0..1 MS
* encounter only Reference(FC_InpatientEncounter)
* source 0..1 MS
* source only Reference(FC_Practitioner)
* source ^short = "下書きを保存した医療従事者"
* meta.tag ^short = "用途の印(questionnaire-response-purpose)"
* extension contains
    IntakeSource named intakeSource 0..1 and
    QuestionnaireResponseProblem named problem 0..1 and
    OrderDepartment named orderDepartment 0..1
* item.extension contains QuestionnaireResponseAnnotatedImage named annotatedImage 0..1

Profile: FC_DpcForm1Response
Parent: FC_QuestionnaireResponse
Id: fc-dpc-form1-response
Title: "DPC 様式1"
Description: """DPC 退院患者調査の様式1。入院 1 件につき 1 つの QuestionnaireResponse に保存する。

- questionnaire = `http://fhir-client.local/Questionnaire/dpc-form1`(固定。バージョン無し。対応する Questionnaire リソースは上流に置かず、項目の定義はアプリの定義表が持つ)。encounter = 入院。
- status: in-progress 下書き / completed 確定 / amended 確定後の修正。提出ファイル(FF1)には completed と amended だけを出す。
- 新規作成は「その入院の様式1 がまだ無いこと」を条件にした transaction(ifNoneExist = questionnaire + encounter)。
- item は提出ファイルの行と 1 対 1。先頭の `header` グループ(子は header.facility 施設コード / header.dataId データ識別番号 / header.admitDate 入院年月日 / header.count 回数管理番号 / header.summaryNo 統括診療情報番号 / header.fiscalYear 使った定義表の版の年度。2026 年度版は 2026-06-01 から)に続き、レコードごとに linkId = レコードのコード(A000010 など)、text = レコード名のグループを並べる。連番のあるレコードは同じ linkId のグループを行の数だけ繰り返す。
- レコードのグループの子: `{コード}.ver` バージョン / `{コード}.seq` 連番(連番の無いレコードは 0)/ `{コード}.p1`〜`.p9` ペイロード(値のあるものだけ)/ `{コード}.ref` 値の元になったリソース(valueReference)。値はすべて提出ファイルに書く文字列のまま valueString で持つ(日付は YYYYMMDD、選択肢はコード)。
- identifier・contained Practitioner・meta.profile はテンプレートの記入と同じ。カルテの時系列には出さない。"""
* questionnaire = "http://fhir-client.local/Questionnaire/dpc-form1"
* subject 1..1
* encounter 1..1
* encounter only Reference(FC_InpatientEncounter)
* item 1..*
* item.linkId ^short = "header、またはレコードのコード(A000010 など)"
* item.item.answer.value[x] only string or Reference

Profile: FC_DpcCodingResponse
Parent: FC_QuestionnaireResponse
Id: fc-dpc-coding-response
Title: "DPC 診断群分類の決定"
Description: """入院の診断群分類(14 桁)を決めた記録。入院 1 件に何件でも追記し、completed のうち authored が最新のものが今の分類、全件が DPC 歴になる。

- questionnaire = `http://fhir-client.local/Questionnaire/dpc-coding`(固定。バージョン無し。対応する Questionnaire リソースは上流に置かない)。encounter = 入院。カルテの時系列には出さない。
- status: completed で作り、取消は同じリソースを entered-in-error にする(If-Match 付きの PUT)。書き直しはせず、決め直しは新しい記録の追加。
- 単独の POST、または転棟時・退院時の決定では未対応の DPC 再判定の督促を completed にする entry と同じ transaction。
- item(linkId): `dpc-code`(valueCoding、dpc-code)/ `edition` 使った点数表の版(valueString、施行日の YYYYMMDD)/ `timing` 決めた時点(valueCoding、dpc-coding-timing)/ `bundled` 包括対象か(valueBoolean)/ `days` 入院期間Ⅰ〜Ⅲの日数 / `points` 期間ごとの 1 日あたり点数(どちらも期間の数だけ answer を並べ、値の無い期間は valueString = \"-\")/ `icd10` 医療資源を最も投入した傷病の ICD-10(valueString、あるときだけ)/ `branch` 分岐ごとのグループ(対象外の分岐は出さない)/ `note` 備考(valueString、あるときだけ)。
- `branch` の子: `branch.key`(pathology / age / surgery / proc1 / proc2 / comorbidity / 重症度の sev_* など)/ `branch.label` 分岐名 / `branch.value` 選んだ値(あるときだけ)/ `branch.status` 自動・上書き・未確定 / `branch.evidence` 根拠(日付・コード・名称・補足を空白で繋いだ文字列。あるときだけ、根拠の数だけ answer を並べる)。すべて valueString。
- identifier・meta.profile はテンプレートの記入と同じ。contained Practitioner(決定者)は、職員としてログインしていれば identifier(system = `http://fhir-client.local/Practitioner`、value = 上流の Practitioner の id)を持つ。author は contained への参照に display(決定者名)を添える。"""
* questionnaire = "http://fhir-client.local/Questionnaire/dpc-coding"
* subject 1..1
* encounter 1..1
* encounter only Reference(FC_InpatientEncounter)
* author 1..1
* item 1..*
* item.linkId ^short = "dpc-code / edition / timing / bundled / days / points / icd10 / branch / note"

Profile: FC_DocumentFormQuestionnaire
Parent: FC_Questionnaire
Id: fc-document-form-questionnaire
Title: "様式テンプレートの Questionnaire"
Description: """様式テンプレート(PDF / 画像の様式に入力欄を配置したもの)の回答を保存するため、項目の配置から機械的に生成する Questionnaire。項目の定義は backend の様式テンプレートが正で、Questionnaire はその写し。

- url = `http://fhir-client.local/Questionnaire/document-form/{テンプレートの code}`。version = \"1\" から始まる整数。項目の増減・種類・ラベル・選択肢が変わったときだけ版を上げ、新しい版を新しいリソースとして POST する(旧版は既存の回答が指すので残す)。
- name = `DF` + code(UUID)のハイフンを除いた先頭 12 文字。title = テンプレート名。status = active。subjectType = Patient。
- code = questionnaire-kind#document-form(テンプレートの選択には出さない)。questionnaire-document-form = テンプレートの code。
- item はすべて最上位に並べ、linkId = 項目の id。type: 1 行 string / 複数行 text / 日付 date / 選択 choice(itemControl = drop-down)/ チェックボックス choice(itemControl = check-box、項目名を display にした選択肢 1 つ)。選択肢は document-form-option。required は必須の項目だけ。初期値の式があれば sdc-questionnaire-initialExpression。"""
* url ^short = "http://fhir-client.local/Questionnaire/document-form/{テンプレートの code}"
* code 1..1
* code = http://fhir-client.local/CodeSystem/questionnaire-kind#document-form
* extension contains QuestionnaireDocumentForm named documentForm 1..1
* item.type from DocumentFormItemTypeVS (required)

Profile: FC_DocumentFormResponse
Parent: FC_QuestionnaireResponse
Id: fc-document-form-response
Title: "様式文書の回答"
Description: """様式テンプレートで作った文書の入力値。表示用 PDF の DocumentReference([FC_PatientFile](StructureDefinition-fc-patient-file.html))と組で作る。

- questionnaire = 様式テンプレートの Questionnaire の canonical(`url|version`)。status = completed。
- item は値のある項目だけを、Questionnaire と同じ並びで最上位に置く(linkId と text は Questionnaire の項目と同じ)。1 行・複数行は valueString、日付は valueDate、選択とチェックボックスは選んだ answerOption の valueCoding。
- questionnaire-response-document = 組の DocumentReference。DocumentReference.context.related から回答を指す。
- 新規は回答 → Binary(PDF)→ DocumentReference を 1 つの transaction で POST する(互いを urn:uuid で指す)。下書き([FC_DocumentFormDraftResponse](StructureDefinition-fc-document-form-draft-response.html))から作るときは回答を作らず、下書きの回答を If-Match 付きの PUT で completed にし(questionnaire-response-document-draft を questionnaire-response-document に置き換える。source は引き継ぐ)、Binary と DocumentReference を同じ transaction で POST する。再編集は回答と DocumentReference をそれぞれ If-Match 付きの PUT にし、PDF は新しい Binary にして DocumentReference の attachment を向け替える。削除は回答と DocumentReference を同じ transaction で消し、Binary は旧版が参照するので残す。
- identifier・contained Practitioner・meta.profile はテンプレートの記入と同じ(order-department は付けない)。カルテの時系列では「文書作成」のカードとして出す。"""
* questionnaire ^short = "http://fhir-client.local/Questionnaire/document-form/{テンプレートの code}|{version}"
* status = #completed
* subject 1..1
* extension contains QuestionnaireResponseDocument named document 1..1
* extension[document].valueReference only Reference(FC_PatientFile)

Profile: FC_DocumentFormDraftResponse
Parent: FC_QuestionnaireResponse
Id: fc-document-form-draft-response
Title: "様式文書の下書き"
Description: """様式テンプレートの文書を下書き保存した回答。回答だけを 1 件の transaction で保存し、表示用 PDF と DocumentReference は作らない(書きかけの文書をファイルに並べない・算定しない・督促を閉じない)。

- questionnaire = 様式テンプレートの Questionnaire の canonical(`url|version`)。status = in-progress。item は様式文書の回答と同じ。
- questionnaire-response-document-draft = 文書の表示名と診療日。source = 下書きを保存した医療従事者。
- 下書きの保存し直しは If-Match 付きの PUT。「作成」で同じ回答が [FC_DocumentFormResponse](StructureDefinition-fc-document-form-response.html) になる。
- 未完了記録一覧では、同じ担当者(source)・患者・様式の文書作成の督促(document-due)があれば督促の側で数える。
- identifier・contained Practitioner・meta.profile はテンプレートの記入と同じ(order-department は付けない)。カルテの時系列では「文書作成」のカードとして出す。"""
* questionnaire ^short = "http://fhir-client.local/Questionnaire/document-form/{テンプレートの code}|{version}"
* status = #in-progress
* subject 1..1
* source 1..1
* extension contains QuestionnaireResponseDocumentDraft named documentDraft 1..1

Profile: FC_PatientFile
Parent: DocumentReference
Id: fc-patient-file
Title: "患者ファイル"
Description: """患者に取り込んだファイル(画像・PDF など)と、文書作成(Word / Excel の文書テンプレートへの差し込み)で作った文書。

- Binary(contentType + data、7 MB まで)と同じ transaction で 1 件ずつ作る。status = current。date = 診察日(00:00、オフセット付き)。
- content[0].attachment = {contentType, url = Binary/{id}, title, size}。title はダウンロード時のファイル名になる。
- category = ファイル分類(file-category、code = UUID、display / text = 分類名。分類を選ばなければ無し)。author = 職員。
- 文書作成で作ったものは type = 元の文書テンプレート(document-template、code = UUID、display / text = テンプレート名)。
- 様式テンプレートで作った文書は、表示用 PDF(application/pdf)の DocumentReference に加え context.related = 入力値の回答([FC_DocumentFormResponse](StructureDefinition-fc-document-form-response.html))を持つ。回答と同じ transaction で作り、再編集では date も替える。
- 本体の差し替えは、新しい Binary を作り、同じ id の DocumentReference の attachment(contentType / url / size、拡張子が変われば title)だけを同じ transaction で替える。元の Binary は消さない(旧版は _history から辿れる)。"""
* insert FCMeta
* type.coding.system = "http://fhir-client.local/CodeSystem/document-template"
* type ^short = "文書作成で作った文書の、元の文書テンプレート"
* status = #current
* subject 1..1
* subject only Reference(FC_Patient)
* date 1..1
* content 1..1
* content.attachment.url 1..1
* content.attachment.contentType 1..1
* category 0..1 MS
* category.coding.system = "http://fhir-client.local/CodeSystem/file-category"
* author only Reference(FC_Practitioner)
* context.related 0..1 MS
* context.related only Reference(FC_DocumentFormResponse)
* context.related ^short = "様式テンプレートで作った文書の回答"

Profile: FC_ImagingStudy
Parent: $JP_ImagingStudy_Radiology
Id: fc-imaging-study
Title: "DICOM スタディ(取込)"
Description: "DICOM ファイルの取込で backend が作る ImagingStudy(identifier で条件付き PUT)。identifier = urn:dicom:uid(urn:oid:{StudyInstanceUID})と ACSN(アクセッション番号)。status = available、started(+09:00。StudyTime が無ければ日付のみ)。modality / series.modality = DCM(無ければ OT)。series(uid / number / description / numberOfInstances / bodySite.display)、instance(uid / sopClass(urn:ietf:rfc:3986)/ number)。imaging-source = 元施設と元患者。DICOM の実体は backend が保持し FHIR には持たない。"
* insert FCMeta
* subject only Reference(FC_Patient)
* identifier 1..*
* status = #available
* extension contains ImagingSource named source 0..1
