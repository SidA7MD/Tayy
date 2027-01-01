# The API, and the migrations as a bundle beside it. Built from the repository root:
#   docker build -f api/Dockerfile -t thiyabi-api .
# The 10.0 tags follow .NET's monthly security fixes; the CI build picks them up.

FROM mcr.microsoft.com/dotnet/sdk:10.0 AS build
WORKDIR /src
COPY api/ ./
RUN dotnet restore src/Thiyabi.Api --locked-mode \
 && dotnet publish src/Thiyabi.Api -c Release -o /out --no-restore \
 && dotnet tool restore \
 && dotnet ef migrations bundle --project src/Thiyabi.Api --configuration Release --output /out/efbundle

FROM mcr.microsoft.com/dotnet/aspnet:10.0
WORKDIR /app
COPY --from=build /out ./
# Data protection keys (they encrypt authenticator secrets) live in a volume mounted here, owned by the app user.
RUN mkdir /keys && chown "$APP_UID" /keys
USER $APP_UID
ENV ASPNETCORE_HTTP_PORTS=8080 \
    DataProtection__KeysPath=/keys
EXPOSE 8080
ENTRYPOINT ["dotnet", "Thiyabi.Api.dll"]
