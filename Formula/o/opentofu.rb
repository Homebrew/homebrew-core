class Opentofu < Formula
  desc "Drop-in replacement for Terraform. Infrastructure as Code Tool"
  homepage "https://opentofu.org/"
  url "https://github.com/opentofu/opentofu/archive/refs/tags/v1.13.13.tar.gz"
  sha256 "a2c28128e38dabc5f0bf9c3de4ae02128cc9cf9be47b041ecfcc77b1d48e35b7"
  license "MPL-2.0"
  compatibility_version 1
  head "https://github.com/opentofu/opentofu.git", branch: "main"

  bottle do
    manifest_sha256 "90914e00ab825c4f95561ab9b8d0542a4b6788a26cf521b189031c9f1b878741"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "713f553f8b22e41d7113d5f5c1f7fd79f28c536c4d39548589dc43749061b92f"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "fa6dd1f28392fb195ee37862258b2190e4aae9389dde66c788c5f1f41e4f7765"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "9dd85a07a59f902ef2fe224e6074a3a088a9de3b4f8738cb88ba09e0d572b5db"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "2b32f9008cf236c0c1adfbdb6a95c9706a38e1564899d5f1573455d753198356"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "c009b5d03e29725396a5b0cd0c45471f5fd0276b57618ae7a1bebbb8d37a9f60"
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
