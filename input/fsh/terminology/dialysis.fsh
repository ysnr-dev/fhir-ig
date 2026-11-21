// 透析(血液浄化)の CodeSystem / ValueSet。

CodeSystem: DialysisModalityCS
Id: dialysis-modality
Title: "浄化方法"
Description: "透析オーダー ServiceRequest.code と実施記録 Procedure.code。hd / hdf / i-hdf は維持透析(人工腎臓)、chdf / chd / pe / dfpp / dhp は急性血液浄化。"
* insert EnumCS
* #hd "血液透析(HD)"
* #hdf "血液透析濾過(HDF)"
* #i-hdf "間歇補充型血液透析濾過(I-HDF)"
* #chdf "持続的血液濾過透析(CHDF)"
* #chd "持続的血液透析(CHD)"
* #pe "血漿交換(PE)"
* #dfpp "二重膜濾過血漿交換(DFPP)"
* #dhp "血液吸着(DHP)"

ValueSet: DialysisModalityVS
Id: dialysis-modality-vs
Title: "浄化方法 ValueSet"
Description: "浄化方法 ValueSet。"
* insert AllOf(DialysisModalityCS)

CodeSystem: DialysisShiftCS
Id: dialysis-shift
Title: "透析のシフト(施設設定)"
Description: "透析室のシフト。code = 施設設定 dialysis_shifts のコード(既定は am 午前 / pm 午後。画面で足したシフトは s- で始まる 8 桁の英数字)。一度付けたコードは変えず、消したシフトのコードを使い回さない。display はオーダー登録・予約時のシフト名で、施設設定の名前を変えても書き直さない。"
* insert MasterCS

CodeSystem: BloodPurifierCS
Id: blood-purifier
Title: "血液浄化器(院内マスタ)"
Description: "code = 血液浄化器の施設マスタ(master_blood_purifiers)の施設内コード。display と text に製品名(膜素材・膜面積を含む)を入れる。算定は製品に紐付けたレセプト電算の特定器材コードで行う。"
* insert MasterCS

CodeSystem: DialysisMeasurementCS
Id: dialysis-measurement
Title: "透析の測定値"
Description: "透析の実施記録の測定値(回の値)、透析経過表の装置の値(時点の値)、ドライウェイトの Observation.code。"
* insert EnumCS
* #pre-weight "透析前体重"
* #post-weight "透析後体重"
* #ultrafiltration "除水量"
* #actual-minutes "実透析時間"
* #qb "血流量"
* #qd "透析液流量"
* #dry-weight "ドライウェイト"
* #uf-rate "除水速度"
* #venous-pressure "静脈圧"
* #arterial-pressure "動脈圧"
* #tmp "膜間圧力差"

ValueSet: DialysisMeasurementVS
Id: dialysis-measurement-vs
Title: "透析の測定値 ValueSet"
Description: "透析の測定値 ValueSet。"
* insert AllOf(DialysisMeasurementCS)

ValueSet: DialysisSessionMeasurementVS
Id: dialysis-session-measurement-vs
Title: "透析の回の測定値 ValueSet"
Description: "実施記録にぶら下がる回の測定値。"
* insert FCMeta
* DialysisMeasurementCS#pre-weight
* DialysisMeasurementCS#post-weight
* DialysisMeasurementCS#ultrafiltration
* DialysisMeasurementCS#actual-minutes
* DialysisMeasurementCS#qb
* DialysisMeasurementCS#qd

CodeSystem: DialysisProcedureCodeCS
Id: dialysis-procedure-code
Title: "透析の追加の手技(レセプト電算 診療行為コード)"
Description: "透析の実施記録にぶら下がる追加の手技の Procedure.code。code = レセプト電算処理システムの診療行為コード(9 桁、診療行為マスタの J 区分から選ぶ)、display と text = 名称。"
* insert MasterCS

CodeSystem: DialysisEventCS
Id: dialysis-event
Title: "透析経過表のイベント"
Description: "透析経過表のイベント Observation.code。other(その他)は note に内容を書き、補液は量を note に書く。"
* insert EnumCS
* #puncture "穿刺"
* #uf-stop "除水停止"
* #uf-resume "除水再開"
* #hypotension "血圧低下"
* #fluid-bolus "補液"
* #circuit-change "回路交換"
* #blood-return "返血"
* #hemostasis "止血確認"
* #other "その他"

ValueSet: DialysisEventVS
Id: dialysis-event-vs
Title: "透析経過表のイベント ValueSet"
Description: "透析経過表のイベント ValueSet。"
* insert AllOf(DialysisEventCS)

CodeSystem: LocationTypeCS
Id: location-type
Title: "場所の種別(独自)"
Description: "Location.type の独自コード。dialysis-unit は透析室とそのベッドで、診察室(v3-RoleCode)・病棟(HU)の画面と集計に混ざらないよう独自のコードにしている。"
* insert EnumCS
* #dialysis-unit "透析室"

ValueSet: LocationTypeVS
Id: location-type-vs
Title: "場所の種別(独自)ValueSet"
Description: "場所の種別(独自)ValueSet。"
* insert AllOf(LocationTypeCS)

// valueCode(system を持たない code 型)で使うコード。CodeSystem の URI は本 IG での定義・バインド用で、
// インスタンスの JSON には現れない。

CodeSystem: DialysisAccessTypeCS
Id: dialysis-access-type
Title: "バスキュラーアクセスの種類"
Description: "透析条件(dialysis-prescription)の access-type のコード。"
* insert EnumCS
* #avf "自己血管内シャント"
* #avg "人工血管"
* #catheter "カテーテル"
* #other "その他"

ValueSet: DialysisAccessTypeVS
Id: dialysis-access-type-vs
Title: "バスキュラーアクセスの種類 ValueSet"
Description: "バスキュラーアクセスの種類 ValueSet。"
* insert AllOf(DialysisAccessTypeCS)

CodeSystem: DialysisTimingCS
Id: dialysis-timing
Title: "透析前後"
Description: "透析の血圧の測定時点(dialysis-measurement-timing)のコード。"
* insert EnumCS
* #pre "透析前"
* #post "透析後"

ValueSet: DialysisTimingVS
Id: dialysis-timing-vs
Title: "透析前後 ValueSet"
Description: "透析前後 ValueSet。"
* insert AllOf(DialysisTimingCS)
