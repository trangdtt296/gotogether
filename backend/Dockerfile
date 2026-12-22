# Image backend cho máy chủ nhỏ (Render Free: 512 MB RAM, 0,1 CPU). Build: docker build backend
# Cấu hình đọc hết từ biến môi trường (backend/.env.prod.example), không đưa bí mật vào image.

FROM eclipse-temurin:25-jdk AS build
WORKDIR /src
COPY gradlew settings.gradle.kts build.gradle.kts ./
COPY gradle gradle
# Tải thư viện trước để Docker giữ lớp cache khi chỉ sửa code
RUN ./gradlew --no-daemon dependencies > /dev/null
COPY src src
# Test đã chạy ở CI (ci-backend.yml), ở đây chỉ đóng gói
RUN ./gradlew --no-daemon bootJar \
    && java -Djarmode=tools -jar build/libs/backend.jar extract --destination /app

FROM eclipse-temurin:25-jre
RUN useradd --system --home-dir /app app
WORKDIR /app
COPY --from=build /app ./
USER app
# Giảm RAM và rút ngắn khởi động trên CPU yếu: GC đơn luồng, chỉ biên dịch JIT mức 1.
# Đổi bằng biến JAVA_OPTS trên máy chủ nếu máy mạnh hơn.
ENV JAVA_OPTS="-XX:MaxRAMPercentage=60 -XX:+UseSerialGC -XX:TieredStopAtLevel=1 -Xss512k -XX:ReservedCodeCacheSize=48m -XX:MaxMetaspaceSize=180m"
EXPOSE 8080
# Render đặt cổng qua biến PORT
ENTRYPOINT ["sh", "-c", "exec java $JAVA_OPTS -Dserver.port=${PORT:-8080} -jar backend.jar"]
