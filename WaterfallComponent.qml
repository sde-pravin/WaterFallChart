import QtQuick 2.15
import QtQuick.Window 2.15

Window {
    id: root
    width: 1200
    height: 700
    visible: true
    color: "#121212"
    title: "Cylindrical Bearing Chart"

    property int padding: 60
    property int axisHeight: 40
    property int labelStripHeight: 40
    property int leftAxisWidth: 60
    property real offsetX: 0
    property real dragStartX: 0
    property real savedOffset: 0

    property var timeLabels: ["0m","15m", "30m", "1h", "2h"]
    property int timeSteps: timeLabels.length

    property var shipData: [
        {id:"ShipA", bearing: -150, timeIndex: 0},
        {id:"ShipB", bearing: -60,  timeIndex: 1},
        {id:"ShipC", bearing: 70,   timeIndex: 2},
        {id:"ShipD", bearing: 160,  timeIndex: 0}
    ]

    // ------------------------------
    // Main chart container
    // ------------------------------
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
            width: parent.width - leftAxisWidth
            height: axisHeight
            anchors.top: parent.top
            anchors.left: parent.left
            anchors.leftMargin: leftAxisWidth
            color: "#121212"
            border.color: "#555"
            border.width: 1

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
                        var normalized = (bearing + 180)/360
                        var x = normalized*width + offsetX
                        x = x % width
                        if(x<0) x+=width

                        // Tick
                        ctx.beginPath()
                        ctx.moveTo(x,height-5)
                        ctx.lineTo(x,height)
                        ctx.stroke()

                        // Label above tick
                        ctx.fillText(bearing+"°",x,12)
                    }
                }
            }
        }

        // ------------------------------
        // Bearing Label Strip (Ship IDs)
        // ------------------------------
        Rectangle {
            id: labelStrip
            width: parent.width - leftAxisWidth
            height: labelStripHeight
            anchors.top: axisBar.bottom
            anchors.left: parent.left
            anchors.leftMargin: leftAxisWidth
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

                    for(var i=0; i<shipData.length; i++){
                        var d = shipData[i]
                        var normalized = (d.bearing + 180)/360
                        var x = normalized*width + offsetX
                        x = x % width
                        if(x<0)x+=width
                        ctx.fillText(d.id,x,height/2+4)
                    }
                }
            }
        }

        // ------------------------------
        // Plotting Area
        // ------------------------------
        Rectangle {
            id: plotArea
            width: parent.width - leftAxisWidth
            height: parent.height - axisHeight - labelStripHeight
            anchors.top: labelStrip.bottom
            anchors.left: parent.left
            anchors.leftMargin: leftAxisWidth
            color: "#121212"
            border.color: "#555"
            border.width: 1

            Canvas {
                id: chartCanvas
                anchors.fill: parent
                onPaint: {
                    var ctx = getContext("2d")
                    ctx.clearRect(0,0,width,height)

                    var timeStepHeight = height / (timeSteps-1)

                    // Horizontal lines for time steps
                    ctx.strokeStyle = "#333"
                    ctx.lineWidth = 1
                    for(var t=0; t<timeSteps; t++){
                        var y = t*timeStepHeight
                        ctx.beginPath()
                        ctx.moveTo(0,y)
                        ctx.lineTo(width,y)
                        ctx.stroke()
                    }

                    // Draw vertical bearing lines
                    ctx.strokeStyle = "#4FC3F7"
                    ctx.lineWidth = 2
                    for(var i=0;i<shipData.length;i++){
                        var d=shipData[i]
                        var normalized = (d.bearing+180)/360
                        var x = normalized*width + offsetX
                        x = x % width
                        if(x<0)x+=width

                        var yStart = d.timeIndex*timeStepHeight
                        var yEnd = yStart + timeStepHeight/2  // small line to indicate time step
                        ctx.beginPath()
                        ctx.moveTo(x,yStart)
                        ctx.lineTo(x,yEnd)
                        ctx.stroke()
                    }
                }
            }

            MouseArea {
                anchors.fill: parent
                cursorShape: Qt.OpenHandCursor
                onPressed: {
                    dragStartX = mouse.x
                    savedOffset = offsetX
                }
                onPositionChanged: {
                    var dx = mouse.x - dragStartX
                    offsetX = (savedOffset + dx) % chartCanvas.width
                    chartCanvas.requestPaint()
                    axisCanvas.requestPaint()
                    labelCanvas.requestPaint()
                    leftAxisCanvas.requestPaint()
                }
            }
        }

        // ------------------------------
        // Left Time Axis
        // ------------------------------
        Canvas {
            id: leftAxisCanvas
            width: leftAxisWidth
            height: plotArea.height
            anchors.left: parent.left
            anchors.top: plotArea.top
            onPaint: {
                var ctx = getContext("2d")
                ctx.clearRect(0,0,width,height)
                ctx.fillStyle = "#AAA"
                ctx.font = "12px sans-serif"
                ctx.textAlign = "right"
                ctx.textBaseline = "middle"

                var stepHeight = height / (timeSteps-1)
                for(var i=0;i<timeSteps;i++){
                    var y = i*stepHeight
                    ctx.fillText(timeLabels[i], width-5, y)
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
