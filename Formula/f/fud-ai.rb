class FudAi < Formula
  desc "Calorie tracker for your browser and terminal, with your own AI"
  homepage "https://www.fud-ai.app/"
  url "https://github.com/apoorvdarshan/fud-ai/releases/download/computer-v2.4.0/fud-ai-2.4.0-source.tar.gz"
  sha256 "beaee832f78d34c55c01796778a44f1a53b80aa900deae6459c2ebd55f9427cd"
  license "MIT"

  livecheck do
    url :stable
    regex(/^computer-v(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "daa5533e2771946c41fe9b28de2f3805fa145b4bd598b61607cc659ba44ead15"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "4442fe3910392fbf249014fe86612e2d7d909629d6f6c0eab14b71864bec8270"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "8689787acc0d4d59d644a0392b143796895a1662b0ab24ed129022b2029d775a"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "2e539e8f05cae598a7a75122506be5279b6bd37beb78db8628d39e5af7bbed03"
    sha256 cellar: :any,                 arm64_linux:       "5f5c68d671f5a158b679186212d40a59719eacf789e6c0bba91bbcb3d12d94ee"
    sha256 cellar: :any,                 x86_64_linux:      "bf8f1c3ab22a80b0f34fa9bb448f83f1e8a3d194519578f56e48a3615817a3d3"
  end

  depends_on "pkgconf" => :build
  depends_on "rust" => :build

  uses_from_macos "sqlite"

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    ENV["LIBSQLITE3_SYS_USE_PKG_CONFIG"] = "1"

    system "cargo", "install", *std_cargo_args(path: "crates/cli")
    generate_completions_from_executable(bin/"fud-ai", "completions")
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/fud-ai --version")

    requests = <<~JSON
      {"jsonrpc":"2.0","id":1,"method":"initialize","params":{"protocolVersion":"2025-11-25","capabilities":{},"clientInfo":{"name":"brew","version":"1"}}}
      {"jsonrpc":"2.0","method":"notifications/initialized"}
      {"jsonrpc":"2.0","id":2,"method":"tools/list"}
    JSON
    assert_match "log_meal", pipe_output(bin/"fud-ai", requests, 0)
  end
end
