package br.com.gestaodebordo.api.compartilhado.armazenamento;

import br.com.gestaodebordo.api.compartilhado.erro.RegraDeNegocioException;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Service;
import org.springframework.web.multipart.MultipartFile;
import software.amazon.awssdk.core.sync.RequestBody;
import software.amazon.awssdk.services.s3.S3Client;
import software.amazon.awssdk.services.s3.model.GetObjectRequest;
import software.amazon.awssdk.services.s3.model.PutObjectRequest;
import software.amazon.awssdk.services.s3.presigner.S3Presigner;
import software.amazon.awssdk.services.s3.presigner.model.GetObjectPresignRequest;

import java.io.IOException;
import java.io.UncheckedIOException;
import java.time.Duration;
import java.util.Objects;
import java.util.UUID;

@Service
public class ArmazenamentoDeFotos {

    private static final Duration VALIDADE_DO_LINK = Duration.ofMinutes(10);

    private final S3Client s3Client;
    private final S3Presigner s3Presigner;
    private final String bucket;

    public ArmazenamentoDeFotos(S3Client s3Client,
                                S3Presigner s3Presigner,
                                @Value("${armazenamento.bucket}") String bucket) {
        this.s3Client = s3Client;
        this.s3Presigner = s3Presigner;
        this.bucket = bucket;
    }

    public String enviar(String pasta, MultipartFile foto) {
        String tipoDoArquivo = Objects.requireNonNullElse(foto.getContentType(), "");
        String chave = pasta + "/" + UUID.randomUUID() + extensaoDe(tipoDoArquivo);

        PutObjectRequest pedido = PutObjectRequest.builder()
                .bucket(bucket)
                .key(chave)
                .contentType(tipoDoArquivo)
                .build();

        try {
            s3Client.putObject(pedido, RequestBody.fromInputStream(foto.getInputStream(), foto.getSize()));
        } catch (IOException erro) {
            throw new UncheckedIOException("Erro ao ler a foto enviada", erro);
        }

        return chave;
    }

    public String gerarLinkTemporario(String chave) {
        GetObjectRequest pedido = GetObjectRequest.builder()
                .bucket(bucket)
                .key(chave)
                .build();

        GetObjectPresignRequest link = GetObjectPresignRequest.builder()
                .signatureDuration(VALIDADE_DO_LINK)
                .getObjectRequest(pedido)
                .build();

        return s3Presigner.presignGetObject(link).url().toString();
    }

    private String extensaoDe(String tipoDoArquivo) {
        return switch (tipoDoArquivo) {
            case "image/jpeg" -> ".jpg";
            case "image/png" -> ".png";
            default -> throw new RegraDeNegocioException("A foto deve ser JPG ou PNG");
        };
    }
}
