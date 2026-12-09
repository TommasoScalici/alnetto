package dev.tommasoscalici.alnetto.widget

import android.net.Uri
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import androidx.glance.unit.ColorProvider
import dev.tommasoscalici.alnetto.R

/**
 * Glance design tokens, SharedPreferences keys, and deep-link constants
 * mirrored from `alnetto_design_system` (`AppSpacing`, `AppRadii`, `AppPalette`).
 */
internal object AlNettoWidgetTokens {
    // Spacing tokens (dp)
    val SpaceXxs = 2.dp
    val SpaceXs = 4.dp
    val SpaceSm = 8.dp
    val SpaceMd = 12.dp
    val SpaceLg = 16.dp
    val WideCardPadding = 14.dp
    val ProgressHeight = 6.dp
    val StatusDotCompact = 8.dp
    val StatusDotWide = 6.dp
    val QuickAddTouchTarget = 48.dp
    val QuickAddVisualSize = 36.dp
    val WideBreakpoint = 240.dp
    val PillPaddingHorizontal = 6.dp
    val PillPaddingVertical = 2.dp
    val StatusPillPaddingHorizontal = 8.dp
    val StatusPillPaddingVertical = 4.dp

    // Corner radius tokens (dp)
    val RadiusProgress = 3.dp
    val RadiusDotWide = 3.dp
    val RadiusDotCompact = 4.dp
    val RadiusModePill = 10.dp
    val RadiusMd = 12.dp
    val RadiusQuickAdd = 18.dp
    val RadiusCompactCard = 20.dp
    val RadiusWideCard = 24.dp

    // Typography tokens (sp)
    val TextCaptionSm = 9.sp
    val TextCaption = 10.sp
    val TextBodySm = 11.sp
    val TextBody = 12.sp
    val TextBrand = 13.sp
    val TextAmountCompact = 20.sp
    val TextAmountWide = 22.sp
    val TextQuickAdd = 20.sp

    // Responsive size breakpoints (dp)
    val CompactWidgetSize = androidx.compose.ui.unit.DpSize(120.dp, 100.dp)
    val WideWidgetSize = androidx.compose.ui.unit.DpSize(250.dp, 100.dp)

    object DeepLinks {
        val Dashboard: Uri = Uri.parse("alnetto://dashboard")
        val NewExpense: Uri = Uri.parse("alnetto://expenses/new")

        fun expenseDetail(expenseId: String): Uri = Uri.parse("alnetto://expenses/$expenseId")
    }

    object SnapshotKeys {
        const val DOUBLE_PREFIX = "home_widget.double."
        const val HAS_BUDGET = "has_budget"
        const val REMAINING_AMOUNT = "remaining_amount"
        const val REMAINING_LABEL = "remaining_label"
        const val TOTAL_EXPENSES = "total_expenses"
        const val BUDGET_LIMIT = "budget_limit"
        const val SPENT_RATIO = "spent_ratio"
        const val SPENT_PERCENTAGE = "spent_percentage"
        const val BUDGET_STATUS = "budget_status"
        const val BUDGET_STATUS_LABEL = "budget_status_label"
        const val HAS_NEXT_EXPENSE = "has_next_expense"
        const val NEXT_EXPENSE_TITLE = "next_expense_title"
        const val NEXT_EXPENSE_AMOUNT = "next_expense_amount"
        const val NEXT_EXPENSE_DUE_DATE = "next_expense_due_date"
        const val NEXT_EXPENSE_ID = "next_expense_id"
        const val ADD_EXPENSE_LABEL = "add_expense_label"
        const val EXPENSES_PREFIX = "expenses_prefix"
        const val NEXT_DUE_LABEL = "next_due_label"
        const val NO_UPCOMING_EXPENSE_LABEL = "no_upcoming_expense_label"
        const val MODE_ACCRUAL_LABEL = "mode_accrual_label"
        const val MODE_ACCRUAL_SHORT_LABEL = "mode_accrual_short_label"
        const val MODE_CASH_FLOW_LABEL = "mode_cash_flow_label"
        const val MODE_CASH_FLOW_SHORT_LABEL = "mode_cash_flow_short_label"
        const val CASH_FLOW_REMAINING_AMOUNT = "cash_flow_remaining_amount"
        const val CASH_FLOW_TOTAL_EXPENSES = "cash_flow_total_expenses"
        const val CASH_FLOW_SPENT_RATIO = "cash_flow_spent_ratio"
        const val CASH_FLOW_SPENT_PERCENTAGE = "cash_flow_spent_percentage"
        const val CASH_FLOW_BUDGET_STATUS = "cash_flow_budget_status"
        const val CASH_FLOW_BUDGET_STATUS_LABEL = "cash_flow_budget_status_label"
    }

    fun statusDotColorProvider(budgetStatus: String): ColorProvider {
        val colorRes = when (budgetStatus) {
            "under_budget" -> R.color.alnetto_budget_safe
            "near_limit" -> R.color.alnetto_budget_warning
            "over_budget" -> R.color.alnetto_budget_over
            else -> R.color.alnetto_outline
        }
        return ColorProvider(colorRes)
    }
}
