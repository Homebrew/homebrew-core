class Tele < Formula
  desc "Telegram client for the terminal: a keyboard-first TUI and a CLI"
  homepage "https://github.com/sorokin-vladimir/tele"
  url "https://github.com/sorokin-vladimir/tele/archive/refs/tags/v2.1.6.tar.gz"
  sha256 "17046f33991b2226ecad8e55713996cb9d5ab08585cc502868b48282b7d29a29"
  license "GPL-3.0-only"

  bottle do
    manifest_sha256 "f0ba5938309cb2ff2a4f8c14a51a40a05b6a5ce967f362ad7111d9c18c930ea6"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "7a305c14d75e257c033e704891e46b1408101044e2cb068d639d10bb21b4c330"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "90c284d45df74a4ab06dcb8171f2b1440159327d6ec61784651faf6d7cd474f1"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "332f3cd5f5578d39d2642905a91b326a7a734eac8a18d4e7aa19fc1248c10151"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "bd1a4629407c9fb9e1599360d77ab2cab8bb1c12d1b3ba8b86d30c097eb60ef2"
    sha256 cellar: :any,                 x86_64_linux:      "766065af71da0c88d06ef9920db431a1a479856dfdc99db8e763d252f4cf5f70"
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
