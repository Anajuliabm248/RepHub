FROM maven:3.9-eclipse-temurin-21
workdir /app
copy . .
RUN mvn package -DskipTests
CMD ["java", "-jar", "target/rep_hub-0.0.1-SNAPSHOT.jar"]
