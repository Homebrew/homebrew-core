class Tenere < Formula
  desc "TUI interface for LLMs written in Rust"
  homepage "https://github.com/pythops/tenere"
  url "https://github.com/pythops/tenere/archive/refs/tags/v0.11.3.tar.gz"
  sha256 "3605fcdff3dbd5d153ed6126e98274994bd00ed83a2a1f5587058d75797257a8"
  license "GPL-3.0-or-later"
  revision 1

  bottle do
    manifest_sha256 "d0f20c2b58af3784e9deb87e9f699e2bce181302786532bdd24d40928993cabf"
    sha256 cellar: :any, arm64_golden_gate: "2cec4d70272494e69cabd9de9b144754207adb87003da5fd96480eb310e5c1a9"
    sha256 cellar: :any, arm64_tahoe:       "a9ef5a5371083d30ffc0c00ae9c81cb9758f451f8674b16bf5936754c93bb676"
    sha256 cellar: :any, arm64_sequoia:     "517c57ce12765a023987bd8b867a996962155cda774323e896777656579369d4"
    sha256 cellar: :any, arm64_linux:       "69eb2d4bc20eb9a64c96a7ccaa704690eb6afd1040d2841a8a2bada300d36ce4"
    sha256 cellar: :any, x86_64_linux:      "b49b58130763b68400086a183b1cf4913d63abb3e534af2ebc80f8812981ebf8"
  end

  depends_on "pkgconf" => :build
  depends_on "rust" => :build
  depends_on "libgit2@1.9" # TODO: migrate to `libgit2`, https://github.com/pythops/tenere/pull/69
  depends_on "oniguruma"

  on_linux do
    depends_on "zlib-ng-compat"
  end

  # Backport dependency updates to use newer libgit2
  patch do
    url "https://github.com/pythops/tenere/commit/2cf22cc3b669c1f2be2c5e9e2c495ed8ab1c95fb.patch?full_index=1"
    sha256 "61759013e19e930e8183df312f5980f5ccfdbd27320dff58c2da943064e1b9d6"
    type :backport
  end
  patch do
    url "https://github.com/pythops/tenere/commit/f6e1ba6734258e3fb0d81778d5ed7d9685ed5bbb.patch?full_index=1"
    sha256 "fa2fef89c41669dd304366bd3e1a5ea85625a09a12096b83c1bb81deffbdf7e4"
    type :backport
  end

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    ENV["LIBGIT2_NO_VENDOR"] = "1"
    ENV["RUSTONIG_SYSTEM_LIBONIG"] = "1"

    system "cargo", "install", *std_cargo_args
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/tenere --version")
    assert_match "Can not find the openai api key", shell_output("#{bin}/tenere 2>&1", 1)
  end
end
