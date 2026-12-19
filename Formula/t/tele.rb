class Tele < Formula
  desc "Telegram client for the terminal: a keyboard-first TUI and a CLI"
  homepage "https://github.com/sorokin-vladimir/tele"
  url "https://github.com/sorokin-vladimir/tele/archive/refs/tags/v2.1.10.tar.gz"
  sha256 "4aaedd68365179147421495a87882bbe3950ddacb3983797b636aea0f79f63aa"
  license "GPL-3.0-only"

  bottle do
    manifest_sha256 "072daaf71316e0a8b8d85f7ed5745e4000a11f43bf0583d06ead98f5eda2dfbb"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "c5781d2925172131de8b54019bf1eee42d9b92f4522af30442112ae5a771e037"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "a431d5f4f5ea191548ff0f895fbf33cce859624d2ccf76b20691dd277f9a3dd9"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "7e497c32d365628f2c19920d2ec198abba92998e997ed751d6c01481337d1754"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "a4dd1e319a082bacabb70006dbbbeb4ae35e7f6a73fa4bc82e94ea84f341e427"
    sha256 cellar: :any,                 x86_64_linux:      "fa90db6ec1c4d018816da7e6dc3e3ed2cafedbca1f5105dc62c393faabbc7a1c"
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
