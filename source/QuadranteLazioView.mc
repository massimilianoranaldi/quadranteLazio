import Toybox.Application;
import Toybox.Graphics;
import Toybox.Lang;
import Toybox.System;
import Toybox.WatchUi;
import Toybox.ActivityMonitor;
import Toybox.Activity;
import Toybox.Time;
import Toybox.Time.Gregorian;

class QuadranteLazioView extends WatchUi.WatchFace {

    var fontOra        as FontResource   or Null = null;
    var _step          as BitmapResource or Null = null;
    var _scale         as BitmapResource or Null = null;
    var _palla         as BitmapResource or Null = null;
    var _calorie       as BitmapResource or Null = null;
    var _strada        as BitmapResource or Null = null;
    var _calendario    as BitmapResource or Null = null;
    var _btOn          as BitmapResource or Null = null;
    var _btOff         as BitmapResource or Null = null;

    var coloreGoal        as Number = 0x00FFFF;
    var coloreStatistiche as Number = 0xFFFF00;
    var colore1900        as Number = 0x007EF7;
    var coloreRosso       as Number = 0xE71230;
    var coloreVerde       as Number = 0x12D621;

    function initialize() {
        WatchFace.initialize();
    }

    function onLayout(dc as Dc) as Void {
        setLayout(Rez.Layouts.WatchFace(dc));
        fontOra = Application.loadResource(Rez.Fonts.FontOra) as FontResource;
    }

    function onShow() as Void {
        if (_step       == null) { _step       = Application.loadResource(Rez.Drawables.Passi)      as BitmapResource; }
        if (_scale      == null) { _scale      = Application.loadResource(Rez.Drawables.Scale)      as BitmapResource; }
        if (_palla      == null) { _palla      = Application.loadResource(Rez.Drawables.Palla)      as BitmapResource; }
        if (_calorie    == null) { _calorie    = Application.loadResource(Rez.Drawables.Calorie)    as BitmapResource; }
        if (_strada     == null) { _strada     = Application.loadResource(Rez.Drawables.Strada)     as BitmapResource; }
        if (_calendario == null) { _calendario = Application.loadResource(Rez.Drawables.Calendario) as BitmapResource; }
        if (_btOn       == null) { _btOn       = Application.loadResource(Rez.Drawables.btOn)       as BitmapResource; }
        if (_btOff      == null) { _btOff      = Application.loadResource(Rez.Drawables.btOff)      as BitmapResource; }
    }

    function onUpdate(dc as Dc) as Void {
        // 1. Sfondo nero
        dc.setColor(Graphics.COLOR_BLACK, Graphics.COLOR_BLACK);
        dc.clear();

        // 2. Layout (aquila + logo1900)
        View.onUpdate(dc);

        // 3. Ora
        var clockTime = System.getClockTime();
        var hours = clockTime.hour;

        if (!System.getDeviceSettings().is24Hour) {
            if (hours > 12) { hours = hours - 12; }
            if (hours == 0) { hours = 12; }
        } else {
            var useMilitary = Application.Properties.getValue("UseMilitaryFormat");
            if (useMilitary != null && useMilitary) {
                hours = hours.format("%02d");
            }
        }

        var hoursString = (hours instanceof String) ? hours : hours.format("%02d");
        var minsString  = clockTime.min.format("%02d");

        // 4. Disegna ora
        drawOra(dc, 130, 175, hoursString, minsString);

        // 5. Icone passi e scale
        drawIconaCentrata(dc, _step,  130, 50);
        drawIconaCentrata(dc, _scale, 185, 50);

        // 6. ActivityMonitor
        var info = ActivityMonitor.getInfo();
        if (info != null) {
            var steps    = info.steps    != null ? info.steps    : 0;
            var stepGoal = info.stepGoal != null ? info.stepGoal : 10000;
            drawCerchioAttivita(dc, 148, 62, steps, stepGoal);

            var floors     = info.floorsClimbed     != null ? info.floorsClimbed     : 0;
            var floorsGoal = info.floorsClimbedGoal != null ? info.floorsClimbedGoal : 10;
            drawCerchioAttivita(dc, 202, 62, floors, floorsGoal);

            var distance = info.distance != null ? info.distance : 0;
            var distKm   = (distance.toFloat() / 100000.0f).toNumber();
            var calories = info.calories != null ? info.calories : 0;

            drawDistanza(dc, 115, 206, distKm);
            drawCalorie(dc, 115, 228, calories);
        }

        // 7. Batteria
        var stats   = System.getSystemStats();
        var battery = stats.battery.toNumber();
        drawBattery(dc, 130, 20, battery);

        // 8. Calendario
        drawCalendario(dc, 195, 165);

        // 9. Bluetooth
        drawBluetooth(dc, 55, 158);

    } // fine onUpdate

    function onHide() as Void {}
    function onExitSleep() as Void {}
    function onEnterSleep() as Void {}

    // ══════════════════════════════════════════════════════
    // Disegna l'ora centrata in (x, y)
    // ══════════════════════════════════════════════════════
    function drawOra(dc as Dc, x as Number, y as Number,
                     hoursString as String, minsString as String) as Void {
        if (fontOra == null) { return; }
        dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_TRANSPARENT);
        dc.drawText(x, y, fontOra, hoursString + ":" + minsString,
                    Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);
    }

    // ══════════════════════════════════════════════════════
    // Disegna una bitmap centrata in (cx, cy)
    // ══════════════════════════════════════════════════════
    function drawIconaCentrata(dc as Dc, bmp as BitmapResource or Null,
                                cx as Number, cy as Number) as Void {
        if (bmp == null) { return; }
        dc.drawBitmap(cx - (bmp.getWidth()  / 2),
                      cy - (bmp.getHeight() / 2), bmp);
    }

    // ══════════════════════════════════════════════════════
    // Cerchio attività con arco e contatore — centro (cx, cy)
    // ══════════════════════════════════════════════════════
    function drawCerchioAttivita(dc as Dc, cx as Number, cy as Number,
                                  valore as Number, goal as Number) as Void {
        var totalDeg = 285.0f;
        var filled   = valore.toFloat() * totalDeg / goal.toFloat();
        if (filled > totalDeg) { filled = totalDeg; }
        var endAngle = (105.0f - filled).toNumber();

        if (endAngle <= 102) {
            dc.setColor(coloreStatistiche, Graphics.COLOR_TRANSPARENT);
            dc.setPenWidth(6);
            dc.drawArc(cx, cy, 18, Graphics.ARC_CLOCKWISE, 105, endAngle);
            dc.setPenWidth(1);
        }

        if (valore >= goal) {
            drawIconaCentrata(dc, _palla, cx, cy);
        }

        // Testo valore sotto il cerchio (offset +33 px)
        dc.setColor(coloreGoal, Graphics.COLOR_TRANSPARENT);
        dc.drawText(cx + 3, cy + 33, Graphics.FONT_XTINY, valore.toString(),
                    Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);
    }

    // ══════════════════════════════════════════════════════
    // Distanza — icona centrata in (cx, cy) + testo a destra
    // ══════════════════════════════════════════════════════
    function drawDistanza(dc as Dc, cx as Number, cy as Number, distKm as Number) as Void {
        drawIconaCentrata(dc, _strada, cx, cy);
        dc.setColor(coloreStatistiche, Graphics.COLOR_TRANSPARENT);
        dc.drawText(cx + 20, cy, Graphics.FONT_XTINY, distKm.toString() + " km",
                    Graphics.TEXT_JUSTIFY_LEFT | Graphics.TEXT_JUSTIFY_VCENTER);
    }

    // ══════════════════════════════════════════════════════
    // Calorie — icona centrata in (cx, cy) + testo a destra
    // ══════════════════════════════════════════════════════
    function drawCalorie(dc as Dc, cx as Number, cy as Number, calories as Number) as Void {
        drawIconaCentrata(dc, _calorie, cx, cy);
        dc.setColor(coloreStatistiche, Graphics.COLOR_TRANSPARENT);
        dc.drawText(cx + 20, cy, Graphics.FONT_XTINY, calories.toString() + " ca",
                    Graphics.TEXT_JUSTIFY_LEFT | Graphics.TEXT_JUSTIFY_VCENTER);
    }

    // ══════════════════════════════════════════════════════
    // Calendario — angolo superiore sinistro in (x, y)
    // ══════════════════════════════════════════════════════
    function drawCalendario(dc as Dc, x as Number, y as Number) as Void {
        var now     = Time.now();
        var infoCal = Gregorian.info(now, Time.FORMAT_SHORT);

        var italianDays   = ["DO", "LU", "MA", "ME", "GI", "VE", "SA"] as Array<String>;
        var italianMonths = ["GEN", "FEB", "MAR", "APR", "MAG", "GIU",
                             "LUG", "AGO", "SET", "OTT", "NOV", "DIC"] as Array<String>;

        var dowIndex = (infoCal.day_of_week as Number) - 1;
        if (dowIndex < 0 || dowIndex > 6) { dowIndex = 0; }

        var monIndex = (infoCal.month as Number) - 1;
        if (monIndex < 0 || monIndex > 11) { monIndex = 0; }

        var dayOfWeek  = italianDays[dowIndex];
        var dayOfMonth = infoCal.day.format("%02d");
        var month      = italianMonths[monIndex];
        var dateString = dayOfWeek + " " + dayOfMonth;

        if (_calendario == null) { return; }

        dc.setColor(coloreStatistiche, Graphics.COLOR_TRANSPARENT);
        dc.drawText(x + _calendario.getWidth() + 5, y,
                    Graphics.FONT_XTINY, month,
                    Graphics.TEXT_JUSTIFY_RIGHT | Graphics.TEXT_JUSTIFY_VCENTER);
        dc.drawText(x, y + 15,
                    Graphics.FONT_XTINY, dateString,
                    Graphics.TEXT_JUSTIFY_LEFT | Graphics.TEXT_JUSTIFY_VCENTER);
    }

    // ══════════════════════════════════════════════════════
    // Bluetooth — icona centrata in x, bordo superiore in y
    // ══════════════════════════════════════════════════════
    function drawBluetooth(dc as Dc, cx as Number, y as Number) as Void {
        var phoneConnected = System.getDeviceSettings().phoneConnected;
        if (phoneConnected) {
            if (_btOff != null) { dc.drawBitmap(cx - (_btOff.getWidth() / 2), y, _btOff); }
        } else {
            if (_btOn  != null) { dc.drawBitmap(cx - (_btOn.getWidth()  / 2), y, _btOn);  }
        }
    }

    // ══════════════════════════════════════════════════════
    // Batteria — centro in (x, y)
    // ══════════════════════════════════════════════════════
    function drawBattery(dc as Dc, x as Number, y as Number, battery as Number) as Void {
        var w      = 36;
        var h      = 16;
        var tipW   = 4;
        var tipH   = 8;
        var border = 2;

        var bx = x - w / 2;
        var by = y - h / 2;

        var colore;
        if (battery >= 80) {
            colore = 0x00CC00;
        } else if (battery >= 20) {
            colore = 0xFF6600;
        } else {
            colore = 0xFF0000;
        }

        // Bordo bianco
        dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_TRANSPARENT);
        dc.setPenWidth(border);
        dc.drawRectangle(bx, by, w, h);

        // Polo +
        dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_TRANSPARENT);
        dc.fillRectangle(bx + w, by + (h - tipH) / 2, tipW, tipH);

        // Riempimento colorato
        var fillW = ((w - border * 2) * battery / 100).toNumber();
        if (fillW > 0) {
            dc.setColor(colore, Graphics.COLOR_TRANSPARENT);
            dc.fillRectangle(bx + border, by + border, fillW, h - border * 2);
        }

        // Testo percentuale con bordo nero
        var tx   = bx + w / 2;
        var ty   = by + h / 2 - 2;
        var txt  = battery.toString() + "%";
        var just = Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER;

        dc.setColor(Graphics.COLOR_BLACK, Graphics.COLOR_TRANSPARENT);
        dc.drawText(tx - 1, ty,     Graphics.FONT_XTINY, txt, just);
        dc.drawText(tx + 1, ty,     Graphics.FONT_XTINY, txt, just);
        dc.drawText(tx,     ty - 1, Graphics.FONT_XTINY, txt, just);
        dc.drawText(tx,     ty + 1, Graphics.FONT_XTINY, txt, just);

        dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_TRANSPARENT);
        dc.drawText(tx, ty, Graphics.FONT_XTINY, txt, just);

        dc.setPenWidth(1);
    }

}
