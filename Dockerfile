FROM python:3.12-slim

# Install system dependencies
RUN apt-get update && apt-get install -y \
    build-essential \
    curl \
    git \
    vim \
    nano \
    tree \
    && rm -rf /var/lib/apt/lists/*

# Install ttyd
RUN curl -L https://github.com/tsl0922/ttyd/releases/download/1.7.4/ttyd.x86_64 -o /usr/local/bin/ttyd \
    && chmod +x /usr/local/bin/ttyd

# Install your CLI tool from PyPI
RUN pip install --no-cache-dir scaffold-cli

# Create workspace directory
RUN mkdir -p /workspace
WORKDIR /workspace

# Add welcome message
RUN echo 'echo "\n🚀 Welcome to Scaffold CLI Playground!\n"' >> /root/.bashrc && \
    echo 'echo "Type '\''scaffold --help'\'' to see available commands\n"' >> /root/.bashrc && \
    echo 'echo "Try: scaffold new my-project\n"' >> /root/.bashrc

# Expose ttyd port
EXPOSE 7681

# Start ttyd with bash
# -W: writable terminal, -t: set terminal type, -p: port
CMD ["ttyd", "-W", "-t", "theme=monokai", "-p", "7681", "bash"]