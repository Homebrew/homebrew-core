class AstGrep < Formula
  desc "Code searching, linting, rewriting"
  homepage "https://ast-grep.github.io/"
  url "https://github.com/ast-grep/ast-grep/archive/refs/tags/0.51.4.tar.gz"
  sha256 "b6a87a22016482fdb4e5850c06235c48bb30d16c21ff13947b867a800820396d"
  license "MIT"
  head "https://github.com/ast-grep/ast-grep.git", branch: "main"

  bottle do
    manifest_sha256 "6545b06c7a1f2dd91256e222405079c41a333ba4deebe10b2c1dd52416956c8c"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "f1e023884c8a13640adce5ac36277c6c48984a88b698dabb102141276251c605"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "effcc83adb89348e0f37a4ab49accf1fdce213c445c3199a30f50aea7a42502b"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "97219be3b45b5050ae2314e916ec19aaa990c4241323ff36fb33c55d20be8705"
    sha256 cellar: :any,                 arm64_linux:       "7363ecc7ccf672785d56442c9fe49540738f2d7bbda1b6e49f902700bafe1a3b"
    sha256 cellar: :any,                 x86_64_linux:      "b6a980fb326159ddad1ac1077881358bd2312822b64336bfb5785e1eb96d9f44"
  end

  depends_on "rust" => :build

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args(path: "crates/cli")

    generate_completions_from_executable(bin/"ast-grep", "completions", shells: [:bash, :zsh, :fish, :pwsh])
  end

  test do
    (testpath/"hi.js").write("console.log('it is me')")
    system bin/"ast-grep", "run", "-l", "js", "-p console.log", (testpath/"hi.js")

    assert_match version.to_s, shell_output("#{bin}/ast-grep --version")
  end
end
