class Opkssh < Formula
  desc "Enables SSH to be used with OpenID Connect"
  homepage "https://eprint.iacr.org/2023/296"
  url "https://github.com/openpubkey/opkssh/archive/refs/tags/v0.21.0.tar.gz"
  sha256 "ae5e4a80624bd9bf92cef340d4d6e7dfdb19d8e9004b333948a3af77ab3e9707"
  license "Apache-2.0"
  head "https://github.com/openpubkey/opkssh.git", branch: "main"

  bottle do
    manifest_sha256 "c16216f0b269340e89ac52926a8dce64d8a142ff633af077b12203546da78309"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "cdb4e4bb841e9b91317f8f03bf61e58c95af5af873a0de2eb85ae8ae4fbc12e0"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "cdb4e4bb841e9b91317f8f03bf61e58c95af5af873a0de2eb85ae8ae4fbc12e0"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "cdb4e4bb841e9b91317f8f03bf61e58c95af5af873a0de2eb85ae8ae4fbc12e0"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "75367aa261858007ffe31603aa5c0ff6e7bb204f6cff0bfe64da9f8eecf765c7"
    sha256 cellar: :any,                 x86_64_linux:      "6ca0cc03a4654ed1dc491be9a11f7159543ee12b3587faf00afbd8b4d33bfb9d"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args(ldflags: "-X main.Version=#{version}")
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/opkssh --version")

    output = shell_output("#{bin}/opkssh add brew brew brew 2>&1", 1)
    assert_match "Failed to add to policy", output
  end
end
