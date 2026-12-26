class Quien < Formula
  desc "Better WHOIS and domain intelligence toolkit"
  homepage "https://benword.com/quien-a-better-whois-and-domain-intelligence-toolkit"
  url "https://github.com/retlehs/quien/archive/refs/tags/v0.12.0.tar.gz"
  sha256 "49eef2d196a1b9c1e46c037c8fa300f6ced71c952828761fb4810ad8151e14c2"
  license "MIT"

  bottle do
    rebuild 1
    manifest_sha256 "edc166c6f82bd1147c6b04c0b98d28649e58ba03b4ab4be0ffc755490e4fb67d"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "e40b074508e337a543d52dc951b629b00f24116b0f6f8b9ef9064185ba61bd62"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "e40b074508e337a543d52dc951b629b00f24116b0f6f8b9ef9064185ba61bd62"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "e40b074508e337a543d52dc951b629b00f24116b0f6f8b9ef9064185ba61bd62"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "8c2fe6985ce0366beb44b182d0f82bfb4af8cd7bc9bc9b9e2bd60fd1b1aaaa80"
    sha256 cellar: :any,                 x86_64_linux:      "70378c34f30e4afe93addc42bd4358a32d78bfe4372becfddf20ccecd342ab0e"
  end

  depends_on "go" => :build

  allow_network_access! :test

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args(ldflags: :goreleaser)
    generate_completions_from_executable(bin/"quien", shell_parameter_format: :cobra)
  end

  test do
    require "expect"
    require "pty"

    assert_match version.to_s, shell_output("#{bin}/quien --version")

    PTY.spawn(bin/"quien", "google.com") do |r, w, pid|
      r.expect "Org *Google LLC"
      w.write "s"
      r.expect "Issuer *Google Trust Services"
    rescue Errno::EIO
      # GNU/Linux raises EIO when read is done on closed pty
    ensure
      Process.kill("TERM", pid)
      Process.wait(pid)
    end
  end
end
