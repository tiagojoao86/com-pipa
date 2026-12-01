package br.com.pipa.backend.auth.dto;

public record TokenResponse(String accessToken, String tokenType, long expiresIn, String refreshToken) {
}
