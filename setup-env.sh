#!/bin/bash
# setup-env.sh — Run before the seminar to verify everything is ready

set -e

echo '=== Seminar Pre-Flight Checklist ==='
echo ''

# 1. Docker Desktop
echo -n '1. Docker Desktop: '
if docker info > /dev/null 2>&1; then
    echo 'RUNNING'
else
    echo 'NOT RUNNING — start Docker Desktop first!'
    exit 1
fi

# 2. Docker images
echo '2. Pre-pulled images:'
IMAGES=("eclipse-temurin:21-jdk-alpine" "eclipse-temurin:21-jre-alpine" "node:20-alpine" "nginx:alpine" "postgres:16-alpine" "apache/kafka:latest" "obsidiandynamics/kafdrop:latest")
ALL_PULLED=true
for img in "${IMAGES[@]}"; do
    if docker image inspect "$img" > /dev/null 2>&1; then
        echo "   OK  $img"
    else
        echo "   MISSING  $img"
        ALL_PULLED=false
    fi
done
if [ "$ALL_PULLED" = false ]; then
    echo '   --> Run ./pre-pull.sh to download missing images'
fi

# 3. Git initialized in demo dirs (auto-init if missing)
echo '3. Git repos:'
for dir in Demo-Act1 Demo-Act2 Demo-Act3+4; do
    if [ -d "$dir/.git" ]; then
        echo "   OK  $dir"
    else
        (cd "$dir" && git init -q)
        echo "   INIT  $dir (just initialized)"
    fi
done

# 4. CLAUDE.md in Act 3+4
echo -n '4. CLAUDE.md in Demo-Act3+4: '
if [ -f "Demo-Act3+4/CLAUDE.md" ]; then
    echo 'PRESENT'
else
    echo 'MISSING'
fi

# 5. Claude Code installed
echo -n '5. Claude Code: '
if command -v claude > /dev/null 2>&1; then
    echo "INSTALLED ($(claude --version 2>/dev/null || echo 'version unknown'))"
else
    echo 'NOT FOUND — install with: npm install -g @anthropic-ai/claude-code'
fi

# 6. Agent Teams env var
echo -n '6. Agent Teams flag: '
if [ -n "$CLAUDE_CODE_EXPERIMENTAL_AGENT_TEAMS" ]; then
    echo "SET ($CLAUDE_CODE_EXPERIMENTAL_AGENT_TEAMS)"
else
    echo 'NOT SET'
    echo '   --> Run: export CLAUDE_CODE_EXPERIMENTAL_AGENT_TEAMS=1'
fi

# 7. Port availability
echo '7. Port availability:'
for port in 3000 5432 8080 9000 9092; do
    if lsof -i :$port > /dev/null 2>&1; then
        echo "   BUSY  :$port — something is already using this port"
    else
        echo "   FREE  :$port"
    fi
done

echo ''
echo '=== Checklist complete ==='
