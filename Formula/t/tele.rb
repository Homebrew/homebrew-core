class Tele < Formula
  desc "Telegram client for the terminal: a keyboard-first TUI and a CLI"
  homepage "https://github.com/sorokin-vladimir/tele"
  url "https://github.com/sorokin-vladimir/tele/archive/refs/tags/v2.1.6.tar.gz"
  sha256 "17046f33991b2226ecad8e55713996cb9d5ab08585cc502868b48282b7d29a29"
  license "GPL-3.0-only"

  bottle do
    manifest_sha256 "eed4351984f9f8fd90e1d531fe80354d07429c4a26dcfb3900858984ffceda74"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "fe7f04fee674f3c9f422879c18891e871a3c1dc9a6c11528fa4b0b32056a1efd"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "711d28d51575f4ecee5823b2538ecf71638fa01acb7f848b7b725b9cdfd573c7"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "ba99f2fa35144414c58d052c750419af3ec2713bc08083011abdebc1aabf953d"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "349d29c59e345e3a350d748718e44f70732505866604c66c58ed87a8069f7ecf"
    sha256 cellar: :any,                 x86_64_linux:      "040b1bf3c4f0ebf148909dedecf2a7ca91f62e4b0c0000bfc1f3a50b7f18a2a2"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args(ldflags: "-X github.com/sorokin-vladimir/tele/internal/version.Version=#{version}"), "./cmd/tele"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/tele --version")
    assert_match "dumped from tele-dark", shell_output("#{bin}/tele --theme-dump=tele-dark")
  end
end
