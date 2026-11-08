// チーム医療: チーム(CareTeam)、チーム依頼(ServiceRequest)と進捗 Task。

Profile: FC_CareTeam
Parent: CareTeam
Id: fc-care-team
Title: "チーム医療のチーム"
Description: """NST・ICT・褥瘡対策・緩和ケアなどの組織的なチーム。JP Core に CareTeam プロファイルは無い。

- subject を持たない(患者コンパートメントに入らない)。チーム依頼の宛先(ServiceRequest.performer と進捗 Task の owner)になる。
- status: active 有効 / inactive 無効。category[0] = チームの区分(care-team-kind)。
- participant: role = care-team-role(lead / member)、member = Practitioner(display = 氏名)。構成員の変更は CareTeam の PUT(読んだ版を If-Match に添える)。
- managingOrganization = 自院(自院が未設定なら持たない)。
- care-team-round-template = 回診記録の既定テンプレート(任意)。"""
* insert FCMeta
* status 1..1 MS
* status from FCCareTeamStatusVS (required)
* category 1..1 MS
* category from CareTeamKindVS (required)
* category.coding 1..1
* name 1..1 MS
* subject 0..0
* encounter 0..0
* participant MS
* participant.role 1..1
* participant.role from CareTeamRoleVS (required)
* participant.role.coding 1..1
* participant.member 1..1
* participant.member only Reference(FC_Practitioner)
* managingOrganization 0..1
* managingOrganization only Reference(FC_Facility)
* extension contains CareTeamRoundTemplate named roundTemplate 0..1

Profile: FC_TeamRequestOrder
Parent: FC_OrderHeader
Id: fc-team-request-order
Title: "チーム依頼"
Description: """チーム医療のチームへの介入依頼。明細 ServiceRequest は無い(他科依頼と同じ形)。

- status は Task と同じ transaction で動かす: active(依頼済・介入中)→ completed(終了)/ revoked(却下)。
- code = チームの区分(care-team-kind、一覧の絞り込み用)。occurrenceDateTime = 希望日。
- performer[0] = 依頼先のチーム(CareTeam、display = チーム名)。
- reasonCode[0].text = 依頼目的。テンプレートで書いたときは team-request-purpose-questionnaire-response。
- 回診記録は診療記録(Progress note、category = clinical-note-category#team-round、event = consult-note-event#round → 依頼)。回診記録の保存と同じ transaction で team-request-last-round / team-request-last-round-date / team-request-next-round を書き、依頼済なら Task を accepted にする。
- 進捗 Task(FC_TeamRequestTask)は登録と同じ transaction で requested のまま作り(focus = ヘッダの urn:uuid)、宛先(owner)を依頼先のチームにする。依頼済のあいだはチームあての通知としてメンバー全員に出る。編集では同じ transaction で Task に依頼先・依頼目的・希望日を写し直し、削除では Task も消す。"""
* category[orderType] = $order-type#team-request "チーム依頼"
* priority 1..1 MS
* priority from FCPriorityRoutineUrgentVS (required)
* code 0..1 MS
* code from CareTeamKindVS (required)
* occurrenceDateTime 1..1
* occurrenceDateTime ^short = "希望日"
* performer 1..1 MS
* performer only Reference(FC_CareTeam)
* reasonCode 0..1 MS
* reasonCode.text 1..1
* reasonCode.text ^short = "依頼目的"
* extension contains
    TeamRequestPurposeQuestionnaireResponse named purposeResponse 0..1 and
    TeamRequestNextRound named nextRound 0..1 MS and
    TeamRequestLastRound named lastRound 0..1 MS and
    TeamRequestLastRoundDate named lastRoundDate 0..1 MS

Profile: FC_TeamRequestTask
Parent: Task
Id: fc-team-request-task
Title: "チーム依頼 進捗 Task"
Description: """チーム依頼の進捗で、依頼済のあいだはチームあての通知を兼ねる。部門進捗 Task(FC_DepartmentTask)と同じ形に、宛先・依頼目的・希望日を加えたもの。

- status: requested 依頼済 / accepted 介入中 / completed 終了 / cancelled 却下。依頼の登録と同じ transaction で requested のまま作る。却下の理由は statusReason.text(却下以外へ動かすと外す)。
- intent = filler-order。focus = 依頼(同じ Bundle で登録するときは urn:uuid)、for = 患者。priority / requester は依頼から複製。authoredOn / lastModified を持つ。executionPeriod は FC_DepartmentTask と同じ(accepted で start、completed で end)。
- owner = 依頼先のチーム(CareTeam、display = チーム名)。メンバーが引き受けると owner = 引き受けた職員(display = 氏名)にし、元のチームを notification-team 拡張に残す(未対応のまま)。チームあてに戻すと owner をチームに戻して拡張を外す。依頼先のチームを変えた編集では、引受けを外して新しいチームあてにする。
- description = 依頼目的(依頼の reasonCode[0].text。無ければ持たない)。input: 希望日(valueDate = 依頼の occurrenceDateTime の日付)。"""
* insert FCMeta
* intent = #filler-order
* code 1..1 MS
* code = $task-code#team-request "チーム依頼"
* code.coding 1..1
* status from FCTaskStatusBasicVS (required)
* focus 1..1 MS
* focus only Reference(FC_TeamRequestOrder)
* for 1..1 MS
* for only Reference(FC_Patient)
* authoredOn 1..1
* lastModified 1..1
* requester only Reference(FC_Practitioner)
* owner 1..1 MS
* owner only Reference(FC_CareTeam or FC_Practitioner)
* owner ^short = "依頼先のチーム。メンバーが引き受けたらその職員"
* executionPeriod MS
* description MS
* description ^short = "依頼目的"
* statusReason.text ^short = "却下の理由"
* businessStatus 0..0
* extension contains NotificationTeam named team 0..1 MS
* insert TaskInputSlicing
* input contains desiredDate 0..1 MS
* input[desiredDate].type.text = "希望日"
* input[desiredDate].value[x] only date
