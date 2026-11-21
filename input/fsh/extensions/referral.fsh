// 地域連携の紹介台帳の拡張。

Extension: ReferralPartnerPractitioner
Id: referral-partner-practitioner
Title: "紹介元・紹介先の医師"
Description: "紹介受では紹介元の医師名、紹介では紹介先の医師名。連携先の医師がマスタに居るとは限らないので文字列で持つ。"
Context: ServiceRequest
* insert FCMeta
* value[x] only string

Extension: ReferralVisitDate
Id: referral-visit-date
Title: "受診日"
Description: "紹介受の患者が受診した日。記録すると受診待ちから返書待ちになる。外すと受診待ちに戻る。"
Context: ServiceRequest
* insert FCMeta
* value[x] only date

Extension: ReferralReply
Id: referral-reply
Title: "返書"
Description: "返書 1 通(紹介受は紹介元へ出した報告、紹介は紹介先から受け取った返書)。記録した順に末尾へ足し、取り消すと最後の 1 件を外す。"
Context: ServiceRequest
* insert FCMeta
* extension contains
    date 1..1 and
    kind 1..1 and
    note 0..1 and
    recorder 0..1 and
    document 0..1
* extension[date].value[x] only date
* extension[date] ^short = "送付日(紹介受)・受領日(紹介)"
* extension[kind].value[x] only code
* extension[kind].valueCode from ReferralReplyKindVS (required)
* extension[kind] ^short = "返書の区分"
* extension[note].value[x] only string
* extension[note] ^short = "メモ"
* extension[recorder].value[x] only Reference(FC_Practitioner)
* extension[recorder] ^short = "記録した職員(display = 氏名)"
* extension[document].value[x] only Reference(FC_PatientFile)
* extension[document] ^short = "返書の文書(患者ファイル、display = ファイル名(content.attachment.title))"
