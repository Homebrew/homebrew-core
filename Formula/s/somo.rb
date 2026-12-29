class Somo < Formula
  desc "Human-friendly alternative to netstat for socket and port monitoring"
  homepage "https://github.com/theopfr/somo"
  url "https://github.com/theopfr/somo/archive/refs/tags/v1.4.1.tar.gz"
  sha256 "f9774698b28e6b1ce3d403108c17e7f77165dedbec57304eb285225ba495a648"
  license "MIT"

  bottle do
    manifest_sha256 "6f3b1428c6555f1367c0de5daa7a79d74e8b01b2a4ddf16e0a8b508b396f7957"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "ad46b12dc0a1f43c008e984e80f2f45e1a1e60e4e7210530583d8ea5c40fca85"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "14d9dc6756a63e6cf0d8ce52edc7b19c9a5babee261b51bead9a7df5a0ec4d71"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "4fa23ee2f9ed8192b8822ffedabda35394ad434a382b101816dd996d5b64e774"
    sha256 cellar: :any,                 arm64_linux:       "257d9540c96b45708bf0605834160acdfd530733e62c15366c9d6fd3c23913f4"
    sha256 cellar: :any,                 x86_64_linux:      "52cc972fc5d6f29fad613079886a95712bd56118c3c7c6f4561a33a60ca828a9"
  end

  depends_on "rust" => :build

  # `test do` block binds a local port.
  allow_network_access! :test

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args
    generate_completions_from_executable(bin/"somo", "generate-completions")
  end

  test do
    port = free_port
    TCPServer.open("localhost", port) do |_server|
      output = JSON.parse(shell_output("#{bin}/somo --json --port #{port}"))
      assert_equal port.to_s, output.first["local_port"]
    end
  end
end
