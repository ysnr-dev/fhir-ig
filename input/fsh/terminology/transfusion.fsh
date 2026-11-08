// 輸血と血液型の CodeSystem。

CodeSystem: TransfusionTestTypeCS
Id: transfusion-test-type
Title: "輸血前検査の種類"
Description: "輸血オーダー ヘッダ ServiceRequest.code。輸血部門が行う適合試験の範囲を表す。saline-crossmatch は危機的出血のレベルⅡ、no-crossmatch はレベルⅠで使う。"
* insert EnumCS
* #crossmatch "交差適合試験"
* #type-screen "T&S(タイプ&スクリーン)"
* #computer-crossmatch "コンピュータクロスマッチ"
* #saline-crossmatch "生食法"
* #no-crossmatch "交差試験なし"

ValueSet: TransfusionTestTypeVS
Id: transfusion-test-type-vs
Title: "輸血前検査の種類 ValueSet"
Description: "輸血前検査の種類 ValueSet。"
* insert AllOf(TransfusionTestTypeCS)

CodeSystem: TransfusionProductCS
Id: transfusion-product
Title: "輸血製剤(院内マスタ)"
Description: "院内マスタ master_transfusion_products。製剤明細 ServiceRequest.code、出庫・自己血の MedicationDispense.medication、投与 MedicationAdministration.medication。"
* insert MasterCS

CodeSystem: TransfusionAboCS
Id: transfusion-abo
Title: "ABO 血液型"
Description: "transfusion-abo 拡張、血液型 Observation(LOINC 883-9)と造血幹細胞移植後の血液型の valueCodeableConcept。unknown は輸血オーダー ヘッダの transfusion-abo(オーダー時点で患者の型が確定していない)だけで使う。"
* insert EnumCS
* #A "A"
* #B "B"
* #O "O"
* #AB "AB"
* #unknown "不明"

ValueSet: TransfusionAboVS
Id: transfusion-abo-vs
Title: "ABO 血液型 ValueSet"
Description: "ABO 血液型 ValueSet。"
* insert AllOf(TransfusionAboCS)

CodeSystem: TransfusionRhdCS
Id: transfusion-rhd
Title: "RhD 血液型"
Description: "transfusion-rhd 拡張、血液型 Observation(LOINC 10331-7)と造血幹細胞移植後の血液型の valueCodeableConcept。unknown は輸血オーダー ヘッダの transfusion-rhd だけで使う。"
* insert EnumCS
* #positive "＋"
* #negative "－"
* #unknown "不明"

ValueSet: TransfusionRhdVS
Id: transfusion-rhd-vs
Title: "RhD 血液型 ValueSet"
Description: "RhD 血液型 ValueSet。"
* insert AllOf(TransfusionRhdCS)

CodeSystem: TransfusionObservationCS
Id: transfusion-observation
Title: "輸血実施の観察項目"
Description: "輸血実施記録にぶら下がる Observation.code。"
* insert EnumCS
* #reaction "輸血副作用"

ValueSet: TransfusionObservationVS
Id: transfusion-observation-vs
Title: "輸血実施の観察項目 ValueSet"
Description: "輸血実施の観察項目 ValueSet。"
* insert AllOf(TransfusionObservationCS)

CodeSystem: TransfusionReactionCS
Id: transfusion-reaction
Title: "輸血副作用の有無"
Description: "輸血副作用の有無のコード。"
* insert EnumCS
* #none "なし"
* #present "あり"

ValueSet: TransfusionReactionVS
Id: transfusion-reaction-vs
Title: "輸血副作用の有無 ValueSet"
Description: "輸血副作用の有無 ValueSet。"
* insert AllOf(TransfusionReactionCS)

CodeSystem: TransfusionReactionSymptomCS
Id: transfusion-reaction-symptom
Title: "輸血副作用の症状項目"
Description: "輸血副作用 Observation.component.code。日本輸血・細胞治療学会 ヘモビジランス委員会「輸血副反応の症状項目」。"
* insert EnumCS
* #fever "発熱"
* #chills "悪寒・戦慄"
* #flushing "熱感・ほてり"
* #itching "掻痒感・かゆみ"
* #redness "発赤・顔面紅潮"
* #urticaria "発疹・蕁麻疹"
* #dyspnea "呼吸困難"
* #nausea "嘔気・嘔吐"
* #pain "胸痛・腹痛・腰背部痛"
* #headache "頭痛・頭重感"
* #hypotension "血圧低下"
* #hypertension "血圧上昇"
* #tachycardia "動悸・頻脈"
* #vascular-pain "血管痛"
* #consciousness "意識障害"
* #hemoglobinuria "赤褐色尿(血色素尿)"
* #other "その他"

ValueSet: TransfusionReactionSymptomVS
Id: transfusion-reaction-symptom-vs
Title: "輸血副作用の症状項目 ValueSet"
Description: "輸血副作用の症状項目 ValueSet。"
* insert AllOf(TransfusionReactionSymptomCS)

CodeSystem: TransfusionBagOutcomeCS
Id: transfusion-bag-outcome
Title: "輸血バッグの実施区分"
Description: "輸血実施記録のバッグごとの扱い。入れなかったバッグ(status = not-done)の MedicationAdministration.statusReason に not-given / returned を書く。given は画面の選択肢で、FHIR には status = completed として現れる。"
* insert EnumCS
* #given "実施"
* #not-given "未実施"
* #returned "返却"

ValueSet: TransfusionBagOutcomeVS
Id: transfusion-bag-outcome-vs
Title: "輸血バッグの実施区分 ValueSet"
Description: "輸血バッグの実施区分 ValueSet。"
* insert AllOf(TransfusionBagOutcomeCS)

CodeSystem: TransfusionPerformerCS
Id: transfusion-performer
Title: "輸血実施の担当の役割"
Description: "輸血実施記録 Procedure.performer.function。"
* insert EnumCS
* #performer "実施者"
* #verifier "確認者"

ValueSet: TransfusionPerformerVS
Id: transfusion-performer-vs
Title: "輸血実施の担当の役割 ValueSet"
Description: "輸血実施の担当の役割 ValueSet。"
* insert AllOf(TransfusionPerformerCS)

CodeSystem: TransfusionVerificationSkipReasonCS
Id: transfusion-verification-skip-reason
Title: "輸血の照合をスキップした理由"
Description: "transfusion-verification 拡張の reason。"
* insert EnumCS
* #emergency "緊急・急変"
* #no-wristband "リストバンド未装着・読取不可"
* #no-label "製剤ラベル読取不可"
* #scanner-unavailable "リーダー不調"
* #no-practitioner "ログインに医療従事者が無い"
* #other "その他"

ValueSet: TransfusionVerificationSkipReasonVS
Id: transfusion-verification-skip-reason-vs
Title: "輸血の照合をスキップした理由 ValueSet"
Description: "輸血の照合をスキップした理由 ValueSet。"
* insert AllOf(TransfusionVerificationSkipReasonCS)

CodeSystem: TransfusionCrossmatchCS
Id: transfusion-crossmatch
Title: "交差適合試験の結果"
Description: "出庫したバッグの transfusion-crossmatch 拡張。omitted は T&S や血漿など試験を行わない払出。"
* insert EnumCS
* #compatible "適合"
* #incompatible "不適合"
* #omitted "省略"

ValueSet: TransfusionCrossmatchVS
Id: transfusion-crossmatch-vs
Title: "交差適合試験の結果 ValueSet"
Description: "交差適合試験の結果 ValueSet。"
* insert AllOf(TransfusionCrossmatchCS)

CodeSystem: TransfusionDispensePerformerCS
Id: transfusion-dispense-performer
Title: "輸血出庫の担当の役割"
Description: "出庫したバッグ MedicationDispense.performer.function。"
* insert EnumCS
* #dispenser "出庫者"
* #crossmatch "適合試験者"

ValueSet: TransfusionDispensePerformerVS
Id: transfusion-dispense-performer-vs
Title: "輸血出庫の担当の役割 ValueSet"
Description: "輸血出庫の担当の役割 ValueSet。"
* insert AllOf(TransfusionDispensePerformerCS)

CodeSystem: RedCellAntigenCS
Id: red-cell-antigen
Title: "赤血球抗原"
Description: "不規則抗体の特異性 Observation.component.code(抗体が向かう抗原)と、出庫したバッグの transfusion-antigen-negative 拡張(陰性を確認した抗原)。"
* insert EnumCS
* #D "D"
* #C "C"
* #c "c"
* #E "E"
* #e "e"
* #K "K"
* #k "k"
* #Jka "Jk(a)"
* #Jkb "Jk(b)"
* #Fya "Fy(a)"
* #Fyb "Fy(b)"
* #M "M"
* #N "N"
* #S "S"
* #s "s"
* #Dia "Di(a)"
* #Lea "Le(a)"
* #Leb "Le(b)"
* #P1 "P1"
* #other "その他"

ValueSet: RedCellAntigenVS
Id: red-cell-antigen-vs
Title: "赤血球抗原 ValueSet"
Description: "赤血球抗原 ValueSet。"
* insert AllOf(RedCellAntigenCS)

CodeSystem: TransfusionProfileCS
Id: transfusion-profile
Title: "輸血に関わる患者の属性"
Description: "患者プロファイルで手入力する輸血関連の Observation.code。"
* insert EnumCS
* #irregular-antibody "不規則抗体の特異性"
* #transplant-blood-type "造血幹細胞移植後の血液型"

ValueSet: TransfusionProfileVS
Id: transfusion-profile-vs
Title: "輸血に関わる患者の属性 ValueSet"
Description: "輸血に関わる患者の属性 ValueSet。"
* insert AllOf(TransfusionProfileCS)

CodeSystem: TransplantBloodTypeComponentCS
Id: transplant-blood-type-component
Title: "造血幹細胞移植後の血液型の項目"
Description: "造血幹細胞移植後の血液型 Observation.component.code。赤血球製剤と血漿・血小板製剤で輸血に使う型を別に持つ。"
* insert EnumCS
* #donor-abo "ドナー ABO"
* #donor-rhd "ドナー RhD"
* #rbc-abo "赤血球製剤 ABO"
* #rbc-rhd "赤血球製剤 RhD"
* #plasma-abo "血漿・血小板製剤 ABO"
* #plasma-rhd "血漿・血小板製剤 RhD"

ValueSet: TransplantBloodTypeComponentVS
Id: transplant-blood-type-component-vs
Title: "造血幹細胞移植後の血液型の項目 ValueSet"
Description: "造血幹細胞移植後の血液型の項目 ValueSet。"
* insert AllOf(TransplantBloodTypeComponentCS)
