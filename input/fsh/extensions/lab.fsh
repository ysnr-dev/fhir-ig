// 検体検査の拡張。

Extension: LabArrivalRecorder
Id: lab-arrival-recorder
Title: "検体到着の記録者"
Description: "検体到着確認をした職員。到着時に Specimen.status = available、receivedTime と一緒に付く。"
Context: Specimen
* insert FCMeta
* value[x] only Reference(Practitioner)

Extension: LabOutsourceShippedAt
Id: lab-outsource-shipped-at
Title: "外注先への提出日時"
Description: "外注に出す管を外注先へ提出した日時。提出の記録で付き、取消で外す。提出していない管には無い。"
Context: Specimen
* insert FCMeta
* value[x] only dateTime

Extension: LabOutsourceShipmentRecorder
Id: lab-outsource-shipment-recorder
Title: "外注先への提出の記録者"
Description: "外注先への提出を記録した職員。lab-outsource-shipped-at と一緒に付く(ログイン中のアカウントに紐付く医療従事者がいるときだけ)。"
Context: Specimen
* insert FCMeta
* value[x] only Reference(Practitioner)
