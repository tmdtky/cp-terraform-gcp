/************************************************************
media-compressor
************************************************************/
resource "aws_sfn_state_machine" "media_compressor" {
  name     = "media-compressor-${var.env}"
  region   = "ap-northeast-1"
  role_arn = var.media_compressor.role_arn
  type     = "STANDARD"
  definition = jsonencode({
    Comment       = "A description of my state machine"
    QueryLanguage = "JSONata"
    StartAt       = "Map"
    States = {
      Map = {
        ItemProcessor = {
          ProcessorConfig = {
            Mode = "INLINE"
          }
          StartAt = "AssignInput"
          States = {
            AssignInput = {
              Assign = {
                input = "{% $states.input %}"
              }
              Next = "WhichMediaType"
              Type = "Pass"
            }
            CompressImage = {
              Arguments = {
                FunctionName = "arn:aws:lambda:ap-northeast-1:${var.aws_account_id}:function:media-compressor-compress-image-${var.env}:$LATEST"
                Payload = {
                  originalImageUrl = "{% $states.input.originalMediaUrl %}"
                }
              }
              Catch = [{
                ErrorEquals = ["States.ALL"]
                Next        = "HandleError"
                Output = {
                  errorMessage = "{% $parse($states.errorOutput.Cause).errorMessage %}"
                }
              }]
              Next = "Format"
              Output = {
                compressedMediaUrl = "{% $states.result.Payload.compressedImageUrl %}"
              }
              Resource = "arn:aws:states:::lambda:invoke"
              Type     = "Task"
            }
            CompressVideo = {
              Arguments = {
                Cluster    = "arn:aws:ecs:ap-northeast-1:${var.aws_account_id}:cluster/cloud-pratica-backend-${var.env}"
                LaunchType = "FARGATE"
                NetworkConfiguration = {
                  AwsvpcConfiguration = {
                    AssignPublicIp = "DISABLED"
                    SecurityGroups = [var.media_compressor.compress_video_security_group_id]
                    Subnets        = var.private_subnet_ids
                  }
                }
                Overrides = {
                  ContainerOverrides = [{
                    Environment = [{
                      Name  = "ORIGINAL_VIDEO_URL"
                      Value = "{% $states.input.originalMediaUrl %}"
                      }, {
                      Name  = "SF_TASK_TOKEN"
                      Value = "{% $states.context.Task.Token %}"
                    }]
                    Name = "app"
                  }]
                }
                TaskDefinition = "arn:aws:ecs:ap-northeast-1:${var.aws_account_id}:task-definition/media-compressor-compress-video-${var.env}"
              }
              Catch = [{
                ErrorEquals = ["States.ALL"]
                Next        = "HandleError"
                Output = {
                  errorMessage = "{% $states.errorOutput.Cause %}"
                }
              }]
              Comment = "video"
              Next    = "Format"
              Output = {
                compressedMediaUrl = "{% $states.result.compressedVideoUrl %}"
              }
              Resource       = "arn:aws:states:::ecs:runTask.waitForTaskToken"
              TimeoutSeconds = 300
              Type           = "Task"
            }
            Format = {
              End = true
              Output = {
                compressedMediaUrl = "{% $exists($states.input.compressedMediaUrl) ? $states.input.compressedMediaUrl : null %}"
                errorMessage       = "{% $exists($states.input.errorMessage) ? $states.input.errorMessage : null %}"
                input              = "{% $input %}"
                status             = "{% $exists($states.input.errorMessage) ? 'failed' : 'success' %}"
              }
              Type = "Pass"
            }
            HandleError = {
              Next = "Format"
              Type = "Pass"
            }
            WhichMediaType = {
              Choices = [{
                Comment   = "image"
                Condition = "{% $states.input.mediaType = 'image' %}"
                Next      = "CompressImage"
                }, {
                Comment   = "video"
                Condition = "{% $states.input.mediaType = 'video' %}"
                Next      = "CompressVideo"
              }]
              Default = "HandleError"
              Output = {
                errorMessage = "invalid extension"
              }
              Type = "Choice"
            }
          }
        }
        Items = "{% $states.input.files %}"
        Next  = "NotifyResult"
        Type  = "Map"
      }
      NotifyResult = {
        Arguments = {
          FunctionName = "arn:aws:lambda:ap-northeast-1:${var.aws_account_id}:function:media-compressor-notify-result-${var.env}:$LATEST"
          Payload = {
            executionId = "{% $states.context.Execution.Id %}"
            results     = "{% $states.input %}"
          }
        }
        End      = true
        Resource = "arn:aws:states:::lambda:invoke"
        Retry = [{
          BackoffRate     = 2
          ErrorEquals     = ["Lambda.ServiceException", "Lambda.AWSLambdaException", "Lambda.SdkClientException", "Lambda.TooManyRequestsException"]
          IntervalSeconds = 1
          JitterStrategy  = "FULL"
          MaxAttempts     = 3
        }]
        Type = "Task"
      }
    }
  })
}
