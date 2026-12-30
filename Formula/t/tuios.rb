class Tuios < Formula
  desc "Terminal UI OS (Terminal Multiplexer)"
  homepage "https://tuios.dev/"
  url "https://github.com/Gaurav-Gosain/tuios/archive/refs/tags/v0.14.0.tar.gz"
  sha256 "712b3e123fbfa320275c5d6433cb2a14a00f73eda1096207971a4d037caed2b9"
  license "MIT"
  head "https://github.com/Gaurav-Gosain/tuios.git", branch: "main"

  bottle do
    manifest_sha256 "3bfb7d4b45f084f20f96d6cbd48542cb02cf1772fa81c838d25f076e1ec52c35"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "2faa3dfe06a29ecb1c5357471ce1ebac01f17112aae16cf80778ab8524799eca"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "4f3c299a8fdcbfd9949c7c6794b7f049b9446c9d9746c9d12631f5b9f02e2ab3"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "02edd1fdc122ced72d92664f5a837d5237a6e6e6e37ec772c8d5130e7e399a34"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "3b6b796093dc424189312a1b5646bde966903b7acf9d2161a92c5d09104d65b1"
    sha256 cellar: :any,                 x86_64_linux:      "0be5c0e95eab55f36f1f36c64837eaf2f615b61c5bc2651047aea5f5f5149024"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args(ldflags: :goreleaser), "./cmd/tuios"

    generate_completions_from_executable(bin/"tuios", shell_parameter_format: :cobra)
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/tuios --version")

    assert_match "git_hub_dark", shell_output("#{bin}/tuios --list-themes")
  end
end
