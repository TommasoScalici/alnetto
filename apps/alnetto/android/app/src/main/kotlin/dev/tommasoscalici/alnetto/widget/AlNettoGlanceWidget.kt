package dev.tommasoscalici.alnetto.widget

import android.content.Context
import android.content.SharedPreferences
import android.net.Uri
import androidx.compose.runtime.Composable
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.unit.DpSize
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import androidx.glance.GlanceId
import androidx.glance.GlanceModifier
import androidx.glance.GlanceTheme
import androidx.glance.LocalSize
import androidx.glance.action.clickable
import androidx.glance.appwidget.GlanceAppWidget
import androidx.glance.appwidget.SizeMode
import androidx.glance.appwidget.cornerRadius
import androidx.glance.appwidget.provideContent
import androidx.glance.background
import androidx.glance.currentState
import androidx.glance.layout.Alignment
import androidx.glance.layout.Box
import androidx.glance.layout.size
import androidx.glance.state.GlanceStateDefinition
import androidx.glance.text.FontWeight
import androidx.glance.text.Text
import androidx.glance.text.TextStyle
import dev.tommasoscalici.alnetto.MainActivity
import es.antonborri.home_widget.HomeWidgetGlanceState
import es.antonborri.home_widget.HomeWidgetGlanceStateDefinition
import es.antonborri.home_widget.actionStartActivity

class AlNettoGlanceWidget : GlanceAppWidget() {

    override val stateDefinition: GlanceStateDefinition<*> = HomeWidgetGlanceStateDefinition()

    override val sizeMode: SizeMode = SizeMode.Responsive(
        setOf(
            DpSize(120.dp, 100.dp), // Compact (2x2)
            DpSize(250.dp, 100.dp)  // Wide / Expanded (4x2)
        )
    )

    override suspend fun provideGlance(context: Context, id: GlanceId) {
        provideContent {
            val state = currentState<HomeWidgetGlanceState>()
            val prefs = state.preferences
            val size = LocalSize.current

            GlanceTheme {
                if (size.width >= 240.dp) {
                    WideWidgetContent(context, prefs)
                } else {
                    CompactWidgetContent(context, prefs)
                }
            }
        }
    }
}

internal fun getSpentRatio(prefs: SharedPreferences): Float {
    return if (prefs.contains("spent_ratio")) {
        if (prefs.getBoolean("home_widget.double.spent_ratio", false)) {
            java.lang.Double.longBitsToDouble(prefs.getLong("spent_ratio", 0L)).toFloat()
        } else {
            try {
                prefs.getFloat("spent_ratio", 0f)
            } catch (_: Exception) {
                0f
            }
        }
    } else {
        0f
    }.coerceIn(0f, 1f)
}

internal fun statusDotColorFor(budgetStatus: String): Color {
    return when (budgetStatus) {
        "under_budget" -> Color(0xFF2E7D32)
        "near_limit" -> Color(0xFFE65100)
        "over_budget" -> Color(0xFFC62828)
        else -> Color(0xFF757575)
    }
}

@Composable
internal fun WidgetQuickAddButton(context: Context) {
    Box(
        modifier = GlanceModifier
            .size(36.dp)
            .cornerRadius(18.dp)
            .background(GlanceTheme.colors.primaryContainer)
            .clickable(actionStartActivity<MainActivity>(context, Uri.parse("alnetto://expenses/new"))),
        contentAlignment = Alignment.Center
    ) {
        Text(
            text = "+",
            style = TextStyle(
                color = GlanceTheme.colors.onPrimaryContainer,
                fontSize = 20.sp,
                fontWeight = FontWeight.Bold
            )
        )
    }
}
