class Netbird < Formula
  desc "Securely connects across any network with one identity-based platform"
  homepage "https://netbird.io"
  url "https://github.com/netbirdio/netbird/archive/refs/tags/v0.86.1.tar.gz"
  sha256 "86c480dff8c23c5cf39f7341a8cf8871ac9ec0fe953b8f470ec8cdb250598741"
  license "BSD-3-Clause"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "71d40d7f290061eda4c8cec4c93448f0fe9a68379b4ef9f871c3ba86499bc1f3"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "8848bc6b146b891d0cf092361b0032eb83c560cd778357e5f6eeddc75cd55d8e"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "8848bc6b146b891d0cf092361b0032eb83c560cd778357e5f6eeddc75cd55d8e"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "8848bc6b146b891d0cf092361b0032eb83c560cd778357e5f6eeddc75cd55d8e"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "79b7fbb7d79eae3a66d650487474b2436856043cbabf0d0d6cead046742969dc"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "81953b218c79ec7272c521f99c98c5d96600a8d24aaeabc71d6f97d2ffbc332e"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ENV["CGO_ENABLED"] = "0"
    ldflags = %W[
      -X github.com/netbirdio/netbird/version.version=#{version}
      -X main.commit=NONE
      -X main.date=#{time.iso8601}
      -X main.builtBy=#{tap.user}
    ]
    system "go", "build", *std_go_args(ldflags:), "./client"
    generate_completions_from_executable(bin/"netbird", shell_parameter_format: :cobra)
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/netbird version")
    status_output = shell_output("#{bin}/netbird status --daemon-addr unix://#{testpath}/netbird.sock 2>&1", 1)
    assert_match "failed to connect to {Addr: \"#{testpath}/netbird.sock\"", status_output
  end
end
