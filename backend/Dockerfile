FROM maven:3.9-eclipse-temurin-21 AS build
WORKDIR /src
COPY pom.xml .
RUN mvn -q -B dependency:go-offline
COPY src src
RUN mvn -q -B package -DskipTests

FROM eclipse-temurin:21-jre
RUN useradd --system --uid 10001 --no-create-home pipa
# Diretório do volume de imagens, já com o dono certo (o volume herda na 1ª montagem)
RUN mkdir -p /data/images && chown pipa /data/images
WORKDIR /app
COPY --from=build /src/target/pipa-backend-*.jar app.jar
USER pipa
EXPOSE 8080
ENTRYPOINT ["java", "-XX:MaxRAMPercentage=75", "-jar", "app.jar"]
