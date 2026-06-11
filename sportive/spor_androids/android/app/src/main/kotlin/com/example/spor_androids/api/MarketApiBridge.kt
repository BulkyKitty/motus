package com.example.spor_androids.api

import com.example.spor_androids.api.dto.LoginRequestDto
import com.example.spor_androids.api.dto.SaleCreateItemDto
import com.example.spor_androids.api.dto.SaleCreateRequestDto
import com.google.gson.Gson
import com.google.gson.JsonElement
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.launch
import kotlinx.coroutines.withContext
import retrofit2.Response

class MarketApiBridge(
    private val scope: CoroutineScope,
    baseUrl: String? = null,
) {
    private val gson = Gson()
    private val api = RetrofitClient.create(baseUrl)
    private var bearerToken: String? = null

    fun handle(call: MethodCall, result: MethodChannel.Result) {
        scope.launch {
            runCatching {
                when (call.method) {
                    "login" -> login(call)
                    "products" -> jsonResponse(api.getProducts(authHeader()))
                    "categories" -> jsonResponse(api.getCategories(authHeader()))
                    "dashboard" -> jsonResponse(api.getDashboard(authHeader()))
                    "sales" -> jsonResponse(api.getSales(authHeader()))
                    "createSale" -> createSale(call)
                    else -> null
                }
            }.onSuccess { payload ->
                withContext(Dispatchers.Main) {
                    if (payload == null) {
                        result.notImplemented()
                    } else {
                        result.success(payload)
                    }
                }
            }.onFailure { error ->
                withContext(Dispatchers.Main) {
                    result.error("API_ERROR", error.message ?: "API hatasi", null)
                }
            }
        }
    }

    private suspend fun login(call: MethodCall): String {
        val password = call.argument<String>("password") ?: ""
        val username = call.argument<String>("username")
        val response = api.login(LoginRequestDto(username = username, password = password))
        if (!response.isSuccessful) {
            throw IllegalStateException(errorMessage(response))
        }
        val body = response.body()
        bearerToken = body?.authToken()
        return gson.toJson(body)
    }

    private suspend fun createSale(call: MethodCall): String {
        val paymentMethod = call.argument<String>("paymentMethod") ?: "cash"
        val rawItems = call.argument<List<Map<String, Any>>>("items") ?: emptyList()
        val items = rawItems.map { item ->
            SaleCreateItemDto(
                productId = (item["productId"] as Number).toInt(),
                quantity = (item["quantity"] as Number).toDouble(),
                unitPrice = (item["unitPrice"] as Number).toDouble(),
                unitType = item["unitType"]?.toString() ?: "piece",
            )
        }
        val request = SaleCreateRequestDto(paymentMethod = paymentMethod, items = items)
        return jsonResponse(api.createSale(authHeader(), request))
    }

    private fun authHeader(): String? = bearerToken?.let { "Bearer $it" }

    private fun jsonResponse(response: Response<JsonElement>): String {
        if (!response.isSuccessful) {
            throw IllegalStateException(errorMessage(response))
        }
        return gson.toJson(response.body())
    }

    private fun errorMessage(response: Response<*>): String {
        val body = response.errorBody()?.string()
        return body?.takeIf { it.isNotBlank() } ?: "HTTP ${response.code()}"
    }
}
