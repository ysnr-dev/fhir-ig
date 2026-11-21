// 地域連携の紹介台帳。紹介 1 件を ServiceRequest 1 件で持つ(部門オーダーではなく、明細・Task を持たない)。

Profile: FC_Referral
Parent: ServiceRequest
Id: fc-referral
Title: "紹介(共通)"
Description: """紹介台帳の ServiceRequest の共通形。紹介受([FC_ReferralInbound](StructureDefinition-fc-referral-inbound.html))と紹介([FC_ReferralOutbound](StructureDefinition-fc-referral-outbound.html))で requester と performer の向きが逆になる。

- category は 3 つで順序を固定する: オーダー種別(order-type#referral)、紹介の向き(referral-direction)、紹介の区分(referral-kind)。カルテのオーダー検索は `category:not` でこの種別を外す。
- status は active(進行中)で登録し、最終の区分の返書を記録すると completed(完了)にする。返書を待たずに終えるときは completed、取り消すときは revoked にする。返書を取り消すと completed は active に戻り、completed / revoked は画面の操作でも active に戻せる。
- authoredOn = 紹介日(紹介状の日付・申込日。その日の 00:00 をオフセット付きで)。occurrenceDateTime = 受診予定日(同じく 00:00、任意)。
- 自院の診療科は order-department 拡張(必須)。紹介元・紹介先の医師名は referral-partner-practitioner。
- reasonCode[0].text = 紹介目的、supportingInfo[0] = 紹介状・診療情報提供書(患者ファイル)、note[0].text = コメント。
- 編集は同じ id への PUT(読んだ版を If-Match に添える)。受診日と返書の拡張は編集フォームの外なので引き継ぐ。"""
* insert FCMeta
* ^abstract = true
* status from ReferralStatusVS (required)
* intent = #order
* category 3..3
* category ^slicing.discriminator[0].type = #pattern
* category ^slicing.discriminator[0].path = "$this"
* category ^slicing.rules = #open
* category ^slicing.ordered = true
* category ^slicing.description = "オーダー種別、紹介の向き、紹介の区分の順"
* category contains
    orderType 1..1 MS and
    direction 1..1 MS and
    kind 1..1 MS
* category[orderType] from OrderTypeVS (required)
* category[orderType].coding 1..1
* category[orderType].coding.system = "http://fhir-client.local/CodeSystem/order-type"
* category[orderType] = $order-type#referral "紹介"
* category[direction] from ReferralDirectionVS (required)
* category[direction].coding 1..1
* category[direction].coding.system = "http://fhir-client.local/CodeSystem/referral-direction"
* category[kind] from ReferralKindVS (required)
* category[kind].coding 1..1
* category[kind].coding.system = "http://fhir-client.local/CodeSystem/referral-kind"
* code 0..0
* basedOn 0..0
* subject 1..1
* subject only Reference(FC_Patient)
* authoredOn 1..1 MS
* authoredOn ^short = "紹介日(00:00、オフセット付き)"
* occurrence[x] only dateTime
* occurrence[x] MS
* occurrence[x] ^short = "受診予定日(00:00、オフセット付き)"
* reasonCode 0..1 MS
* reasonCode.text 1..1
* reasonCode.text ^short = "紹介目的"
* supportingInfo 0..1 MS
* supportingInfo only Reference(FC_PatientFile)
* supportingInfo ^short = "紹介状(紹介受)・診療情報提供書(紹介)。display = ファイル名(content.attachment.title)"
* note 0..1 MS
* note ^short = "note[0].text = コメント"
* extension contains
    OrderDepartment named orderDepartment 1..1 MS and
    ReferralPartnerPractitioner named partnerPractitioner 0..1 MS and
    ReferralVisitDate named visitDate 0..1 MS and
    ReferralReply named reply 0..* MS
* extension[orderDepartment] ^short = "自院の診療科"

Profile: FC_ReferralInbound
Parent: FC_Referral
Id: fc-referral-inbound
Title: "紹介受"
Description: """他院から受けた紹介。

- requester = 紹介元の医療機関(連携先の施設 Organization、display = 名称)。performer[0] = 自院の担当医(任意)。
- 受診を記録すると referral-visit-date を持つ(受診待ち → 返書待ち)。
- 返書は自院が紹介元へ出した報告(visit-report 受診報告 / interim-report 中間報告 / final-report 最終報告)。final-report で completed。"""
* category[direction] = ReferralDirectionCS#inbound "紹介受"
* category[kind] from ReferralKindInboundVS (required)
* requester 1..1 MS
* requester only Reference(FC_Facility)
* requester ^short = "紹介元の医療機関"
* performer 0..1 MS
* performer only Reference(FC_Practitioner)
* performer ^short = "自院の担当医"
* extension[partnerPractitioner] ^short = "紹介医"
* extension[reply].extension[kind].valueCode from ReferralReplyKindInboundVS (required)

Profile: FC_ReferralOutbound
Parent: FC_Referral
Id: fc-referral-outbound
Title: "紹介(紹介・逆紹介・転院)"
Description: """他院へ出した紹介。

- requester = 自院の担当医(任意)。performer[0] = 紹介先の医療機関(連携先の施設 Organization、display = 名称)。
- 受診日は持たない(登録した時点で返書待ち)。
- 返書は紹介先から受け取ったもの(received 返書受領 / interim-received 経過報告受領)。received で completed。"""
* category[direction] = ReferralDirectionCS#outbound "紹介"
* category[kind] from ReferralKindOutboundVS (required)
* requester 0..1 MS
* requester only Reference(FC_Practitioner)
* requester ^short = "自院の担当医"
* performer 1..1 MS
* performer only Reference(FC_Facility)
* performer ^short = "紹介先の医療機関"
* extension[partnerPractitioner] ^short = "紹介先医師"
* extension[visitDate] 0..0
* extension[reply].extension[kind].valueCode from ReferralReplyKindOutboundVS (required)
