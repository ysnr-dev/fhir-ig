### 予約枠(Schedule / Slot)

- [FC_Schedule](StructureDefinition-fc-schedule.html): 予約枠の定義。`actor` = Practitioner および/または Location(診察室・検査室・リハ室など)。`serviceType` = 予約枠の種類(`schedule-service-type`: 診察 / 検査 / リハビリ / 栄養指導 / 化学療法 / 透析)+ text = 枠の名前。`specialty` = SS-MIX2 診療科コード。`planningHorizon`、`active`、`comment`。
- Slot の生成パターンは `schedule-slot-pattern` 拡張に JSON 文字列で持ちます: `{"weekdays": [1,2,3,4,5], "blocks": [{"start": "09:00", "end": "12:00"}], "durationMinutes": 15, "capacity": 1}`。
- [FC_Slot](StructureDefinition-fc-slot.html): 予約枠 1 コマ。同じ時刻の Slot を複数作ることで定員を表します。`status`: free / busy / busy-tentative / busy-unavailable / entered-in-error。`appointmentType` = v2-0276#ROUTINE。

### 予約・受付(Appointment)

[FC_Appointment](StructureDefinition-fc-appointment.html)

- `status`: booked(予約)/ checked-in(受付済。当日受付は最初から checked-in)/ fulfilled(診察終了)/ noshow(未来院。予約枠は触らず、取り消すと booked に戻る)/ cancelled。
- `appointmentType` = v2-0276(ROUTINE 通常 / CHECKUP 健診 / FOLLOWUP 再診 / WALKIN 当日受付 / EMERGENCY 救急)。
- `participant[0]` は必ず Patient、続いて Practitioner / Location。すべて `required = required`、`status = accepted`。
- `serviceType` / `specialty` は Schedule から複製(当日受付では選んだ診療科。SS-MIX2 コードを持たない院内独自の科は `specialty.text` だけ)。`description` = 予約枠の名前。`slot` = 使った予約枠(同じ transaction で busy にする)。`reasonReference` = Condition。
- `basedOn` = オーダーのヘッダ ServiceRequest。放射線・生理検査・内視鏡・処置はオーダーの transaction に Appointment と Slot を含め、リハビリ・栄養指導・化学療法は別 transaction で予約します。輸血オーダーの自己血の採血予定は予約枠を持たない Appointment(`serviceType` = autologous、[FC_AutologousCollectionAppointment](StructureDefinition-fc-autologous-collection-appointment.html))で、輸血オーダーの transaction に含めます。
- オーダーが終わると、そのオーダーの予約を同じ transaction で取り消します(Appointment を cancelled、Slot を free)。放射線・生理検査・内視鏡・処置は中止で有効な予約すべて、リハビリ・栄養指導・透析は中止で今日以降、終了で終了日の翌日以降、退院での打ち切りで退院日の翌日以降に始まる予約です(透析は中断でもその期間の予約を取り消す)(過ぎた予約は来院の記録として残す)。中止取消・終了取消では予約を戻しません。
- `appointment-checked-in-at` = 実際の受付日時(checked-in 以外の status に変えると外れる)。
- `appointment-visit-kind` = 受付で指定した初再診(first 初診 / revisit 再診)。未指定は判定をレセプトコンピュータに任せる意味で、拡張ごと持ちません。
- レセプトコンピュータからの受付取込(backend)は `identifier.system` = `integrations/receipt-computer/reception` で条件付き PUT し、WALKIN + checked-in の形で作り、`reception-coverage-set` 拡張(保険組合せキー)を付けます。
- 受付番号 = `identifier`(system = `http://fhir-client.local/identifier/reception-number`)。受付するときに backend が当日の連番を払い出して書き、受付を取り消すと外します。レセプトコンピュータから取り込んだ受付は、レセコンが振った受付 ID を backend が同じ system で書きます(こちらでは採番しない)。待合表示板と外来一覧に出します。
- `appointment-board-called-at` = カルテの「患者呼出」で待合表示板に受付番号を呼び出した時刻(呼び直すたびに上書き。status は変えない)。
- 外来受診(Encounter、class = AMB)の `appointment[0]` がこれを指し、診察終了で fulfilled になります。診察開始の確認で「呼出なし」を選んだ外来受診は `outpatient-board-call`(valueBoolean = false)を持ち、待合表示板はその受付番号を「お呼び出し中」に出しません。
- 待合表示板(backend)は、当日の受付(Appointment)・外来受診(Encounter)・診察室(Location の `location-display-order`)を読んで表示するだけで、FHIR には書きません。

### 手術室の割当

透析ベッドの枠表・枠・予約は [FC_DialysisBedSchedule](StructureDefinition-fc-dialysis-bed-schedule.html) / [FC_DialysisSlot](StructureDefinition-fc-dialysis-slot.html) / [FC_DialysisAppointment](StructureDefinition-fc-dialysis-appointment.html) です([透析](order-dialysis.html))。

手術は Appointment を作らず、手術オーダーの `surgery-room` 拡張と `occurrenceDateTime` で手術室の割当を表します。

### 例

- [予約枠の定義](Schedule-example-schedule.html) / [予約枠](Slot-example-slot.html) / [予約](Appointment-example-appointment.html) / [外来受診](Encounter-example-outpatient-encounter.html)
