package dev.tommasoscalici.alnetto.widget

import android.app.Activity
import android.appwidget.AppWidgetManager
import android.content.Intent
import android.os.Build
import android.os.Bundle
import android.view.View
import android.view.WindowInsets
import android.view.accessibility.AccessibilityNodeInfo
import android.widget.Button
import android.widget.LinearLayout
import android.widget.RadioButton
import androidx.glance.appwidget.GlanceAppWidgetManager
import androidx.glance.appwidget.state.updateAppWidgetState
import dev.tommasoscalici.alnetto.R
import es.antonborri.home_widget.HomeWidgetGlanceState
import es.antonborri.home_widget.HomeWidgetGlanceStateDefinition
import es.antonborri.home_widget.HomeWidgetPlugin
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.SupervisorJob
import kotlinx.coroutines.cancel
import kotlinx.coroutines.launch
import kotlinx.coroutines.withContext

class AlNettoWidgetConfigActivity : Activity() {

    private val activityScope = CoroutineScope(SupervisorJob() + Dispatchers.Main.immediate)
    private var appWidgetId: Int = AppWidgetManager.INVALID_APPWIDGET_ID
    private var selectedMode: AlNettoWidgetMode = AlNettoWidgetMode.ACCRUAL

    private lateinit var optionAccrual: LinearLayout
    private lateinit var optionCashFlow: LinearLayout
    private lateinit var radioAccrual: RadioButton
    private lateinit var radioCashFlow: RadioButton
    private lateinit var saveButton: Button

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        setResult(RESULT_CANCELED)

        appWidgetId = intent?.extras?.getInt(
            AppWidgetManager.EXTRA_APPWIDGET_ID,
            AppWidgetManager.INVALID_APPWIDGET_ID,
        ) ?: AppWidgetManager.INVALID_APPWIDGET_ID

        if (appWidgetId == AppWidgetManager.INVALID_APPWIDGET_ID) {
            finish()
            return
        }

        setContentView(R.layout.activity_alnetto_widget_config)
        applySystemBarInsets(findViewById(R.id.widget_config_root))

        optionAccrual = findViewById(R.id.option_accrual)
        optionCashFlow = findViewById(R.id.option_cash_flow)
        radioAccrual = findViewById(R.id.radio_accrual)
        radioCashFlow = findViewById(R.id.radio_cash_flow)
        saveButton = findViewById(R.id.button_save)
        val cancelButton: Button = findViewById(R.id.button_cancel)

        selectedMode = savedInstanceState
            ?.getString(STATE_SELECTED_MODE)
            ?.let(AlNettoWidgetMode::fromStorage)
            ?: AlNettoWidgetPreferences.readMode(HomeWidgetPlugin.getData(this), appWidgetId)
        attachRadioAccessibilityDelegate(optionAccrual, AlNettoWidgetMode.ACCRUAL)
        attachRadioAccessibilityDelegate(optionCashFlow, AlNettoWidgetMode.CASH_FLOW)
        renderSelection()

        optionAccrual.setOnClickListener {
            selectedMode = AlNettoWidgetMode.ACCRUAL
            renderSelection()
        }
        optionCashFlow.setOnClickListener {
            selectedMode = AlNettoWidgetMode.CASH_FLOW
            renderSelection()
        }
        cancelButton.setOnClickListener {
            finish()
        }
        saveButton.setOnClickListener {
            saveAndFinish()
        }
    }

    override fun onSaveInstanceState(outState: Bundle) {
        super.onSaveInstanceState(outState)
        outState.putString(STATE_SELECTED_MODE, selectedMode.storageValue)
    }

    override fun onDestroy() {
        activityScope.cancel()
        super.onDestroy()
    }

    private fun applySystemBarInsets(root: View) {
        val initialLeft = root.paddingLeft
        val initialTop = root.paddingTop
        val initialRight = root.paddingRight
        val initialBottom = root.paddingBottom
        root.setOnApplyWindowInsetsListener { view, insets ->
            val (topInset, bottomInset) = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.R) {
                val systemBars = insets.getInsets(WindowInsets.Type.systemBars())
                systemBars.top to systemBars.bottom
            } else {
                @Suppress("DEPRECATION")
                insets.systemWindowInsetTop to insets.systemWindowInsetBottom
            }
            view.setPadding(
                initialLeft,
                initialTop + topInset,
                initialRight,
                initialBottom + bottomInset,
            )
            insets
        }
    }

    private fun renderSelection() {
        val isAccrual = selectedMode == AlNettoWidgetMode.ACCRUAL
        radioAccrual.isChecked = isAccrual
        radioCashFlow.isChecked = !isAccrual
        optionAccrual.isSelected = isAccrual
        optionCashFlow.isSelected = !isAccrual
        optionAccrual.setBackgroundResource(
            if (isAccrual) R.drawable.widget_config_card_selected_bg else R.drawable.widget_config_card_bg,
        )
        optionCashFlow.setBackgroundResource(
            if (!isAccrual) R.drawable.widget_config_card_selected_bg else R.drawable.widget_config_card_bg,
        )
    }

    private fun saveAndFinish() {
        saveButton.isEnabled = false
        val modeToSave = selectedMode
        val widgetId = appWidgetId
        activityScope.launch {
            withContext(Dispatchers.IO) {
                AlNettoWidgetPreferences.saveMode(this@AlNettoWidgetConfigActivity, widgetId, modeToSave)
                runCatching {
                    val glanceId = GlanceAppWidgetManager(this@AlNettoWidgetConfigActivity)
                        .getGlanceIdBy(widgetId)
                    val widget = AlNettoGlanceWidget()
                    val stateDef = widget.stateDefinition
                    if (stateDef is HomeWidgetGlanceStateDefinition) {
                        updateAppWidgetState<HomeWidgetGlanceState>(
                            context = this@AlNettoWidgetConfigActivity,
                            definition = stateDef,
                            glanceId = glanceId,
                        ) { currentState -> currentState }
                    }
                    widget.update(this@AlNettoWidgetConfigActivity, glanceId)
                }
            }
            setResult(
                RESULT_OK,
                Intent().putExtra(AppWidgetManager.EXTRA_APPWIDGET_ID, widgetId),
            )
            finish()
        }
    }

    private fun attachRadioAccessibilityDelegate(container: View, mode: AlNettoWidgetMode) {
        container.accessibilityDelegate = object : View.AccessibilityDelegate() {
            override fun onInitializeAccessibilityNodeInfo(host: View, info: AccessibilityNodeInfo) {
                super.onInitializeAccessibilityNodeInfo(host, info)
                info.className = RadioButton::class.java.name
                info.isCheckable = true
                info.isChecked = selectedMode == mode
            }
        }
    }

    private companion object {
        private const val STATE_SELECTED_MODE = "selected_mode"
    }
}
