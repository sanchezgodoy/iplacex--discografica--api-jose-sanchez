#STAGE 1: Build 
# Etapa de construcción - utiliza imagen completa con Gradle y JDK

FROM gradle:jdk21 as builder
# Establece el directorio de trabajo dentro del contenedor
WORKDIR /app    

# Copia los archivos de configuración de Gradle primero
# Esto permite aprovechar el cache de Docker si solo cambia el código
COPY ./build.gradle .
COPY ./settings.gradle .

# Copia el código fuente de la aplicación
COPY src ./src

# Compila la aplicación, ejecuta tests y genera el JAR
# --no-daemon evita procesos en segundo plano (mejor para contenedores)
RUN gradle build --no-daemon

#STAGE 2: Runtime

FROM eclipse-temurin:21-jre-alpine
WORKDIR /app

# Copia el JAR generado desde el stage anterior
COPY --from=builder /app/build/libs/*.jar discografia.jar

# Expone el puerto 443 (asignado por el profesor)
EXPOSE 443

# Comando por defecto para ejecutar la aplicación Spring Boot
CMD ["java", "-jar", "discografia.jar"]