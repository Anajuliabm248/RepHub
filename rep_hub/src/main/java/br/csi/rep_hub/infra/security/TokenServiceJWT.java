package br.csi.rep_hub.infra.security;

import com.auth0.jwt.JWT;
import com.auth0.jwt.algorithms.Algorithm;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.security.core.userdetails.UserDetails;
import org.springframework.stereotype.Service;

import java.time.Duration;
import java.time.Instant;

@Service
public class TokenServiceJWT {
    private static final String ISSUER = "API RepHub";

    private final Algorithm algoritmo;
    private final Duration validade;

    public TokenServiceJWT(@Value("${api.security.token.secret}") String segredo,
                           @Value("${api.security.token.expiration-hours}") long horasDeValidade) {
        this.algoritmo = Algorithm.HMAC256(segredo);
        this.validade = Duration.ofHours(horasDeValidade);
    }

    public String gerarToken(UserDetails user) {
        Instant agora = Instant.now();
        return JWT.create()
                .withIssuer(ISSUER)
                .withSubject(user.getUsername())
                .withClaim("ROLE", user.getAuthorities().stream()
                        .findFirst()
                        .map(Object::toString)
                        .orElse("ROLE_USER"))
                .withIssuedAt(agora)
                .withExpiresAt(dataExpiracao(agora))
                .sign(algoritmo);
    }

    private Instant dataExpiracao(Instant agora) {
        return agora.plus(validade);
    }

    public String getSubject(String token) {
        return JWT.require(algoritmo)
                .withIssuer(ISSUER)
                .build()
                .verify(token)
                .getSubject();
    }
}
