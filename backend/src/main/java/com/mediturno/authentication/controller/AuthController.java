package com.mediturno.authentication.controller;

import com.mediturno.authentication.dto.AuthResponse;
import com.mediturno.authentication.dto.ForgotPasswordRequest;
import com.mediturno.authentication.dto.LoginRequest;
import com.mediturno.authentication.dto.MeResponse;
import com.mediturno.authentication.dto.RefreshTokenRequest;
import com.mediturno.authentication.dto.RegisterRequest;
import com.mediturno.authentication.dto.ResetPasswordRequest;
import com.mediturno.authentication.service.AuthService;
import com.mediturno.authentication.service.PasswordResetService;
import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.responses.ApiResponse;
import io.swagger.v3.oas.annotations.security.SecurityRequirements;
import io.swagger.v3.oas.annotations.tags.Tag;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.http.HttpStatus;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.ResponseStatus;
import org.springframework.web.bind.annotation.RestController;

@Tag(name = "Autenticación", description = "Registro, inicio de sesión, renovación de tokens y recuperación de contraseña")
@RestController
@RequestMapping("/api/v1/auth")
@RequiredArgsConstructor
public class AuthController {

    private final AuthService authService;
    private final PasswordResetService passwordResetService;

    @Operation(summary = "Registrar un paciente",
            description = "Crea la cuenta con rol PATIENT y su perfil. Exige aceptar la política de datos (Ley 1581).")
    @ApiResponse(responseCode = "201", description = "Cuenta creada; devuelve los tokens de la nueva sesión")
    @ApiResponse(responseCode = "409", description = "Correo o documento ya registrados")
    @SecurityRequirements
    @PostMapping("/register")
    @ResponseStatus(HttpStatus.CREATED)
    public AuthResponse register(@Valid @RequestBody RegisterRequest request) {
        return authService.register(request);
    }

    @Operation(summary = "Iniciar sesión")
    @ApiResponse(responseCode = "200", description = "Credenciales válidas")
    @ApiResponse(responseCode = "401", description = "Correo o contraseña incorrectos (INVALID_CREDENTIALS)")
    @ApiResponse(responseCode = "403", description = "Cuenta bloqueada temporalmente (ACCOUNT_LOCKED)")
    @ApiResponse(responseCode = "429", description = "Demasiados intentos desde esta IP")
    @SecurityRequirements
    @PostMapping("/login")
    public AuthResponse login(@Valid @RequestBody LoginRequest request) {
        return authService.login(request);
    }

    @Operation(summary = "Renovar tokens",
            description = "Cada refresh token sirve una sola vez. Reutilizar uno ya usado revoca toda la sesión.")
    @ApiResponse(responseCode = "401", description = "Token inválido, vencido o revocado (INVALID_TOKEN)")
    @SecurityRequirements
    @PostMapping("/refresh")
    public AuthResponse refresh(@Valid @RequestBody RefreshTokenRequest request) {
        return authService.refresh(request.refreshToken());
    }

    @Operation(summary = "Cerrar sesión", description = "Revoca la sesión del refresh token. Es idempotente.")
    @ApiResponse(responseCode = "204", description = "Sesión cerrada")
    @SecurityRequirements
    @PostMapping("/logout")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    public void logout(@Valid @RequestBody RefreshTokenRequest request) {
        authService.logout(request.refreshToken());
    }

    @Operation(summary = "Solicitar código de recuperación",
            description = "Siempre responde 202, exista o no la cuenta, para no revelar qué correos están registrados.")
    @ApiResponse(responseCode = "202", description = "Si la cuenta existe, se envió un código por correo")
    @SecurityRequirements
    @PostMapping("/forgot-password")
    @ResponseStatus(HttpStatus.ACCEPTED)
    public void forgotPassword(@Valid @RequestBody ForgotPasswordRequest request) {
        passwordResetService.requestReset(request.email());
    }

    @Operation(summary = "Restablecer contraseña con el código recibido",
            description = "Cierra todas las sesiones activas del usuario.")
    @ApiResponse(responseCode = "204", description = "Contraseña actualizada")
    @ApiResponse(responseCode = "400", description = "Código inválido o vencido (INVALID_RESET_CODE)")
    @SecurityRequirements
    @PostMapping("/reset-password")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    public void resetPassword(@Valid @RequestBody ResetPasswordRequest request) {
        passwordResetService.resetPassword(request.code(), request.newPassword());
    }

    @Operation(summary = "Usuario autenticado")
    @GetMapping("/me")
    public MeResponse me() {
        return authService.me();
    }
}
