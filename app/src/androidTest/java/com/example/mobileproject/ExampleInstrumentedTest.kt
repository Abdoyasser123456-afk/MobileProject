package com.example.mobileproject

import androidx.test.platform.app.InstrumentationRegistry
import androidx.test.ext.junit.runners.AndroidJUnit4
import org.junit.Test
import org.junit.runner.RunWith
import org.junit.Assert.*
import androidx.compose.ui.test.assertIsDisplayed
import androidx.compose.ui.test.junit4.createAndroidComposeRule
import androidx.compose.ui.test.onNodeWithText
import org.junit.Rule
import androidx.compose.ui.test.onAllNodesWithText




/**
 * Instrumented test, which will execute on an Android device.
 *
 * See [testing documentation](http://d.android.com/tools/testing).
 */
@RunWith(AndroidJUnit4::class)
class ExampleInstrumentedTest {
    @get:Rule
    val loginScreen = createAndroidComposeRule<MainActivity>()

    @Test
    fun loginScreen() {
        loginScreen.onNodeWithText("Email").assertIsDisplayed()
        loginScreen.onNodeWithText("Password").assertIsDisplayed()
        loginScreen.onNodeWithText("Sign Up").assertIsDisplayed()
    }

}

@RunWith(AndroidJUnit4::class)
class SignUpScreenInstrumentedTest {

    @get:Rule
    val signUp = createAndroidComposeRule<SignUpActivity>()

    @Test
    fun signUpScreen() {
        signUp.onNodeWithText("Sign Up").assertIsDisplayed()
        signUp.onNodeWithText("Name").assertIsDisplayed()
        signUp.onNodeWithText("Email").assertIsDisplayed()
        signUp.onNodeWithText("Password").assertIsDisplayed()
        signUp.onNodeWithText("Register").assertIsDisplayed()
    }
}

@RunWith(AndroidJUnit4::class)
class MenuScreenInstrumentedTest {

    @get:Rule
    val menuScreen = createAndroidComposeRule<MenuActivity>()

    @Test
    fun menuScreen() {
        menuScreen.onNodeWithText("Restaurant Menu").assertIsDisplayed()
        menuScreen.onNodeWithText("Order Assistant").assertIsDisplayed()
        menuScreen.onNodeWithText("All").assertIsDisplayed()
        assertTrue(menuScreen.onAllNodesWithText("Pizza").fetchSemanticsNodes().isNotEmpty())
    }
}