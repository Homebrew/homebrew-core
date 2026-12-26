class Quien < Formula
  desc "Better WHOIS and domain intelligence toolkit"
  homepage "https://benword.com/quien-a-better-whois-and-domain-intelligence-toolkit"
  url "https://github.com/retlehs/quien/archive/refs/tags/v0.12.0.tar.gz"
  sha256 "49eef2d196a1b9c1e46c037c8fa300f6ced71c952828761fb4810ad8151e14c2"
  license "MIT"

  bottle do
    rebuild 2
    manifest_sha256 "e788ee3bfa27e5b40f713eed96f1880ae4838ef349e0df030505a4bab31448ed"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "59111a22fe1ff6b8241c2d14b6498d349134963d7beb07bcf464aef59503eb04"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "59111a22fe1ff6b8241c2d14b6498d349134963d7beb07bcf464aef59503eb04"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "59111a22fe1ff6b8241c2d14b6498d349134963d7beb07bcf464aef59503eb04"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "ca5259259e57bc984a12a98bd76523442b70884e3171dbf8acf34aac3b118042"
    sha256 cellar: :any,                 x86_64_linux:      "c98dc1fa99d760f9fc61e96067543202f0f72b5520282f4b8dc69ececcfd2eb8"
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
