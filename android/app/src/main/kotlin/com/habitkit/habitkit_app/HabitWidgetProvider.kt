package com.habitkit.habitkit_app

/** The 4-habit widget: the same native list, capped at four rows. */
class HabitWidgetProvider : HabitListWidgetProvider() {
    override val limit = 4
}
