# Build-only SDK image validated with the same patch updates used by the API and worker build stages.
FROM mcr.microsoft.com/dotnet/sdk:10.0
# LearnPip does not use the development JWT generator bundled with the SDK.
# Its private copy of Microsoft.Bcl.Cryptography is not used by the app.
RUN rm -rf /usr/share/dotnet/sdk/*/DotnetTools/dotnet-user-jwts \
    && apt-get update \
    && apt-get upgrade -y \
    && rm -rf /var/lib/apt/lists/*
