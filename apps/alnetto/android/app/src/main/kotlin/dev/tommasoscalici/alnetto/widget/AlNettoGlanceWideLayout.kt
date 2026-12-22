package dev.tommasoscalici.alnetto.widget

import android.content.Context
import androidx.compose.runtime.Composable
import androidx.glance.GlanceModifier
import androidx.glance.GlanceTheme
import androidx.glance.action.clickable
import androidx.glance.appwidget.LinearProgressIndicator
import androidx.glance.appwidget.cornerRadius
import androidx.glance.background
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
import androidx.glance.layout.width
import androidx.glance.text.FontWeight
import androidx.glance.text.Text
import androidx.glance.text.TextStyle
import dev.tommasoscalici.alnetto.MainActivity
import es.antonborri.home_widget.actionStartActivity

@Composable
internal fun WideWidgetContent(
    context: Context,
    presentation: AlNettoWidgetPresentation,
) {
    Box(
        modifier = GlanceModifier
            .fillMaxSize()
            .cornerRadius(AlNettoWidgetTokens.RadiusWideCard)
            .background(GlanceTheme.colors.surface)
            .padding(AlNettoWidgetTokens.WideCardPadding),
    ) {
        Row(
            modifier = GlanceModifier.fillMaxSize(),
            verticalAlignment = Alignment.Vertical.CenterVertically,
        ) {
            Column(
                modifier = GlanceModifier
                    .defaultWeight()
                    .fillMaxHeight()
                    .clickable(actionStartActivity<MainActivity>(context, AlNettoWidgetTokens.DeepLinks.Dashboard)),
                verticalAlignment = Alignment.Vertical.Top,
            ) {
                Row(verticalAlignment = Alignment.Vertical.CenterVertically) {
                    Text(
                        text = presentation.appName,
                        style = TextStyle(
                            color = GlanceTheme.colors.primary,
                            fontSize = AlNettoWidgetTokens.TextBrand,
                            fontWeight = FontWeight.Bold,
                        ),
                    )
                    Spacer(modifier = GlanceModifier.width(AlNettoWidgetTokens.StatusDotWide))
                    Box(
                        modifier = GlanceModifier
                            .cornerRadius(AlNettoWidgetTokens.RadiusModePill)
                            .background(GlanceTheme.colors.secondaryContainer)
                            .padding(
                                horizontal = AlNettoWidgetTokens.PillPaddingHorizontal,
                                vertical = AlNettoWidgetTokens.PillPaddingVertical,
                            ),
                    ) {
                        Text(
                            text = presentation.modeLabel,
                            style = TextStyle(
                                color = GlanceTheme.colors.onSecondaryContainer,
                                fontSize = AlNettoWidgetTokens.TextCaptionSm,
                                fontWeight = FontWeight.Medium,
                            ),
                            maxLines = 1,
                        )
                    }
                }

                Spacer(modifier = GlanceModifier.defaultWeight())

                Column {
                    Text(
                        text = presentation.remainingLabel,
                        style = TextStyle(
                            color = GlanceTheme.colors.onSurfaceVariant,
                            fontSize = AlNettoWidgetTokens.TextBodySm,
                            fontWeight = FontWeight.Medium,
                        ),
                    )
                    Text(
                        text = presentation.remainingAmount,
                        style = TextStyle(
                            color = GlanceTheme.colors.onSurface,
                            fontSize = AlNettoWidgetTokens.TextAmountWide,
                            fontWeight = FontWeight.Bold,
                        ),
                        maxLines = 1,
                    )
                }

                Spacer(modifier = GlanceModifier.defaultWeight())

                if (presentation.hasBudget) {
                    Column(modifier = GlanceModifier.fillMaxWidth()) {
                        LinearProgressIndicator(
                            progress = presentation.remainingGaugeRatio,
                            modifier = GlanceModifier
                                .fillMaxWidth()
                                .height(AlNettoWidgetTokens.ProgressHeight)
                                .cornerRadius(AlNettoWidgetTokens.RadiusProgress),
                            color = AlNettoWidgetTokens.statusColorProvider(presentation.budgetStatus),
                            backgroundColor = GlanceTheme.colors.surfaceVariant,
                        )
                        Spacer(modifier = GlanceModifier.height(AlNettoWidgetTokens.RadiusProgress))
                        Text(
                            text = "${presentation.totalExpenses} / ${presentation.budgetLimit} (${presentation.spentPercentage}%)",
                            style = TextStyle(
                                color = GlanceTheme.colors.onSurfaceVariant,
                                fontSize = AlNettoWidgetTokens.TextCaption,
                            ),
                            maxLines = 1,
                        )
                    }
                } else {
                    Text(
                        text = presentation.expensesSummary,
                        style = TextStyle(
                            color = GlanceTheme.colors.onSurfaceVariant,
                            fontSize = AlNettoWidgetTokens.TextBodySm,
                        ),
                        maxLines = 1,
                    )
                }
            }

            Spacer(modifier = GlanceModifier.width(AlNettoWidgetTokens.SpaceMd))

            Column(
                modifier = GlanceModifier
                    .defaultWeight()
                    .fillMaxHeight(),
                verticalAlignment = Alignment.Vertical.Top,
            ) {
                Row(
                    modifier = GlanceModifier.fillMaxWidth(),
                    verticalAlignment = Alignment.Vertical.CenterVertically,
                    horizontalAlignment = Alignment.Horizontal.End,
                ) {
                    if (presentation.budgetStatusLabel.isNotEmpty()) {
                        Box(
                            modifier = GlanceModifier.defaultWeight(),
                            contentAlignment = Alignment.CenterEnd,
                        ) {
                            Row(
                                modifier = GlanceModifier
                                    .cornerRadius(AlNettoWidgetTokens.RadiusMd)
                                    .background(GlanceTheme.colors.surfaceVariant)
                                    .padding(
                                        horizontal = AlNettoWidgetTokens.StatusPillPaddingHorizontal,
                                        vertical = AlNettoWidgetTokens.StatusPillPaddingVertical,
                                    ),
                                verticalAlignment = Alignment.Vertical.CenterVertically,
                            ) {
                                WidgetStatusDot(
                                    budgetStatus = presentation.budgetStatus,
                                    size = AlNettoWidgetTokens.StatusDotWide,
                                    radius = AlNettoWidgetTokens.RadiusDotWide,
                                )
                                Spacer(modifier = GlanceModifier.width(AlNettoWidgetTokens.SpaceXs))
                                Text(
                                    text = presentation.budgetStatusLabel,
                                    style = TextStyle(
                                        color = GlanceTheme.colors.onSurfaceVariant,
                                        fontSize = AlNettoWidgetTokens.TextCaption,
                                        fontWeight = FontWeight.Medium,
                                    ),
                                    maxLines = 1,
                                )
                            }
                        }
                    }

                    Spacer(modifier = GlanceModifier.width(AlNettoWidgetTokens.SpaceSm))
                    WidgetQuickAddButton(context, presentation.addExpenseLabel)
                }

                Spacer(modifier = GlanceModifier.defaultWeight())

                val nextExpense = presentation.nextExpense
                if (nextExpense != null) {
                    val targetUri = if (nextExpense.id != null) {
                        AlNettoWidgetTokens.DeepLinks.expenseDetail(nextExpense.id)
                    } else {
                        AlNettoWidgetTokens.DeepLinks.Dashboard
                    }
                    Column(
                        modifier = GlanceModifier
                            .fillMaxWidth()
                            .cornerRadius(AlNettoWidgetTokens.RadiusMd)
                            .background(GlanceTheme.colors.surfaceVariant)
                            .padding(AlNettoWidgetTokens.SpaceSm)
                            .clickable(actionStartActivity<MainActivity>(context, targetUri)),
                    ) {
                        Text(
                            text = presentation.nextDueLabel,
                            style = TextStyle(
                                color = GlanceTheme.colors.onSurfaceVariant,
                                fontSize = AlNettoWidgetTokens.TextCaptionSm,
                                fontWeight = FontWeight.Medium,
                            ),
                        )
                        Spacer(modifier = GlanceModifier.height(AlNettoWidgetTokens.SpaceXxs))
                        Row(
                            modifier = GlanceModifier.fillMaxWidth(),
                            verticalAlignment = Alignment.Vertical.CenterVertically,
                        ) {
                            Text(
                                text = nextExpense.title,
                                style = TextStyle(
                                    color = GlanceTheme.colors.onSurface,
                                    fontSize = AlNettoWidgetTokens.TextBody,
                                    fontWeight = FontWeight.Bold,
                                ),
                                modifier = GlanceModifier.defaultWeight(),
                                maxLines = 1,
                            )
                            Text(
                                text = nextExpense.amount,
                                style = TextStyle(
                                    color = GlanceTheme.colors.primary,
                                    fontSize = AlNettoWidgetTokens.TextBody,
                                    fontWeight = FontWeight.Bold,
                                ),
                            )
                        }
                        if (!nextExpense.dueDate.isNullOrEmpty()) {
                            Text(
                                text = nextExpense.dueDate,
                                style = TextStyle(
                                    color = GlanceTheme.colors.onSurfaceVariant,
                                    fontSize = AlNettoWidgetTokens.TextCaption,
                                ),
                            )
                        }
                    }
                } else {
                    Box(
                        modifier = GlanceModifier
                            .fillMaxWidth()
                            .cornerRadius(AlNettoWidgetTokens.RadiusMd)
                            .background(GlanceTheme.colors.surfaceVariant)
                            .padding(AlNettoWidgetTokens.SpaceSm)
                            .clickable(actionStartActivity<MainActivity>(context, AlNettoWidgetTokens.DeepLinks.Dashboard)),
                        contentAlignment = Alignment.Center,
                    ) {
                        Text(
                            text = presentation.noUpcomingExpenseLabel,
                            style = TextStyle(
                                color = GlanceTheme.colors.onSurfaceVariant,
                                fontSize = AlNettoWidgetTokens.TextBodySm,
                            ),
                        )
                    }
                }
            }
        }
    }
}
