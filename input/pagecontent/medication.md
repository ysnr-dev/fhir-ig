### 処方

<div style="overflow: hidden;"><pre class="language-mermaid"><code class="language-mermaid">flowchart BT
  SR["ServiceRequest&lt;br/&gt;order header"]
  MR["MedicationRequest&lt;br/&gt;drug line"] -- basedOn --> SR
  TD["Task&lt;br/&gt;rx-dispense"] -- focus --> SR
  TI["Task&lt;br/&gt;rx-inquiry"] -- focus --> SR
  TV["Task&lt;br/&gt;rx-verification"] -- focus --> SR
  PR["Procedure&lt;br/&gt;administration record"] -- basedOn --> SR
  SR -. orderDetail .-> MR
  MD["MedicationDispense&lt;br/&gt;dispense"] -- authorizingPrescription --> MR
  MA["MedicationAdministration"] -- partOf --> PR
  MA -- request --> MR
</code></pre></div>

<table class="grid" style="clear: both;">
<thead><tr><th>リソース</th><th>プロファイル</th><th>参照</th><th>主な要素・備考</th></tr></thead>
<tbody>
<tr><td style="white-space: nowrap;"><b>ServiceRequest</b> ヘッダ</td><td><a href="StructureDefinition-fc-prescription-order.html">FC_PrescriptionOrder</a></td><td></td><td><code>category</code> = prescription + 入院・外来区分 + 処方区分<br><code>orderDetail[]</code> = "RP{n}-{m}" + prescription-medication-request → MedicationRequest<br><code>extension</code>: prescription-dose-basis(1 回量で入力した処方だけ)</td></tr>
<tr><td style="white-space: nowrap;"><span style="white-space: pre; color: #888;">├ </span><b>MedicationRequest</b> 薬剤行</td><td><a href="StructureDefinition-fc-prescription-medication-request.html">FC_PrescriptionMedicationRequest</a></td><td><span style="white-space: nowrap;"><code>basedOn</code>&nbsp;→&nbsp;ヘッダ</span></td><td><code>identifier</code> = RP 番号 + RP 内連番<br><code>dosageInstruction[0]</code> = 用法・用量・補足用法<br><code>dispenseRequest.expectedSupplyDuration</code> = 日数<br><code>dispenseRequest.extension</code> = 調剤指示<br><code>substitution</code> = 後発品変更不可<br><code>extension</code>: promised-prescription(約束処方の構成薬)</td></tr>
<tr><td style="white-space: nowrap;"><span style="white-space: pre; color: #888;">├ </span><b>Task</b> rx-dispense</td><td><a href="StructureDefinition-fc-rx-dispense-task.html">FC_RxDispenseTask</a></td><td><span style="white-space: nowrap;"><code>focus</code>&nbsp;→&nbsp;ヘッダ</span></td><td>疑義照会の回答待ちは <code>on-hold</code></td></tr>
<tr><td style="white-space: nowrap;"><span style="white-space: pre; color: #888;">├ </span><b>Task</b> rx-inquiry</td><td><a href="StructureDefinition-fc-rx-inquiry-task.html">FC_RxInquiryTask</a></td><td><span style="white-space: nowrap;"><code>focus</code>&nbsp;→&nbsp;ヘッダ</span></td><td>疑義照会(処方医宛の通知)</td></tr>
<tr><td style="white-space: nowrap;"><span style="white-space: pre; color: #888;">├ </span><b>Task</b> rx-verification</td><td><a href="StructureDefinition-fc-rx-verification-task.html">FC_RxVerificationTask</a></td><td><span style="white-space: nowrap;"><code>focus</code>&nbsp;→&nbsp;ヘッダ</span></td><td>処方監査(院内処方のみ)</td></tr>
<tr><td style="white-space: nowrap;"><span style="white-space: pre; color: #888;">├ </span><b>MedicationDispense</b> 調剤</td><td><a href="StructureDefinition-fc-medication-dispense.html">FC_MedicationDispense</a></td><td><span style="white-space: nowrap;"><code>authorizingPrescription</code>&nbsp;→&nbsp;薬剤行</span></td><td>薬剤行ごと、Task と同じ transaction</td></tr>
<tr><td style="white-space: nowrap;"><span style="white-space: pre; color: #888;">└ </span><b>Procedure</b> 与薬記録</td><td><a href="StructureDefinition-fc-oral-administration-procedure.html">FC_OralAdministrationProcedure</a></td><td><span style="white-space: nowrap;"><code>basedOn</code>&nbsp;→&nbsp;ヘッダ</span></td><td>服用予定ごと</td></tr>
<tr><td style="white-space: nowrap;"><span style="white-space: pre; color: #888;">  └ </span><b>MedicationAdministration</b></td><td><a href="StructureDefinition-fc-medication-administration.html">FC_MedicationAdministration</a></td><td><span style="white-space: nowrap;"><code>partOf</code>&nbsp;→&nbsp;与薬記録</span><br><span style="white-space: nowrap;"><code>request</code>&nbsp;→&nbsp;薬剤行</span></td><td></td></tr>
</tbody>
</table>

#### 見分け方

処方のヘッダは、ほかのオーダーと同じく `ServiceRequest.category` の先頭にオーダー種別 `order-type#prescription` を持ちます。

#### 区分

- 入院・外来区分(`v3-ActCode` の `IMP` 入院 / `AMB` 外来)と処方区分(`prescription-category`: 入院は 定期 / 継続 / 臨時 / 退院 / 緊急、外来は 院外 / 院内、持参薬の継続は 持参)。
- `authoredOn` = 処方日(交付日)、`occurrenceDateTime` = 投与開始日。定期処方は処方日と投与開始日が一致しないのが普通です。

#### 薬剤行(MedicationRequest)

- `identifier`: RP 番号(`Medication-RPGroupNumber`)と RP 内連番(`MedicationAdministrationIndex`)。同じ RP 番号の行が 1 つの RP で、用法・日数・回数は RP 内の全行に複製します。
- `medicationCodeableConcept`: 銘柄は レセプト電算コード(`medicine-code`)+ YJ コード、一般名処方は `MedicationGeneralOrderCode` のみ。
- `dosageInstruction[0].timing.code` = 用法(JAMI 16 桁 `medicine-usage` + 基本区分 `medicine-usage-basic-category` + text)。
- `doseAndRate[0]` = 用量。量はいずれも `{value, unit}` で UCUM の code を持ちません。意味は用法で変わります。

| 用法 | `doseQuantity` | `rateRatio` |
|---|---|---|
| 内服(頓用以外) | 1 回量 | 1 日量(JP Core の JP_MedicationRatio_DosePerDay: `numerator` = 1 日量、`denominator` = 1 日(UCUM `d`)) |
| 内服の不均等投与・回数の分からない用法(用法コード 4 桁目が Z など) | 持たない | 1 日量(不均等投与は各回の量の合計) |
| 頓用 | 1 回量 | 持たない |
| 外用など(日数を持たないもの) | 全量 | 持たない |

- 内服の 1 回量と 1 日量は、入力した方からもう一方を 1 日の服用回数(用法コード 4 桁目。`A` = 10 回 …)で換算し、小数第 3 位で丸めます。医師が 1 回量・1 日量のどちらで入れたかは、ヘッダの `prescription-dose-basis` 拡張(1 回量で入れた処方だけ `valueCode = single`)に残し、編集・DO で同じ区分のフォームを開くのに使います。量の形は区分によりません。
- 量を力価(原薬量)で指示した行は `doseAndRate[0].type` = JP Core の力価区分(`http://jpfhir.jp/fhir/core/mhlw/CodeSystem/MedicationIngredientStrengthStrengthType`)`#2`「原薬量」で、単位は mg など力価の単位です。`type` の無い量は製剤量で、単位は薬価算定単位か、投与量換算マスタ(backend)に包装単位(湿布の枚・点眼の本など)の行がある薬ではその包装単位です。力価の量は、調剤の数量とレセコンへの数量を投与量換算マスタで製剤の数量に直します。包装単位の量は調剤もその単位のまま出し、レセコンへの数量だけを薬価算定単位に直します。
- 調剤の数量は 1 日量 × 投与日数(頓用は 1 回量 × 回数)です。
- `additionalInstruction[]` = JAMI 補足用法コード(`urn:oid:1.2.392.200250.2.2.20.22`: I 日数間隔 / W 曜日 / D 日付 / C 期間内回数、不均等投与 V)と用法コメント(text のみ)。
- 頓用は用法コードの 3 桁目が 5 で、`asNeededBoolean = true`、`timing.repeat.count` = 回数。用法マスタに「頓服」区分はありません。
- `dispenseRequest.expectedSupplyDuration` = 投与日数(内服・非頓用のみ、UCUM d)。
- `dispenseRequest.extension` = 調剤指示(JP Core の `JP_MedicationRequest_DispenseRequest_InstructionForDispense`、`valueCodeableConcept` は JAMI 調剤方法コード `http://jami.jp/CodeSystem/DrugDispensePreparationMethod` の OP 一包化 / C 粉砕 / SP 別包化 / MX 混合)。RP 単位で選び、RP 内の全行に同じものを書きます。
- `substitution` = 後発品変更不可。銘柄を指定した外来処方の行だけに付きます(一般名処方と入院処方には付きません)。`allowedCodeableConcept` = JP Core の変更可否コード `MedicationSubstitutionProhibittedCategory#1`「後発品変更不可」、`reason` = `substitution-not-allowed-reason`(medical-necessity 医療上必要 / patient-request 患者希望。処方箋の「変更不可」「患者希望」の列)。変更可なら `substitution` を持ちません。
- 持参薬の継続から作った行は `supportingInformation` が MedicationStatement を指します。
- 約束処方(院内で決めた薬剤の組み合わせと量に名前を付けたもの)は、構成薬をそれぞれ通常の薬剤行として同じ RP に並べ、各行に `promised-prescription` 拡張(`code` / `name` = 約束処方のコードと名称、`group` = RP 内の組の番号、`amount` = 約束処方としての量、`ratio` = 構成薬の量 ÷ 約束処方の量)を付けます。`amount` は入力区分によらず 1 日量(頓用は 1 回量、外用などは全量)です。請求・調剤・薬剤チェックは構成薬の行をそのまま読み、画面と処方箋は同じ組の連続する行を「約束処方名 + 内訳」にまとめて出します。混合する約束処方では、RP の調剤指示に MX 混合が入ります。

#### 中止

処方を中止すると、調剤 Task(`rx-dispense`)を cancelled にする transaction で、ヘッダの `status` を active → revoked、薬剤行の `status` を active → cancelled にします。中止取消では両方を active に戻します。中止した処方を編集しても、ヘッダは revoked、薬剤行は cancelled のまま書きます。注射(1 日分ごとのヘッダと薬剤行)、化学療法の日オーダー、持参薬の判断で止めた処方も同じです。

### 注射

<div style="overflow: hidden;"><pre class="language-mermaid"><code class="language-mermaid">flowchart BT
  SR["ServiceRequest&lt;br/&gt;daily order"]
  SF["ServiceRequest&lt;br/&gt;first day of series"]
  SR -. "requisition (series)" .- SF
  MR["MedicationRequest&lt;br/&gt;drug line"] -- basedOn --> SR
  TJ["Task&lt;br/&gt;injection"] -- focus --> SR
  TI["Task&lt;br/&gt;rx-inquiry"] -- focus --> SR
  TV["Task&lt;br/&gt;rx-verification"] -- focus --> SF
  PR["Procedure&lt;br/&gt;administration record"] -- basedOn --> SR
  MD["MedicationDispense&lt;br/&gt;issue"] -- authorizingPrescription --> MR
  MA["MedicationAdministration"] -- partOf --> PR
  MA -- request --> MR
</code></pre></div>

<table class="grid" style="clear: both;">
<thead><tr><th>リソース</th><th>プロファイル</th><th>参照</th><th>主な要素・備考</th></tr></thead>
<tbody>
<tr><td style="white-space: nowrap;"><b>ServiceRequest</b> 1 日分</td><td><a href="StructureDefinition-fc-injection-order.html">FC_InjectionOrder</a></td><td></td><td><code>category</code> = injection + 入院・外来区分 + 注射区分<br><code>extension</code>: injection-series-start / injection-series-schedule(Timing)<br>連日は日ごとに展開(最大 14 件 / 90 日)、requisition(injection-series)で束ねる</td></tr>
<tr><td style="white-space: nowrap;"><span style="white-space: pre; color: #888;">├ </span><b>MedicationRequest</b> 薬剤行</td><td><a href="StructureDefinition-fc-injection-medication-request.html">FC_InjectionMedicationRequest</a></td><td><span style="white-space: nowrap;"><code>basedOn</code>&nbsp;→&nbsp;1 日分</span></td><td><code>dosageInstruction[0]</code>: injection-usage-type(点滴 / ワンショット)/ JP_MedicationDosage_Line(injection-line)/ injection-scheduled-period / insulin-scale / timing.event / route(JP route-codes)/ site(JAMI 部位)/ method(JAMI 手技)/ doseQuantity または doseRange / rateQuantity(mL/h)/ type(力価で指示した量は原薬量)</td></tr>
<tr><td style="white-space: nowrap;"><span style="white-space: pre; color: #888;">├ </span><b>Task</b> injection</td><td><a href="StructureDefinition-fc-injection-task.html">FC_InjectionTask</a></td><td><span style="white-space: nowrap;"><code>focus</code>&nbsp;→&nbsp;1 日分</span></td><td>疑義照会の回答待ちは <code>on-hold</code></td></tr>
<tr><td style="white-space: nowrap;"><span style="white-space: pre; color: #888;">├ </span><b>Task</b> rx-inquiry</td><td><a href="StructureDefinition-fc-rx-inquiry-task.html">FC_RxInquiryTask</a></td><td><span style="white-space: nowrap;"><code>focus</code>&nbsp;→&nbsp;1 日分</span></td><td>疑義照会(処方医宛の通知)</td></tr>
<tr><td style="white-space: nowrap;"><span style="white-space: pre; color: #888;">├ </span><b>Task</b> rx-verification</td><td><a href="StructureDefinition-fc-rx-verification-task.html">FC_RxVerificationTask</a></td><td><span style="white-space: nowrap;"><code>focus</code>&nbsp;→&nbsp;束ねの最初の日</span><br><span style="white-space: nowrap;"><code>groupIdentifier</code>&nbsp;=&nbsp;束ね</span></td><td>処方監査(束ねに 1 件。化学療法の日オーダーは日ごとに 1 件)</td></tr>
<tr><td style="white-space: nowrap;"><span style="white-space: pre; color: #888;">├ </span><b>MedicationDispense</b> 払出</td><td></td><td><span style="white-space: nowrap;"><code>authorizingPrescription</code>&nbsp;→&nbsp;薬剤行</span></td><td></td></tr>
<tr><td style="white-space: nowrap;"><span style="white-space: pre; color: #888;">└ </span><b>Procedure</b> 実施記録</td><td><a href="StructureDefinition-fc-injection-procedure.html">FC_InjectionProcedure</a></td><td><span style="white-space: nowrap;"><code>basedOn</code>&nbsp;→&nbsp;1 日分</span></td><td><code>extension</code>: injection-verification(3点認証)</td></tr>
<tr><td style="white-space: nowrap;"><span style="white-space: pre; color: #888;">  └ </span><b>MedicationAdministration</b></td><td><a href="StructureDefinition-fc-medication-administration.html">FC_MedicationAdministration</a></td><td><span style="white-space: nowrap;"><code>partOf</code>&nbsp;→&nbsp;実施記録、request → 薬剤行(投与時に追加した薬剤は request 無し)</span></td><td></td></tr>
</tbody>
</table>

実施記録の数が `timing.event` の数に達すると Task が completed になります。

#### 3点認証

施設設定で照合を出すと、実施入力の前に患者番号(リストバンド・注射ラベル。患者の `identifier` のいずれかの値か id)と注射ラベルの RP バーコード(`INJ-{オーダー id の先頭 12 桁}-{RP 番号}`)を読み、開いているオーダーと照合します。実施者はログイン中の医療従事者で代替します。結果は実施記録(ハブ)の `injection-verification` 拡張に残します。

- `status` = verified(照合済)/ skipped(スキップ)、`patient` = matched / not-scanned、`performer` = login / missing、`rp` = 一致した RP 番号(1 件ごと)、`at` = 照合を終えた・スキップした日時。
- スキップのときは `reason` = 理由(`injection-verification-skip-reason`: 緊急・急変 / リストバンド未装着・読取不可 / ラベル未発行・読取不可 / リーダー不調 / ログインに医療従事者が無い / その他)と補足の text。
- 照合を出さない施設の記録は拡張を持ちません。

注射の量を力価で入れた行は、処方と同じく `doseAndRate[0].type` = 原薬量です(インスリンには付けません)。

薬剤付加情報マスタでロット管理にした薬(特定生物由来製剤など)は、施用の MedicationAdministration に `medication-lot-number`(valueString)でロット番号を持ちます。注射のほか、処置・手術・内視鏡・放射線の実施入力で投与した薬剤も同じで、ロット管理画面から後で入れることもあります(拡張だけを付け替える)。`Medication.batch` は使いません。上流サーバーの `lot-number` 検索は、この拡張と輸血の `transfusion-lot-number` の両方を引きます。

#### インスリン

量の単位が「単位」の薬剤(インスリン)は、オーダーの `doseQuantity` と実施の `dosage.dose` に UCUM の `[iU]` を持ちます(経過表はこれでインスリンの行を作り、輸血製剤の「単位」と区別します)。スケール指示は薬剤行の `insulin-scale` 拡張です。

| 指示 | dosageInstruction[0] |
|---|---|
| 単位指定 | `doseAndRate.doseQuantity` |
| 血糖・食事量・フリースケール | `insulin-scale`(kind = `insulin-scale-kind`、row = 幅 low / high または条件 condition、dose、note)+ `doseAndRate.doseRange`(施行量の最小〜最大) |
| 単位指定 + スケール | `doseQuantity`(基本量)+ `insulin-scale`(行の dose は基本量への上乗せ) |

- `dose[x]` は choice なので doseQuantity と doseRange は併せ持てません。スケールのみで doseRange を置くのは、単一の量を前提にした読み手(払出数量など)が量を見失わないためです。`text` にはスケールの要約を足します。
- スケールセット(院内マスタ)から写したまま直していなければ `set`(`insulin-scale-set`)を持ちます。
- 実施の MedicationAdministration は 0 単位でも `dose` を残し、`supportingInformation` = スケールに使った測定値(血糖値または主食の摂取量の Observation)です。直近の記録が無く実施入力で血糖値を入れたときは、同じ transaction で血糖値の Observation([FC_CapillaryGlucoseObservation](StructureDefinition-fc-capillary-glucose-observation.html))を作って指します。手で入れた主食の摂取量・フリースケールで選んだ行・案内量と変えた理由は `note` に残します。
- 払出の数量は、スケールの薬剤では施行しうる最大量で数えます。

連日のシリーズを継続するときは、同じ requisition・開始日(`injection-series-start`)・間隔で日を足します。足した日の `injection-series-schedule` だけが新しい終了日(`repeat.boundsPeriod.end`)を持ち、既存の日は書き換えません。

### 疑義照会

処方・注射の疑義照会は、薬剤部から処方医(オーダーの依頼医)への通知 Task で持ちます。照会 1 件が通知 1 件で、1 オーダーに未回答の照会は同時に 1 件までです。

1. 照会: 通知 `rx-inquiry`([FC_RxInquiryTask](StructureDefinition-fc-rx-inquiry-task.html)、owner = 処方医、requester = 薬剤師、input に照会内容)を作り、同じ transaction で進捗 Task(`rx-dispense` / `injection`)を `on-hold`(`statusReason` = `rx-hold-reason#inquiry` 照会中)にします。進捗 Task がまだ無ければ作ります。照会中は調剤登録・払出登録をしません。
2. 回答: 処方医が照会を completed にし、`output` に回答区分(`rx-inquiry-answer`: 処方どおり / 薬剤部で変更してよい / 処方を変更する)と回答文を書きます。同じ transaction で照会した薬剤師宛の通知 `rx-inquiry-answered`([FC_RxInquiryAnsweredTask](StructureDefinition-fc-rx-inquiry-answered-task.html))を作り、進捗 Task を受付済(`accepted`、statusReason を消す)へ戻します。「処方を変更する」のときは `on-hold` のまま `statusReason` を `rx-hold-reason#order-change`(処方変更待ち)にし、処方医がオーダーを編集して保存した transaction で受付済へ戻します。
3. 調剤登録・払出登録の transaction で、そのオーダーの未対応の回答通知を completed にします。
4. 取下げ: 照会を cancelled にし、進捗 Task を受付済へ戻します。

`executionPeriod.start` は on-hold の間も最初に受け付けた時刻のままです。

### 処方監査

院内の処方と注射は、確定したとき(登録・編集の transaction)に処方監査の Task `rx-verification`([FC_RxVerificationTask](StructureDefinition-fc-rx-verification-task.html))を作り、薬剤師が監査して completed にします。院外処方は保険薬局が、持参の処方は持参薬鑑別が確かめるので対象外です。化学療法の日オーダーは投与日ごとに投与量と検査値の確認が要るので、注射も束ねず日オーダー 1 件に 1 件です。

- 宛先は個人ではなく職種で、`owner` を持たずに `performerType` = `practitioner-role#pharmacist` にします。通知の対応表(ベル)には載せず、「処方監査」一覧で追います。
- 処方はオーダーごと、注射は束ね(requisition = `injection-series`)ごとに 1 件です。注射の Task は `groupIdentifier` = 束ねの uuid、`focus` = 束ねの最初の日(最初の日を消すと残りの日に付け替える)、input の 期間 = 束ねの最初と最後の日です。
- `priority` はオーダーの至急区分(priority)を写します。
- 監査済にすると `owner` = 監査した薬剤師、`output` に 監査結果(`rx-verification-result`: 問題なし / 介入あり)と、介入ありなら 介入種別(`pharmacist-intervention-type`、backend のマスタ)/ 介入内容 / 処方医の対応(`rx-intervention-outcome`: 処方変更 / 変更なし / 中止)を書きます(プレアボイドの記録)。
- 監査済のオーダーを編集すると、同じ Task を requested に戻して `output` を消し、`note` に「処方が変更されたため再監査」を残します。
- 施設設定で、監査済になるまで調剤登録・払出登録を出さないようにできます。

### 持参薬

入院時の持参薬は薬剤ごとに MedicationStatement([FC_BroughtMedication](StructureDefinition-fc-brought-medication.html))で持ち、登録(`brought-medication-info`)→ 薬剤部の鑑別(`brought-medication-identification`、Task `brought-med-review`)→ 医師の判断(`brought-medication-decision`、statusReason = 継続 / 休止 / 中止)の順に拡張が増えます。鑑別が終わると入院の主治医宛(主治医がいなければ宛先なし)に `brought-med-identified` 通知が作られます。持参薬の `dosage` は処方と同じ形で、用法を選んだ内服は `doseQuantity` = 1 回量・`rateRatio` = 1 日量、自由記載の用法では `doseQuantity` = 1 回量だけです。継続で処方を起こすときは、1 日量で入力した処方(`prescription-dose-basis` 無し)として、内服(頓用以外)の用量を 1 回量 × 1 日の服用回数にします。「継続」は処方区分 brought の院内処方を同じ transaction で作ります。

### 特定抗菌薬の届出と警告の確認

- 薬剤マスタ(backend)の抗菌薬区分が届出制・許可制の薬剤を含む処方・注射を登録すると、同じ transaction で依頼医宛に特定抗菌薬の届出の通知([FC_AntimicrobialNotificationTask](StructureDefinition-fc-antimicrobial-notification-task.html))を作ります。処方は 1 オーダーに 1 件、注射は同じ束(requisition)に 1 件。抗菌薬区分と DDD は backend のマスタにだけあり、FHIR には書きません。
- 届出書はテンプレート AST_NOTIFY_01(`http://fhir-client.local/Questionnaire/ast-notify-01`)の QuestionnaireResponse で、`basedOn` = オーダー。保存と同じ transaction で通知の input に届出書を足し、届出制は completed、許可制は AST(CareTeam の区分 `ast`)の構成員の許可で completed になります。AST の回診記録はチーム依頼の回診記録([チーム医療](care-team.html))と同じで、テンプレート AST_ROUND_01 をチームの回診テンプレートに設定して使います。
- 処方・注射などの登録画面の警告(アレルギー・重複・相互作用・用量・特定抗菌薬、CDS Hooks のカード)のうち確認を要するものは、理由を選んで登録すると警告の確認の来歴([FC_AdvisoryOverrideProvenance](StructureDefinition-fc-advisory-override-provenance.html))が同じ transaction に付きます([通知 Task と Provenance](notifications.html))。CDS Hooks に渡す未保存の処方(status = draft の MedicationRequest)は上流サーバーには書きません。

### 化学療法レジメン

レジメンの定義は backend のマスタで、適用は `intent = plan` の ServiceRequest([FC_RegimenOrder](StructureDefinition-fc-regimen-order.html))です。

#### レジメンの定義(PlanDefinition / ActivityDefinition)

レジメン編集画面の「FHIR出力」は、マスタ 1 件を collection の Bundle(`regimen-{レジメンコード}.json`)として書き出します。先頭が PlanDefinition、続いて薬剤ごとの ActivityDefinition です。上流サーバーには保存しません。

<div style="overflow: hidden;"><pre class="language-mermaid"><code class="language-mermaid">flowchart BT
  PD["PlanDefinition&lt;br/&gt;regimen"]
  AD["ActivityDefinition&lt;br/&gt;drug"]
  PD -- "action.action.action.definitionCanonical" --> AD
  SR["ServiceRequest&lt;br/&gt;regimen order"]:::ext
  SR -. "instantiatesUri = url" .-> PD
  classDef ext stroke-dasharray: 5 5
</code></pre></div>

<table class="grid" style="clear: both;">
<thead><tr><th>リソース</th><th>プロファイル</th><th>参照</th><th>主な要素・備考</th></tr></thead>
<tbody>
<tr><td style="white-space: nowrap;"><b>PlanDefinition</b> レジメン</td><td><a href="StructureDefinition-fc-regimen-plan-definition.html">FC_RegimenPlanDefinition</a></td><td></td><td><code>url</code> = <code>http://fhir-client.local/regimen/{code}</code>(適用の <code>instantiatesUri</code> と同じ)<br><code>identifier</code> = レジメンコード(<code>regimen</code>)<br><code>status</code> = draft(下書き)/ active(承認済)/ retired(廃止)<br><code>useContext</code> = 適応疾患・診療科・実施区分<br><code>goal.description</code> = 治療目的<br><code>extension</code>: regimen-emetic-risk / regimen-lab-criterion / regimen-dose-reduction-criteria / regimen-discontinuation-criteria / regimen-adverse-event</td></tr>
<tr><td style="white-space: nowrap;"><span style="white-space: pre; color: #888;">└ </span><code>action</code> 1 クール</td><td></td><td></td><td><code>timingTiming.repeat</code>: <code>count</code> = 予定クール数、<code>duration</code> = 投与期間、<code>period</code> = 1 クールの日数</td></tr>
<tr><td style="white-space: nowrap;"><span style="white-space: pre; color: #888;">  └ </span><code>action</code> 投与ステップ</td><td></td><td></td><td>注射の RP(混注)に相当。<code>prefix</code> = 投与順、<code>extension</code> = timing-daysOfCycle(投与日)<br>内服は <code>timingTiming.repeat.boundsDuration</code> = 各投与日からの日数</td></tr>
<tr><td style="white-space: nowrap;"><span style="white-space: pre; color: #888;">    └ </span><code>action</code> 薬剤</td><td></td><td><span style="white-space: nowrap;"><code>definitionCanonical</code>&nbsp;→&nbsp;ActivityDefinition</span></td><td><code>code</code> = 薬剤の種類(<code>regimen-drug-role</code>)</td></tr>
<tr><td style="white-space: nowrap;"><b>ActivityDefinition</b> 薬剤</td><td><a href="StructureDefinition-fc-regimen-activity-definition.html">FC_RegimenActivityDefinition</a></td><td></td><td><code>kind</code> = MedicationRequest<br><code>productCodeableConcept</code> = medicine-code + YJ コード<br><code>dosage</code> = 用法(注射の経路・手技・ライン・点滴時間、内服の用法)<br><code>dosage.doseAndRate[0]</code> = 算出基準(<code>type</code>)と基準量(注射は <code>doseQuantity</code>、内服は 1 日量の <code>rateRatio</code>)<br><code>dosage.maxDosePer*</code> = 上限量</td></tr>
</tbody>
</table>

- 基準量は体格から計算する前の値です(体表面積あたり mg/m2、体重あたり mg/kg、AUC は目標 AUC(mg.min/mL)、固定量・製剤単位はそのままの単位)。投与量を出す式は持ちません。
- 検査基準は検査項目(`jlac11-analyte` の分析物 5 桁。CCr のような計算値は text だけ)と下限・上限です。
- 承認者と内部の備考は持ちません。

#### レジメン適用(ServiceRequest)


- `code` = レジメンコード(`regimen`)、`identifier` = `regimen-instance`、`instantiatesUri` = `http://fhir-client.local/regimen/{code}`、`occurrenceDateTime` = 第 1 サイクル Day 1。
- `regimen` 拡張にサイクル日数・治療日数・予定サイクル数(任意。無ければ継続)・体表面積・身長・体重と、中止・完了の記録。体表面積・身長・体重と入外区分は直近に登録したクールの値で、クールを追加登録したときに変わっていれば同じ transaction でヘッダを書き換えます(ヘッダの PUT は Bundle の末尾)。
- 日オーダーを移動して最初の投与日が変わると、同じ transaction でヘッダの `occurrenceDateTime` も合わせます。
- 日オーダーを中止すると、その調剤・注射の Task が cancelled になり `statusReason.text` に中止理由を持ちます(中止取消で消える)。同じ transaction で日オーダーのヘッダを revoked、薬剤行を cancelled にします(中止取消で active)。
- 各サイクル・各日の注射 / 処方は通常の注射 / 処方オーダーで、`requisition` = regimen-instance、`regimen-order` 拡張(regimen / cycle / day / code / name / reduction と、そのクールの体格 bsa / height / weight)を持ち、各 MedicationRequest に `regimen-dose`(drug / ratio / bsa / amount / unit / packs)が付きます。`regimen-dose` の bsa は登録したときの体表面積で、累積投与量(mg/m²)をオーダーごとの体格で積算するのに使います。内服の量を力価で計算した薬剤は処方と同じく `doseAndRate[0].type` = 原薬量です。
- 投与日の「実施可」は日オーダー 1 件に Task `chemo-go`([FC_RegimenDecisionTask](StructureDefinition-fc-regimen-decision-task.html))1 件で、医師が検査値・体調を見て completed にし、取り消すと cancelled にします。input の オーダー版 に確認した時点の日オーダーの `meta.versionId` を残し、その後に日オーダーが移動・編集されたら確認し直しが要るものとして扱います。見合わせは Task にせず、延期は投与日の移動、取りやめは中止で記録します。
- 化学療法の予約 Appointment は日オーダーを `basedOn` で指します。有害事象は Observation([FC_AdverseEventObservation](StructureDefinition-fc-adverse-event-observation.html))で、`basedOn` がレジメン適用を指します。

### JP Core との関係

処方・注射の MedicationRequest は JP Core の RP 番号・RP 内連番の identifier を持ちます。MedicationRequest / MedicationDispense / MedicationAdministration / MedicationStatement のプロファイルは FHIR の基本定義から派生しています。

### 例

- 処方: [ヘッダ](ServiceRequest-example-prescription-order.html) / [薬剤行](MedicationRequest-example-prescription-medication-request.html) / [外来のヘッダ](ServiceRequest-example-outpatient-prescription-order.html) / [力価・後発品変更不可・調剤指示のある薬剤行](MedicationRequest-example-outpatient-prescription-medication-request.html) / [調剤](MedicationDispense-example-medication-dispense.html) / [与薬記録](Procedure-example-oral-administration-procedure.html) / [投与](MedicationAdministration-example-medication-administration.html) / [Task](Task-example-rx-dispense-task.html)
- 注射: [1 日分](ServiceRequest-example-injection-order.html) / [薬剤行](MedicationRequest-example-injection-medication-request.html) / [実施記録](Procedure-example-injection-procedure.html) / [Task](Task-example-injection-task.html)
- 疑義照会: [照会](Task-example-rx-inquiry-task.html) / [回答の通知](Task-example-rx-inquiry-answered-task.html) / [処方変更待ちの調剤 Task](Task-example-rx-dispense-task-on-hold.html)
- インスリン: [薬剤行(血糖スケール)](MedicationRequest-example-insulin-medication-request.html) / [施用](MedicationAdministration-example-insulin-medication-administration.html) / [血糖値](Observation-example-capillary-glucose-observation.html)
- ロット番号: [施用](MedicationAdministration-example-lot-medication-administration.html)
- 特定抗菌薬: [届出の通知](Task-example-antimicrobial-notification-task.html) / [警告の確認の来歴](Provenance-example-advisory-override-provenance.html)
- 処方監査: [監査済・介入あり](Task-example-rx-verification-task.html)
- [持参薬](MedicationStatement-example-brought-medication.html) / [鑑別 Task](Task-example-brought-med-review-task.html)
- [レジメンの定義](PlanDefinition-regimen-900003.html) / [注射の薬剤](ActivityDefinition-regimen-900003-s2-d2.html) / [内服の薬剤](ActivityDefinition-regimen-900003-s3-d1.html)
- [レジメン適用](ServiceRequest-example-regimen-order.html) / [投与可否](Task-example-regimen-decision-task.html) / [有害事象](Observation-example-adverse-event-observation.html)
