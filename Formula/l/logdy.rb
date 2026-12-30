class Logdy < Formula
  desc "Web based real-time log viewer"
  homepage "https://logdy.dev"
  url "https://github.com/logdyhq/logdy-core/archive/refs/tags/v0.23.2.tar.gz"
  sha256 "ad173370d1da9a0bd11da06a833f4b4b7f1fd5dfb86aa0cf5b6afdd905a7368b"
  license "Apache-2.0"
  head "https://github.com/logdyhq/logdy-core.git", branch: "main"

  bottle do
    manifest_sha256 "9d44bb7b6c5d19c64be892ebce9b1116cd23837934d630ed5da6f88bb41174a8"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "7281da70b1608f0a6a1ad7499fb01f5ba49fd115e8aadfdb161fdfd429ac8835"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "7281da70b1608f0a6a1ad7499fb01f5ba49fd115e8aadfdb161fdfd429ac8835"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "7281da70b1608f0a6a1ad7499fb01f5ba49fd115e8aadfdb161fdfd429ac8835"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "ef55e76e58f2ab9198b6c870a8ad2c49115468c0c6c8286ff6085a35dfda375f"
    sha256 cellar: :any,                 x86_64_linux:      "0a878b9014e818ad1636a059750f54177fa865f5fa674fe8344dd384515e51e5"
  end

  depends_on "go" => :build

  allow_network_access! :test

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args(ldflags: "-X main.Version=#{version}")

    generate_completions_from_executable(bin/"logdy", shell_parameter_format: :cobra)
  end

  test do
    port = free_port
    r, _, pid = PTY.spawn("#{bin}/logdy stdin --port=#{port}")
    assert_match "Listen to stdin (from pipe)", r.readline
  ensure
    Process.kill("TERM", pid)
  end
end
