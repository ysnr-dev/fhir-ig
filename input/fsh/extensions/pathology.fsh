// 病理検査(オーダー・レポート)の拡張。

Extension: PathoClinicalInfo
Id: patho-clinical-info
Title: "臨床情報(病理)"
Description: "臨床情報(病理)。"
Context: ServiceRequest
* insert FCMeta
* value[x] only string

Extension: PathoClinicalInfoQuestionnaireResponse
Id: patho-clinical-info-questionnaire-response
Title: "臨床情報テンプレートの記入(病理)"
Description: "臨床情報テンプレートの記入(病理)。"
Context: ServiceRequest
* insert FCMeta
* value[x] only Reference(QuestionnaireResponse)

Extension: PathoReportDue
Id: patho-report-due
Title: "報告希望日"
Description: "報告希望日。"
Context: ServiceRequest
* insert FCMeta
* value[x] only date

Extension: PathoOperatingRoom
Id: patho-operating-room
Title: "手術室(術中迅速)"
Description: "術中迅速のとき、検体を出す手術室(自由記載)。"
Context: ServiceRequest
* insert FCMeta
* value[x] only string

Extension: PathoSchemaImage
Id: patho-schema-image
Title: "シェーマ画像(病理オーダー)"
Description: "採取部位のシェーマ画像(image/png)。url は Binary/{id}。画像ごとに繰り返す。"
Context: ServiceRequest
* insert FCMeta
* value[x] only Attachment
* valueAttachment.contentType = #image/png
* valueAttachment.url 1..1

Extension: PathoReportImage
Id: patho-report-image
Title: "病理レポートの画像"
Description: "レポートに添える画像。kind は種類(肉眼写真 / 切り出し図 / 鏡検写真 / その他)、image は Binary を指す Attachment(title = 説明)。画像ごとに繰り返す。DiagnosticReport.media は Media を要求し上流で扱えないので使わない。"
Context: DiagnosticReport
* insert FCMeta
* extension contains
    kind 1..1 and
    image 1..1
* extension[kind].value[x] only Coding
* extension[kind].valueCoding from PathoReportImageKindVS (required)
* extension[image].value[x] only Attachment
* extension[image].valueAttachment.url 1..1

Extension: PathoDiagnosisResponse
Id: patho-diagnosis-response
Title: "病理診断のテンプレート回答"
Description: "診断(組織診・術中迅速)をテンプレート(シノプティックレポート)から記載したときの、記入内容の QuestionnaireResponse(同じ transaction で作る・更新する)。診断の Observation(LOINC 22637-3)の valueString にはその平文が入る。細胞診には付かない。紐付けを外すと QR も同じ transaction で消し、レポートの削除でも消す。"
Context: DiagnosticReport
* insert FCMeta
* value[x] only Reference(FC_QuestionnaireResponse)

Extension: PathoContainerCount
Id: patho-container-count
Title: "容器数(病理)"
Description: "検体を入れた容器の数(1 以上)。検体明細の contained Specimen に必ず 1 つ付く。1 検体が複数の容器に分かれることがあり、検体ラベルは検体明細ごとの容器数の和だけ刷る(容器ごとの台帳は FC_PathoContainerSpecimen)。"
Context: Specimen
* insert FCMeta
* value[x] only integer
* valueInteger ^minValueInteger = 1

Extension: PathoReportImportance
Id: patho-report-importance
Title: "病理レポートの重要度"
Description: "悪性 / 悪性疑い。指定したときだけ付く。確定した報告の検査結果確認の通知を alert(stat)に、患者説明の台帳を caution(urgent)にし、どちらにも重要度の表示名を添える。"
Context: DiagnosticReport
* insert FCMeta
* value[x] only Coding
* valueCoding from PathoReportImportanceVS (required)

Extension: PathoFollowUp
Id: patho-follow-up
Title: "フォロー推奨(病理)"
Description: "フォロー推奨(再生検・追加検査・他科受診などの推奨の内容と期限)。推奨と期限がそろったときだけ付く。報告が確定(final / amended / appended)していれば、依頼医宛のフォロー推奨 Task(followup-recommendation)が同じ transaction で作られる。"
Context: DiagnosticReport
* insert FollowUpExtension
