### 報告の共通点

検査結果・報告は **DiagnosticReport** で、`basedOn` がオーダーのヘッダ ServiceRequest、`result` が項目ごとの Observation、`specimen` が検体を指します。検体検査・細菌検査・病理は、オーダーに紐付けずに結果を登録(取込)でき、そのときは `basedOn` を持ちません。

| 報告 | プロファイル | category | code | status |
|---|---|---|---|---|
| 検体検査 | [FC_LabDiagnosticReport](StructureDefinition-fc-lab-diagnostic-report.html) | v2-0074#LAB + 入院・外来区分 | LOINC 11502-2 | preliminary 中間 / final 最終 / corrected 訂正 |
| 細菌検査 | [FC_MicroDiagnosticReport](StructureDefinition-fc-micro-diagnostic-report.html) | v2-0074#MB + 入院・外来区分 | LOINC 18725-2 | preliminary / final |
| 放射線 読影 | [FC_RadDiagnosticReport](StructureDefinition-fc-rad-diagnostic-report.html) | LOINC LP29684-5 + v2-0074#RAD + 入院・外来区分 | JP_DocumentCodes_CS#18748-4 | preliminary / final / amended |
| 生理検査 所見 | [FC_PhysioDiagnosticReport](StructureDefinition-fc-physio-diagnostic-report.html) | order-type#physio + v2-0074#OTH + 入院・外来区分 | exam-report#physio | preliminary / final / amended |
| 内視鏡 所見 | [FC_EndoscopyDiagnosticReport](StructureDefinition-fc-endoscopy-diagnostic-report.html) | order-type#endoscopy + v2-0074#OTH + 入院・外来区分 | LOINC 18751-8 | preliminary / final / amended |
| 病理診断 | [FC_PathoDiagnosticReport](StructureDefinition-fc-patho-diagnostic-report.html) | v2-0074#SP または #CP + 入院・外来区分 | LOINC 11526-1 | registered 下書き / preliminary / final / amended 訂正 / appended 追加 |

- 入院・外来区分は `v3-ActCode` の `IMP`(入院)/ `AMB`(外来)。オーダーと同じコード。
- 依頼科は `order-department` 拡張。
- 確定した報告を編集保存すると status が corrected(検体検査)/ amended(読影・生理検査・内視鏡)に遷移します。病理は amended 訂正報告か appended 追加報告を選びます。
- 中間報告(preliminary)・下書き(registered)でない報告で依頼医宛の `result-review` 通知が作られ、確認すると結果確認の Provenance(verifier + signature)が付きます。オーダーに紐付かない結果の通知は宛先(owner)を持ちません。
- 同じ報告に緊急異常値(検体検査)・重要所見(読影・生理検査・内視鏡)の通知が未対応で残っている間は `result-review` を作らず、既にある未対応の `result-review` は cancelled にします(1 つの結果に通知を 1 件にする)。緊急の通知を確認したときに、報告が final / corrected(amended)なら結果確認の Provenance も書き、未対応の `result-review` を completed にします。
- `effectiveDateTime` の意味は報告ごとに違います: 検体検査・細菌検査 = 検体日(採取日、日付のみ)、読影・生理検査・内視鏡 = 検査日時(実施記録の日時。無ければオーダーの実施予定日)、病理 = 報告日。`issued` と `performer` は検体検査と読影・生理検査・内視鏡が持ち、細菌検査と病理は持ちません。

### 検体検査

- 項目ごとの Observation([FC_LabResultObservation](StructureDefinition-fc-lab-result-observation.html)): `code.coding` = [院内結果項目(`lab-result-item`), JLAC11, JLAC10, 略称(`lab-item-abbreviation`。code = 結果項目コード、display = 略称)]。施設の結果項目コードを持たない項目は JLAC11 から始まります、値はマスタのデータ型で Quantity(UCUM)/ CodeableConcept / string、`interpretation` = v3(HH / H / L / LL / N)、`referenceRange`。
- パニック値(HH / LL)があると、報告区分に関係なく(中間報告でも)`lab-panic` 通知(priority = stat)が作られます。訂正で値が変わると本文を更新して未対応に戻し、パニック値が無くなると未対応の通知を cancelled にします。宛先が決まらないときは owner を持ちません。
- 検体は検体ラベルの Specimen を参照します(結果入力で作ることもある)。結果入力で作る検体は材料と行き先の組ごとに 1 件で、外注の項目の検体は `identifier` = `lab-tube-destination` を持ちます。
- 外注先で測った項目は `performer` = 外注先(オーダーの明細の外注先。取込では取込で指定した外注先)で、`specimen` は外注に出した管です。院内で測った項目は `performer` を持たず、実施施設は報告の `performer`(自院)に従います。

### 細菌検査

- 所見([FC_MicroFindingObservation](StructureDefinition-fc-micro-finding-observation.html)): 培養結果(陰性 / 陽性)、塗抹・鏡検所見(string)、喀痰品質評価(Miller & Jones 分類 / Geckler 分類)、膿尿評価(method = 判定方法)。
- 分離菌([FC_MicroIsolateObservation](StructureDefinition-fc-micro-isolate-observation.html)): `valueCodeableConcept` = 菌種(JANIS)、component = 菌量(半定量 / 定量)/ 菌数 / 起炎性。
- 感受性([FC_MicroSusceptibilityObservation](StructureDefinition-fc-micro-susceptibility-observation.html)): `code` = 抗菌薬(JANIS コード + 同じコードに略号を display として付けた coding)、`derivedFrom` = 分離菌、`method` = 測定法、MIC は Quantity(µg/mL、comparator)、component = 阻止円径 / 判定(+)、`interpretation` = S / I / R。
- オーダーに紐付く結果の保存・削除と同じ transaction で、進捗 Task(`micro-exam`)を進めます(最終報告で completed、中間報告で accepted、結果の削除で completed から accepted。[細菌検査](order-micro.html))。

### 放射線 読影

- `result` = 所見 Observation(category imaging、`rad-report-item#findings`、valueString)、`conclusion` = 診断、`resultsInterpreter` = 読影医。
- 画像は `rad-report-image`(source / annotated、Binary)、重要所見は `rad-critical-finding`(通知 Task)、テンプレート記入は `rad-report-findings-response` / `rad-report-conclusion-response`。
- フォロー推奨は `rad-follow-up`(複合拡張: recommendation = 推奨の内容、due = 期限)。報告が確定(final / amended / corrected)していて推奨と期限があれば、依頼医宛のフォロー推奨 Task(`followup-recommendation`、restriction.period.end = 期限)を同じ transaction で作り、検査結果フォローの台帳に載せます(通知のベルには出しません)。推奨・期限を変えると未対応に戻し、推奨を外すかレポートを削除すると未対応の Task を cancelled にします(対応済みは残す)。対応すると completed になり、output に対応の区分(`followup-resolution`: ordered / referred / declined / not-needed)と、出したオーダー(あるとき)が付きます(生理検査・内視鏡も同じ)。
- 重要所見の通知は暫定報告でも出します。要点を書き換えると通知を未対応に戻し、要点を外すと未対応の通知を cancelled にします。レポートを削除すると、未対応の重要所見・検査結果確認の通知を cancelled にします(生理検査・内視鏡も同じ)。

### 生理検査・内視鏡 所見

読影レポートと同じ形で、category・code・拡張の接頭辞(`physio-` / `endoscopy-`)が違います。

- category の 1 つ目はオーダー種別(`order-type#physio` / `#endoscopy`、実施記録 Procedure.category と同じ coding)で、`DiagnosticReport?category=` で種別ごとに引けます。2 つ目の v2-0074 は `OTH` に固定しています。
- code は生理検査が施設コード `exam-report#physio`(心電図・超音波・呼吸機能…と文書の種類が分かれるため)、内視鏡が LOINC 18751-8。`code.text` = 検査内容。
- `result` = 所見 Observation([FC_PhysioFindingsObservation](StructureDefinition-fc-physio-findings-observation.html) / [FC_EndoscopyFindingsObservation](StructureDefinition-fc-endoscopy-findings-observation.html)、category procedure、`physio-report-item#findings` / `endoscopy-report-item#findings`、valueString)、`conclusion` = 判定(生理検査)/ 診断(内視鏡)、`resultsInterpreter` = 記載医。
- 画像は `<接頭辞>-report-image`、重要所見は `<接頭辞>-critical-finding`(通知 Task `physio-critical-finding` / `endoscopy-critical-finding`)、フォロー推奨は `<接頭辞>-follow-up`、テンプレート記入は `<接頭辞>-report-findings-response` / `<接頭辞>-report-conclusion-response`。

### 病理診断

- `result` = セクションごとの Observation([FC_PathoFindingObservation](StructureDefinition-fc-patho-finding-observation.html)、LOINC 22634-0 肉眼所見 / 22635-7 顕微鏡所見 / 22637-3 診断 / 10157-6 採取法・検体処理法)。細胞診の診断は `patho-cyto-judgement` と component 推定病変。
- `specimen` = 検体(臓器・検体タイプ・実採取日)。検体が 1 件のときだけ Observation.specimen も指します。
- `status`: registered 下書き(一時保存。新規か下書きのレポートだけ。臨床側には結果として見せず、通知も作らない)/ preliminary 中間報告 / final 最終報告。確定(final / amended / appended)したレポートを直すときは amended 訂正報告か appended 追加報告を選び、final には戻しません。Observation の `status` はレポートと同じで、追加報告では amended です。
- `resultsInterpreter` = 診断医(最大 3 名、先頭が主たる診断医)。
- 画像は `patho-report-image`(kind + image)。
- 重要度(`patho-report-importance`: suspicious 悪性疑い / malignant 悪性)があると、検査結果確認の通知は priority = stat になり、input「印」に重要度の表示名が入ります。訂正・追加報告では「訂正報告」「追加報告」も「印」に入ります。
- 確定した報告では、依頼医宛の患者説明 Task([FC_ResultExplanationTask](StructureDefinition-fc-result-explanation-task.html)、`result-explanation`)を同じ transaction で作り、検査結果フォローの台帳に載せます(通知のベルには出しません)。確定後に保存し直すと説明済みでも未対応に戻します。説明を記録すると completed になり、output に対応の区分(`result-explanation-resolution`: explained 説明済 / referred 紹介先で説明 / not-needed 説明不要)と説明日が付きます。
- フォロー推奨は `patho-follow-up`(読影の `rad-follow-up` と同じ複合拡張)で、確定した報告でフォロー推奨 Task(`followup-recommendation`、種別 = patho)を作ります。
- レポートを削除すると、未対応の検査結果確認・患者説明・フォロー推奨の Task を cancelled にします。
- 診断(組織診・術中迅速)をテンプレート(シノプティックレポート。同梱は patho-synoptic-tnm-01 固形がん共通 TNM / patho-synoptic-colon-01 大腸癌)から記載したときは、`patho-diagnosis-response` が記入内容の QuestionnaireResponse を指し、診断の Observation の `valueString` にはその平文が入ります。QR はレポートと同じ transaction で作り、紐付けを外すと消します(レポートの削除でも消す)。テンプレートの項目は `pathology-synoptic` の `item.code` を持ち、院内がん登録の初期値(形態コード・グレード・病期)はこのコードで回答から値を拾います。レポートが指す QR はカルテの時系列に単独のカードとして出しません。

### JP Core との関係

検体検査の報告(DiagnosticReport)は JP_DiagnosticReport_Common から、結果項目(Observation)は FHIR の基本定義から派生しています。

### 例

- 検体検査: [報告](DiagnosticReport-example-lab-diagnostic-report.html) / [結果項目](Observation-example-lab-result-observation.html) / [結果項目(外注)](Observation-example-lab-outsource-result-observation.html) / [緊急異常値の通知](Task-example-lab-panic-task.html)
- 細菌検査: [報告](DiagnosticReport-example-micro-diagnostic-report.html) / [分離菌](Observation-example-micro-isolate-observation.html) / [感受性](Observation-example-micro-susceptibility-observation.html)
- 放射線: [読影レポート](DiagnosticReport-example-rad-diagnostic-report.html) / [重要所見の通知](Task-example-rad-critical-finding-task.html) / [フォロー推奨](Task-example-followup-recommendation-task.html)
- 生理検査: [所見レポート](DiagnosticReport-example-physio-diagnostic-report.html) / [所見](Observation-example-physio-findings-observation.html) / [重要所見の通知](Task-example-physio-critical-finding-task.html)
- 内視鏡: [所見レポート](DiagnosticReport-example-endoscopy-diagnostic-report.html) / [所見](Observation-example-endoscopy-findings-observation.html) / [重要所見の通知](Task-example-endoscopy-critical-finding-task.html)
- 病理: [レポート](DiagnosticReport-example-patho-diagnostic-report.html) / [細胞診の追加報告](DiagnosticReport-example-patho-cyto-diagnostic-report.html) / [検査結果確認(重要度あり)](Task-example-patho-result-review-task.html) / [患者説明](Task-example-patho-result-explanation-task.html)
