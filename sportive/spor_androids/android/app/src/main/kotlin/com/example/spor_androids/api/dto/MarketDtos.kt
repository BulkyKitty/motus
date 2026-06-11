package com.example.spor_androids.api.dto

import com.google.gson.JsonElement
import com.google.gson.annotations.SerializedName

data class LoginRequestDto(
    val username: String? = null,
    val password: String,
)

data class SaleCreateRequestDto(
    @SerializedName("payment_method")
    val paymentMethod: String,
    val items: List<SaleCreateItemDto>,
)

data class SaleCreateItemDto(
    @SerializedName("product_id")
    val productId: Int,
    val quantity: Double,
    @SerializedName("unit_price")
    val unitPrice: Double,
    @SerializedName("unit_type")
    val unitType: String,
)

data class LoginResponseDto(
    val token: String? = null,
    val key: String? = null,
    val access: String? = null,
    val user: JsonElement? = null,
    val message: String? = null,
) {
    fun authToken(): String? = token ?: key ?: access
}
