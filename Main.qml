import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import QtQuick.Window

ApplicationWindow {
    id: win
    visible: true
    width: 430; height: 780
    title: "PreMarket｜美股盤前"
    color: "#090f20"
    property int page: 0
    property int groupIndex: 0
    property int subIndex: 0
    property bool rotating: false
    property var order: { let a=[]; for (let g of market.groups) for(let s of g[1]) a.push(s[1]); return a }
    property var p: market.pages[page] || ["", "", "close", []]
    property var rows: p[3]
    property var core: market.core
    property var dates: { let a=[]; for(let r of rows){let q=market.quotes[r[1]]; if(q && q.date && a.indexOf(q.date)<0)a.push(q.date)} return a.sort() }
    property string day: p[2] === "close" && core.date ? core.date : dates.length ? dates[dates.length-1] : "待更新"
    property real base: Math.max(21, Math.min(37, width/18))
    property real small: Math.max(15, Math.min(22, base*0.72))
    property real navSize: Math.max(18, Math.min(25, base*0.85))
    property var stats: { let up=0,down=0,flat=0; for(let r of rows){let q=market.quotes[r[1]]; if(!q || q.error || (p[2]==="close" && (!core.date || q.date!==core.date || !q.daily_close)))continue; if(q.pct>0)up++;else if(q.pct<0)down++;else flat++}return [up,down,flat] }
    function syncPage(n) { if(n<0 || n>=order.length)return; page=order[n]; for(let i=0;i<market.groups.length;i++){let a=market.groups[i][1];for(let j=0;j<a.length;j++)if(a[j][1]===page){groupIndex=i;subIndex=j}} Qt.callLater(function(){let item=groupRow.children[groupIndex]; if(item)primary.contentX=Math.max(0,Math.min(primary.contentWidth-primary.width,groupIndex*(Math.max(61,win.navSize*2.5,(primary.width-21)/8)+3)-primary.width/3))}); if(rotator.running)rotator.restart() }
    function go(n) { let i=order.indexOf(n); if(i>=0){pager.setCurrentIndex(i);syncPage(i)} }
    function step(d){go(order[(order.indexOf(page)+d+order.length)%order.length])}
    function source(s){if(!s)return "";if(s.indexOf("鉅亨")===0)return "鉅亨";if(s.indexOf("FRED")===0)return "FRED";if(s.indexOf("Cboe")===0)return "Cboe";if(s.indexOf("央行")===0)return "央行";if(s.indexOf("ECB")===0)return "ECB";return s==="TWSE"?"證交所":s}
    function detailText(){let a=[market.status,market.diagnostics,p[1]];for(let r of rows){let q=market.quotes[r[1]];a.push(r[0]+" "+r[1]+"｜"+r[2]+"\n"+(q && !q.error ? q.source+"｜"+q.date+" vs "+q.prev_date+"｜昨收 "+q.previous+"｜"+market.stamp(q):"無有效行情"))}for(let s in market.roundQuotes){let q=market.roundQuotes[s];if(q.error)a.push(s+"："+q.error)}return a.join("\n\n")}
    component NavButton: Button {
        id: b
        property bool selected: false
        font.pixelSize: win.navSize; font.bold: true
        implicitHeight: Math.max(44, win.navSize+22)
        leftPadding: 4; rightPadding: 4
        contentItem: Text {text:b.text; color:b.enabled?"#f3f5fb":"#8291a9";font:b.font; horizontalAlignment:Text.AlignHCenter;verticalAlignment:Text.AlignVCenter;fontSizeMode:Text.HorizontalFit;minimumPixelSize:15;elide:Text.ElideRight}
        background: Rectangle {radius:5; color:b.selected?"#31578b":b.down?"#344f76":"#1d3153";border.color:b.selected?"#ffd269":"#405779";border.width:b.selected?2:1}
    }
    Timer {id:rotator;interval:[5000,8000,12000,20000][speed.currentIndex];repeat:true;running:win.rotating && market.loaded && !market.busy;onTriggered:win.step(1)}
    Shortcut {sequence:"Esc";onActivated:win.showNormal()}
    ColumnLayout {
        anchors.fill: parent;anchors.margins:5;anchors.topMargin: Qt.platform.os==="android" && win.visibility!==Window.FullScreen ? 30 : 5; spacing:3
        Flickable {
            id: primary;Layout.fillWidth:true;Layout.preferredHeight:Math.max(45, win.navSize+23);contentWidth:Math.max(width,groupRow.implicitWidth);contentHeight:height;clip:true;boundsBehavior:Flickable.StopAtBounds
            Row {id:groupRow;spacing:3;Repeater{model:market.groups;delegate:NavButton{required property var modelData;required property int index;text:modelData[0];selected:index===win.groupIndex;width:Math.max(61,win.navSize*2.5,(primary.width-21)/8);onClicked:win.go(modelData[1][0][1])}}}
        }
        Flickable {
            id: secondary; Layout.fillWidth:true;Layout.preferredHeight:Math.max(45, win.navSize+23);visible:market.groups[win.groupIndex][1].length>1;contentWidth:subRow.implicitWidth;contentHeight:height;clip:true;boundsBehavior:Flickable.StopAtBounds
            Row {id:subRow;spacing:3;Repeater{model:market.groups[win.groupIndex][1];delegate:NavButton{required property var modelData;required property int index;text:modelData[0];selected:index===win.subIndex;onClicked:win.go(modelData[1])}}}
        }
        Rectangle {Layout.fillWidth:true;Layout.preferredHeight:Math.max(40, win.base+14);color:"#213d6a";radius:4
            Text {anchors.fill:parent;anchors.margins:5;verticalAlignment:Text.AlignVCenter;text:("0"+(win.order.indexOf(win.page)+1)).slice(-2)+"/15  "+win.p[0];color:"white";font.bold:true;font.pixelSize:win.base;elide:Text.ElideRight}
        }
        Text {Layout.fillWidth:true;text:(win.p[2]==="close"?"收盤參考":"最新／參考")+"｜"+win.day+(win.dates.length>1||win.dates.some(d=>win.p[2]==="close"&&win.core.date&&d!==win.core.date)?"｜異日":"")+(win.p[2]==="close"&&win.page!==0&&win.page!==2?"｜USD":"");color:"#bdcce3";font.pixelSize:win.small;elide:Text.ElideRight}
        Rectangle {visible:win.page===0;Layout.fillWidth:true;Layout.preferredHeight:visible?Math.max(33,win.small+15):0;color:"#15233b";radius:4
            Text {anchors.fill:parent;anchors.margins:3;horizontalAlignment:Text.AlignHCenter;verticalAlignment:Text.AlignVCenter;fontSizeMode:Text.HorizontalFit;minimumPixelSize:13;text:win.core.valid?"核心 "+win.core.direction+"  "+market.format(win.core.score,2,true)+"%｜"+win.core.weight+"% 權重":(market.busy?"核心資料更新中":("核心收盤待核｜"+(win.core.date||"交易日曆待更新")+"｜"+win.core.weight+"%"));color:win.core.valid?(win.core.score>0?"#f5a4a9":win.core.score<0?"#22dc83":"#ffd269"):"#a7b7d0";font.bold:true;font.pixelSize:win.small}
        }
        Rectangle {Layout.fillWidth:true;Layout.preferredHeight:Math.max(30,win.small+12);color:"#213c68"
            Row {anchors.fill:parent;Repeater{model:["名稱／代號",win.p[2]==="close"?"收盤參考價":"最新報價","漲跌幅／金額"];delegate:Text{required property var modelData;width:parent.width/3;height:parent.height;text:modelData;horizontalAlignment:Text.AlignHCenter;verticalAlignment:Text.AlignVCenter;color:"#e0eaff";font.bold:true;font.pixelSize:win.small}}}
        }
        SwipeView {
            id: pager
            Layout.fillWidth:true; Layout.fillHeight:true; clip:true
            orientation:Qt.Horizontal
            interactive:true
            onCurrentIndexChanged:win.syncPage(currentIndex)
            Repeater {
                model:win.order
                delegate: Item {
                    id: pagePane
                    required property var modelData
                    property int pageIndex:modelData
                    property var pageData:market.pages[pageIndex] || ["","","close",[]]
                    ListView {
            id:board;anchors.fill:parent;clip:true;model:pagePane.pageData[3];boundsBehavior:Flickable.StopAtBounds;reuseItems:true;flickableDirection:Flickable.VerticalFlick
            ScrollBar.vertical:ScrollBar{policy:ScrollBar.AsNeeded;width:10}
            delegate: Rectangle {
                id:rowItem;required property var modelData;required property int index
                width:board.width;height:Math.max(80,win.base*2.9+14);color:index%2?"#15233b":"#101a2d"
                property string sym:modelData[1]
                property var q:market.quotes[sym] || ({})
                property var fresh:market.roundQuotes[sym] || ({})
                property bool valid:!!q.date && !q.error
                property int digits:sym.endsWith("=X")?4:sym==="HG=F"?3:2
                property color trend:valid?(q.pct>0?"#f5a4a9":q.pct<0?"#22dc83":"#f3f5fb"):"#a7b7d0"
                property string shortDate:valid?(pagePane.pageData[2]==="close"?q.date.slice(5)+(win.core.date&&q.date!==win.core.date?" 舊":"")+(q.snapshot?" 參考":""):(q.market_ts?market.stamp(q):q.date.slice(5)+(q.reference?" 參考":q.daily_close?" 收盤":" 日線"))):""
                RowLayout {anchors.fill:parent;anchors.margins:5;spacing:6
                    Column {Layout.fillWidth:true;Layout.preferredWidth:1;spacing:2
                        Text {width:parent.width;text:win.width<650&&pagePane.pageIndex===1?rowItem.modelData[0].split(" ")[0]:rowItem.modelData[0];color:"#f3f5fb";font.pixelSize:win.base;font.bold:true;wrapMode:Text.WrapAtWordBoundaryOrAnywhere;maximumLineCount:2;elide:Text.ElideRight}
                        Text {width:parent.width;text:rowItem.sym;color:"#a7b7d0";font.pixelSize:win.small;elide:Text.ElideRight}
                    }
                    Column {Layout.fillWidth:true;Layout.preferredWidth:1;spacing:2
                        Text {width:parent.width;text:rowItem.valid?market.format(rowItem.q.price,rowItem.digits,false):"--";color:rowItem.valid?"#f3f5fb":"#a7b7d0";font.bold:true;font.pixelSize:win.base;fontSizeMode:Text.Fit;minimumPixelSize:15;horizontalAlignment:Text.AlignRight}
                        Text {width:parent.width;text:rowItem.valid?rowItem.shortDate+" "+win.source(rowItem.q.source)+(market.loaded&&(rowItem.fresh.error||rowItem.fresh.date!==rowItem.q.date||rowItem.fresh.source!==rowItem.q.source)?" 舊":""):market.busy?"讀取中":rowItem.q.error?"無資料":"請按更新";color:"#a7b7d0";font.pixelSize:win.small;wrapMode:Text.WrapAtWordBoundaryOrAnywhere;maximumLineCount:2;horizontalAlignment:Text.AlignRight;elide:Text.ElideRight}
                    }
                    Column {Layout.fillWidth:true;Layout.preferredWidth:1;spacing:2
                        Text {width:parent.width;text:rowItem.valid?(rowItem.q.pct>0?"▲ ":rowItem.q.pct<0?"▼ ":"")+market.format(rowItem.q.pct,2,true)+"%":rowItem.q.error?"無資料":market.busy?"…":"--";color:rowItem.trend;font.pixelSize:win.base+5;font.bold:true;fontSizeMode:Text.Fit;minimumPixelSize:15;horizontalAlignment:Text.AlignRight}
                        Text {width:parent.width;text:rowItem.valid?market.format(rowItem.q.change,rowItem.digits,rowItem.q.change!==0)+(rowItem.sym==="^TNX"?" 點":""):"";color:rowItem.trend;font.pixelSize:win.small+1;horizontalAlignment:Text.AlignRight;elide:Text.ElideRight}
                    }
                }
                TapHandler {onTapped: {details.body=win.detailText();details.open()}}
            }
                    }
                }
            }
        }
        Text {Layout.fillWidth:true;color:"#e7c983";font.pixelSize:win.small;elide:Text.ElideRight;text:win.p[2]==="close"?win.stats[0]+" 漲 / "+win.stats[1]+" 跌 / "+win.stats[2]+" 平｜有效 "+(win.stats[0]+win.stats[1]+win.stats[2])+"/"+win.rows.length:win.page===13?"USD/TWD ↑ 台幣弱｜參考匯率非即時":win.page===14?"各市場時間不同｜日期見各列":"最新／收盤參考｜日期見各列"}
        RowLayout {Layout.fillWidth:true;Text{Layout.fillWidth:true;text:market.status;color:"#b4c6dd";font.pixelSize:win.small;font.bold:true;wrapMode:Text.Wrap;maximumLineCount:2;elide:Text.ElideRight}NavButton{text:"驗證";enabled:market.loaded&&!market.busy;onClicked:market.verify()} NavButton{text:"詳情";implicitHeight:Math.max(38,win.navSize+14);onClicked:{details.body=win.detailText();details.open()}}}
        RowLayout {Layout.fillWidth:true;spacing:3
            NavButton{text:"◀";Layout.fillWidth:true;onClicked:win.step(-1)}
            NavButton{text:"▶";Layout.fillWidth:true;onClicked:win.step(1)}
            NavButton{text:win.rotating?"暫停":"輪播";selected:win.rotating;Layout.fillWidth:true;onClicked:win.rotating=!win.rotating}
            ComboBox{id:speed;model:["5 秒","8 秒","12 秒","20 秒"];currentIndex:1;Layout.preferredWidth:Math.max(64,win.navSize*3.5);implicitHeight:Math.max(44,win.navSize+22);font.pixelSize:win.small;contentItem:Text{text:speed.displayText;color:"white";verticalAlignment:Text.AlignVCenter;leftPadding:5} background:Rectangle{color:"#1d3153";border.color:"#405779";radius:5}}
            NavButton{text:market.busy?"更新中":"更新";enabled:!market.busy;Layout.fillWidth:true;onClicked:market.refresh()}
            NavButton{text:win.visibility===Window.FullScreen?"退出":"全屏";Layout.fillWidth:true;onClicked:win.visibility===Window.FullScreen?win.showNormal():win.showFullScreen()}
        }
    }
    Dialog {id:details;property string body:"";title:"行情資料詳情";modal:true;anchors.centerIn:parent;width:Math.min(win.width-20,680);height:Math.min(win.height-20,560);standardButtons:Dialog.Close
        ColumnLayout{anchors.fill:parent;RowLayout{Layout.fillWidth:true;NavButton{text:"全70筆報表";Layout.fillWidth:true;onClicked:details.body=market.auditReport()} NavButton{text:"複製報表";Layout.fillWidth:true;onClicked:{market.copyAudit();details.body=market.auditReport()}}}ScrollView{Layout.fillWidth:true;Layout.fillHeight:true;TextArea{text:details.body;readOnly:true;wrapMode:TextEdit.Wrap;font.pixelSize:win.base;selectByMouse:true}}}
    }
}
