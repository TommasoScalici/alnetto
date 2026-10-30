package dev.tommasoscalici.alnetto.widget

import es.antonborri.home_widget.HomeWidgetGlanceWidgetReceiver

class AlNettoGlanceWidgetReceiver : HomeWidgetGlanceWidgetReceiver<AlNettoGlanceWidget>() {
    override val glanceAppWidget: AlNettoGlanceWidget = AlNettoGlanceWidget()
}
