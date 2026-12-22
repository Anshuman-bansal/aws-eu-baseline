terraform {
  required_version = ">= 1.11.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }

  # No backend block on the first run: state is local until the bucket exists.
  # docs/bootstrap.md shows how to move it into S3 afterwards.
}
