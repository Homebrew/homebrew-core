class Opentofu < Formula
  desc "Drop-in replacement for Terraform. Infrastructure as Code Tool"
  homepage "https://opentofu.org/"
  url "https://github.com/opentofu/opentofu/archive/refs/tags/v1.13.14.tar.gz"
  sha256 "aa3f27f4fb16c1ed266f98d56e87deab384eb4765557341bf2349fef88e1320d"
  license "MPL-2.0"
  compatibility_version 1
  head "https://github.com/opentofu/opentofu.git", branch: "main"

  bottle do
    manifest_sha256 "18c00f0c966e0e0d885a11a53016cb8c6d15e063cc0e3701b4a94ef349c7991d"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "18a5d44260b4c57f6e176df4a902a8222425c749f58047787eaeacc0bcf5c934"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "141b2b0444f2d5c9d675d7086a82f680d4c04eb2f293ad6442f95df06ef973d4"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "83a56e419258003fef83e15f428dcdc1ac5405e5bbf1c3e835b3fd1c8d94c578"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "2cbc885990104d557a46831cdfc6b1e3ae0916e24851a81194339de0c9fd1c6b"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "7583bc0daa34dd9a3cd176eee53dcb4b8dce6093653c4458124e8e3763b2694b"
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
