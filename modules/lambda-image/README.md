# lambda-image

Reusable module for a Lambda function that runs from a container image.

## What it creates

- Execution role `<name>-exec`, assumable by Lambda only
- Log group `/aws/lambda/<name>` with a retention period
- Inline role policy `logs`, which allows writing to that log group only
- The Lambda function `<name>`

It creates no triggers and grants no other permissions. The caller adds those, using the `role_name` and `function_arn` outputs.

## Image version

`image_uri` is only the image the function is **created** with. After that, the image version is deployed by the service's release workflow, and Terraform ignores changes to it. Changing `image_uri` here does not update an existing function.

## Inputs

| Name | Type | Default | Description |
|---|---|---|---|
| `name` | `string` | required | Function name; role and log group names derive from it |
| `image_uri` | `string` | required | Image the function is created with |
| `architecture` | `string` | `"arm64"` | Instruction set architecture of the image |
| `timeout` | `number` | `30` | Maximum run time of one invocation, in seconds |
| `memory_size` | `number` | `256` | Memory, in MB |
| `environment_variables` | `map(string)` | `{}` | Environment variables for the function |
| `log_retention_in_days` | `number` | `14` | Days to keep logs |
| `tags` | `map(string)` | `{}` | Tags for the role, log group and function |

## Outputs

| Name | Description |
|---|---|
| `function_name` | Name of the Lambda function |
| `function_arn` | ARN of the Lambda function |
| `role_name` | Name of the execution role |
| `role_arn` | ARN of the execution role |
| `log_group_name` | Name of the log group |
