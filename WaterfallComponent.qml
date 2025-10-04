import QtQuick 2.15
import QtQuick.Window 2.15
import QtQuick.Controls 2.15

Window {
    id: root
    width: 1200
    height: 700
    visible: true
    color: "#121212"
    title: "Cylindrical Bearing Chart"

    property int padding: 60
    property int innerSpacing: 8
    property int axisHeight: 40
    property int labelStripHeight: 40
    property int leftAxisWidth: 60
    property real offsetX: 0
    property real dragStartX: 0
    property real savedOffset: 0

    property var timeLabels: ["0m", "15m", "30m", "1h", "2h"]
    property int timeSteps: timeLabels.length

    property var shipData: [
        {id: "ShipA", bearing: -150, timeIndex: 0},
        {id: "ShipB", bearing: -60,  timeIndex: 1},
        {id: "ShipC", bearing: 70,   timeIndex: 2},
        {id: "ShipD", bearing: 160,  timeIndex: 0}
    ]

    property var timeRanges: [15, 30, 60, 120]
    property int currentTimeRangeIndex: 0
    property int currentTimeRange: timeRanges[currentTimeRangeIndex]

    Rectangle {
        id: chartContainer
        anchors.fill: parent
        anchors.margins: padding
        color: "#1A1A1A"
        radius: 10
        border.color: "#555"
        border.width: 2

        // ------------------------------
        // Top Bearing Axis
        // ------------------------------
        Rectangle {
            id: axisBar
            width: parent.width - leftAxisWidth - innerSpacing*2
            height: axisHeight
            anchors.top: parent.top
            anchors.topMargin: innerSpacing
            anchors.left: parent.left
            anchors.leftMargin: leftAxisWidth + innerSpacing
            color: "transparent"

            Canvas {
                id: axisCanvas
                anchors.fill: parent
                onPaint: {
                    var ctx = getContext("2d")
                    ctx.clearRect(0,0,width,height)
                    ctx.strokeStyle = "#888"
                    ctx.fillStyle = "#AAA"
                    ctx.font = "12px sans-serif"
                    ctx.textAlign = "center"

                    for(var bearing=-180; bearing<=180; bearing+=30){
                        var normalized = (bearing+180)/360
                        var x = normalized*width + offsetX
                        x = x % width
                        if(x<0) x+=width

                        // Major tick
                        ctx.beginPath()
                        ctx.moveTo(x,height-8)
                        ctx.lineTo(x,height)
                        ctx.stroke()

                        // Label above axis
                        ctx.fillText(bearing+"°", x, 12)
                    }

                    // Minor ticks
                    ctx.strokeStyle = "#555"
                    for(var minor=-180; minor<=180; minor+=10){
                        if(minor%30===0) continue
                        var n = (minor+180)/360
                        var mx = n*width + offsetX
                        mx = mx % width
                        if(mx<0) mx+=width
                        ctx.beginPath()
                        ctx.moveTo(mx,height-5)
                        ctx.lineTo(mx,height)
                        ctx.stroke()
                    }
                }
            }
        }

        // ------------------------------
        // Ship ID Label Strip
        // ------------------------------
        Rectangle {
            id: labelStrip
            width: parent.width - leftAxisWidth - innerSpacing*2
            height: labelStripHeight
            anchors.top: axisBar.bottom
            anchors.topMargin: innerSpacing
            anchors.left: parent.left
            anchors.leftMargin: leftAxisWidth + innerSpacing
            color: "#1E1E1E"
            border.color: "#555"
            border.width: 1

            Canvas {
                id: labelCanvas
                anchors.fill: parent
                onPaint: {
                    var ctx = getContext("2d")
                    ctx.clearRect(0,0,width,height)
                    ctx.fillStyle = "#FFF"
                    ctx.font = "12px sans-serif"
                    ctx.textAlign = "center"

                    for(var i=0;i<shipData.length;i++){
                        var d = shipData[i]
                        var normalized = (d.bearing+180)/360
                        var x = normalized*width + offsetX
                        x = x % width
                        if(x<0) x+=width
                        ctx.fillText(d.id, x, height/2+4)
                    }
                }
            }
        }

        // ------------------------------
        // Time Scale Button
        // ------------------------------
        Rectangle {
            id: timeScaleButtonContainer
            width: leftAxisWidth + innerSpacing - 5 // from left of chart to left of label strip
            height: labelStripHeight           // same as label strip
            color: labelStrip.color            // match the label strip
            border.color: labelStrip.border.color
            border.width: labelStrip.border.width

            anchors.left: chartContainer.left + 2.5
            anchors.top: labelStrip.top
            anchors.topMargin: 0

            MouseArea {
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                onClicked: {
                    currentTimeRangeIndex = (currentTimeRangeIndex + 1) % timeRanges.length
                    currentTimeRange = timeRanges[currentTimeRangeIndex]
                    timeScaleButtonText.text = currentTimeRange + "m"
                    chartCanvas.requestPaint()
                    leftAxisCanvas.requestPaint()
                }
            }

            Text {
                id: timeScaleButtonText
                anchors.centerIn: parent
                text: "TR :"+ currentTimeRange + "m"
                color: "#FFF"
                font.pixelSize: 14
            }
        }


        // ------------------------------
        // Plotting Area
        // ------------------------------
        // Inside plotArea Rectangle
        Rectangle {
            id: plotArea
            width: parent.width - leftAxisWidth - innerSpacing*2
            height: parent.height - axisHeight - labelStripHeight - innerSpacing*6
            anchors.top: labelStrip.bottom
            anchors.topMargin: innerSpacing
            anchors.left: parent.left
            anchors.leftMargin: leftAxisWidth + innerSpacing
            color: "#121212"
            border.color: "#555"
            border.width: 1

            property bool mouseInside: false
            property real mouseX: 0
            property real mouseY: 0

            Canvas {
                id: chartCanvas
                anchors.fill: parent
                onPaint: {
                    var ctx = getContext("2d")
                    ctx.clearRect(0,0,width,height)

                    var yStepHeight = height/currentTimeRange*15

                    // Draw bearing lines
                    ctx.strokeStyle = "#4FC3F7"
                    ctx.lineWidth = 2
                    for(var i=0;i<shipData.length;i++){
                        var d = shipData[i]
                        var normalizedX = (d.bearing+180)/360
                        var x = normalizedX*width + offsetX
                        x = x%width
                        if(x<0)x+=width

                        var timeRatio = (d.timeIndex/(timeSteps-1))
                        var y = timeRatio*height*(timeRanges[0]/currentTimeRange)
                        ctx.beginPath()
                        ctx.moveTo(x, y)
                        ctx.lineTo(x, y+20)
                        ctx.stroke()
                    }

                    // Draw vertical and horizontal dotted lines
                    if(plotArea.mouseInside){
                        ctx.strokeStyle = "#888"
                        ctx.setLineDash([4,4])
                        ctx.lineWidth = 1

                        // vertical line
                        ctx.beginPath()
                        ctx.moveTo(plotArea.mouseX,0)
                        ctx.lineTo(plotArea.mouseX,height)
                        ctx.stroke()

                        // horizontal line
                        ctx.beginPath()
                        ctx.moveTo(0,plotArea.mouseY)
                        ctx.lineTo(width,plotArea.mouseY)
                        ctx.stroke()
                        ctx.setLineDash([])
                    }
                }
            }

            MouseArea {
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.OpenHandCursor
                onPressed: {
                    dragStartX = mouse.x
                    savedOffset = offsetX
                }
                onPositionChanged: {
                    if(mouse.buttons & Qt.LeftButton){
                        var dx = mouse.x - dragStartX
                        offsetX = (savedOffset+dx)%chartCanvas.width
                        chartCanvas.requestPaint()
                        axisCanvas.requestPaint()
                        labelCanvas.requestPaint()
                        leftAxisCanvas.requestPaint()
                    }

                    plotArea.mouseX = mouse.x
                    plotArea.mouseY = mouse.y
                    plotArea.mouseInside = true
                    chartCanvas.requestPaint()
                }
                onReleased: {
                    plotArea.mouseInside = true
                    chartCanvas.requestPaint()
                }
                onExited: {
                    plotArea.mouseInside = false
                    chartCanvas.requestPaint()
                }
            }

            // Tracker Label
            Rectangle {
                id: trackerLabel
                width: 120
                height: 30
                radius: 5
                color: "#333"
                border.color: "#AAA"
                border.width: 1
                opacity: 0.14
                visible: plotArea.mouseInside
                x: Math.min(plotArea.width - width, plotArea.mouseX + 10)
                y: Math.max(0, plotArea.mouseY - height - 10)

                Text {
                    anchors.centerIn: parent
                    color: "#FFF"
                    font.pixelSize: 12
                    text: {
                        // Bearing (normalized 0°–360°)
                        var rawBearing = ((plotArea.mouseX - offsetX) / plotArea.width) * 360;
                        var bearing = ((rawBearing % 360) + 360) % 360; // always positive
                        bearing = bearing.toFixed(2);

                        // Time calculation (in minutes)
                        var totalMinutes = (plotArea.mouseY / plotArea.height) * currentTimeRange;

                        // Convert to HH:MM if exceeds 60 minutes
                        var hours = Math.floor(totalMinutes / 60);
                        var minutes = Math.floor(totalMinutes % 60);
                        var timeFormatted = (totalMinutes < 60)
                            ? totalMinutes.toFixed(2) + "m"
                            : hours.toString().padStart(2, "0") + ":" + minutes.toString().padStart(2, "0") + "h";

                        "Bearing: " + bearing + "°\nTime: " + timeFormatted;
                    }
                }
            }
        }

        // ------------------------------
        // Left Transparent Time Axis
        // ------------------------------
        Rectangle {
            id: leftAxis
            width: leftAxisWidth
            height: plotArea.height
            anchors.left: parent.left
            anchors.leftMargin: innerSpacing
            anchors.top: plotArea.top
            color: "transparent"

            Canvas {
                id: leftAxisCanvas
                anchors.fill: parent
                onPaint: {
                    var ctx = getContext("2d")
                    ctx.clearRect(0, 0, width, height)
                    ctx.fillStyle = "#AAA"
                    ctx.font = "12px sans-serif"
                    ctx.textAlign = "right"

                    var stepHeight = height/currentTimeRange*15

                    // Major ticks + labels
                    ctx.strokeStyle = "#888"
                    for(var i=0;i<=currentTimeRange;i+=currentTimeRange/(timeSteps-1)){
                        var y = (i/currentTimeRange)*height
                        ctx.beginPath()
                        ctx.moveTo(width-10, y)
                        ctx.lineTo(width, y)
                        ctx.stroke()

                        ctx.textBaseline=(i===0)?"top":(i===currentTimeRange)?"bottom":"middle"
                        ctx.fillText(Math.round(i)+"m", width-15, y)
                    }

                    // Minor ticks
                    ctx.strokeStyle="#555"
                    for(var j=0;j<currentTimeRange;j+=currentTimeRange/(timeSteps-1)/3){
                        var y = (j/currentTimeRange)*height
                        ctx.beginPath()
                        ctx.moveTo(width-5, y)
                        ctx.lineTo(width, y)
                        ctx.stroke()
                    }
                }
            }
        }
    }

    onOffsetXChanged: {
        chartCanvas.requestPaint()
        axisCanvas.requestPaint()
        labelCanvas.requestPaint()
        leftAxisCanvas.requestPaint()
    }
}
