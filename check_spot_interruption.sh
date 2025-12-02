#!/bin/bash

while true; do
    # IMDSv2 토큰 발급
    TOKEN=$(curl -s -X PUT "http://169.254.169.254/latest/api/token" \
        -H "X-aws-ec2-metadata-token-ttl-seconds: 21600")

    # Rebalance Recommendation 체크
    REBALANCE=$(curl -s -H "X-aws-ec2-metadata-token: $TOKEN" \
        http://169.254.169.254/latest/meta-data/events/recommendations/rebalance)

    # Interruption Notice 체크 (2분 전)
    INTERRUPTION=$(curl -s -H "X-aws-ec2-metadata-token: $TOKEN" \
        http://169.254.169.254/latest/meta-data/spot/instance-action)

    TIMESTAMP=$(date '+%Y-%m-%d %H:%M:%S')

    if [[ $REBALANCE != *"404"* ]] && [[ -n $REBALANCE ]]; then
        echo "[$TIMESTAMP] ⚠️  REBALANCE SIGNAL DETECTED (30분 목표)"
        echo "$REBALANCE"
        # 여기에 체크포인트 저장 로직 추가
    fi

    if [[ $INTERRUPTION != *"404"* ]] && [[ -n $INTERRUPTION ]]; then
        echo "[$TIMESTAMP] 🚨 INTERRUPTION WARNING (2분 전)"
        echo "$INTERRUPTION"
        # 여기에 긴급 종료 로직 추가
        break
    fi

    sleep 5
done
