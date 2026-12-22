class PolicyEngine < Formula
  desc "Unified Policy Engine"
  homepage "https://github.com/snyk/policy-engine"
  url "https://github.com/snyk/policy-engine/archive/refs/tags/v1.1.9.tar.gz"
  sha256 "a582969de0a55c411bd2cc3e49ede4129f9ade3d966b7640c5bc0978ca18b27e"
  license "Apache-2.0"
  head "https://github.com/snyk/policy-engine.git", branch: "main"

  bottle do
    manifest_sha256 "daa0aa8a2ad6244812319cf603906c4784a0632b7318d96a1e8212175283add8"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "7529266a00870cf0ddb8d015bcc36e93eae5b827d40d1cd20b8ad9571111f48a"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "7529266a00870cf0ddb8d015bcc36e93eae5b827d40d1cd20b8ad9571111f48a"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "7529266a00870cf0ddb8d015bcc36e93eae5b827d40d1cd20b8ad9571111f48a"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "32bf44acbd1847aafed0a615baa99880aeaeb4895005d702bcccea21edfcdd32"
    sha256 cellar: :any,                 x86_64_linux:      "969303e42a31bb9bbc0eec6e73ff1fc0d3c5256fe5135b7fc0a6bad782646998"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = "-X github.com/snyk/policy-engine/pkg/version.Version=#{version}"
    system "go", "build", *std_go_args(ldflags:)

    generate_completions_from_executable(bin/"policy-engine", shell_parameter_format: :cobra)
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/policy-engine version")

    (testpath/"infra/test.tf").write <<~HCL
      resource "aws_s3_bucket" "foo-bucket" {
        region        = "us-east-1"
        bucket        = "test"
        acl           = "public-read"
        force_destroy = true

        versioning {
          enabled = true
        }
      }
    HCL

    assert_match "\"rule_results\": []", shell_output("#{bin}/policy-engine run infra")
  end
end
