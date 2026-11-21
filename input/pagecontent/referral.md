### 概要

地域連携の紹介台帳は、他院から受けた紹介(紹介受)と、他院へ出した紹介(紹介・逆紹介・転院)を 1 件ずつ **ServiceRequest** 1 件で持ちます。部門オーダーではないので明細・Task・実施記録を持たず、カルテのタイムラインにも出しません(カルテのオーダー検索は `category:not` で `order-type#referral` を外す)。受診と返書は台帳そのものの属性として拡張に書きます。

紹介元・紹介先の医療機関は連携先の施設 Organization([FC_Facility](StructureDefinition-fc-facility.html)、[患者・管理リソース](admin.html))、紹介状・診療情報提供書・返書の文書は患者ファイル([FC_PatientFile](StructureDefinition-fc-patient-file.html))を指します。台帳から文書は作りません。

### 構造

<div style="overflow: hidden;"><pre class="language-mermaid"><code class="language-mermaid">flowchart BT
  IN["ServiceRequest&lt;br/&gt;referral inbound"]
  OUT["ServiceRequest&lt;br/&gt;referral outbound"]
  ORG["Organization&lt;br/&gt;partner facility"]:::ext
  PR["Practitioner&lt;br/&gt;own doctor"]:::ext
  DEP["Organization&lt;br/&gt;department"]:::ext
  DOC["DocumentReference&lt;br/&gt;patient file"]:::ext
  IN -- requester --> ORG
  IN -- performer --> PR
  OUT -- requester --> PR
  OUT -- performer --> ORG
  IN -- "order-department (extension)" --> DEP
  OUT -- "order-department (extension)" --> DEP
  IN -- supportingInfo --> DOC
  OUT -- supportingInfo --> DOC
  IN -- "referral-reply (extension)" --> DOC
  OUT -- "referral-reply (extension)" --> DOC
  classDef ext stroke-dasharray: 4 3
</code></pre></div>

<table class="grid" style="clear: both;">
<thead><tr><th>リソース</th><th>プロファイル</th><th>参照</th><th>主な要素・備考</th></tr></thead>
<tbody>
<tr><td style="white-space: nowrap;"><b>ServiceRequest</b> 紹介受</td><td><a href="StructureDefinition-fc-referral-inbound.html">FC_ReferralInbound</a></td><td><span style="white-space: nowrap;"><code>requester</code>&nbsp;→&nbsp;紹介元の医療機関</span><br><span style="white-space: nowrap;"><code>performer</code>&nbsp;→&nbsp;自院の担当医</span><br><span style="white-space: nowrap;"><code>supportingInfo</code>&nbsp;→&nbsp;紹介状</span></td><td><code>category</code> = order-type#referral / referral-direction#inbound / referral-kind(visit / admission / exam)<br><code>authoredOn</code> = 紹介日<br><code>occurrenceDateTime</code> = 受診予定日<br><code>extension</code>: order-department / referral-partner-practitioner(紹介医) / referral-visit-date / referral-reply</td></tr>
<tr><td style="white-space: nowrap;"><b>ServiceRequest</b> 紹介</td><td><a href="StructureDefinition-fc-referral-outbound.html">FC_ReferralOutbound</a></td><td><span style="white-space: nowrap;"><code>requester</code>&nbsp;→&nbsp;自院の担当医</span><br><span style="white-space: nowrap;"><code>performer</code>&nbsp;→&nbsp;紹介先の医療機関</span><br><span style="white-space: nowrap;"><code>supportingInfo</code>&nbsp;→&nbsp;診療情報提供書</span></td><td><code>category</code> = order-type#referral / referral-direction#outbound / referral-kind(referral / counter-referral / transfer)<br><code>authoredOn</code> = 紹介日<br><code>occurrenceDateTime</code> = 紹介先の受診予定日<br><code>extension</code>: order-department / referral-partner-practitioner(紹介先医師) / referral-reply</td></tr>
</tbody>
</table>

### 要素

- `category` は 3 つで順序を固定します: オーダー種別(`order-type#referral`)、紹介の向き(`referral-direction`: inbound 紹介受 / outbound 紹介)、紹介の区分(`referral-kind`)。一覧は `category` を 2 回渡して(AND)種別と向きで絞ります。
- `authoredOn` = 紹介日(紹介状の日付・申込日)、`occurrenceDateTime` = 受診予定日(任意)。どちらもその日の 00:00 をオフセット付きで書きます。
- 紹介受は `requester` = 紹介元の医療機関、`performer[0]` = 自院の担当医。紹介は `requester` = 自院の担当医、`performer[0]` = 紹介先の医療機関。医療機関は必須、担当医は任意で、どちらも display に名称・氏名を持ちます。連携先での絞り込みは `requester=Organization/{id}`(紹介受)・`performer=Organization/{id}`(紹介)です。
- 自院の診療科は `order-department` 拡張(必須、上流の `department` 検索で引ける)。紹介元・紹介先の医師名は、連携先の医師がマスタに居るとは限らないので `referral-partner-practitioner` に文字列で持ちます(任意)。
- `reasonCode[0].text` = 紹介目的、`supportingInfo[0]` = 紹介状(紹介受)・診療情報提供書(紹介)の患者ファイル(display = ファイル名)、`note[0].text` = コメント。いずれも任意です。
- 登録は transaction の POST(`fullUrl` = urn:uuid)、編集は同じ id への PUT(読んだ版を If-Match に添える)です。編集でもフォームの外にある受診日と返書の拡張は引き継ぎます。

### 受診・返書と状態

| 画面の状態 | `status` | 条件 |
|---|---|---|
| 受診待ち | active | 紹介受で `referral-visit-date` が無い |
| 返書待ち | active | 紹介受で受診日あり、または紹介 |
| 完了 | completed | 最終の区分の返書を記録した、または「完了」 |
| 取消 | revoked | 「取消」 |

- 受診日(`referral-visit-date`、valueDate)は紹介受だけが持ちます。受診日の変更は値の差し替え、外すと受診待ちに戻ります。
- 返書は 1 通ごとに `referral-reply` 拡張を 1 つ末尾に足します。子拡張は `date`(送付日・受領日)、`kind`(valueCode、`referral-reply-kind`)、`note`(メモ、任意)、`recorder`(記録した職員の Practitioner、display = 氏名。職員に紐づかないログインでは無し)、`document`(返書の患者ファイル、任意)。
  - 紹介受の返書は自院が紹介元へ出した報告: visit-report 受診報告 / interim-report 中間報告 / final-report 最終報告。
  - 紹介の返書は紹介先から受け取ったもの: received 返書受領 / interim-received 経過報告受領。
  - final-report と received を記録すると同じ PUT で `completed` にします。
- 返書の取り消しは最後の `referral-reply` を外し、`completed` なら `active` に戻します。
- 返書を待たずに終えるときは `completed`(完了)、取り消すときは `revoked`。どちらも `active` に戻せます。削除はしません。

### 例

- [紹介受(最終報告まで記録して完了)](ServiceRequest-example-referral-inbound.html)
- [紹介(逆紹介、返書待ち)](ServiceRequest-example-referral-outbound.html)
- [連携先の施設](Organization-example-partner-organization.html)
