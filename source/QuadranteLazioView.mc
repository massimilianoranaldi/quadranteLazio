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

    // Variabile font dichiarata a livello classe
    var fontOra as FontResource or Null = null;
    var _step as BitmapResource or Null;
    var _scale as BitmapResource or Null;
    var _palla as BitmapResource or Null;
    //var _corsa as BitmapResource or Null;
    var _calorie as BitmapResource or Null;
    var _strada as BitmapResource or Null;
    var _calendario as BitmapResource or Null;
    var centerY =130;

    var coloreGoal as  Number = 0x00FFFF;  // ciano
    var coloreStatistiche as Number = 0x007EF7; //giallo=0xFFFF00
    var colore1900 as Number = 0x007EF7; //blue
    var coloreRosso as Number = 0xE71230; //rosso
    var coloreVerde as Number = 0x12D621; //verde
   
    var _btOn          as BitmapResource or Null = null;
    var _btOff         as BitmapResource or Null = null;   

    function initialize() {
        WatchFace.initialize();
    }

    function onLayout(dc as Dc) as Void {
        setLayout(Rez.Layouts.WatchFace(dc));
        // Carica il font UNA SOLA VOLTA qui, non in onUpdate
        fontOra = Application.loadResource(Rez.Fonts.FontOra) as FontResource;



    }

    function onShow() as Void {
        if (_step == null)         { _step         = Application.loadResource(Rez.Drawables.Passi)        as BitmapResource; }
        if (_scale == null)         { _scale         = Application.loadResource(Rez.Drawables.Scale)        as BitmapResource; }
        if (_palla == null)         { _palla         = Application.loadResource(Rez.Drawables.Palla)        as BitmapResource; }
        //if (_corsa == null)         { _corsa         = Application.loadResource(Rez.Drawables.Corsa)        as BitmapResource; }
        if (_calorie == null)         { _calorie        = Application.loadResource(Rez.Drawables.Calorie)        as BitmapResource; }
        if (_strada == null)         { _strada         = Application.loadResource(Rez.Drawables.Strada)        as BitmapResource; }
        if (_calendario == null)         { _calendario         = Application.loadResource(Rez.Drawables.Calendario)        as BitmapResource; }

        if (_btOn == null)         { _btOn         = Application.loadResource(Rez.Drawables.btOn)        as BitmapResource; }
        if (_btOff == null)        { _btOff        = Application.loadResource(Rez.Drawables.btOff)       as BitmapResource; }

    }

    function onUpdate(dc as Dc) as Void {
        // 1. Sfondo nero
        dc.setColor(Graphics.COLOR_BLACK, Graphics.COLOR_BLACK);
        dc.clear();

        // 2. Disegna layout (aquila + logo1900)
        View.onUpdate(dc);

        // 3. Calcola ora
        var timeFormat = "$1$:$2$";
        var clockTime = System.getClockTime();
        var hours = clockTime.hour;

        if (!System.getDeviceSettings().is24Hour) {
            if (hours > 12) { hours = hours - 12; }
            if (hours == 0) { hours = 12; }
        } else {
            var useMilitary = Application.Properties.getValue("UseMilitaryFormat");
            if (useMilitary != null && useMilitary) {
                timeFormat = "$1$$2$";
                hours = hours.format("%02d");
            }
        }

        var timeString = Lang.format(timeFormat, [
            (hours instanceof String) ? hours : hours.format("%02d"),
            clockTime.min.format("%02d")
        ]);

        // 4. Disegna ora con font Digital-7
        if (fontOra != null) {
            dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_TRANSPARENT);
            dc.drawText(130, 170, fontOra, timeString, 
                        Graphics.TEXT_JUSTIFY_CENTER|Graphics.TEXT_JUSTIFY_VCENTER);
        }
//disegna icona passi
         if (_step != null) { dc.drawBitmap(168 - (_step.getWidth() / 2), 48- (_step.getHeight() / 2), _step); }
//disegna icona scale
         if (_scale != null) { dc.drawBitmap(220 - (_scale.getWidth() / 2), 49- (_scale.getHeight() / 2), _scale); }         



            // ══════════════════════════════════════════════════════
            // CERCHIO PASSI 
            // ══════════════════════════════════════════════════════
            // Recupera i passi e il goal dalle impostazioni utente
                // Costante comune a tutti i cerchi
            
            var info = ActivityMonitor.getInfo();
            var steps = info.steps != null ? info.steps : 0;

            // Goal preso dalle impostazioni Garmin dell'utente
            var stepGoal = info.stepGoal != null ? info.stepGoal : 10000;

            // Calcola l'angolo proporzionale
            var totalDegrees = 285;
            var filledDegrees = (steps.toFloat() * totalDegrees.toFloat() / stepGoal.toFloat());

            if (filledDegrees > totalDegrees) {
                filledDegrees = totalDegrees;
            }
            var endAngle = 75 + filledDegrees.toNumber();

            // Arco ciano proporzionale
            if (filledDegrees > 0) {
                dc.setColor(0x00FFFF, Graphics.COLOR_TRANSPARENT);
                dc.setPenWidth(4);
                dc.drawArc(148, 62, 18, Graphics.ARC_COUNTER_CLOCKWISE, 75, endAngle);
            }

        if (steps >= stepGoal) {
            // Opzione 1 – icona PNG
            if (_palla != null) {
            dc.drawBitmap(149 - (_palla.getWidth() / 2), 62 - (_palla.getHeight() / 2), _palla);
                }

            // Opzione 2 – testo/emoji come icona (no PNG)
            //dc.setColor(0x00FFFF, Graphics.COLOR_TRANSPARENT);
            //dc.drawText(151, 15, Graphics.FONT_TINY, "GOAL!", Graphics.TEXT_JUSTIFY_CENTER);

        
            }
            dc.setColor(coloreGoal, Graphics.COLOR_TRANSPARENT);
            dc.drawText(151, 95, Graphics.FONT_XTINY, steps, Graphics.TEXT_JUSTIFY_CENTER|Graphics.TEXT_JUSTIFY_VCENTER);

            // ══════════════════════════════════════════════════════
            // CERCHIO SCALE — centro (222, 62)
            // ══════════════════════════════════════════════════════
            var floors     = info.floorsClimbed     != null ? info.floorsClimbed.toFloat()     : 0;
            var floorsGoal = info.floorsClimbedGoal != null ? info.floorsClimbedGoal.toFloat() : 10;

            var filledFloors   = floors * totalDegrees / floorsGoal;
            if (filledFloors > totalDegrees) { filledFloors = totalDegrees; }

            var endAngleFloors = (75.0f + filledFloors).toNumber();

            // Arco ciano scale
            if (filledFloors > 0.0f) {
                dc.setColor(coloreGoal, Graphics.COLOR_TRANSPARENT);
                dc.setPenWidth(4);
                dc.drawArc(202, 62, 18, Graphics.ARC_COUNTER_CLOCKWISE, 75, endAngleFloors);
            }

            // Goal scale raggiunto → palla al centro + GOAL!
            if (floors >= floorsGoal) {
                if (_palla != null) {
                    dc.drawBitmap(202 - (_palla.getWidth()  / 2),
                                   62 - (_palla.getHeight() / 2), _palla);
                }
                
            }
            dc.setColor(0x00FFFF, Graphics.COLOR_TRANSPARENT);
            dc.drawText(204, 95, Graphics.FONT_XTINY, floors.toNumber().toString(),
                            Graphics.TEXT_JUSTIFY_CENTER|Graphics.TEXT_JUSTIFY_VCENTER);
    
    
            //if (_corsa != null) {
            //dc.drawBitmap(60 - (_corsa.getWidth() / 2), 194 - (_corsa.getHeight() / 2), _corsa);
                        //    }

            // Distanza
            var distance      = info.distance      != null ? info.distance      : 0;
            var distKm        = (distance.toFloat() / 100000.0f).toNumber(); // intero km

            // Calorie
            var calories      = info.calories      != null ? info.calories      : 0;
            

            if (_strada != null) {
            dc.drawBitmap(115 - (_strada.getWidth() / 2), 206 - (_strada.getHeight() / 2), _strada);
                }

            dc.setColor(coloreStatistiche, Graphics.COLOR_TRANSPARENT);    
            dc.drawText(135, 206, Graphics.FONT_XTINY, distKm+" km",
                            Graphics.TEXT_JUSTIFY_LEFT|Graphics.TEXT_JUSTIFY_VCENTER);                
    
            if (_calorie != null) {
            dc.drawBitmap(115 - (_calorie.getWidth() / 2), 228 - (_calorie.getHeight() / 2), _calorie);
                }
            dc.setColor(coloreStatistiche, Graphics.COLOR_TRANSPARENT);    
            dc.drawText(135, 228, Graphics.FONT_XTINY, calories+" c.",
                            Graphics.TEXT_JUSTIFY_LEFT|Graphics.TEXT_JUSTIFY_VCENTER); 
    
                // Recupera batteria
            var stats   = System.getSystemStats();
            var battery = stats.battery.toNumber(); // 0-100

            // Disegna batteria centrata in alto
            drawBattery(dc, 130,20, battery);

//calendario
        var now = Time.now();
        var infoCal = Gregorian.info(now, Time.FORMAT_SHORT);

            var italianDays = ["DO", "LU", "MA", "ME", "GI", "VE", "SA"] as Array<String>;
            var italianMonths = ["GEN", "FEB", "MAR", "APR", "MAG", "GIU", "LUG", "AGO", "SET", "OTT", "NOV", "DIC"] as Array<String>;

            var dowIndex = (infoCal.day_of_week as Number) - 1;
            if (dowIndex < 0 || dowIndex > 6) { dowIndex = 0; }

            var monIndex = (infoCal.month as Number) - 1;
            if (monIndex < 0 || monIndex > 11) { monIndex = 0; }

            var dayOfWeek = italianDays[dowIndex];
            var dayOfMonth = infoCal.day.format("%02d");
            var month = italianMonths[monIndex];
            var dateString = dayOfWeek + " " + dayOfMonth ;

                    if (_calendario != null) {
                        var icalX = 30 ;
                        var icalY = 165 - (_calendario.getHeight()/2);
                        dc.drawBitmap(icalX, icalY, _calendario);
                    }

                    dc.setColor(coloreStatistiche, Graphics.COLOR_TRANSPARENT);
                    dc.drawText(
                        30 + _calendario.getWidth()+5,
                        165,
                        Graphics.FONT_XTINY,
                        month,
                        Graphics.TEXT_JUSTIFY_LEFT | Graphics.TEXT_JUSTIFY_VCENTER
                    );
                    dc.drawText(
                        30,
                        180,
                        Graphics.FONT_XTINY,
                        dateString,
                        Graphics.TEXT_JUSTIFY_LEFT | Graphics.TEXT_JUSTIFY_VCENTER
                    );

        // ── BLUETOOTH ────────────────────────────────────────
        var phoneConnected = System.getDeviceSettings().phoneConnected;
        if (phoneConnected) {
            if (_btOn != null)  { dc.drawBitmap(210 - (_btOn.getWidth()  / 2), 162, _btOn);  }
        } else {
            if (_btOff != null) { dc.drawBitmap(210 - (_btOff.getWidth() / 2), 162, _btOff); }
        }                    
                
    }

    function onHide() as Void {
    }

    function onExitSleep() as Void {
    }

    function onEnterSleep() as Void {
    }

    function drawBattery(dc as Dc, x as Number, y as Number, battery as Number) as Void {
    var w      = 36;
    var h      = 16;
    var tipW   = 4;
    var tipH   = 8;
    var border = 2;

    // Converti coordinate centro → angolo in alto a sinistra
    var bx = x - w / 2;
    var by = y - h / 2;

    // Colore in base alla carica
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

    // Riempimento
    var fillW = ((w - border * 2) * battery / 100).toNumber();
    if (fillW > 0) {
        dc.setColor(colore, Graphics.COLOR_TRANSPARENT);
        dc.fillRectangle(bx + border, by + border, fillW, h - border * 2);
    }

    // Testo centrato
    dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_TRANSPARENT);
    dc.drawText(
        bx + w / 2,
        by + h / 2-2,
        Graphics.FONT_XTINY,
        battery.toString() + "%",
        Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER
    );

    dc.setPenWidth(1);
}

}