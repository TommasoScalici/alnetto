package dev.tommasoscalici.alnetto.widget

import android.appwidget.AppWidgetManager
import android.content.Context
import android.content.SharedPreferences
import dev.tommasoscalici.alnetto.R
import dev.tommasoscalici.alnetto.widget.AlNettoWidgetTokens.SnapshotKeys
import es.antonborri.home_widget.HomeWidgetPlugin
import java.util.Locale

internal enum class AlNettoWidgetMode(val storageValue: String) {
    ACCRUAL("accrual"),
    CASH_FLOW("cash_flow");

    companion object {
        fun fromStorage(raw: String?): AlNettoWidgetMode =
            entries.firstOrNull { it.storageValue == raw } ?: ACCRUAL
    }
}

internal data class NextExpensePresentation(
    val title: String,
    val amount: String,
    val dueDate: String?,
    val id: String?,
)

internal data class AlNettoWidgetPresentation(
    val appName: String,
    val hasBudget: Boolean,
    val mode: AlNettoWidgetMode,
    val modeLabel: String,
    val remainingLabel: String,
    val compactHeaderLabel: String,
    val remainingAmount: String,
    val totalExpenses: String,
    val expensesSummary: String,
    val budgetLimit: String,
    val remainingGaugeRatio: Float,
    val spentPercentage: Int,
    val budgetStatus: String,
    val budgetStatusLabel: String,
    val nextDueLabel: String,
    val noUpcomingExpenseLabel: String,
    val addExpenseLabel: String,
    val nextExpense: NextExpensePresentation?,
)

internal object AlNettoWidgetPreferences {
    fun modePreferenceKey(appWidgetId: Int): String = "widget_mode_$appWidgetId"

    fun readMode(prefs: SharedPreferences, appWidgetId: Int): AlNettoWidgetMode {
        if (appWidgetId == AppWidgetManager.INVALID_APPWIDGET_ID) {
            return AlNettoWidgetMode.ACCRUAL
        }
        return AlNettoWidgetMode.fromStorage(prefs.getString(modePreferenceKey(appWidgetId), null))
    }

    fun saveMode(context: Context, appWidgetId: Int, mode: AlNettoWidgetMode) {
        if (appWidgetId == AppWidgetManager.INVALID_APPWIDGET_ID) return
        HomeWidgetPlugin.getData(context)
            .edit()
            .putString(modePreferenceKey(appWidgetId), mode.storageValue)
            .commit()
    }

    fun clearModes(context: Context, appWidgetIds: IntArray) {
        if (appWidgetIds.isEmpty()) return
        val editor = HomeWidgetPlugin.getData(context).edit()
        for (appWidgetId in appWidgetIds) {
            editor.remove(modePreferenceKey(appWidgetId))
        }
        editor.apply()
    }

    fun readSpentRatio(prefs: SharedPreferences, key: String): Float {
        return if (prefs.contains(key)) {
            if (prefs.getBoolean("${SnapshotKeys.DOUBLE_PREFIX}$key", false)) {
                java.lang.Double.longBitsToDouble(prefs.getLong(key, 0L)).toFloat()
            } else {
                try {
                    prefs.getFloat(key, 0f)
                } catch (_: Exception) {
                    0f
                }
            }
        } else {
            0f
        }.coerceIn(0f, 1f)
    }
}

internal object AlNettoWidgetPresentationMapper {
    fun fromPreferences(
        context: Context,
        prefs: SharedPreferences,
        mode: AlNettoWidgetMode,
    ): AlNettoWidgetPresentation {
        val appName = context.getString(R.string.widget_name)
        val hasBudget = prefs.getBoolean(SnapshotKeys.HAS_BUDGET, false)
        val zeroFallback = context.getString(R.string.widget_zero_amount)
        val remainingLabel = prefs.getStringOrFallback(
            SnapshotKeys.REMAINING_LABEL,
            context.getString(R.string.widget_remaining_label),
        )
        val expensesPrefix = prefs.getStringOrFallback(
            SnapshotKeys.EXPENSES_PREFIX,
            context.getString(R.string.widget_expenses_prefix),
        )
        val rawNextDue = prefs.getStringOrFallback(
            SnapshotKeys.NEXT_DUE_LABEL,
            context.getString(R.string.widget_next_due_label),
        )
        val noUpcomingLabel = prefs.getStringOrFallback(
            SnapshotKeys.NO_UPCOMING_EXPENSE_LABEL,
            context.getString(R.string.widget_no_upcoming_expense),
        )
        val addExpenseLabel = prefs.getStringOrFallback(
            SnapshotKeys.ADD_EXPENSE_LABEL,
            context.getString(R.string.widget_add_expense_label),
        )
        val budgetLimit = prefs.getStringOrFallback(SnapshotKeys.BUDGET_LIMIT, "—")

        val accrualRemaining = prefs.getStringOrFallback(SnapshotKeys.REMAINING_AMOUNT, zeroFallback)
        val accrualExpenses = prefs.getStringOrFallback(SnapshotKeys.TOTAL_EXPENSES, zeroFallback)
        val accrualStatus = prefs.getStringOrFallback(SnapshotKeys.BUDGET_STATUS, "no_budget")
        val accrualStatusLabel = prefs.getStringOrFallback(SnapshotKeys.BUDGET_STATUS_LABEL, "")
        val accrualRatio = AlNettoWidgetPreferences.readSpentRatio(prefs, SnapshotKeys.SPENT_RATIO)
        val accrualPercentage = prefs.getInt(SnapshotKeys.SPENT_PERCENTAGE, 0)

        val isCashFlow = mode == AlNettoWidgetMode.CASH_FLOW
        val remainingAmount = if (isCashFlow) {
            prefs.getStringOrFallback(SnapshotKeys.CASH_FLOW_REMAINING_AMOUNT, accrualRemaining)
        } else {
            accrualRemaining
        }
        val totalExpenses = if (isCashFlow) {
            prefs.getStringOrFallback(SnapshotKeys.CASH_FLOW_TOTAL_EXPENSES, accrualExpenses)
        } else {
            accrualExpenses
        }
        val budgetStatus = if (isCashFlow) {
            prefs.getStringOrFallback(SnapshotKeys.CASH_FLOW_BUDGET_STATUS, accrualStatus)
        } else {
            accrualStatus
        }
        val budgetStatusLabel = if (isCashFlow) {
            prefs.getStringOrFallback(SnapshotKeys.CASH_FLOW_BUDGET_STATUS_LABEL, accrualStatusLabel)
        } else {
            accrualStatusLabel
        }
        val spentRatio = if (isCashFlow && prefs.contains(SnapshotKeys.CASH_FLOW_SPENT_RATIO)) {
            AlNettoWidgetPreferences.readSpentRatio(prefs, SnapshotKeys.CASH_FLOW_SPENT_RATIO)
        } else {
            accrualRatio
        }
        val spentPercentage = if (isCashFlow && prefs.contains(SnapshotKeys.CASH_FLOW_SPENT_PERCENTAGE)) {
            prefs.getInt(SnapshotKeys.CASH_FLOW_SPENT_PERCENTAGE, accrualPercentage)
        } else {
            accrualPercentage
        }

        val modeLabel = if (isCashFlow) {
            prefs.getStringOrFallback(
                SnapshotKeys.MODE_CASH_FLOW_LABEL,
                context.getString(R.string.widget_mode_cash_flow_label),
            )
        } else {
            prefs.getStringOrFallback(
                SnapshotKeys.MODE_ACCRUAL_LABEL,
                context.getString(R.string.widget_mode_accrual_label),
            )
        }
        val modeShortLabel = if (isCashFlow) {
            prefs.getStringOrFallback(
                SnapshotKeys.MODE_CASH_FLOW_SHORT_LABEL,
                context.getString(R.string.widget_mode_cash_flow_short),
            )
        } else {
            prefs.getStringOrFallback(
                SnapshotKeys.MODE_ACCRUAL_SHORT_LABEL,
                context.getString(R.string.widget_mode_accrual_short),
            )
        }

        val hasNextExpense = prefs.getBoolean(SnapshotKeys.HAS_NEXT_EXPENSE, false)
        val nextTitle = prefs.getString(SnapshotKeys.NEXT_EXPENSE_TITLE, null)
        val nextAmount = prefs.getString(SnapshotKeys.NEXT_EXPENSE_AMOUNT, null)
        val nextExpense = if (hasNextExpense && nextTitle != null && nextAmount != null) {
            NextExpensePresentation(
                title = nextTitle,
                amount = nextAmount,
                dueDate = prefs.getString(SnapshotKeys.NEXT_EXPENSE_DUE_DATE, null),
                id = prefs.getString(SnapshotKeys.NEXT_EXPENSE_ID, null),
            )
        } else {
            null
        }

        val locale = Locale.ROOT
        val upperRemaining = remainingLabel.uppercase(locale)
        val upperShortMode = modeShortLabel.uppercase(locale)

        return AlNettoWidgetPresentation(
            appName = appName,
            hasBudget = hasBudget,
            mode = mode,
            modeLabel = modeLabel,
            remainingLabel = upperRemaining,
            compactHeaderLabel = "$upperRemaining · $upperShortMode",
            remainingAmount = remainingAmount,
            totalExpenses = totalExpenses,
            expensesSummary = "$expensesPrefix: $totalExpenses",
            budgetLimit = budgetLimit,
            remainingGaugeRatio = remainingGaugeRatio(spentRatio, budgetStatus),
            spentPercentage = spentPercentage,
            budgetStatus = budgetStatus,
            budgetStatusLabel = budgetStatusLabel,
            nextDueLabel = rawNextDue.uppercase(locale),
            noUpcomingExpenseLabel = noUpcomingLabel,
            addExpenseLabel = addExpenseLabel,
            nextExpense = nextExpense,
        )
    }

    internal fun remainingGaugeRatio(spentRatio: Float, budgetStatus: String): Float =
        when (budgetStatus) {
            "under_budget", "near_limit" -> (1f - spentRatio).coerceIn(0f, 1f)
            "over_budget" -> 1f
            else -> 0f
        }

    private fun SharedPreferences.getStringOrFallback(key: String, fallback: String): String =
        getString(key, fallback) ?: fallback
}
