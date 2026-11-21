// 地域連携の紹介台帳。

CodeSystem: ReferralDirectionCS
Id: referral-direction
Title: "紹介の向き"
Description: "紹介台帳の ServiceRequest.category の 2 番目。inbound = 他院から受けた紹介、outbound = 他院へ出した紹介。"
* insert EnumCS
* #inbound "紹介受"
* #outbound "紹介"

ValueSet: ReferralDirectionVS
Id: referral-direction-vs
Title: "紹介の向き ValueSet"
Description: "紹介の向き ValueSet。"
* insert AllOf(ReferralDirectionCS)

CodeSystem: ReferralKindCS
Id: referral-kind
Title: "紹介の区分"
Description: "紹介台帳の ServiceRequest.category の 3 番目。紹介受は visit / admission / exam、紹介は referral / counter-referral / transfer。逆紹介率は紹介の counter-referral を数える。"
* insert EnumCS
* #visit "診察"
* #admission "入院"
* #exam "検査"
* #referral "紹介"
* #counter-referral "逆紹介"
* #transfer "転院"

ValueSet: ReferralKindVS
Id: referral-kind-vs
Title: "紹介の区分 ValueSet"
Description: "紹介の区分 ValueSet。"
* insert AllOf(ReferralKindCS)

ValueSet: ReferralKindInboundVS
Id: referral-kind-inbound-vs
Title: "紹介の区分(紹介受)"
Description: "visit 診察 / admission 入院 / exam 検査"
* insert FCMeta
* ReferralKindCS#visit
* ReferralKindCS#admission
* ReferralKindCS#exam

ValueSet: ReferralKindOutboundVS
Id: referral-kind-outbound-vs
Title: "紹介の区分(紹介)"
Description: "referral 紹介 / counter-referral 逆紹介 / transfer 転院"
* insert FCMeta
* ReferralKindCS#referral
* ReferralKindCS#counter-referral
* ReferralKindCS#transfer

CodeSystem: ReferralReplyKindCS
Id: referral-reply-kind
Title: "返書の区分"
Description: "referral-reply 拡張の kind(valueCode)。紹介受は自院が出した報告、紹介は紹介先から受け取った返書。final-report 最終報告と received 返書受領を記録すると台帳は完了(completed)になる。"
* insert EnumCS
* #visit-report "受診報告"
* #interim-report "中間報告"
* #final-report "最終報告"
* #received "返書受領"
* #interim-received "経過報告受領"

ValueSet: ReferralReplyKindVS
Id: referral-reply-kind-vs
Title: "返書の区分 ValueSet"
Description: "返書の区分 ValueSet。"
* insert AllOf(ReferralReplyKindCS)

ValueSet: ReferralReplyKindInboundVS
Id: referral-reply-kind-inbound-vs
Title: "返書の区分(紹介受)"
Description: "visit-report 受診報告 / interim-report 中間報告 / final-report 最終報告"
* insert FCMeta
* ReferralReplyKindCS#visit-report
* ReferralReplyKindCS#interim-report
* ReferralReplyKindCS#final-report

ValueSet: ReferralReplyKindOutboundVS
Id: referral-reply-kind-outbound-vs
Title: "返書の区分(紹介)"
Description: "received 返書受領 / interim-received 経過報告受領"
* insert FCMeta
* ReferralReplyKindCS#received
* ReferralReplyKindCS#interim-received

ValueSet: ReferralStatusVS
Id: referral-status-vs
Title: "紹介の状態"
Description: "active 進行中 / completed 完了 / revoked 取消"
* insert FCMeta
* http://hl7.org/fhir/request-status#active
* http://hl7.org/fhir/request-status#completed
* http://hl7.org/fhir/request-status#revoked
