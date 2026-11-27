package dev.tommasoscalici.alnetto.widget

import android.content.Context
import android.content.SharedPreferences
import android.net.Uri
import androidx.compose.runtime.Composable
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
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
import androidx.glance.layout.size
import androidx.glance.layout.width
import androidx.glance.text.FontWeight
import androidx.glance.text.Text
import androidx.glance.text.TextStyle
import dev.tommasoscalici.alnetto.MainActivity
import es.antonborri.home_widget.actionStartActivity

@Composable
internal fun CompactWidgetContent(context: Context, prefs: SharedPreferences) {
    val remainingAmount = prefs.getString("remaining_amount", "0,00 €") ?: "0,00 €"
    val remainingLabel = prefs.getString("remaining_label", "Al Netto") ?: "Al Netto"
    val budgetStatus = prefs.getString("budget_status", "no_budget") ?: "no_budget"
    val budgetStatusLabel = prefs.getString("budget_status_label", "") ?: ""
    val totalExpenses = prefs.getString("total_expenses", "0,00 €") ?: "0,00 €"
    val statusDotColor = statusDotColorFor(budgetStatus)

    Box(
        modifier = GlanceModifier
            .fillMaxSize()
            .cornerRadius(20.dp)
            .background(GlanceTheme.colors.surface)
            .padding(12.dp)
            .clickable(actionStartActivity<MainActivity>(context, Uri.parse("alnetto://dashboard")))
    ) {
        Column(
            modifier = GlanceModifier.fillMaxSize(),
            verticalAlignment = Alignment.Vertical.Top
        ) {
            Row(
                modifier = GlanceModifier.fillMaxWidth(),
                verticalAlignment = Alignment.Vertical.CenterVertically
            ) {
                Text(
                    text = "AlNetto",
                    style = TextStyle(
                        color = GlanceTheme.colors.primary,
                        fontSize = 13.sp,
                        fontWeight = FontWeight.Bold
                    ),
                    modifier = GlanceModifier.defaultWeight()
                )
                WidgetQuickAddButton(context)
            }

            Spacer(modifier = GlanceModifier.defaultWeight())

            Text(
                text = remainingLabel.uppercase(),
                style = TextStyle(
                    color = GlanceTheme.colors.onSurfaceVariant,
                    fontSize = 11.sp,
                    fontWeight = FontWeight.Medium
                )
            )

            Text(
                text = remainingAmount,
                style = TextStyle(
                    color = GlanceTheme.colors.onSurface,
                    fontSize = 20.sp,
                    fontWeight = FontWeight.Bold
                ),
                maxLines = 1
            )

            Spacer(modifier = GlanceModifier.height(4.dp))

            Row(verticalAlignment = Alignment.Vertical.CenterVertically) {
                Box(
                    modifier = GlanceModifier
                        .size(8.dp)
                        .cornerRadius(4.dp)
                        .background(statusDotColor)
                ) {}
                Spacer(modifier = GlanceModifier.width(6.dp))
                Text(
                    text = if (budgetStatusLabel.isNotEmpty()) budgetStatusLabel else "Spese: $totalExpenses",
                    style = TextStyle(
                        color = GlanceTheme.colors.onSurfaceVariant,
                        fontSize = 11.sp
                    ),
                    maxLines = 1
                )
            }
        }
    }
}
