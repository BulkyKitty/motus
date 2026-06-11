package com.example.spor_androids.api

import com.example.spor_androids.api.dto.LoginRequestDto
import com.example.spor_androids.api.dto.LoginResponseDto
import com.example.spor_androids.api.dto.SaleCreateRequestDto
import com.google.gson.JsonElement
import retrofit2.Response
import retrofit2.http.Body
import retrofit2.http.GET
import retrofit2.http.Header
import retrofit2.http.POST

interface ApiService {
    @POST("login/")
    suspend fun login(@Body request: LoginRequestDto): Response<LoginResponseDto>

    @GET("products/")
    suspend fun getProducts(@Header("Authorization") authorization: String? = null): Response<JsonElement>

    @GET("categories/")
    suspend fun getCategories(@Header("Authorization") authorization: String? = null): Response<JsonElement>

    @GET("dashboard/")
    suspend fun getDashboard(@Header("Authorization") authorization: String? = null): Response<JsonElement>

    @GET("sales/")
    suspend fun getSales(@Header("Authorization") authorization: String? = null): Response<JsonElement>

    @POST("sales/")
    suspend fun createSale(
        @Header("Authorization") authorization: String? = null,
        @Body request: SaleCreateRequestDto,
    ): Response<JsonElement>
}
