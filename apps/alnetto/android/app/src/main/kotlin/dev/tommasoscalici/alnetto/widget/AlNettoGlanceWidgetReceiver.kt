package dev.tommasoscalici.alnetto.widget

import android.content.Context
import es.antonborri.home_widget.HomeWidgetGlanceWidgetReceiver

class AlNettoGlanceWidgetReceiver : HomeWidgetGlanceWidgetReceiver<AlNettoGlanceWidget>() {
    override val glanceAppWidget: AlNettoGlanceWidget = AlNettoGlanceWidget()

    override fun onDeleted(context: Context, appWidgetIds: IntArray) {
        super.onDeleted(context, appWidgetIds)
        AlNettoWidgetPreferences.clearModes(context, appWidgetIds)
    }
}
