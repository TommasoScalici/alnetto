package dev.tommasoscalici.alnetto.widget

import android.content.Context
import androidx.compose.runtime.Composable
import androidx.glance.GlanceModifier
import androidx.glance.GlanceTheme
import androidx.glance.action.clickable
import androidx.glance.appwidget.cornerRadius
import androidx.glance.background
import androidx.glance.layout.Alignment
import androidx.glance.layout.Box
import androidx.glance.layout.Column
import androidx.glance.layout.Row
import androidx.glance.layout.Spacer
import androidx.glance.layout.fillMaxSize
import androidx.glance.layout.fillMaxWidth
import androidx.glance.layout.height
import androidx.glance.layout.padding
import androidx.glance.layout.width
import androidx.glance.text.FontWeight
import androidx.glance.text.Text
import androidx.glance.text.TextStyle
import dev.tommasoscalici.alnetto.MainActivity
import es.antonborri.home_widget.actionStartActivity

@Composable
internal fun CompactWidgetContent(
    context: Context,
    presentation: AlNettoWidgetPresentation,
) {
    Box(
        modifier = GlanceModifier
            .fillMaxSize()
            .cornerRadius(AlNettoWidgetTokens.RadiusCompactCard)
            .background(GlanceTheme.colors.surface)
            .padding(AlNettoWidgetTokens.SpaceMd)
            .clickable(actionStartActivity<MainActivity>(context, AlNettoWidgetTokens.DeepLinks.Dashboard)),
    ) {
        Column(
            modifier = GlanceModifier.fillMaxSize(),
            verticalAlignment = Alignment.Vertical.Top,
        ) {
            Row(
                modifier = GlanceModifier.fillMaxWidth(),
                verticalAlignment = Alignment.Vertical.CenterVertically,
            ) {
                Text(
                    text = presentation.appName,
                    style = TextStyle(
                        color = GlanceTheme.colors.primary,
                        fontSize = AlNettoWidgetTokens.TextBrand,
                        fontWeight = FontWeight.Bold,
                    ),
                    modifier = GlanceModifier.defaultWeight(),
                )
                WidgetQuickAddButton(context, presentation.addExpenseLabel)
            }

            Spacer(modifier = GlanceModifier.defaultWeight())

            Text(
                text = presentation.compactHeaderLabel,
                style = TextStyle(
                    color = GlanceTheme.colors.onSurfaceVariant,
                    fontSize = AlNettoWidgetTokens.TextCaption,
                    fontWeight = FontWeight.Medium,
                ),
                maxLines = 1,
            )

            Text(
                text = presentation.remainingAmount,
                style = TextStyle(
                    color = GlanceTheme.colors.onSurface,
                    fontSize = AlNettoWidgetTokens.TextAmountCompact,
                    fontWeight = FontWeight.Bold,
                ),
                maxLines = 1,
            )

            Spacer(modifier = GlanceModifier.height(AlNettoWidgetTokens.SpaceXs))

            Row(verticalAlignment = Alignment.Vertical.CenterVertically) {
                WidgetStatusDot(
                    budgetStatus = presentation.budgetStatus,
                    size = AlNettoWidgetTokens.StatusDotCompact,
                    radius = AlNettoWidgetTokens.RadiusDotCompact,
                )
                Spacer(modifier = GlanceModifier.width(AlNettoWidgetTokens.StatusDotWide))
                Text(
                    text = presentation.budgetStatusLabel.ifEmpty { presentation.expensesSummary },
                    style = TextStyle(
                        color = GlanceTheme.colors.onSurfaceVariant,
                        fontSize = AlNettoWidgetTokens.TextBodySm,
                    ),
                    maxLines = 1,
                )
            }
        }
    }
}
