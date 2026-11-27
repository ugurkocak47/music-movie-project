# ---------- Stage 1: build ----------
FROM mcr.microsoft.com/dotnet/sdk:10.0 AS build
WORKDIR /src

# Copy only the project files first (for caching)
COPY Core/Core.csproj Core/
COPY DTO/DTO.csproj DTO/
COPY Entity/Entity.csproj Entity/
COPY Service/Service.csproj Service/
COPY WebAPI/WebAPI.csproj WebAPI/                          
# the other 4 .csproj files, same pattern
RUN dotnet restore WebAPI/WebAPI.csproj                           
# restore packages for WebAPI

# Now copy all the source code and publish
COPY . .
RUN dotnet publish WebAPI/WebAPI.csproj -c Release -o /app/publish                           
# publish WebAPI in Release mode to /app/publish

# ---------- Stage 2: run ----------
FROM mcr.microsoft.com/dotnet/aspnet:10.0
WORKDIR /app
COPY --from=build /app/publish .  
# take only the published output from stage 1
EXPOSE 8080
ENTRYPOINT ["dotnet", "WebAPI.dll"]
