import json

def lambda_handler(event, context):
    return {
        "statusCode": 200,
        "body": json.dumps({"mensaje": "¡Hola desde Lambda desplegada con Terraform y GitHub Actions!"})
    }

