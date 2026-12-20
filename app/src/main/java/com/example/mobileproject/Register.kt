package com.example.mobileproject

object Register {

    fun test(name: String, email: String, password: String, gender: String): String? {
        if (name.isBlank() || email.isBlank() || password.isBlank()) {
            return "Required"
        }

        if (gender.isBlank()) {
            return "Select gender"
        }

        val emailRegex = Regex("""^[A-Za-z0-9+_.-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}$""")

        if (!emailRegex.matches(email.trim())) {
            return "Invalid email format"
        }

        if (password.length < 8) {
            return "Password must be at least 8 characters"
        }

        val passwordRegex = Regex("""^(?=.*[A-Za-z])(?=.*\d).{8,}$""")

        if (!passwordRegex.matches(password)) {
            return "Password must include both letters and numbers"
        }

        return null
    }
}