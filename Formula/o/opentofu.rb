class Opentofu < Formula
  desc "Drop-in replacement for Terraform. Infrastructure as Code Tool"
  homepage "https://opentofu.org/"
  url "https://github.com/opentofu/opentofu/archive/refs/tags/v1.13.11.tar.gz"
  sha256 "339a47d8f961b4ee4c9ff6c0b3371679419646fa8ecfebdbe4177ff994ba5bc1"
  license "MPL-2.0"
  compatibility_version 1
  head "https://github.com/opentofu/opentofu.git", branch: "main"

  bottle do
    manifest_sha256 "de66da8cb8b504ba73d030fd18ed9c263627f50ffc6e3dc7b4bdebf4a0fd6b27"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "2db39722b59c791cea65f0fb0f009b17458cbfb0f0ec3eab72d611891d6f9d6c"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "4dc43ee0add343a9fdd0b4ae7a78e6bdeb84ee591427975d8ea17c17916adce5"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "6fb08ed98bc65d5a763fadf9c25880f603e1bd17cfff6eac88a6efd3c064e1da"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "d6e58effb356367faa6050c19ab8d8385e57740e46117dbaa94e61e26b230573"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "5e77f7e8360e75cd53af10ab4a4dd65f105ebb13de99fcd587ae1469dc473f4e"
  end

  depends_on "go" => :build

  conflicts_with "tenv", "tofuenv", because: "both install tofu binary"

  # `test do` block downloads a provider from the OpenTofu registry
  allow_network_access! :test

  def fetch
    system "go", "mod", "download"
  end

  def install
    ENV["CGO_ENABLED"] = OS.mac? ? "1" : "0"
    ldflags = "-X github.com/opentofu/opentofu/version.dev=no"
    system "go", "build", *std_go_args(output: bin/"tofu", ldflags:), "./cmd/tofu"

    generate_completions_from_executable(bin/"tofu", "completion")
  end

  test do
    (testpath/"minimal.tf").write <<~HCL
      variable "aws_region" {
        default = "us-west-2"
      }

      variable "aws_amis" {
        default = {
          eu-west-1 = "ami-b1cf19c6"
          us-east-1 = "ami-de7ab6b6"
          us-west-1 = "ami-3f75767a"
          us-west-2 = "ami-21f78e11"
        }
      }

      # Specify the provider and access details
      provider "aws" {
        access_key = "this_is_a_fake_access"
        secret_key = "this_is_a_fake_secret"
        region     = var.aws_region
      }

      resource "aws_instance" "web" {
        instance_type = "m1.small"
        ami           = var.aws_amis[var.aws_region]
        count         = 4
      }
    HCL

    system bin/"tofu", "init"
    system bin/"tofu", "graph"
  end
end
