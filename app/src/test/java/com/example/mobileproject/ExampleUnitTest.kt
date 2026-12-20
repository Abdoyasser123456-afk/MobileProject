package com.example.mobileproject

import org.junit.Test

import org.junit.Assert.*


class ExampleUnitTest {
    @Test
    fun emptyField(){
        val res = Register.test(name = "", email = "Ahmed@gmail.com", password = "ahmed1234", gender = "Male")

        assertEquals("Required", res)
    }

    @Test
    fun emailFormat(){
        val res = Register.test(name = "Ahmed", email = "Ahmed", password = "ahmed1234", gender = "Male")

        assertEquals("Invalid email format", res)
    }

    @Test
    fun passwordLength(){
        val res = Register.test(name = "Ahmed", email = "Ahmed@gmail.com", password = "ahmed", gender = "Male")

        assertEquals("Password must be at least 8 characters", res)
    }

    @Test
    fun passwordFormat(){
        val res = Register.test(name = "Ahmed", email = "Ahmed@gmail.com", password = "12345678", gender = "Male")

        assertEquals("Password must include both letters and numbers", res)
    }

    @Test
    fun gender(){
        val res = Register.test(name = "Ahmed", email = "Ahmed@gmail.com", password = "ahmed1234", gender = "")

        assertEquals("Select gender", res)
    }

    @Test
    fun registered(){
        val res = Register.test(name = "Ahmed", email = "ahmed@gmail.com", password = "ahmed1234", gender = "Male")

        assertNull(res)
    }

}