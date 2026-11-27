### 診療記録(Composition)

診療記録は **Composition**([FC_ClinicalNote](StructureDefinition-fc-clinical-note.html))です。

- `type` = LOINC 11506-3 Progress note。他科依頼への回答は 11488-4 Consult note で、`event.code` = `consult-note-event#reply`、`event.detail` = 依頼の ServiceRequest。
- チーム依頼の回診記録は Progress note のまま `category` = `clinical-note-category#team-round`、`event.code` = `consult-note-event#round`、`event.detail` = チーム依頼の ServiceRequest です([チーム医療・褥瘡](care-team.html))。
- `status`: preliminary / final / amended。final の記録を編集すると必ず amended になります。final 以降は `attester`(mode = legal)。
- `author` 1..*(上流サーバーが必須にする)。`title` は診療記録タイトルマスタの文字列(既定「診療記録」)。記録した診療科(他科依頼の回答では回答した科)は `order-department`。
- `section`: 任意の問題セクション(LOINC 11450-4、entry = Condition)と本文セクション。

| section.code(LOINC) | 内容 |
|---|---|
| 11450-4 | 問題(entry = Condition、text.status = generated) |
| 61150-9 | S |
| 61149-1 | O |
| 51848-0 | A |
| 18776-5 | P |
| 51847-2 | A/P |
| 77599-9 | 自由記載 |

看護職(看護師・保健師・助産師)が書いた記録は `category` = `clinical-note-category#nursing` を持ちます(新規保存のときに付け、編集では保存済みの値を引き継ぐ)。看護サマリーの「看護記録」の取り込みはこれで検索します。

研修医・学生(Practitioner に `trainee-level`)が書いた記録は `category` = `clinical-note-category#countersign` を持ち、指導医のカウンターサインの対象になります(付け方は nursing と同じ。書いた時点の区分なので、後から研修を終えても外れない)。状態は Composition だけで読みます。

| 状態 | status | attester |
|---|---|---|
| 作成中 | preliminary | なし |
| 承認待ち | final / amended | legal = 研修医 |
| 承認済 | 承認待ちのまま(内容は変えない) | legal + professional = 指導医(time) |
| 差戻し | preliminary | なし。理由は `note-returned` 通知 Task(研修医宛)で、確定し直すと completed |

承認待ちになると、研修医が属する指導医グループの指導医ごとに `note-countersign` 通知 Task を作ります([通知](notifications.html))。承認できるのは、その研修医の指導医で、作成者本人ではない人です。研修医が確定し直すと legal だけになり、また承認待ちになります。

事務系の職種(`clerk` 事務職員 / `medical-clerk` 医師事務作業補助者)が書く記録は代行入力です。指示医師の記録として書き、`author` = 指示医師、`category` = `clinical-note-category#proxy-entry` を持ちます。入力した本人は署名せず、同じ transaction の来歴([FC_NoteProvenance](StructureDefinition-fc-note-provenance.html)。author = 指示医師、enterer = 入力した本人)に残ります。代行入力で書いた・直した記録に付け、以後は外れません。

| 状態 | status | attester |
|---|---|---|
| 作成中 | preliminary | なし |
| 承認待ち | final / amended | なし |
| 承認済 | 承認待ちのまま(内容は変えない) | legal = 指示医師(time) |
| 差戻し | preliminary | なし。理由は `note-returned` 通知 Task(最後に入力した本人宛) |

承認待ちになると、指示医師あてに `note-countersign` 通知 Task を 1 件作ります(input に入力者)。承認できるのは指示医師本人だけです。指示医師が自分で直して確定したときも legal が付いて承認済みになります。代行入力で直して確定すると attester が外れ、また承認待ちになります。

本文は `text.status = additional` の XHTML で、画像は data URI で埋め込みます。テンプレートで書いたセクションは `clinical-note-section-questionnaire-response` 拡張が QuestionnaireResponse を指し、QR・Binary・抽出した Observation を同じ transaction で登録します。

カルテの時系列では、Composition を type で「診療記録」「退院時サマリー」「看護サマリー」([看護計画・看護サマリー](nursing-care-plan.html))に分け、日付未定(最上部)と日付なし(最下部)を別に扱います。

### 退院時サマリー

[FC_DischargeSummary](StructureDefinition-fc-discharge-summary.html): `type` = LOINC 18842-5、`encounter` = 入院 Encounter(入院ごとに 1 件)。section は固定です。

| section.code | タイトル | 内容 |
|---|---|---|
| 11535-2 | 退院時診断 | entry = Condition |
| 8648-8 | 入院経過 | text |
| 47519-4 | 手術・処置 | entry = ヘッダ ServiceRequest |
| 30954-2 | 検査 | text |
| 10183-2 | 退院時処方 | entry = MedicationRequest |
| 10184-0 | 退院時状態 | text |
| 18776-5 | 方針 | text |
| 48765-2 | アレルギー | entry = AllergyIntolerance |

退院先は `Encounter.hospitalization.dischargeDisposition`(discharge-disposition: home / other-hcf / snf / hosp / aadvice / exp / oth)に同じ transaction で PUT します。退院で `document-due` 督促 Task が作られ、確定で completed になります。

### 患者プロファイルの Observation

| 内容 | プロファイル | code | value |
|---|---|---|---|
| 血液型(手入力) | [FC_BloodTypeObservation](StructureDefinition-fc-blood-type-observation.html) | LOINC 883-9(ABO)/ 10331-7(RhD) | `transfusion-abo` / `transfusion-rhd`、method = 情報源。確定した型は検体検査の結果(2 検体の一致)から読む |
| 不規則抗体の特異性 | [FC_IrregularAntibodyObservation](StructureDefinition-fc-irregular-antibody-observation.html) | `transfusion-profile#irregular-antibody` | valueCodeableConcept.text、component = 抗体ごとに `red-cell-antigen` + valueBoolean、category = exam |
| 造血幹細胞移植後の血液型 | [FC_TransplantBloodTypeObservation](StructureDefinition-fc-transplant-blood-type-observation.html) | `transfusion-profile#transplant-blood-type` | valueCodeableConcept.text、component = `transplant-blood-type-component`(ドナー・赤血球製剤・血漿・血小板製剤の ABO / RhD)、category = exam |
| 妊娠・授乳 | [FC_PregnancyObservation](StructureDefinition-fc-pregnancy-observation.html) | LOINC 82810-3 / 63895-7 | SNOMED CT、component 11778-8 分娩予定日 |
| 感染症(手入力) | [FC_InfectionObservation](StructureDefinition-fc-infection-observation.html) | `infection-type` + LOINC | `infection-result`、method = 情報源 |
| バイタル | [FC_VitalObservation](StructureDefinition-fc-vital-observation.html) | LOINC(85354-9 血圧、8310-5 体温、8867-4 脈拍、2708-6 SpO2、9279-1 呼吸数、8302-2 身長、29463-7 体重、39156-5 BMI、3151-8 酸素流量) | Quantity(UCUM)、identifier = vital-entry、`observation-problem`、記録した診療科 `order-department`。病棟の経過表一括入力は encounter = 入院・performer = 測定者を持ち、体重だけのときは最新の身長で BMI も書く |
| 意識(JCS) | [FC_JcsObservation](StructureDefinition-fc-jcs-observation.html) | MEDIS 31001657 意識評価(JCS)+ `vital-measure#jcs` | `jcs`(0 / I-1 〜 III-300)。バイタルと同じ identifier |
| 早期警告スコア | [FC_EarlyWarningObservation](StructureDefinition-fc-early-warning-observation.html) | `early-warning-score#news2` | valueInteger = 合計、interpretation = `early-warning-band`、component = 7 項目の点数(測っていない項目は dataAbsentReason)、derivedFrom = 同じ測定の Observation。施設設定で有効なときだけ測定の transaction に同梱し、入院中で区分が下限以上なら早期警告の通知を出す |
| 口腔診査情報 | [FC_OralExamObservation](StructureDefinition-fc-oral-exam-observation.html) | `oral-exam`(snapshot / tooth / tooth-content / mouth) | component = JDAOES の項目(`jdaoes-item`)。identifier = oral-exam-snapshot で 1 回の診査を束ね、歯は bodySite = MEDIS 標準歯式、category = exam |
| 有害事象(CTCAE) | [FC_AdverseEventObservation](StructureDefinition-fc-adverse-event-observation.html) | text(CTCAE 用語) | valueInteger = Grade、category = 本 IG の `observation-category#adverse-event`、`treatment-context` |
| 留置物の刺入部観察 | [FC_LineDrainSiteObservation](StructureDefinition-fc-line-drain-site-observation.html) | `line-drain-site-finding#site-check` | component = 観察項目、category = 本 IG の `observation-category#line-drain-site`、partOf = 留置の Procedure([留置物](line-drain.html)) |
| テンプレート抽出 | [FC_ExtractedObservation](StructureDefinition-fc-extracted-observation.html) | item.code(`observation-item` など) | derivedFrom = QuestionnaireResponse |

身長・体重・eGFR はプロファイル画面では読むだけで、バイタルと検体検査結果(JLAC11 分析物 C3002 クレアチニン / C3003 シスタチン C)から取ります。

### 患者ファイルと画像

- 患者ファイル: [FC_PatientFile](StructureDefinition-fc-patient-file.html)(DocumentReference)+ Binary。category = ファイル分類(`file-category`、code = UUID)。
- 文書作成(Word / Excel の文書テンプレートへの差し込み)で作った文書も同じ FC_PatientFile で、`type` = 元の文書テンプレート(`document-template`、code = backend の document_templates の UUID、display / text = テンプレート名)を持ちます。文書テンプレートの本体は backend のマスタにあり、FHIR には持ちません。
- 様式テンプレート(PDF / 画像の様式に入力欄を配置したもの)で作った文書は、表示用 PDF の FC_PatientFile に `context.related` = 入力値の回答([FC_DocumentFormResponse](StructureDefinition-fc-document-form-response.html))を持ちます。回答・Binary・DocumentReference を 1 つの transaction で作り、再編集は回答と DocumentReference の If-Match 付き PUT + 新しい Binary、削除は回答と DocumentReference を一緒に消します(Binary は残す)。Questionnaire の生成は [Questionnaire](questionnaire.html) を参照。
- 本体の差し替えは、新しい Binary を作り、同じ id の DocumentReference の `content[0].attachment`(contentType / url / size、拡張子が変われば title)だけを同じ transaction で替えます。元の Binary は消しません(旧版は `_history` から辿れます)。
- DICOM: backend が取り込み、[FC_ImagingStudy](StructureDefinition-fc-imaging-study.html)を identifier(`urn:dicom:uid`)で条件付き PUT。`imaging-source` に元施設・元患者。DICOM の実体は FHIR には持ちません。

### 例

- [診療記録](Composition-example-clinical-note.html) / [看護記録](Composition-example-nursing-clinical-note.html) / [研修医の記録(承認済)](Composition-example-countersign-clinical-note.html) / [代行入力の記録(承認済)](Composition-example-proxy-clinical-note.html) / [代行入力の来歴](Provenance-example-note-provenance.html) / [退院時サマリー](Composition-example-discharge-summary.html) / [督促 Task](Task-example-document-due-task.html)
- [血液型](Observation-example-blood-type-observation.html) / [妊娠](Observation-example-pregnancy-observation.html) / [感染症](Observation-example-infection-observation.html) / [バイタル](Observation-example-vital-observation.html) / [体重(経過表一括入力)](Observation-example-weight-observation.html) / [JCS](Observation-example-jcs-observation.html) / [NEWS2](Observation-example-early-warning-observation.html) / [口腔診査情報(見出し)](Observation-example-oral-exam-snapshot.html) / [口腔診査情報(歯)](Observation-example-oral-exam-tooth.html)
- [患者ファイル](DocumentReference-example-patient-file.html) / [文書作成で作った文書](DocumentReference-example-patient-document.html) / [様式テンプレートで作った文書](DocumentReference-example-document-form-file.html) / [DICOM スタディ](ImagingStudy-example-imaging-study.html)
