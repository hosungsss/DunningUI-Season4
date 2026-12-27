local C=DunningMinimalT133Bridge
if not C then return end
local lang=C.api.locale()
local keys={"hud","sell","repair","gryphon","move","coords","url","links","bags","advanced","right","conflicts","positions","stock","undo","reset","diag"}
local words={
enUS={"Show stats","Sell junk","Repair · own gold","Hide gryphons","Move windows","Map coordinates","Remember chat URL","Copy latest URL","Free bag slots","More options","Align right","Check conflicts","Reset windows","Blizzard UI","Undo","Defaults","Diagnostics"},
koKR={"정보 표시","잡템 자동 판매","자동 수리 · 개인 골드","독수리 숨김","창 이동","지도 좌표","채팅 URL 기억","최근 URL 복사","가방 빈칸","세부 설정","오른쪽 배치","충돌 확인","창 위치 초기화","기본 UI","실행 취소","초기화","진단"},
deDE={"Status","Plunder verkaufen","Reparatur · eigenes Gold","Greifen aus","Fenster bewegen","Koordinaten","Chat-URL merken","URL kopieren","Freie Plätze","Mehr Optionen","Rechts","Konflikte prüfen","Fenster zurücksetzen","Blizzard-UI","Zurück","Standard","Diagnose"},
esES={"Estadísticas","Vender basura","Reparar · oro propio","Ocultar grifos","Mover ventanas","Coordenadas","Recordar URL","Copiar URL","Espacio libre","Más opciones","A la derecha","Conflictos","Restaurar ventanas","Interfaz Blizzard","Deshacer","Reiniciar","Diagnóstico"},
frFR={"Statistiques","Vendre les gris","Réparer · or perso","Masquer griffons","Déplacer fenêtres","Coordonnées","Mémoriser URL","Copier URL","Places libres","Plus d’options","À droite","Conflits","Réinit. fenêtres","Interface Blizzard","Annuler","Défaut","Diagnostic"},
itIT={"Statistiche","Vendi scarti","Ripara · oro proprio","Nascondi grifoni","Sposta finestre","Coordinate","Ricorda URL","Copia URL","Spazio libero","Altre opzioni","A destra","Conflitti","Ripristina finestre","Interfaccia Blizzard","Annulla","Predefiniti","Diagnostica"},
ptBR={"Estatísticas","Vender lixo","Reparo · ouro próprio","Ocultar grifos","Mover janelas","Coordenadas","Lembrar URL","Copiar URL","Espaços livres","Mais opções","À direita","Conflitos","Restaurar janelas","Interface Blizzard","Desfazer","Padrões","Diagnóstico"},
ruRU={"Показатели","Продажа хлама","Ремонт · своё золото","Скрыть грифонов","Двигать окна","Координаты","Запомнить URL","Копировать URL","Места в сумках","Дополнительно","Справа","Конфликты","Сбросить окна","Интерфейс Blizzard","Отмена","Сброс","Диагностика"},
zhCN={"显示信息","出售垃圾","自动修理 · 个人金币","隐藏狮鹫","移动窗口","地图坐标","记住聊天链接","复制最近链接","背包空位","更多选项","靠右","冲突检查","重置窗口","默认界面","撤销","重置","诊断"},
zhTW={"顯示資訊","出售垃圾","自動修理 · 個人金幣","隱藏獅鷲","移動視窗","地圖座標","記住聊天網址","複製最近網址","背包空位","更多選項","靠右","衝突檢查","重設視窗","預設介面","復原","重設","診斷"}
}
local list=words[lang=="esMX" and "esES" or lang] or words.enUS
C.labels={fps="FPS",latency="ms"}
for i,key in ipairs(keys) do C.labels[key]=list[i] or words.enUS[i] end

local header={
koKR={"클라이언트 점검","Shift + 상점 열기 · 자동 판매와 수리 건너뛰기"},
enUS={"Client check","Hold Shift when opening a vendor to skip sales and repairs"},
deDE={"Client prüfen","Umschalt beim Händler hält die Automatik an."},
esES={"Verificar cliente","Mayús al abrir la tienda omite la venta y reparación."},
frFR={"Vérifier le client","Maj à l’ouverture suspend la vente et la réparation."},
itIT={"Verifica client","Maiusc all’apertura sospende vendita e riparazione."},
ruRU={"Проверка клиента","Shift при открытии отменяет продажу и ремонт."},
ptBR={"Verificar cliente","Segure Shift ao abrir a loja para ignorar venda e reparo."},
zhCN={"客户端检查","按住 Shift 打开商店可跳过出售和修理。"},
zhTW={"檢查用戶端","按住 Shift 開啟商店可略過出售和修理。"}
}
local row=header[lang=="esMX" and "esES" or lang] or header.enUS
C.labels.client=row[1];C.labels.shift=row[2]
