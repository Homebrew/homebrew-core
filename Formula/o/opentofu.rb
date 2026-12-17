class Opentofu < Formula
  desc "Drop-in replacement for Terraform. Infrastructure as Code Tool"
  homepage "https://opentofu.org/"
  url "https://github.com/opentofu/opentofu/archive/refs/tags/v1.13.12.tar.gz"
  sha256 "f50b8eeb3b017477484ca6de1b628a0a031dac70a0b7ce585cde81c480ce2b3c"
  license "MPL-2.0"
  compatibility_version 1
  head "https://github.com/opentofu/opentofu.git", branch: "main"

  bottle do
    manifest_sha256 "2edcd7c0280391880c777a1f5301929b8d742478696a5197a0039bbc1a2790a6"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "ad8132449ea59e7352522cdff940321054c244dd39391dde060fa4184e460fa1"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "2b10f92260d4a1fdc716aa11b3617dd88a4a16512f851aaafa010127320cd1e1"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "b19e621b7eb93f1004aa4cc4737ecf8f57f28eb0f7eed63e6efcf87f2584239e"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "44dd6078b8e168c8fd1ace03998352fb82305b5f1c144da52e744150c622c345"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "55a1596f60387f21fedf8fb0d8f2f8c7c23ccf46cf84e12d5fa4f69bdf986b4e"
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
