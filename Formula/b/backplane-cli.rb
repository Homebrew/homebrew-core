class BackplaneCli < Formula
  desc "CLI for interacting with the OpenShift Backplane API"
  homepage "https://github.com/openshift/backplane-cli"
  url "https://github.com/openshift/backplane-cli/archive/refs/tags/v1.1.1.tar.gz"
  sha256 "231d773fdb7d0e5d892c4108227cc388be6c84ab5fcabe9b1f10a52b231678b0"
  license "Apache-2.0"
  head "https://github.com/openshift/backplane-cli.git", branch: "main"

  bottle do
    manifest_sha256 "3843a4d7e5ae61170030c6980e4dbbdb4df073170aa4057740448d718a70b92f"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "6a571384a42a92185c0603c3818641311130ebd7f598221d12dcf0ccf339e291"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "f1665321c7b0ea079b2ae2c7fc6e4b371c58125125957e6953ca1aee74a78161"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "8b26255e55d57df767c103fc09e7ac082dbf8db1ec9c57dbfb6dd71a360b43de"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "3901cd079a609513e29d176017ef3a1b59b08d8053d0f3f7f9325f9bb27f09d5"
    sha256 cellar: :any,                 x86_64_linux:      "75edbd8b60c23e7a2e7e97f590500f30070bf65d78d2ca1ffa3fc8765996c623"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = %W[-X github.com/openshift/backplane-cli/pkg/info.Version=#{version}]
    system "go", "build", *std_go_args(ldflags:, output: bin/"ocm-backplane"), "./cmd/ocm-backplane"
    generate_completions_from_executable(bin/"ocm-backplane", shell_parameter_format: :cobra)
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/ocm-backplane version")

    # Verify config set persists to disk
    ENV["BACKPLANE_CONFIG"] = testpath/"config.json"
    system bin/"ocm-backplane", "config", "set", "url", "https://test.example.com"
    config_json = JSON.parse(File.read(testpath/"config.json"))
    assert_equal "https://test.example.com", config_json["url"]
  end
end
