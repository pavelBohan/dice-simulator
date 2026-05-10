# syntax=docker/dockerfile:1

# ========== СТАДИЯ 1: СБОРКА (.NET 10 SDK) ==========
FROM mcr.microsoft.com/dotnet/sdk:10.0 AS build
WORKDIR /src

COPY DiceSimulator.csproj ./
RUN dotnet restore

COPY . ./
RUN dotnet publish -c Release -o /app/publish /p:UseAppHost=false

# ========== СТАДИЯ 2: ЗАПУСК (.NET 10 Runtime) ==========
FROM mcr.microsoft.com/dotnet/aspnet:10.0
WORKDIR /app
COPY --from=build /app/publish .

ENV ASPNETCORE_URLS=http://+:${PORT:-10000}
EXPOSE ${PORT:-10000}
ENTRYPOINT ["dotnet", "DiceSimulator.dll"]