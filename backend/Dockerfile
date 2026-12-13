FROM mcr.microsoft.com/dotnet/sdk:10.0 AS build
# Remove the unused development JWT tool and its vulnerable bundled dependency.
RUN rm -rf /usr/share/dotnet/sdk/*/DotnetTools/dotnet-user-jwts \
    && apt-get update \
    && apt-get upgrade -y \
    && rm -rf /var/lib/apt/lists/*
WORKDIR /src
COPY backend/src/LearnPip.Api/LearnPip.Api.csproj backend/src/LearnPip.Api/
COPY backend/src/LearnPip.Data/LearnPip.Data.csproj backend/src/LearnPip.Data/
RUN dotnet restore backend/src/LearnPip.Api/LearnPip.Api.csproj
COPY backend/src/LearnPip.Api/ backend/src/LearnPip.Api/
COPY backend/src/LearnPip.Data/ backend/src/LearnPip.Data/
RUN dotnet publish backend/src/LearnPip.Api/LearnPip.Api.csproj \
    --configuration Release --no-restore --output /app/publish

FROM mcr.microsoft.com/dotnet/aspnet:10.0 AS runtime
RUN apt-get update \
    && apt-get upgrade -y \
    && apt-get install -y --no-install-recommends libgssapi-krb5-2 libfontconfig1 \
    && rm -rf /var/lib/apt/lists/*
WORKDIR /app
ENV ASPNETCORE_URLS=http://+:8080
EXPOSE 8080
COPY --from=build /app/publish .
ENTRYPOINT ["dotnet", "LearnPip.Api.dll"]
