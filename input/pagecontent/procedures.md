### Procedure ハブのパターン

オーダーの実施は **Procedure をハブ**にして、子リソースを `partOf` でぶら下げます。共通形は [FC_ProcedureHub](StructureDefinition-fc-procedure-hub.html) です。

- `meta.profile` = JP_Procedure(アプリが付ける)。
- `category.coding[0]` = オーダー種別(`order-type`)。上流サーバーは category の先頭しか索引しません。
- `basedOn` = オーダーのヘッダ ServiceRequest。`performer.actor` = 実施者。
- `code` = 先頭の手技(レセプト手技コード)。2 件目以降の手技は別の Procedure(`partOf` → ハブ、`basedOn` は同じ)。
- `usedCode` = 材料。院内材料コードや特定保険医療材料コード(`medical-material`)に、数量の拡張(`<種別>-material-quantity`)を CodeableConcept 上に付けます。
- 薬剤は MedicationAdministration(`partOf` → ハブ、`medicationCodeableConcept` = medicine-code + YJ、`dosage.route` = JP Core route-codes)。
- 測定値は Observation(`partOf` → ハブ)。
- 取消はリソースを削除します(`entered-in-error` にしない)。放射線治療の照射済みの記録だけは `entered-in-error` にします(照射予定 = preparation の取消は削除)。
- 検査・処置・手術・輸血・注射の実施は、同じ transaction で部門 Task を進めます(completed など)。リハビリ・透析・栄養指導・服薬指導・指導・管理料・看護行為・与薬・放射線治療(照射・治療終了サマリー)は Task を変えません。

### 種別ごとのプロファイル

| 種別 | プロファイル | 特徴 |
|---|---|---|
| 放射線検査 | [FC_RadProcedure](StructureDefinition-fc-rad-procedure.html) | 材料 `rad-material` + `medical-material`、線量 Observation(`rad-dose`)、造影剤 |
| 内視鏡 | [FC_EndoscopyProcedure](StructureDefinition-fc-endoscopy-procedure.html) | 材料は `medical-material` のみ(text は常に) |
| 生理検査 | [FC_PhysioProcedure](StructureDefinition-fc-physio-procedure.html) | 同上 |
| 処置 | [FC_TreatmentProcedure](StructureDefinition-fc-treatment-procedure.html) | 同上 |
| 手術 | [FC_SurgeryProcedure](StructureDefinition-fc-surgery-procedure.html) | code = `surgery-procedure-code`(レセプト電算コード + display)、performedPeriod = 入退室、各時刻(`surgery-perform-times`)、performer.function = 役割、outcome、創分類、カウント確認、出血量・尿量・輸血量 Observation、手術部位感染の判定 Observation([医療関連感染サーベイランス](hai-surveillance.html)) |
| 麻酔チャート | [FC_AnesthesiaChartProcedure](StructureDefinition-fc-anesthesia-chart-procedure.html) | category = anesthesia-chart、basedOn = 手術オーダー、code.text = 麻酔チャート、in-progress ⇄ completed(確定後に再開できる)、バイタル・イベント Observation と麻酔薬 MedicationAdministration |
| リハビリ | [FC_RehabProcedure](StructureDefinition-fc-rehab-procedure.html) | 回ごと、code = 療法種別、単位数 |
| 透析 | [FC_DialysisProcedure](StructureDefinition-fc-dialysis-procedure.html) | 回ごと、status preparation → in-progress → completed、code = 浄化方法、performedPeriod、usedCode = 血液浄化器・材料(dialysis-material-quantity)、dialysis-appointment、測定値・透析前後の血圧 Observation、追加の手技は partOf の子、所定点数に包括される薬剤は dialysis-bundled-medication。透析経過表は別のハブ([FC_DialysisChartProcedure](StructureDefinition-fc-dialysis-chart-procedure.html)、category = dialysis-chart、partOf = 回のハブ) |
| 栄養指導 | [FC_NutritionGuidanceProcedure](StructureDefinition-fc-nutrition-guidance-procedure.html) | 回ごと、code = 実施区分、指導時間、指導記録(QuestionnaireResponse) |
| 服薬指導 | [FC_MedicationGuidanceProcedure](StructureDefinition-fc-medication-guidance-procedure.html) | 回ごと、code = 指導種別、performer = 薬剤師、理解度、指導記録(QuestionnaireResponse)、note = 指導内容 |
| 指導・管理料 | [FC_MedicalManagementProcedure](StructureDefinition-fc-medical-management-procedure.html) | 算定する項目ごと(加算は partOf = 項目)、code = `medical-management-procedure-code`(レセ電算コード)、performedDateTime = 算定日、note は持たない |
| 放射線治療 照射 | [FC_RadiotherapyFractionProcedure](StructureDefinition-fc-radiotherapy-fraction-procedure.html) | category に `radiotherapy-procedure#fraction`、status preparation → completed / not-done / entered-in-error、performedPeriod(時刻あり)または performedDateTime(日付のみ)、`radiotherapy-fraction` 拡張(fractionNumber はフェーズ内の回数) |
| 放射線治療 治療終了サマリー | [FC_RadiotherapyCourseSummaryProcedure](StructureDefinition-fc-radiotherapy-course-summary-procedure.html) | category に `#course-summary`、performedPeriod(日付のみ)、outcome、`radiotherapy-course-summary` 拡張 |
| 輸血 | [FC_TransfusionProcedure](StructureDefinition-fc-transfusion-procedure.html) | バッグごとの [FC_TransfusionMedicationAdministration](StructureDefinition-fc-transfusion-medication-administration.html)(単位数・製剤番号・型。入れなかったバッグは not-done)、輸血副作用 Observation、観察時点のバイタル、投与時の照合(`transfusion-verification`)。出庫と自己血の採血は別のハブ(category = `procedure-category`、[輸血](order-transfusion.html)) |
| 与薬 | [FC_OralAdministrationProcedure](StructureDefinition-fc-oral-administration-procedure.html) | category = prescription、服用予定ごと(`medication-schedule-slot`)、completed / not-done |
| 注射 | [FC_InjectionProcedure](StructureDefinition-fc-injection-procedure.html) | completed / stopped / not-done、performedPeriod、3点認証の照合結果(`injection-verification`) |
| 看護行為 | [FC_NursingActionProcedure](StructureDefinition-fc-nursing-action-procedure.html) | code = 指示の MEDIS 看護行為(16 桁コード + 8 桁管理番号)、identifier = nursing-perform-entry |
| パスのタスク | [FC_PathwayTaskProcedure](StructureDefinition-fc-pathway-task-procedure.html) | ePath の Procedure。ハブではない |
| 留置物 | [FC_LineDrainProcedure](StructureDefinition-fc-line-drain-procedure.html) | オーダーに属さない(category = `procedure-category#line-drain`)。ハブではない。[留置物](line-drain.html) を参照 |

### MedicationAdministration の共通形

[FC_MedicationAdministration](StructureDefinition-fc-medication-administration.html): `partOf` = ハブ、`request` = 元の MedicationRequest(無いこともある)、`effectiveDateTime` または `effectivePeriod`、`dosage` はオーダーから複製(与薬の `dose` は、処方の 1 日量をその枠の 1 回量に割ったもの)。注射の途中中止は `stopped`、麻酔の持続投与中は `in-progress`。
