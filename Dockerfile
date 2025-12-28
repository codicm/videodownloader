FROM elixir:1.15-alpine

# Install system dependencies including yt-dlp and ffmpeg
RUN apk add --no-cache \
    build-base \
    git \
    python3 \
    py3-pip \
    ffmpeg

# Install yt-dlp
RUN pip install yt-dlp

WORKDIR /app

# Install Erlang/Elixir tools
RUN mix local.hex --force && \
    mix local.rebar --force

# Copy dependency files
COPY mix.exs mix.lock ./

# Install dependencies
RUN mix deps.get && \
    mix deps.compile

# Copy application source
COPY . .

# Compile application
RUN MIX_ENV=prod mix compile

# Build release
RUN MIX_ENV=prod mix release

# Runtime stage
FROM elixir:1.15-alpine

# Install runtime dependencies
RUN apk add --no-cache \
    python3 \
    py3-pip \
    ffmpeg \
    openssl

# Install yt-dlp
RUN pip install yt-dlp

WORKDIR /app

# Copy release from builder
COPY --from=builder /app/_build/prod/rel/ydownload /app

# Create download directory
RUN mkdir -p /app/downloads

# Expose port
EXPOSE 4000

# Set environment
ENV MIX_ENV=prod
ENV PORT=4000

# Health check
HEALTHCHECK --interval=30s --timeout=3s --start-period=40s --retries=3 \
    CMD /app/bin/ydownload rpc ping || exit 1

# Run application
CMD ["/app/bin/ydownload", "start"]
