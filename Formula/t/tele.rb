class Tele < Formula
  desc "Telegram client for the terminal: a keyboard-first TUI and a CLI"
  homepage "https://github.com/sorokin-vladimir/tele"
  url "https://github.com/sorokin-vladimir/tele/archive/refs/tags/v2.1.8.tar.gz"
  sha256 "5752e43e73d397ec726b508e805e6d7d364e68103b003ff12d702f323545b0e8"
  license "GPL-3.0-only"

  bottle do
    manifest_sha256 "cb64e26a6b257b9a45d55efb95d6332b9b97449df6790b726c71af7b958edb29"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "cf3c8e97595b1498c04e89f2c7559b2575670796aff5b323030cbe2144dcecfa"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "42c7e19bb23e936fa60a0898d194a1d4ad05cd2514b160bf819918945c5052ee"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "d4336dfed186b63bfd8af5fed8203abe30f4581abb17398a93784e68cc0e4b22"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "3d262986f00f952a4866f87c518d7bb873b8c85692a2c6bf6fb17764f9a8a26e"
    sha256 cellar: :any,                 x86_64_linux:      "988deb31d32d001001685bff807a8c937fc12a8110ad331851e64ef8ddf9ca92"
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
