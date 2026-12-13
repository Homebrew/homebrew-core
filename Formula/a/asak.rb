class Asak < Formula
  desc "Cross-platform audio recording/playback CLI tool with TUI"
  homepage "https://github.com/chaosprint/asak"
  url "https://github.com/chaosprint/asak/archive/refs/tags/v0.5.1.tar.gz"
  sha256 "ef9b0603c9901e497c78763cdb4ccb13a8c730d8a8496b4bbf3371569912e23e"
  license "MIT"
  head "https://github.com/chaosprint/asak.git", branch: "main"

  bottle do
    manifest_sha256 "2e2d827f8bc13170b56b2197d2d900c1940077b7e506a1682f656a7ecca04a20"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "2bafdbd1d3199b74be2fb01a99484642d713c91baaeb694ff33cc46a034458e0"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "f40011d3a2dc543af6d8d6d541701469dc5acb190246d5a84dca3a421f068e5d"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "3baca04e687232ae83999be1f5961fb5a9911433614a1544866ed5d516bef57f"
    sha256 cellar: :any,                 arm64_linux:       "f38f5cf0b208155286a73bc0dac1207dfa975629799e22caa89ab9f32f186ee1"
    sha256 cellar: :any,                 x86_64_linux:      "55e5656be58288f66f6c9d9e3c63511aa59427811f93395edccd3585aaa82736"
  end

  depends_on "pkgconf" => :build
  depends_on "rust" => :build

  on_linux do
    depends_on "alsa-lib"
    depends_on "jack" => :no_linkage
  end

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args

    bash_completion.install "target/completions/asak.bash" => "asak"
    fish_completion.install "target/completions/asak.fish"
    zsh_completion.install "target/completions/_asak"
    man1.install "target/man/asak.1"
  end

  test do
    touch "play.wav"
    output = shell_output("#{bin}/asak play.wav 2>&1", 1)
    assert_match "no suitable format reader found", output

    assert_match version.to_s, shell_output("#{bin}/asak --version")
  end
end
