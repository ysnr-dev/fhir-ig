// 留置物(ライン・ドレーン・カテーテル)と、オーダーに属さない Procedure の category の CodeSystem。

CodeSystem: ProcedureCategoryCS
Id: procedure-category
Title: "オーダーに属さない Procedure の区分"
Description: "オーダーの実施記録(category = order-type)ではない Procedure の category。line-drain = 留置物の挿入(留置 1 件)、transfusion-dispense = 輸血の出庫記録ハブ、autologous-collection = 自己血の採血記録ハブ。"
* insert EnumCS
* #line-drain "留置物"
* #transfusion-dispense "輸血出庫"
* #autologous-collection "自己血採血"

ValueSet: ProcedureCategoryVS
Id: procedure-category-vs
Title: "オーダーに属さない Procedure の区分 ValueSet"
Description: "オーダーに属さない Procedure の区分 ValueSet。"
* insert AllOf(ProcedureCategoryCS)

CodeSystem: LineDrainTypeCS
Id: line-drain-type
Title: "留置物の種別"
Description: "留置物の種別(院内マスタ master_line_drain_types の code。cvc 中心静脈カテーテル、foley 尿道留置カテーテル など)。留置の Procedure.code.coding の先頭と Device.type に使い、display は登録時点の名称の写し。"
* insert MasterCS

CodeSystem: LineDrainKindCS
Id: line-drain-kind
Title: "留置物の区分"
Description: "留置物の種別マスタが持つ区分の写し。留置の Procedure.code.coding の 2 つ目に置き、マスタを引かずに系統(中心静脈・尿路・気道のデバイス日数など)を分けるのに使う。"
* insert EnumCS
* #vascular-central "中心静脈"
* #vascular-peripheral "末梢静脈"
* #arterial "動脈"
* #urinary "尿路"
* #airway "気道"
* #gi "消化管"
* #drain "ドレーン"
* #other "その他"

ValueSet: LineDrainKindVS
Id: line-drain-kind-vs
Title: "留置物の区分 ValueSet"
Description: "留置物の区分 ValueSet。"
* insert AllOf(LineDrainKindCS)

CodeSystem: LineDrainRemovalCS
Id: line-drain-removal
Title: "留置物の抜去の区分"
Description: "留置の Procedure.outcome(抜去したときだけ)。self(自己抜去)と accidental(事故抜去)を計画外抜去として数える。"
* insert EnumCS
* #planned "計画抜去"
* #self "自己抜去"
* #accidental "事故抜去"
* #infection "感染疑い"
* #occlusion "閉塞・不良"
* #other "その他"

ValueSet: LineDrainRemovalVS
Id: line-drain-removal-vs
Title: "留置物の抜去の区分 ValueSet"
Description: "留置物の抜去の区分 ValueSet。"
* insert AllOf(LineDrainRemovalCS)

CodeSystem: LineDrainSiteFindingCS
Id: line-drain-site-finding
Title: "刺入部観察の項目と値"
Description: "刺入部観察 Observation の code(site-check)、component.code(観察項目)と component.valueCodeableConcept(観察値)。発赤・腫脹・疼痛・滲出液の値は none / mild / marked、固定は ok / loose / detached、開通性は ok / sluggish / occluded(血管・尿路・消化管・ドレーンの区分だけ)。ドレッシング交換は valueBoolean = true。"
* insert EnumCS
* #site-check "刺入部観察"
* #redness "発赤"
* #swelling "腫脹"
* #pain "疼痛"
* #exudate "滲出液"
* #fixation "固定"
* #patency "開通性"
* #dressing "ドレッシング交換"
* #none "なし"
* #mild "軽度"
* #marked "著明"
* #ok "良"
* #loose "緩み"
* #detached "外れ"
* #sluggish "不良"
* #occluded "閉塞"

ValueSet: LineDrainSiteItemVS
Id: line-drain-site-item-vs
Title: "刺入部観察の項目 ValueSet"
Description: "刺入部観察 Observation の component.code。"
* insert FCMeta
* LineDrainSiteFindingCS#redness "発赤"
* LineDrainSiteFindingCS#swelling "腫脹"
* LineDrainSiteFindingCS#pain "疼痛"
* LineDrainSiteFindingCS#exudate "滲出液"
* LineDrainSiteFindingCS#fixation "固定"
* LineDrainSiteFindingCS#patency "開通性"
* LineDrainSiteFindingCS#dressing "ドレッシング交換"

ValueSet: LineDrainSiteValueVS
Id: line-drain-site-value-vs
Title: "刺入部観察の値 ValueSet"
Description: "刺入部観察 Observation の component.valueCodeableConcept。"
* insert FCMeta
* LineDrainSiteFindingCS#none "なし"
* LineDrainSiteFindingCS#mild "軽度"
* LineDrainSiteFindingCS#marked "著明"
* LineDrainSiteFindingCS#ok "良"
* LineDrainSiteFindingCS#loose "緩み"
* LineDrainSiteFindingCS#detached "外れ"
* LineDrainSiteFindingCS#sluggish "不良"
* LineDrainSiteFindingCS#occluded "閉塞"

ValueSet: LineDrainStatusVS
Id: line-drain-status-vs
Title: "留置の状態"
Description: "in-progress 留置中 / completed 抜去済 / entered-in-error 誤登録"
* insert FCMeta
* http://hl7.org/fhir/event-status#in-progress
* http://hl7.org/fhir/event-status#completed
* http://hl7.org/fhir/event-status#entered-in-error
