class Tele < Formula
  desc "Telegram client for the terminal: a keyboard-first TUI and a CLI"
  homepage "https://github.com/sorokin-vladimir/tele"
  url "https://github.com/sorokin-vladimir/tele/archive/refs/tags/v2.1.7.tar.gz"
  sha256 "0822c5728bebbad962fff211ecc0b4c33f491a8cf83636fa18b5005df18f2068"
  license "GPL-3.0-only"

  bottle do
    manifest_sha256 "2d04da9801e3111688c4b09454bac2791a78e11003950914bedc9cef12feb963"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "3df866707e029537dbd695169e19ca06e04dff9a6de083d1641e2c10fc25d10a"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "d51b35318eca0f1b46c072368239d14a194140f712c3545af503076c47dc68e4"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "0c413902fea281ac0de147ac2a7b06bcfe7feb2c0d1c36f74d82b922331ccf5e"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "85298ef9639a34278a5b4147cf49f6c9a1a8eb8af2f0ab57b5ca4500e70f2bad"
    sha256 cellar: :any,                 x86_64_linux:      "a881c5ef6be13d1f663e1a211a5e12f8df81e10f7aa22354288133feab973cf9"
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
