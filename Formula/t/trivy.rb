class Trivy < Formula
  desc "Vulnerability scanner for container images, file systems, and Git repos"
  homepage "https://trivy.dev/"
  url "https://github.com/aquasecurity/trivy/archive/refs/tags/v0.77.0.tar.gz"
  sha256 "88eea432e845c9737c1954e2169c28bf70a3d30743d3c99e4d7b13677b37612f"
  license "Apache-2.0"
  compatibility_version 1
  head "https://github.com/aquasecurity/trivy.git", branch: "main"

  bottle do
    manifest_sha256 "ebbe219756cd1b64dab2ce7bafc4cdad1ca112d2d3297567f65915e508e4c928"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "3fbd13663328bc1128451e63ccc20892e9c52a203d93c069d7f92380e8d1842f"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "b57dc8d8894b6855757033678b9e3a85198770a179cf5cf4d2c386d49cd766f3"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "0cdc0c408cb55aa49ff2bb8c4129e2ae4003b1432faee39d5daf6b75418d973f"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "5f99e8d15a688014e226cc363ce973cf53f27049d11a8918c5b6aa4f199f2105"
    sha256 cellar: :any,                 x86_64_linux:      "2158f5f3942e76a50eb0931395099c0a9c6822fe401c1db96de70c39ca1767c4"
  end

  depends_on "go" => :build

  # `test do` block downloads a container image and the vulnerability DB
  allow_network_access! :test

  def fetch
    system "go", "mod", "download"
  end

  def install
    ENV["GOEXPERIMENT"] = "jsonv2"

    ldflags = %W[-X github.com/aquasecurity/trivy/pkg/version/app.ver=#{version}]
    system "go", "build", *std_go_args(ldflags:), "./cmd/trivy"
    (pkgshare/"templates").install Dir["contrib/*.tpl"]

    generate_completions_from_executable(bin/"trivy", shell_parameter_format: :cobra)
  end

  test do
    output = shell_output("#{bin}/trivy image alpine:3.10")
    assert_match(/\(UNKNOWN: \d+, LOW: \d+, MEDIUM: \d+, HIGH: \d+, CRITICAL: \d+\)/, output)

    assert_match version.to_s, shell_output("#{bin}/trivy --version")
  end
end
