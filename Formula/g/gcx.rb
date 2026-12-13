class Gcx < Formula
  desc "CLI for managing Grafana Cloud resources"
  homepage "https://github.com/grafana/gcx"
  url "https://github.com/grafana/gcx/archive/refs/tags/v1.10.0.tar.gz"
  sha256 "e3f405927675e8e95c4bffc02e12a6c028457bb5ea860b40add307e949cfea67"
  license "Apache-2.0"
  head "https://github.com/grafana/gcx.git", branch: "main"

  bottle do
    manifest_sha256 "e81af801457be0ab4c63a8f0e0d9cd4890630dfe2ea009b2c377b754fc279da5"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "f419550246fd956860b5430c3f054781f4edd5fed464789c8ed98dd6422433c1"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "d4f15a6acb3d0b5e006559478c6af1e709f1a5f1aea01880d75b9f476488bbc1"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "458caf22422e247bf6b7a36753e55b14927919611173748d08a0724c656f478e"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "f53ce8f9921b3ab273e46f5b682cd059bfd39698a56a47935ac9e9df43b1ba56"
    sha256 cellar: :any,                 x86_64_linux:      "26b81ebbdfcb55ce0692e3854b5e83ccb1fb06aa1f6cd7437edbd8bd7cb42b20"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args(ldflags: :goreleaser), "./cmd/gcx"

    generate_completions_from_executable(bin/"gcx", shell_parameter_format: :cobra)
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/gcx --version")

    system bin/"gcx", "config", "set", "stacks.test.grafana.server", "https://grafana.example.net"
    assert_match "https://grafana.example.net", shell_output("#{bin}/gcx config view")

    assert_match "unknown output format", shell_output("#{bin}/gcx commands --output bogus 2>&1", 1)
  end
end
