#!/bin/bash
# pre-pull.sh — Run the night before the seminar
# Downloads all base Docker images (~2GB total) to avoid live download delays

echo 'Pulling base images for demo...'

docker pull eclipse-temurin:21-jdk-alpine
docker pull eclipse-temurin:21-jre-alpine
docker pull node:20-alpine
docker pull nginx:alpine
docker pull postgres:16-alpine
docker pull apache/kafka:latest
docker pull obsidiandynamics/kafdrop:latest

echo ''
echo 'All images pulled. Ready for demo.'
echo ''
echo 'Verify with: docker images | grep -E "temurin|node|nginx|postgres|kafka|kafdrop"'
