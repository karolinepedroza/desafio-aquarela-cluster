resource "aws_iam_user" "desafio_aquarela" {
  name = "desafio_aquarela"
  tags = {
    Project = "desafio-aquarela"
  }
}

resource "aws_iam_access_key" "desafio_aquarela" {
  user = aws_iam_user.desafio_aquarela.name
}

output "desafio_aquarela_access_key_id" {
  value       = aws_iam_access_key.desafio_aquarela.id
  description = "Access key ID user cluster admin"
  sensitive   = true
}

output "desafio_aquarela_secret_access_key" {
  value       = aws_iam_access_key.desafio_aquarela.secret
  description = "Access key secret user cluster admin"
  sensitive   = true
}
