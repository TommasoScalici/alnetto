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
import androidx.glance.appwidget.LinearProgressIndicator
import androidx.glance.appwidget.SizeMode
import androidx.glance.appwidget.cornerRadius
import androidx.glance.appwidget.provideContent
import androidx.glance.background
import androidx.glance.currentState
import androidx.glance.layout.Alignment
import androidx.glance.layout.Box
import androidx.glance.layout.Column
import androidx.glance.layout.Row
import androidx.glance.layout.Spacer
import androidx.glance.layout.fillMaxHeight
import androidx.glance.layout.fillMaxSize
import androidx.glance.layout.fillMaxWidth
import androidx.glance.layout.height
import androidx.glance.layout.padding
import androidx.glance.layout.size
import androidx.glance.layout.width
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

private fun getSpentRatio(prefs: SharedPreferences): Float {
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

@Composable
private fun CompactWidgetContent(context: Context, prefs: SharedPreferences) {
    val remainingAmount = prefs.getString("remaining_amount", "0,00 €") ?: "0,00 €"
    val remainingLabel = prefs.getString("remaining_label", "Al Netto") ?: "Al Netto"
    val budgetStatus = prefs.getString("budget_status", "no_budget") ?: "no_budget"
    val budgetStatusLabel = prefs.getString("budget_status_label", "") ?: ""
    val totalExpenses = prefs.getString("total_expenses", "0,00 €") ?: "0,00 €"

    val statusDotColor = when (budgetStatus) {
        "under_budget" -> Color(0xFF2E7D32)
        "near_limit" -> Color(0xFFE65100)
        "over_budget" -> Color(0xFFC62828)
        else -> Color(0xFF757575)
    }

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
            // Header: Title and quick add button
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

            Row(
                verticalAlignment = Alignment.Vertical.CenterVertically
            ) {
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

@Composable
private fun WideWidgetContent(context: Context, prefs: SharedPreferences) {
    val hasBudget = prefs.getBoolean("has_budget", false)
    val remainingAmount = prefs.getString("remaining_amount", "0,00 €") ?: "0,00 €"
    val remainingLabel = prefs.getString("remaining_label", "Al Netto") ?: "Al Netto"
    val budgetStatus = prefs.getString("budget_status", "no_budget") ?: "no_budget"
    val budgetStatusLabel = prefs.getString("budget_status_label", "") ?: ""
    val totalExpenses = prefs.getString("total_expenses", "0,00 €") ?: "0,00 €"
    val budgetLimit = prefs.getString("budget_limit", "—") ?: "—"
    val spentRatio = getSpentRatio(prefs)
    val spentPercentage = prefs.getInt("spent_percentage", 0)

    val hasNextExpense = prefs.getBoolean("has_next_expense", false)
    val nextExpenseTitle = prefs.getString("next_expense_title", null)
    val nextExpenseAmount = prefs.getString("next_expense_amount", null)
    val nextExpenseDueDate = prefs.getString("next_expense_due_date", null)
    val nextExpenseId = prefs.getString("next_expense_id", null)

    val statusDotColor = when (budgetStatus) {
        "under_budget" -> Color(0xFF2E7D32)
        "near_limit" -> Color(0xFFE65100)
        "over_budget" -> Color(0xFFC62828)
        else -> Color(0xFF757575)
    }

    Box(
        modifier = GlanceModifier
            .fillMaxSize()
            .cornerRadius(24.dp)
            .background(GlanceTheme.colors.surface)
            .padding(14.dp)
    ) {
        Row(
            modifier = GlanceModifier.fillMaxSize(),
            verticalAlignment = Alignment.Vertical.CenterVertically
        ) {
            // Left Column (Balance & Budget Progress)
            Column(
                modifier = GlanceModifier
                    .defaultWeight()
                    .fillMaxHeight()
                    .clickable(actionStartActivity<MainActivity>(context, Uri.parse("alnetto://dashboard"))),
                verticalAlignment = Alignment.Vertical.Top
            ) {
                Text(
                    text = "AlNetto",
                    style = TextStyle(
                        color = GlanceTheme.colors.primary,
                        fontSize = 13.sp,
                        fontWeight = FontWeight.Bold
                    )
                )

                Spacer(modifier = GlanceModifier.defaultWeight())

                Column {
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
                            fontSize = 22.sp,
                            fontWeight = FontWeight.Bold
                        ),
                        maxLines = 1
                    )
                }

                Spacer(modifier = GlanceModifier.defaultWeight())

                if (hasBudget) {
                    Column(modifier = GlanceModifier.fillMaxWidth()) {
                        LinearProgressIndicator(
                            progress = spentRatio,
                            modifier = GlanceModifier.fillMaxWidth().height(6.dp).cornerRadius(3.dp)
                        )
                        Spacer(modifier = GlanceModifier.height(3.dp))
                        Text(
                            text = "$totalExpenses / $budgetLimit ($spentPercentage%)",
                            style = TextStyle(
                                color = GlanceTheme.colors.onSurfaceVariant,
                                fontSize = 10.sp
                            ),
                            maxLines = 1
                        )
                    }
                } else {
                    Text(
                        text = "Spese: $totalExpenses",
                        style = TextStyle(
                            color = GlanceTheme.colors.onSurfaceVariant,
                            fontSize = 11.sp
                        ),
                        maxLines = 1
                    )
                }
            }

            Spacer(modifier = GlanceModifier.width(12.dp))

            // Right Column (Status & Upcoming & Add Button)
            Column(
                modifier = GlanceModifier
                    .defaultWeight()
                    .fillMaxHeight(),
                verticalAlignment = Alignment.Vertical.Top
            ) {
                // Top row: Status pill + Add Button
                Row(
                    modifier = GlanceModifier.fillMaxWidth(),
                    verticalAlignment = Alignment.Vertical.CenterVertically,
                    horizontalAlignment = Alignment.Horizontal.End
                ) {
                    if (budgetStatusLabel.isNotEmpty()) {
                        Row(
                            modifier = GlanceModifier
                                .cornerRadius(12.dp)
                                .background(GlanceTheme.colors.surfaceVariant)
                                .padding(horizontal = 8.dp, vertical = 4.dp),
                            verticalAlignment = Alignment.Vertical.CenterVertically
                        ) {
                            Box(
                                modifier = GlanceModifier
                                    .size(6.dp)
                                    .cornerRadius(3.dp)
                                    .background(statusDotColor)
                            ) {}
                            Spacer(modifier = GlanceModifier.width(4.dp))
                            Text(
                                text = budgetStatusLabel,
                                style = TextStyle(
                                    color = GlanceTheme.colors.onSurfaceVariant,
                                    fontSize = 10.sp,
                                    fontWeight = FontWeight.Medium
                                ),
                                maxLines = 1
                            )
                        }
                    }

                    Spacer(modifier = GlanceModifier.width(8.dp))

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

                Spacer(modifier = GlanceModifier.defaultWeight())

                // Bottom: Upcoming expense tile or placeholder
                if (hasNextExpense && nextExpenseTitle != null && nextExpenseAmount != null) {
                    val targetUri = if (nextExpenseId != null) "alnetto://expenses/$nextExpenseId" else "alnetto://dashboard"
                    Column(
                        modifier = GlanceModifier
                            .fillMaxWidth()
                            .cornerRadius(12.dp)
                            .background(GlanceTheme.colors.surfaceVariant)
                            .padding(8.dp)
                            .clickable(actionStartActivity<MainActivity>(context, Uri.parse(targetUri)))
                    ) {
                        Text(
                            text = "PROSSIMA SCADENZA",
                            style = TextStyle(
                                color = GlanceTheme.colors.onSurfaceVariant,
                                fontSize = 9.sp,
                                fontWeight = FontWeight.Medium
                            )
                        )
                        Spacer(modifier = GlanceModifier.height(2.dp))
                        Row(
                            modifier = GlanceModifier.fillMaxWidth(),
                            verticalAlignment = Alignment.Vertical.CenterVertically
                        ) {
                            Text(
                                text = nextExpenseTitle,
                                style = TextStyle(
                                    color = GlanceTheme.colors.onSurface,
                                    fontSize = 12.sp,
                                    fontWeight = FontWeight.Bold
                                ),
                                modifier = GlanceModifier.defaultWeight(),
                                maxLines = 1
                            )
                            Text(
                                text = nextExpenseAmount,
                                style = TextStyle(
                                    color = GlanceTheme.colors.primary,
                                    fontSize = 12.sp,
                                    fontWeight = FontWeight.Bold
                                )
                            )
                        }
                        if (nextExpenseDueDate != null && nextExpenseDueDate.isNotEmpty()) {
                            Text(
                                text = nextExpenseDueDate,
                                style = TextStyle(
                                    color = GlanceTheme.colors.onSurfaceVariant,
                                    fontSize = 10.sp
                                )
                            )
                        }
                    }
                } else {
                    Box(
                        modifier = GlanceModifier
                            .fillMaxWidth()
                            .cornerRadius(12.dp)
                            .background(GlanceTheme.colors.surfaceVariant)
                            .padding(8.dp)
                            .clickable(actionStartActivity<MainActivity>(context, Uri.parse("alnetto://dashboard"))),
                        contentAlignment = Alignment.Center
                    ) {
                        Text(
                            text = "Nessuna spesa imminente",
                            style = TextStyle(
                                color = GlanceTheme.colors.onSurfaceVariant,
                                fontSize = 11.sp
                            )
                        )
                    }
                }
            }
        }
    }
}
