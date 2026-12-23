# Etapa 1: Compilación del proyecto con Maven y JDK 21
#FROM maven:3.9-eclipse-temurin-21 AS build
#WORKDIR /app

#COPY pom.xml .
#RUN mvn dependency:go-offline -B

# Copiar el código fuente y generar el JAR omitiendo los tests
#COPY src ./src
#RUN mvn clean package -DskipTests -B

# Etapa 2: Imagen final ligera solo con JRE 21
#FROM eclipse-temurin:21-jre-alpine
#WORKDIR /app


#RUN addgroup -S spring && adduser -S spring -G spring
#USER spring:spring


#COPY --from=build /app/target/buscadorTecnologias-0.0.1-SNAPSHOT.jar app.jar

# Exponer el puerto por defecto de Spring Boot
#EXPOSE 8080

# Comando de arranque
#ENTRYPOINT ["java", "-jar", "app.jar"]

# Primera fase: compilar
FROM maven:3.9-eclipse-temurin-21 AS build

WORKDIR /app

# Copiar primero el pom.xml y descargar dependencias para aprovechar la caché de Docker
COPY pom.xml .
RUN mvn dependency:go-offline -B

COPY src ./src

# Compila aplicación sin tests
# Antes daba error porque cambiaba del usuario root a spring
RUN mvn clean package -DskipTests

# Crear un usuario sin privilegios por seguridad
# RUN addgroup -S spring && adduser -S spring -G spring
# La anterior fallaba porque estaba usando comandos de Alpine Linux para una imagen Debian
RUN groupadd --system spring && useradd --system --gid spring spring
USER spring:spring

# Segunda fase: ejecutar
FROM eclipse-temurin:21-jre

WORKDIR /app

# Copiar el JAR generado desde la etapa de compilación
COPY --from=build /app/target/*.jar app.jar

EXPOSE 8080

# Ejecutamos el jar generado en compilación
ENTRYPOINT ["java", "-jar", "app.jar"]