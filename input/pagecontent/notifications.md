### Task の 2 つの使い方

Task は同じ CodeSystem(`task-code`)を使う 2 つの系統があります。

| 系統 | 共通プロファイル | intent | focus | owner |
|---|---|---|---|---|
| 部門進捗 Task | [FC_DepartmentTask](StructureDefinition-fc-department-task.html) | filler-order | ヘッダ ServiceRequest | 無し(看護指示は看護師、服薬指導は担当薬剤師、チーム依頼は依頼先のチーム) |
| 通知 Task | [FC_NotificationTask](StructureDefinition-fc-notification-task.html) | filler-order | 通知の対象(Provenance / Encounter / DiagnosticReport / Observation / ServiceRequest) | 宛先の職員 |

持参薬鑑別([FC_BroughtMedReviewTask](StructureDefinition-fc-brought-med-review-task.html))は intent = order の作業 Task で、どちらにも属しません。

### 部門進捗 Task

| code | 種別 | 状態(code: 表示) |
|---|---|---|
| lab-exam | 検体検査 | requested 依頼済 / accepted 受付済 / completed 実施済 / cancelled 中止 |
| rad-exam | 放射線検査 | 同上 |
| endoscopy-exam | 内視鏡 | 同上 |
| physio-exam | 生理検査 | 同上 |
| patho-exam | 病理検査 | requested 依頼済 / accepted 受付済 / completed 検査済 / cancelled 中止 |
| micro-exam | 細菌検査 | requested 依頼済 / accepted 受付済 / completed 報告済 / cancelled 中止 |
| treatment | 処置 | requested / accepted / completed / cancelled |
| surgery | 手術 | requested 申込済 / accepted 受付済 / in-progress 入室中 / completed 実施済 / cancelled 中止 |
| transfusion | 輸血 | requested 依頼済 / accepted 受付済 / in-progress 出庫済 / completed 実施済 / cancelled 中止 |
| radiotherapy | 放射線治療 | requested 処方済 / accepted 計画中 / in-progress 治療中 / on-hold 休止 / completed 終了 / cancelled 中止 |
| rehab | リハビリ | requested 依頼済 / accepted 実施中 / completed 終了 / cancelled 中止 |
| dialysis | 透析 | requested 依頼済 / accepted 実施中 / on-hold 中断(statusReason.text = 中断の期間)/ completed 終了 / cancelled 中止 |
| nutrition-guidance | 栄養指導 | 同上 |
| medication-guidance | 服薬指導 | 同上(owner = 担当薬剤師) |
| consult | 他科依頼 | requested 依頼済 / accepted 対応中 / completed 回答済 / cancelled 取消 |
| team-request | チーム依頼 | requested 依頼済 / accepted 介入中 / completed 終了 / cancelled 却下([FC_TeamRequestTask](StructureDefinition-fc-team-request-task.html)。owner = 依頼先のチーム) |
| nursing | 看護指示 | requested 指示受け待ち / accepted 指示受け済 / cancelled 中止 |
| rx-dispense | 調剤 | requested 依頼済 / accepted 受付済 / on-hold 照会中・処方変更待ち / in-progress 調剤済 / completed 実施済 / cancelled 中止 |
| injection | 注射 | requested 依頼済 / accepted 受付済 / on-hold 照会中・処方変更待ち / in-progress 払出済 / completed 実施済 / cancelled 中止 |

- Task が無い = requested。最初の状態変更で作られます(看護指示とチーム依頼は登録時に requested で作る。放射線検査の即時実施・処置の即実施は completed、日程未定のまま入室した手術は in-progress で、最初からその状態で作る)。
- `executionPeriod`: accepted / in-progress / on-hold で start(最初に受け付けた時刻を保つ)、completed で end が加わります。requested / cancelled では持ちません。
- リハビリ・透析・栄養指導・服薬指導・看護行為・与薬・放射線治療の実施記録は Task を変えません(期間中は accepted / in-progress のまま)。
- 中止(cancelled)は、同じ transaction でオーダーのヘッダ ServiceRequest を revoked にします(処方・注射は薬剤行も cancelled)。中止取消で active に戻します([共通規約](guidance-common.html))。
- レジメンの日オーダーを中止したとき、調剤・注射の Task は cancelled になり `statusReason.text` に中止理由を持ちます。
- 調剤・注射の Task は、疑義照会の回答待ちの間 on-hold になり `statusReason` に止めている理由(`rx-hold-reason`: 照会中 / 処方変更待ち)を持ちます([薬剤](medication.html))。
- `priority` / `requester` はオーダーから複製。`authoredOn` / `lastModified`。
- 上流サーバーの Task は inv-1(lastModified ≥ authoredOn)を検証します。

### 通知 Task

通知の種別はアプリのレジストリ(`notificationRegistry.tsx`)に 1 要素ずつ登録され、種別を足すのはレジストリへの追加です。

| code | 種別 | 重要度(priority) | focus | input(type.text) | プロファイル |
|---|---|---|---|---|---|
| order-approval | オーダー承認 | info(routine) | Provenance | 活動 / 種別(prescription / injection / lab-order / rad-order / chemo-regimen などカルテのカード種別)/ 対象オーダー / 開始日 / 依頼 / セット / 研修医 | [FC_OrderApprovalTask](StructureDefinition-fc-order-approval-task.html) |
| brought-med-identified | 持参薬鑑別済 | info | Encounter | 入院 / 入院日 / 剤数 / 判断待ち | [FC_BroughtMedIdentifiedTask](StructureDefinition-fc-brought-med-identified-task.html) |
| document-due | 文書作成 | info、期限あり | Encounter(退院時サマリー)/ ServiceRequest(指導・管理料の要件の文書) | 文書 / 文書名 / 入院 / 退院日 / 期限(退院時サマリー)、文書 / 文書名 / テンプレート / 算定項目 / 算定コード / 算定日 / 期限(指導・管理料) | [FC_DocumentDueTask](StructureDefinition-fc-document-due-task.html) |
| lab-panic | 緊急異常値 | alert(stat) | DiagnosticReport | 検体採取日 + 項目ごとの値 | [FC_LabPanicTask](StructureDefinition-fc-lab-panic-task.html) |
| result-review | 検査結果確認 | info(病理の重要度があれば alert(stat)) | DiagnosticReport | 種別 / 対象日 / 内容 / 印(病理の重要度・訂正・追加報告) | [FC_ResultReviewTask](StructureDefinition-fc-result-review-task.html) |
| rad-critical-finding | 重要所見 | alert(stat) | DiagnosticReport | 撮影日 / 撮影内容 / 要点 | [FC_RadCriticalFindingTask](StructureDefinition-fc-rad-critical-finding-task.html) |
| physio-critical-finding | 重要所見(生理検査) | alert(stat) | DiagnosticReport | 検査日 / 検査内容 / 要点 | [FC_PhysioCriticalFindingTask](StructureDefinition-fc-physio-critical-finding-task.html) |
| endoscopy-critical-finding | 重要所見(内視鏡) | alert(stat) | DiagnosticReport | 検査日 / 検査内容 / 要点 | [FC_EndoscopyCriticalFindingTask](StructureDefinition-fc-endoscopy-critical-finding-task.html) |
| pathway-variance | パスのバリアンス | caution(urgent) | 評価 Observation | パス名 / 適用 / 病日 / 病日の表示 / 対象日 / アウトカム | [FC_PathwayVarianceTask](StructureDefinition-fc-pathway-variance-task.html) |
| radiotherapy-review-due | 放射線治療の診察 | info | ServiceRequest | 治療コース / 前回の診察 | [FC_RadiotherapyReviewDueTask](StructureDefinition-fc-radiotherapy-review-due-task.html) |
| nursing-summary-returned | 看護サマリー差戻し | info | 看護サマリー Composition | 看護サマリ / 理由 | [FC_NursingSummaryReturnedTask](StructureDefinition-fc-nursing-summary-returned-task.html) |
| note-countersign | カルテ承認 | info | 診療記録 Composition | 記録 / 研修医(代行入力の記録は入力者) | [FC_NoteCountersignTask](StructureDefinition-fc-note-countersign-task.html) |
| note-returned | カルテ差戻し | info | 診療記録 Composition | 記録 / 理由 | [FC_NoteReturnedTask](StructureDefinition-fc-note-returned-task.html) |
| dpc-recoding-due | DPC再判定 | info | Encounter | 入院 / 転棟日 / 転棟元 / 転棟先 | [FC_DpcRecodingDueTask](StructureDefinition-fc-dpc-recoding-due-task.html) |
| rx-inquiry | 疑義照会 | caution(urgent) | 処方・注射のヘッダ ServiceRequest | 照会内容 / オーダー種別 / オーダー。回答は output(回答区分 / 回答) | [FC_RxInquiryTask](StructureDefinition-fc-rx-inquiry-task.html) |
| rx-inquiry-answered | 疑義照会回答 | info | 処方・注射のヘッダ ServiceRequest | 照会内容 / オーダー種別 / オーダー / 回答区分 / 回答 | [FC_RxInquiryAnsweredTask](StructureDefinition-fc-rx-inquiry-answered-task.html) |
| meal-allergy-check | 食事のアレルギー確認 | alert(stat、重篤化リスクが高いとき)/ caution(urgent) | 食事オーダー ServiceRequest | アレルギー(valueReference)/ アレルゲン / 食事オーダー / 開始日 | [FC_MealAllergyCheckTask](StructureDefinition-fc-meal-allergy-check-task.html) |
| ews-alert | 早期警告 | alert(stat、区分が高)/ caution(urgent) | NEWS2 Observation | 合計(valueInteger)/ 区分(valueCode)/ 項目 / 欠測 / 測定日時(valueDateTime) | [FC_EwsAlertTask](StructureDefinition-fc-ews-alert-task.html) |
| antimicrobial-notification | 特定抗菌薬の届出 | caution(urgent) | 処方・注射のヘッダ ServiceRequest | 区分(valueCode)/ 薬剤 / 種別 / 開始日 / 束 / 届出書(valueReference) | [FC_AntimicrobialNotificationTask](StructureDefinition-fc-antimicrobial-notification-task.html) |
| followup-recommendation | フォロー推奨 | info(routine)、期限あり | 所見レポート・病理診断レポート DiagnosticReport | 種別 / 検査日 / 検査内容 / 推奨。対応は output(対応 / 対応オーダー) | [FC_FollowUpRecommendationTask](StructureDefinition-fc-followup-recommendation-task.html) |
| result-explanation | 患者説明 | info(routine)/ 重要度があれば caution(urgent) | 病理診断レポート DiagnosticReport | 種別 / 対象日 / 内容 / 重要度 / 報告区分。記録は output(対応 / 説明日) | [FC_ResultExplanationTask](StructureDefinition-fc-result-explanation-task.html) |

- `status`: requested 未対応 / completed 対応済 / cancelled 取消。`owner` = 宛先の職員、`requester` = 発生させた職員、`basedOn` = 関連するオーダー。`description` = 人が読める要約 1 行、`code.text` = 種別名、`authoredOn` / `lastModified` は常に持ちます。
- 宛先が決まらないときは `owner` を持ちません: オーダーに紐付かない結果の緊急異常値・検査結果確認、主治医のいない入院の持参薬鑑別済・文書作成の督促・DPC 再判定の督促、主治医のいない入院や入院外のバリアンス。
- チームあての通知: チーム依頼の進捗 Task([FC_TeamRequestTask](StructureDefinition-fc-team-request-task.html))は依頼済のあいだ、宛先(`owner`)が依頼先のチーム(CareTeam)の通知としてメンバー全員の一覧に出て、誰かが受付・却下すると消えます。メンバーが「引受」すると `owner` を引き受けた職員にし、元のチームを `notification-team` 拡張に残します(未対応のまま)。「戻す」で `owner` をチームに戻して拡張を外します。どちらも読んだ版で書くので、先に別のメンバーが書いていれば 412 になります。`description` = 依頼目的、input 希望日(valueDate)。
- 日付の input は `valueDate` です(退院日 / 期限 / 対象日 / 検体採取日 / 撮影日 / 検査日 / 入院日 / 前回の診察 / 転棟日)。
- 内容が変わると同じ Task を書き換えて未対応に戻します(前の対応記録の `note` / `executionPeriod` は消す)。
- 食事のアレルギー確認は、アレルギーの保存と同じ transaction で、そのアレルギーを写していない進行中の食事オーダーごとに作ります([食事](order-meal.html))。
- 早期警告は、入院中の患者のバイタル測定と同じ transaction で作り、同じ入院の未対応の通知は書き換えて出し直します(区分が下限を下回れば cancelled)。特定抗菌薬の届出は、届出制・許可制の抗菌薬を含む処方・注射の登録と同じ transaction で作り、届出書の提出で completed(許可制は AST の許可で completed)になります([薬剤](medication.html))。フォロー推奨と患者説明は通知のベルには出さず、検査結果フォローの台帳に載ります([検査結果・報告](results.html))。
- 検査結果確認は、同じ報告の緊急異常値・重要所見が未対応の間は作りません([検査結果・報告](results.html))。パスのバリアンスは、重要アウトカム(CriticalIndicator = Y)を未達成にしたときだけ作り、未達成でなくなれば cancelled にします。
- `restriction.period.end` = 期限(日付のみ)。対応済みにすると `executionPeriod` と `note`(authorReference / time / text)が付きます。
- backend もオーダー承認 Task を backfill します(`notifications.rake`)。
- 研修医・学生(Practitioner に `trainee-level`)の活動は指導医のカウンターサインの対象です。オーダー承認・カルテ承認は、その研修医が属する指導医グループの指導医ごとに 1 件ずつ作り(1 通知 = 1 宛先。指導医が登録されていなければ作らない)、誰かが承認すると、その人の Task を completed、残りを cancelled にします。カルテ承認の `note` には指導医のコメント(`task-note-comment` = true)が積まれ、対応済みにしても残ります。指導医グループは backend のマスタで、FHIR リソースではありません。

### Provenance

- オーダーの来歴([FC_OrderProvenance](StructureDefinition-fc-order-provenance.html)): オーダーの登録・変更に 1 件(ログイン中のアカウントに紐付く医療従事者が無いとき、またはヘッダに requester が無いときは付かない)。`target` = ヘッダ ServiceRequest(同じ Bundle の MedicationRequest も。明細 ServiceRequest は含めない。パス適用では根の CarePlan、フェーズ単位の追加適用ではそのフェーズ最初の病日の CarePlan)。中止・完了・休止・再開の来歴は、別の transaction で `ServiceRequest/{id}` を target に作ることがあります。`activity` = v3-DataOperation(CREATE / UPDATE / CANCEL / REACTIVATE / COMPLETE / SUSPEND / RESUME)。`agent` = author(依頼医)と enterer(ログイン中の職員、onBehalfOf = 依頼医)。enterer ≠ author が代行入力で、承認依頼の通知が依頼医に届き(パス適用の来歴には通知を作らない)、承認で verifier の agent と signature(Verification Signature、data 無し)が加わります。研修医・学生が自分を依頼医として入れた活動は author.role = `trainee-level#resident` / `#student` を持ち、承認依頼は指導医に届きます。
- 警告の確認の来歴([FC_AdvisoryOverrideProvenance](StructureDefinition-fc-advisory-override-provenance.html)): オーダーの警告のうち確認を要するものを、理由を添えて無視して登録したとき、オーダーの来歴とは別の 1 件として同じ transaction に付きます。`target` はオーダーの来歴と同じ、`activity` = `provenance-activity#override`、`agent` = enterer(無視した本人)だけ、`reason` = 無視した警告 1 件ずつ(coding = 理由 `advisory-override-reason`、text = 警告の種類と文)。
- 結果確認の来歴([FC_ReviewProvenance](StructureDefinition-fc-review-provenance.html)): verifier と signature だけで activity は持ちません。
- 削除の来歴([FC_DeleteProvenance](StructureDefinition-fc-delete-provenance.html)): 診療記録(患者・記録・オーダー・薬剤・観察・報告・検体・実施記録・病名・アレルギー・文書・注意情報・計画・入院・予約・画像)を消すと、backend の中継が同じ transaction に 1 件足します(画面は組み立てない)。`target` = 消したリソース、`activity` = v3-DataOperation#DELETE、`agent` = enterer(消した職員。医療従事者でないアカウントは display = ログイン名だけ)、`reason[0].text` = 画面で入力した削除の理由(入力したときだけ)。上流は論理削除で直前の内容を `_history` に残すので、カルテ印刷の履歴はこれと合わせて「誰が・いつ・なぜ消したか」を出します。
- 単一ヘッダの Bundle でも fullUrl が必須です。fullUrl が無いと来歴とパスの参照が付きません。

### 例

- [オーダーの来歴](Provenance-example-order-provenance.html) / [オーダーの来歴(研修医)](Provenance-example-trainee-order-provenance.html) / [結果確認の来歴](Provenance-example-review-provenance.html) / [警告の確認の来歴](Provenance-example-advisory-override-provenance.html) / [削除の来歴](Provenance-example-delete-provenance.html)
- [チーム依頼(チームあて)](Task-example-team-request-task.html) / [チーム依頼(引受け済み)](Task-example-team-request-task-claimed.html)
- [オーダー承認](Task-example-order-approval-task.html) / [持参薬鑑別済](Task-example-brought-med-identified-task.html) / [文書作成](Task-example-document-due-task.html) / [文書作成(指導・管理料)](Task-example-fee-document-due-task.html) / [緊急異常値](Task-example-lab-panic-task.html) / [検査結果確認](Task-example-result-review-task.html) / [重要所見](Task-example-rad-critical-finding-task.html) / [重要所見(生理検査)](Task-example-physio-critical-finding-task.html) / [重要所見(内視鏡)](Task-example-endoscopy-critical-finding-task.html) / [バリアンス](Task-example-pathway-variance-task.html) / [放射線治療の診察](Task-example-radiotherapy-review-due-task.html) / [看護サマリー差戻し](Task-example-nursing-summary-returned-task.html) / [オーダー承認(研修医)](Task-example-trainee-order-approval-task.html) / [カルテ承認](Task-example-note-countersign-task.html) / [カルテ承認(代行入力)](Task-example-note-proxy-approval-task.html) / [カルテ差戻し](Task-example-note-returned-task.html) / [DPC再判定](Task-example-dpc-recoding-due-task.html) / [疑義照会](Task-example-rx-inquiry-task.html) / [疑義照会回答](Task-example-rx-inquiry-answered-task.html) / [食事のアレルギー確認](Task-example-meal-allergy-check-task.html) / [早期警告](Task-example-ews-alert-task.html) / [特定抗菌薬の届出](Task-example-antimicrobial-notification-task.html) / [フォロー推奨](Task-example-followup-recommendation-task.html) / [患者説明](Task-example-patho-result-explanation-task.html)
