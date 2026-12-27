class Tele < Formula
  desc "Telegram client for the terminal: a keyboard-first TUI and a CLI"
  homepage "https://github.com/sorokin-vladimir/tele"
  url "https://github.com/sorokin-vladimir/tele/archive/refs/tags/v2.1.10.tar.gz"
  sha256 "4aaedd68365179147421495a87882bbe3950ddacb3983797b636aea0f79f63aa"
  license "GPL-3.0-only"

  bottle do
    manifest_sha256 "4a4a7da526c2db210e75f5f46ae4d91606275ad6f7e23b97935572b644a053ea"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "e5ee4e7e814ae6fb538cbd590d8bd79fb659ca277b11909ce910e16d74fff30f"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "d683dcfbe900e083c0c42a8d39da0bdb563de259f61b77a0a3255bd1c4456e87"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "3bb3c5f8155fb830f3c04534b7111460c0868dc1ef547219fbdc800be0484ba9"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "5a7c38fa53a0463f6bdcd95a62aae2325643992f879889eaf1fdf244e505e61a"
    sha256 cellar: :any,                 x86_64_linux:      "5c84473426b8ae6d30b81c1412d0dd9d8142d045d7a0762f68116aa004cc0e6c"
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
