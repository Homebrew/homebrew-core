class Labctl < Formula
  desc "CLI tool for interacting with iximiuz labs and playgrounds"
  homepage "https://labs.iximiuz.com/playgrounds"
  url "https://github.com/iximiuz/labctl/archive/refs/tags/v0.1.129.tar.gz"
  sha256 "3bb57876e909efaff6f5a95c4b511f3c9befbebe5aeeb09aa5a34ed3506a4706"
  license "Apache-2.0"

  bottle do
    manifest_sha256 "c2d90706bcda01faa5e296050b91ccc4897ce07e3b948acb2df63b324606c21c"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "1a35347e9bfdedbd57e0d7da52ed8618f29c66a325e814700fa1d584dbb2eda8"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "1a35347e9bfdedbd57e0d7da52ed8618f29c66a325e814700fa1d584dbb2eda8"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "1a35347e9bfdedbd57e0d7da52ed8618f29c66a325e814700fa1d584dbb2eda8"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "735fed01acb2ba1b5c74374376a23f383e3bac85f6a4189dac851ae56a1fcc6a"
    sha256 cellar: :any,                 x86_64_linux:      "80b4f7cd48eae608d9135cdc26f82c572edb164d6fc28d8089cb0f7df52d9ea6"
  end

  depends_on "go" => :build

  allow_network_access! :test

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = %W[
      -X main.version=#{version}
      -X main.commit=#{tap.user}
      -X main.date=#{time.iso8601}
    ]
    system "go", "build", *std_go_args(ldflags:)
    generate_completions_from_executable(bin/"labctl", shell_parameter_format: :cobra)
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/labctl --version")

    assert_match "Not logged in.", shell_output("#{bin}/labctl auth whoami 2>&1")
    assert_match "authentication required.", shell_output("#{bin}/labctl playground list 2>&1", 1)
  end
end
