# syntax=docker/dockerfile:1

# ========== СТАДИЯ 1: СБОРКА ==========
FROM mcr.microsoft.com/dotnet/sdk:8.0 AS build
WORKDIR /src

# Копируем csproj-файл и восстанавливаем зависимости
COPY *.csproj ./
RUN dotnet restore

# Копируем исходный код и публикуем приложение
COPY . ./
RUN dotnet publish -c Release -o /app/publish /p:UseAppHost=false

# ========== СТАДИЯ 2: ЗАПУСК ==========
FROM mcr.microsoft.com/dotnet/aspnet:8.0
WORKDIR /app
COPY --from=build /app/publish .

# ASP.NET Core должен слушать порт из переменной окружения
# Render передаёт порт через переменную $PORT (по умолчанию 10000)
ENV ASPNETCORE_URLS=http://+:${PORT:-10000}

EXPOSE ${PORT:-10000}
ENTRYPOINT ["dotnet", "DiceSimulator.dll"]