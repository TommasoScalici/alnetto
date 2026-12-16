package dev.tommasoscalici.alnetto.widget

import android.appwidget.AppWidgetManager
import android.content.Context
import androidx.compose.runtime.Composable
import androidx.compose.ui.unit.Dp
import androidx.glance.GlanceId
import androidx.glance.GlanceModifier
import androidx.glance.GlanceTheme
import androidx.glance.LocalSize
import androidx.glance.action.clickable
import androidx.glance.appwidget.GlanceAppWidget
import androidx.glance.appwidget.GlanceAppWidgetManager
import androidx.glance.appwidget.SizeMode
import androidx.glance.appwidget.cornerRadius
import androidx.glance.appwidget.provideContent
import androidx.glance.background
import androidx.glance.currentState
import androidx.glance.layout.Alignment
import androidx.glance.layout.Box
import androidx.glance.layout.size
import androidx.glance.semantics.contentDescription
import androidx.glance.semantics.semantics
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
            AlNettoWidgetTokens.CompactWidgetSize,
            AlNettoWidgetTokens.WideWidgetSize,
        ),
    )

    override suspend fun provideGlance(context: Context, id: GlanceId) {
        val appWidgetId = runCatching {
            GlanceAppWidgetManager(context).getAppWidgetId(id)
        }.getOrDefault(AppWidgetManager.INVALID_APPWIDGET_ID)

        provideContent {
            val state = currentState<HomeWidgetGlanceState>()
            val prefs = state.preferences
            val size = LocalSize.current
            val mode = AlNettoWidgetPreferences.readMode(prefs, appWidgetId)
            val presentation = AlNettoWidgetPresentationMapper.fromPreferences(context, prefs, mode)

            GlanceTheme {
                if (size.width >= AlNettoWidgetTokens.WideBreakpoint) {
                    WideWidgetContent(context, presentation)
                } else {
                    CompactWidgetContent(context, presentation)
                }
            }
        }
    }
}

@Composable
internal fun WidgetStatusDot(budgetStatus: String, size: Dp, radius: Dp) {
    Box(
        modifier = GlanceModifier
            .size(size)
            .cornerRadius(radius)
            .background(AlNettoWidgetTokens.statusDotColorProvider(budgetStatus)),
    ) {}
}

@Composable
internal fun WidgetQuickAddButton(context: Context, contentDescription: String) {
    Box(
        modifier = GlanceModifier
            .size(AlNettoWidgetTokens.QuickAddTouchTarget)
            .semantics { this.contentDescription = contentDescription }
            .clickable(actionStartActivity<MainActivity>(context, AlNettoWidgetTokens.DeepLinks.NewExpense)),
        contentAlignment = Alignment.Center,
    ) {
        Box(
            modifier = GlanceModifier
                .size(AlNettoWidgetTokens.QuickAddVisualSize)
                .cornerRadius(AlNettoWidgetTokens.RadiusQuickAdd)
                .background(GlanceTheme.colors.primaryContainer),
            contentAlignment = Alignment.Center,
        ) {
            Text(
                text = "+",
                style = TextStyle(
                    color = GlanceTheme.colors.onPrimaryContainer,
                    fontSize = AlNettoWidgetTokens.TextQuickAdd,
                    fontWeight = FontWeight.Bold,
                ),
            )
        }
    }
}
