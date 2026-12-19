class Mise < Formula
  desc "Polyglot runtime manager (asdf rust clone)"
  homepage "https://mise.jdx.dev/"
  url "https://github.com/jdx/mise/archive/refs/tags/v2026.12.13.tar.gz"
  sha256 "c05002a87f75dd302f5c86ba278b0ffe203193bc6856827501b978acff2b18a3"
  license "MIT"
  head "https://github.com/jdx/mise.git", branch: "main"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "6c0cecaaecf2af3c3effd866337b89b21cae54edfb7a614e3794869109031e6f"
    sha256               arm64_golden_gate: "dcd926cdf24978d774f9c5b2a6e2f094adf82743692117065abb6bfe9cd44734"
    sha256               arm64_tahoe:       "d9b084233b702d3d6e9357951fadd15c4db80e75d79d594f7a39478b09e93abd"
    sha256               arm64_sequoia:     "f5fd7eb76cc646d2b5b4cec241c7519c9cadf561ec294da76fae1a960b24d3da"
    sha256 cellar: :any, arm64_linux:       "59593d4eb562d56108797ca742df1fa5f892522e0ded5fc8069b9ca9f6f56745"
    sha256 cellar: :any, x86_64_linux:      "da5410af5caf688fad4e8ab34a23826a648a52aef4b9969c26b5ed9627cb1ceb"
  end

  depends_on "cmake" => :build
  depends_on "llvm" => :build
  depends_on "pkgconf" => :build
  depends_on "rust" => :build

  uses_from_macos "bzip2"

  on_linux do
    depends_on "openssl@4"
  end

  # downloads crates during install and binaries in the test
  deny_network_access! :postinstall

  def install
    # Ensure that the `openssl` crate picks up the intended library.
    ENV["OPENSSL_DIR"] = dep("openssl").opt_prefix if OS.linux?

    system "cargo", "install", *std_cargo_args
    man1.install "man/man1/mise.1"
    lib.mkpath
    touch lib/".disable-self-update"
    (share/"fish/vendor_conf.d/mise-activate.fish").write <<~FISH
      if [ "$MISE_FISH_AUTO_ACTIVATE" != "0" ]
        #{opt_bin}/mise activate fish | source
      end
    FISH

    # Untrusted config path problem, `generate_completions_from_executable` is not usable
    bash_completion.install "completions/mise.bash" => "mise"
    fish_completion.install "completions/mise.fish"
    zsh_completion.install "completions/_mise"
  end

  def caveats
    <<~EOS
      If you are using fish shell, mise will be activated for you automatically.
    EOS
  end

  test do
    system bin/"mise", "settings", "set", "experimental", "true"
    system bin/"mise", "use", "go@1.23"
    assert_match "1.23", shell_output("#{bin}/mise exec -- go version")
  end
end
