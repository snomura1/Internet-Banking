# Build stage
FROM mcr.microsoft.com/dotnet/sdk:6.0 AS build
WORKDIR /src

# Copy solution and project files
COPY InternetBanking.sln .
COPY InternetBanking/InternetBanking.WebApp.csproj InternetBanking/
COPY InternetBanking.Core.Application/InternetBanking.Core.Application.csproj InternetBanking.Core.Application/
COPY InternetBanking.Core.Domain/InternetBanking.Core.Domain.csproj InternetBanking.Core.Domain/
COPY InternetBanking.Infrastructure.Identity/InternetBanking.Infrastructure.Identity.csproj InternetBanking.Infrastructure.Identity/
COPY InternetBanking.Infrastructure.Persistence/InternetBanking.Infrastructure.Persistence.csproj InternetBanking.Infrastructure.Persistence/
COPY InternetBanking.Infrastructure.Shared/InternetBanking.Infrastructure.Shared.csproj InternetBanking.Infrastructure.Shared/

# Restore dependencies
RUN dotnet restore

# Copy all source files
COPY . .

# Build the application
WORKDIR /src/InternetBanking
RUN dotnet build -c Release -o /app/build

# Publish stage
FROM build AS publish
RUN dotnet publish -c Release -o /app/publish /p:UseAppHost=false

# Runtime stage
FROM mcr.microsoft.com/dotnet/aspnet:6.0 AS final
WORKDIR /app
EXPOSE 80
EXPOSE 443

COPY --from=publish /app/publish .

# Install EF Core tools and SQL Server tools
RUN apt-get update && apt-get install -y wget apt-transport-https gnupg2 && \
    wget -qO- https://packages.microsoft.com/keys/microsoft.asc | apt-key add - && \
    wget -qO /etc/apt/sources.list.d/mssql-release.list https://packages.microsoft.com/config/debian/11/prod.list && \
    apt-get update && \
    ACCEPT_EULA=Y apt-get install -y msodbcsql18 mssql-tools && \
    apt-get clean && rm -rf /var/lib/apt/lists/*

# Add mssql-tools to PATH
ENV PATH="$PATH:/opt/mssql-tools/bin"

# Copy and set up entrypoint script
COPY entrypoint.sh /app/entrypoint.sh
RUN chmod +x /app/entrypoint.sh

ENTRYPOINT ["/app/entrypoint.sh"]
