#!/bin/bash
# Ayudas para la demo conjunta (P3 + opcionales + P4). Uso: ./demo.sh <orden>
source /Users/adrianql5/Desktop/COMPNU/3_Practica/ids.env
ASG=ASG-Adrian

ids() { aws ec2 describe-instances --filters Name=tag:aws:autoscaling:groupName,Values=$ASG Name=instance-state-name,Values=running \
          --query 'Reservations[].Instances[].InstanceId' --output text | tr '\t' ' '; }

case "$1" in
  estado)   # instancias, salud en el TG y alarmas
    aws ec2 describe-instances --filters Name=tag:aws:autoscaling:groupName,Values=$ASG Name=instance-state-name,Values=pending,running \
      --query 'Reservations[].Instances[].[InstanceId,Placement.AvailabilityZone,PrivateIpAddress]' --output table
    aws elbv2 describe-target-health --target-group-arn $TG --query 'TargetHealthDescriptions[].[Target.Id,TargetHealth.State]' --output text
    aws cloudwatch describe-alarms --alarm-name-prefix Alarma --query 'MetricAlarms[].[AlarmName,StateValue,ActionsEnabled]' --output text ;;
  web)      # 8 peticiones al ALB
    for i in $(seq 1 8); do curl -s http://$DNS/ | grep -oE '(Instance ID|Zone|Hostname): [^<]*' | tr '\n' ' '; echo; done ;;
  opc1)     # 4 instancias (una en us-east-1d) sin que la alarma baja las quite
    aws cloudwatch disable-alarm-actions --alarm-names "Alarma carga baja CPU"
    aws autoscaling set-desired-capacity --auto-scaling-group-name $ASG --desired-capacity 4 ;;
  alarmas-on)
    aws cloudwatch enable-alarm-actions --alarm-names "Alarma carga baja CPU" "Alarma carga alta CPU" ;;
  nat-up)   # NAT regional + ruta (necesario para SSM)
    NAT=$(aws ec2 create-nat-gateway --vpc-id $VPC --availability-mode regional \
      --tag-specifications 'ResourceType=natgateway,Tags=[{Key=Name,Value=NGW-Regional-Adrian}]' --query NatGateway.NatGatewayId --output text)
    sed -i '' "s/^NAT=.*/NAT=$NAT/" /Users/adrianql5/Desktop/COMPNU/3_Practica/ids.env
    until [ "$(aws ec2 describe-nat-gateways --nat-gateway-ids $NAT --query 'NatGateways[0].State' --output text)" = available ]; do sleep 10; done
    aws ec2 create-route --route-table-id $PRIVRT --destination-cidr-block 0.0.0.0/0 --nat-gateway-id $NAT >/dev/null && echo "NAT $NAT listo" ;;
  nat-down)
    aws ec2 delete-route --route-table-id $PRIVRT --destination-cidr-block 0.0.0.0/0
    aws ec2 delete-nat-gateway --nat-gateway-id $NAT --query NatGatewayId --output text ;;
  estres-on)  # requiere nat-up
    aws ssm send-command --instance-ids $(ids) --document-name AWS-RunShellScript \
      --parameters 'commands=["for k in 1 2 3 4; do nohup setsid sh -c \"yes > /dev/null\" >/dev/null 2>&1 & done"]' --query Command.CommandId --output text ;;
  estres-off)
    aws ssm send-command --instance-ids $(ids) --document-name AWS-RunShellScript --parameters 'commands=["pkill yes; true"]' --query Command.CommandId --output text ;;
  actividad)
    aws autoscaling describe-scaling-activities --auto-scaling-group-name $ASG --max-items 6 --query 'Activities[].[StartTime,Description]' --output text ;;
  deploy)   # P4: sube index.php y vigila que todo sea 200
    ( for i in $(seq 1 60); do curl -s -o /dev/null -w "%{http_code}\n" http://$DNS/; sleep 0.5; done | sort | uniq -c ) &
    sleep 3; aws s3 cp /Users/adrianql5/Desktop/COMPNU/4_Practica/web/index.php s3://$BUCKET/index.php; wait ;;
  logs)     # últimas líneas de la Lambda
    aws logs tail /aws/lambda/$FN --since 30m | grep -E 'Desplegado|REPORT|ERROR' | tail -6 ;;
  *) echo "Órdenes: estado web opc1 alarmas-on nat-up nat-down estres-on estres-off actividad deploy logs" ;;
esac
